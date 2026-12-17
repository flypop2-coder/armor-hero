const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const out=process.env.CAMPAIGN_REPORT_DIR?path.resolve(process.env.CAMPAIGN_REPORT_DIR):path.resolve(__dirname,'../build/campaign-qa');fs.mkdirSync(out,{recursive:true});
const modesOnly=process.env.CAMPAIGN_MODES_ONLY==='1';
const rightSpawn=process.env.CAMPAIGN_RIGHT_SPAWN==='1';
const expectedLevels=Number(process.env.CAMPAIGN_LEVELS||18);
const numberedArenas=process.env.CAMPAIGN_NUMBERED_ARENAS==='1';
const reinforcedArenas=process.env.CAMPAIGN_ARENA_REINFORCEMENTS==='1';
const report={checks:[],errors:[],levels:[]};let browser,page;
function check(name,ok,detail){report.checks.push({name,passed:!!ok,detail});if(!ok)throw new Error(name+': '+JSON.stringify(detail));}
(async()=>{
 browser=await chromium.launch({headless:true,channel:'chrome',args:['--autoplay-policy=no-user-gesture-required']});
 page=await browser.newPage({viewport:{width:960,height:720}});
 page.on('pageerror',e=>report.errors.push(String(e)));
 const call=(name,...args)=>page.evaluate(([name,args])=>player.ruffle().callExternalInterface(name,...args),[name,args]);
 const campaign=()=>call('armorCampaignState'),state=()=>call('armorState');
 const until=async(phase,timeout=12000)=>page.waitForFunction(value=>player.ruffle().callExternalInterface('armorCampaignState').phase===value,phase,{timeout});
 const wait=ms=>page.waitForTimeout(ms);
 const defeatArena=async()=>{
  if(!reinforcedArenas){await call('armorCampaignTestDefeat');return;}
  await page.waitForFunction(()=>{const r=player.ruffle(),s=r.callExternalInterface('armorCampaignState');if(s.phase==='arena')r.callExternalInterface('armorCampaignTestDefeat');return s.phase==='clear';},null,{timeout:25000,polling:200});
 };
 let postedGuard;
 const observeGuardian=async()=>{
  if(!rightSpawn)return;
  const s=await campaign();postedGuard=s.fighters[0];
  check('level '+s.level+' starts with a targetable guardian',postedGuard&&postedGuard.onStage&&!postedGuard.waiting&&postedGuard.inEnemyRoster,postedGuard);
  check('level '+s.level+' native and elite enemies enter from the right',s.enemyBirths.length>0&&s.enemyBirths.every(e=>e.x-e.playersRight>=149),s.enemyBirths);
  check('level '+s.level+' guardian is stationed at the exit',Math.abs(s.births[0].x-s.guardianAnchor.x)<=81,s.guardianAnchor);
 };
 const reachFirstWave=async()=>{
  await wait(700);
  if((await campaign()).elitesAdded>=2)return;
  // Later maps trigger their first wave only when the player approaches it.
  await call('armorTestInput',68,true);
  try{await page.waitForFunction(()=>player.ruffle().callExternalInterface('armorCampaignState').elitesAdded>=2,null,{timeout:20000});}
  finally{await call('armorTestInput',68,false);}
 };
 const reachGuardian=async()=>{
  // Native waves can still have delayed spawns after the exit request.
  await page.waitForFunction(()=>{
   const r=player.ruffle(),s=r.callExternalInterface('armorCampaignState');
   if(s.phase==='finale-wait')r.callExternalInterface('armorCampaignTestEnd');
   return s.phase==='guardian';
  },null,{timeout:16000,polling:180});
  if(rightSpawn&&postedGuard){const s=await campaign();check('level '+s.level+' keeps the same guardian at activation',s.fighters[0].name===postedGuard.name&&!s.fighters[0].waiting&&s.fighters[0].inEnemyRoster,{before:postedGuard.name,after:s.fighters[0].name});}
 };
 await page.goto(process.env.GAME_URL||'http://127.0.0.1:61144/desktop.html?test');
 // Historical preview packages include the old introduction.
 if(await page.locator('#campaign-intro-close').isVisible())await page.locator('#campaign-intro-close').click();
 await page.waitForFunction(()=>window.player?.armorCampaignState,null,{timeout:60000});
 check('startup reaches the main menu',(await state()).page==='[object MainMenuPage]');
 if(!modesOnly){
 report.routes=await call('armorCampaignTestRoutes');check('campaign route has '+expectedLevels+' levels',report.routes.length===expectedLevels,report.routes);
 await call('armorSelect',5,'story');await until('normal');await wait(800);
 let s=await campaign();let audit=await call('armorCombatAudit');
 check('ordinary monsters have more HP',audit.enemies.some(e=>e.id==='goblin'&&e.maxHp>100),audit.enemies.map(e=>({id:e.id,hp:e.maxHp})));
 check('advanced reinforcements join the first level',s.elitesAdded>=2&&audit.enemies.some(e=>e.id==='bull2'),s);
 await observeGuardian();
 await page.screenshot({path:path.join(out,'elite-wave.png')});
 // Exercise the actual guarded native transition, including repeated requests.
 await call('armorTestNextStage');await wait(100);check('native next-level route waits for the finale',(await campaign()).phase==='finale-wait'&&(await state()).stage==='blade1');
 await call('armorCampaignTestEnd');await reachGuardian();
 if(rightSpawn){s=await campaign();await call('armorTestPosition',s.fighters[0].x-210,s.fighters[0].y);}
 await wait(7000);s=await campaign();let health=(await state()).p1.hp;
 check('dark opponent chases and attacks',s.fighters[0].attacks>0,s.fighters[0]);
 check('dark opponent uses a native skill',s.fighters[0].skills>0,s.fighters[0]);
 check('enemy attacks damage the player',health<2400,health);
 await call('armorSetPaused',true);const frozen=(await campaign()).fighters[0];await wait(300);const still=(await campaign()).fighters[0];
 check('pause freezes dark AI',frozen.x===still.x&&frozen.attacks===still.attacks);await call('armorSetPaused',false);
 await call('armorTestSetup');await call('armorTestPosition',200);await call('armorTestEnemyPosition',285);let before=(await campaign()).fighters[0].hp;
 await call('armorSkill',0);await wait(1300);s=await campaign();
 check('player native skill damages the dark opponent',s.fighters[0].hp<before,{before,after:s.fighters[0].hp});
 await page.screenshot({path:path.join(out,'guardian-combat.png')});
 const count=report.routes.length;
 for(let level=1;level<=count;level++){
  if(numberedArenas&&level%5===0){
   await until('arena');s=await campaign();audit=await call('armorCombatAudit');
   check('level '+level+' directly enters its standalone duel',s.level===level&&s.arenaLevel&&s.fighters.length===(reinforcedArenas?4:2)&&s.fighters.every(f=>!f.guardian&&!f.waiting),s);
   check('level '+level+' never contains ordinary waves',s.enemyBirths.length===0&&s.elitesAdded===0&&s.queued===0&&s.waves===0&&audit.enemies.every(e=>s.fighters.some(f=>f.name===e.name)),s.enemyBirths);
   check('level '+level+' uses its own numbered route',(await state()).stage===report.routes[level-1].name);
   await call('armorTestNextStage');check('arena '+level+' prevents early exit',(await campaign()).phase==='arena');
   if(level===5)await page.screenshot({path:path.join(out,'dark-arena.png')});
   await defeatArena();
   if(reinforcedArenas){s=await campaign();check('level '+level+' defeats its complete armor roster',s.arenaTotal===3+level/5&&s.arenaSpawned===s.arenaTotal&&s.arenaReserve===0&&s.arenaRemaining===0,{total:s.arenaTotal,spawned:s.arenaSpawned});}
  }else{
  if(level>1){await until('normal');await reachFirstWave();s=await campaign();check('level '+level+' has advanced reinforcements',s.elitesAdded>=2,s.elitesAdded);await observeGuardian();await call('armorTrainingRestore',1);await call('armorTestNextStage');await call('armorCampaignTestEnd');await reachGuardian();}
  s=await campaign();
  check('level '+level+' has one black-and-white guardian',s.level===level&&s.fighters.length===1&&s.fighters[0].guardian&&s.fighters[0].monochrome&&!s.fighters[0].isHero,s);
  check('level '+level+' uses the expected original map',(await state()).stage===report.routes[level-1].name,(await state()).stage);
  await call('armorTestNextStage');check('guardian prevents early exit '+level,(await campaign()).phase==='guardian');
  await call('armorCampaignTestDefeat');
  if(level%5===0){
   await until('arena',15000);s=await campaign();
   check('level '+level+' adds a separate two-enemy dark encounter',s.fighters.length===2&&new Set(s.fighters.map(f=>f.armor)).size===2,s);
   audit=await call('armorCombatAudit');
   check('arena '+level+' contains only dark enemy actors',audit.enemies.length===s.fighters.length&&audit.enemies.every(e=>s.fighters.some(f=>f.name===e.name)),audit.enemies.map(e=>e.id));
   await call('armorTestNextStage');check('arena blocks early advancement '+level,(await campaign()).phase==='arena');
   if(level===5){await wait(1800);await page.screenshot({path:path.join(out,'dark-arena.png')});}
   await call('armorCampaignTestDefeat');
  }
  }
  if(level<count){await page.waitForFunction(({n,arena})=>{const s=player.ruffle().callExternalInterface('armorCampaignState');return s.phase===(arena?'arena':'normal')&&s.level===n},{n:level+1,arena:numberedArenas&&(level+1)%5===0},{timeout:15000});}
  else await page.waitForFunction(()=>player.ruffle().callExternalInterface('armorState').page!=='[object Sprite]',null,{timeout:15000});
  report.levels.push({level,arena:level%5===0,completed:true});console.log('Cleared',level,level%5===0?(numberedArenas?'dark-duel stage':'with dark arena'):'');
 }
 check('final level reaches the original victory screen',(await campaign()).completed===expectedLevels,(await state()).page);
 }
 await call('armorBack');await wait(300);await call('armorSelect',5,'double',6);await until('normal');
 await page.waitForFunction(()=>player.ruffle().callExternalInterface('armorCampaignState').elitesAdded>=3,null,{timeout:5000});
 check('co-op receives additional reinforcements',(await campaign()).elitesAdded>=3);
 await call('armorCampaignTestLevel',numberedArenas?4:5);await observeGuardian();await call('armorCampaignTestEnd');await reachGuardian();
 check('co-op guardian health scales for two players',(await campaign()).fighters[0].maxHp>1975);
 check('co-op guardian uses whole-number health',Number.isInteger((await campaign()).fighters[0].maxHp));
 await call('armorCampaignTestDefeat');await until('arena',15000);
 check('co-op arena fields its active dark armor roster',(await campaign()).fighters.length===(reinforcedArenas?5:3));
 if(reinforcedArenas)check('co-op arena schedules the larger total',(await campaign()).arenaTotal===6&&(await campaign()).arenaReserve===1);
 await call('armorBack');await wait(400);await call('armorSelect',0,'pk',1);await wait(900);
 check('PK mode keeps normal player-versus-player rules',!(await campaign()).enabled&&(await call('armorCombatAudit')).enemies.length===0);
 await call('armorBack');await wait(300);await call('armorSelect',6,'story');await until('normal');
 check('new run resets the campaign counter',(await campaign()).level===1&&(await campaign()).completed===0);
 check('no JavaScript runtime exceptions',report.errors.length===0,report.errors);
 report.passed=true;
})().catch(async e=>{report.passed=false;report.failure=String(e);console.error(e);if(page){report.failureState=await page.evaluate(()=>({campaign:player.ruffle().callExternalInterface('armorCampaignState'),game:player.ruffle().callExternalInterface('armorState')}));await page.screenshot({path:path.join(out,'failure.png')});}process.exitCode=1;}).finally(async()=>{
 fs.writeFileSync(path.join(out,modesOnly?'mode-tests.json':'runtime-tests.json'),JSON.stringify(report,null,2)+'\n');
 console.log(JSON.stringify({passed:report.passed,checks:report.checks.length,failure:report.failure}));if(browser)await browser.close();
});
