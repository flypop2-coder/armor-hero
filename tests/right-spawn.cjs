const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const out=path.resolve('build/right-spawn-qa');
const report={checks:[],errors:[],skills:[]};let browser,page;
function check(name,ok,detail){report.checks.push({name,passed:!!ok,detail});if(!ok)throw new Error(name+': '+JSON.stringify(detail));}
(async()=>{
 browser=await chromium.launch({headless:true,channel:'chrome'});page=await browser.newPage({viewport:{width:960,height:720}});
 page.on('pageerror',e=>report.errors.push(String(e)));page.on('console',m=>{if(m.type()==='error'&&!m.text().includes('404'))report.errors.push(m.text());});
 const c=(n,...a)=>page.evaluate(([n,a])=>player.ruffle().callExternalInterface(n,...a),[n,a]);
 const state=()=>c('armorCampaignState'),wait=ms=>page.waitForTimeout(ms);
 const until=phase=>page.waitForFunction(phase=>player.ruffle().callExternalInterface('armorCampaignState').phase===phase,phase,{timeout:18000});
 await page.goto(process.env.GAME_URL||'http://127.0.0.1:61144/build/right-spawn-qa/preview.html?test');
 await page.locator('#campaign-intro-close').click();await page.waitForFunction(()=>window.player?.armorCampaignTestKillWave,null,{timeout:60000});
 check('version 0.128.3 loads',(await c('armorState')).version==='0.128.3');
 for(const mode of ['story','double']){
  await c('armorBack');await c('armorSelect',5,mode,6);await until('normal');await wait(900);
  let s=await state(),guard=s.fighters[0],game=await c('armorState'),audit=await c('armorCombatAudit');
  check(mode+' has an existing idle guardian before monsters die',guard&&guard.waiting&&guard.onStage&&guard.attacks===0&&!guard.inEnemyRoster&&guard.action==='stand',guard);
  check(mode+' guardian is stationed beside the future exit',Math.abs(guard.x-s.guardianAnchor.x)<=81&&s.births[0].at===0,s.guardianAnchor);
  check(mode+' native and elite births are right of every player',s.enemyBirths.length>=3&&s.enemyBirths.every(e=>e.x-e.playersRight>=149),s.enemyBirths);
  check(mode+' actual enemies begin right of players',audit.enemies.every(e=>e.x>Math.max(game.p1.x,game.p2?.x||0)),audit.enemies.map(e=>({id:e.id,x:e.x})));
  const wave=s.enemyBirths.length;
  await c('armorCampaignTestKillWave');
  await c('armorTestInput',68,true);if(mode==='double')await c('armorTestInput',39,true);
  try{await page.waitForFunction(n=>{const s=player.ruffle().callExternalInterface('armorCampaignState');return s.enemyBirths.length>n;},wave,{timeout:20000});}
  finally{await c('armorTestInput',68,false);if(mode==='double')await c('armorTestInput',39,false);}
  s=await state();check(mode+' waiting guard does not stop native next-wave spawns',s.phase==='normal'&&s.fighters[0].name===guard.name&&s.fighters[0].waiting&&s.fighters[0].attacks===0,{phase:s.phase,births:s.enemyBirths.length});
  check(mode+' subsequent native wave also enters from right',s.enemyBirths.slice(wave).every(e=>e.x-e.playersRight>=149),s.enemyBirths.slice(wave));
  await c('armorTestNextStage');await c('armorCampaignTestEnd');
  await page.waitForFunction(()=>{const r=player.ruffle(),s=r.callExternalInterface('armorCampaignState');if(s.phase==='finale-wait')r.callExternalInterface('armorCampaignTestEnd');return s.phase==='guardian';},null,{timeout:15000});
  s=await state();check(mode+' activates the same preplaced guardian',s.fighters[0].name===guard.name&&!s.fighters[0].waiting&&s.fighters[0].inEnemyRoster&&Math.abs(s.births[0].x-guard.x)<1,{before:guard,after:s.fighters[0]});
 }
 for(const level of [1,2]){
  await c('armorBack');await c('armorSelect',0,'story');await until('normal');await c('armorCampaignTestLevel',level);
  await c('armorTestNextStage');await c('armorCampaignTestEnd');
  await page.waitForFunction(()=>{const r=player.ruffle(),s=r.callExternalInterface('armorCampaignState');if(s.phase==='finale-wait')r.callExternalInterface('armorCampaignTestEnd');return s.phase==='guardian';},null,{timeout:15000});
  const armor=(await state()).fighters[0].armor;
  for(const action of ['sk_p1','sk_p3',armor==='YL'?'sk_biao':'sk_quan1','sk_s1','sk_s2','sk_s3']){
   await c('armorTrainingRestore',1);await c('armorTestSetup');await c('armorTestPosition',200);await c('armorTestEnemyPosition',260);
   const start=await c('armorCampaignTestDarkAction',action);check(armor+' starts '+action,start.fighters[0].action===action,start.fighters[0]);
   const samples=[];let shot=false;
   for(let i=0;i<18;i++){
    await wait(100);const s=await state();samples.push({fighter:s.fighters[0],visuals:s.visuals.active});
    if(!shot&&s.visuals.active.some(v=>v.kind==='background')){await page.screenshot({path:path.join(out,armor+'-'+action+'.png')});shot=true;}
   }
   check(armor+' '+action+' action frames remain monochrome',samples.every(s=>s.fighter.actionMonochrome&&s.fighter.monochrome));
   check(armor+' '+action+' separate effects retain grayscale',samples.every(s=>s.visuals.every(v=>v.gray)));
   report.skills.push({armor,action,samples});
  }
  const history=(await state()).visuals.history;
  check(armor+' skill cut-in is covered',history.some(v=>v.kind==='background'),history);
  check(armor+' projectile is covered',history.some(v=>v.kind==='projectile'),history);
  check(armor+' hit effect is covered',history.some(v=>v.kind==='impact'),history);
  await c('armorCampaignTestTrail',true);await wait(160);
  const trails=(await state()).visuals.active.filter(v=>v.kind==='trail');
  check(armor+' native colored afterimage becomes grayscale',trails.length>0&&trails.every(v=>v.gray),trails);
 }
 await c('armorBack');await c('armorSelect',0,'pk',1);await wait(800);await c('armorTestAction','sk_s1');await wait(160);
 await c('armorCampaignTestTrail',false);await page.screenshot({path:path.join(out,'normal-player-color.png')});
 check('normal player skills do not acquire dark filters',(await state()).visuals.history.length===0);
 check('no JS or AVM2 runtime exceptions',report.errors.length===0,report.errors);report.passed=true;
})().catch(async e=>{report.passed=false;report.failure=String(e);console.error(e);if(page){report.failureState=await page.evaluate(()=>({campaign:player.ruffle().callExternalInterface('armorCampaignState'),game:player.ruffle().callExternalInterface('armorState')}));await page.screenshot({path:path.join(out,'failure.png')});}process.exitCode=1;}).finally(async()=>{
 fs.writeFileSync(path.join(out,'runtime-tests.json'),JSON.stringify(report,null,2)+'\n');console.log(JSON.stringify({passed:report.passed,checks:report.checks.length,errors:report.errors,failure:report.failure}));if(browser)await browser.close();
});
