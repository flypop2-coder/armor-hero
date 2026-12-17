const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const out=path.resolve('build/shadow-campaign-qa');const report={checks:[],errors:[],levels:[],finals:[]};let b,p;
function check(name,ok,detail){report.checks.push({name,passed:!!ok,detail});if(!ok)throw new Error(name+': '+JSON.stringify(detail));}
(async()=>{
 b=await chromium.launch({headless:true,channel:'chrome'});p=await b.newPage({viewport:{width:960,height:720}});
 p.on('pageerror',e=>report.errors.push(String(e)));p.on('console',m=>{if(m.type()==='error'&&!m.text().includes('404'))report.errors.push(m.text());});
 const c=(n,...a)=>p.evaluate(([n,a])=>player.ruffle().callExternalInterface(n,...a),[n,a]);
 const state=()=>c('armorCampaignState'),game=()=>c('armorState'),wait=ms=>p.waitForTimeout(ms);
 const ready=level=>p.waitForFunction(level=>{const s=player.ruffle().callExternalInterface('armorCampaignState');return s.level===level&&['normal','arena','shadow-final'].includes(s.phase)&&s.scenePresent;},level,{timeout:18000});
 const start=async(level,mode='story')=>{await c('armorBack');await c('armorSelect',5,mode,5,level);await ready(level);await wait(800);};
 const until=phase=>p.waitForFunction(phase=>player.ruffle().callExternalInterface('armorCampaignState').phase===phase,phase,{timeout:18000});
 const restore=async()=>{await c('armorTrainingRestore',1);if((await game()).p2)await c('armorTrainingRestore',2);};
 await p.goto(process.env.GAME_URL||'http://127.0.0.1:61144/build/shadow-campaign-qa/preview.html?test');await p.locator('#campaign-intro-close').click();
 await p.waitForFunction(()=>window.player?.armorCampaignTestDefeatShadows,null,{timeout:60000});
 check('new build loads',(await game()).version==='0.130.7');
 const info=await c('armorTrainingStages'),finalTotal=info.levels[23].shadowEnemies;
 const expected=level=>level===24?finalTotal:level>10?2:level>5?1:0;
 check('24-stage schedule has exact threshold counts',info.total===24&&info.levels.every(r=>r.shadowEnemies===expected(r.level))&&info.levels[23].shadowOnly&&info.levels[23].shadowBatch===2,info.levels.map(r=>({level:r.level,bosses:r.shadowEnemies,only:r.shadowOnly})));
 check('dark armor encounters remain at 5 10 15 20',JSON.stringify(info.levels.filter(r=>r.arena).map(r=>r.level))==='[5,10,15,20]');
 for(let level=1;level<=24;level++){
  await start(level);const s=await state(),g=await game(),audit=await c('armorCombatAudit');const visible=level===24?2:expected(level);
  check('level '+level+' has exactly its scheduled black beasts',s.shadowTotal===expected(level)&&s.shadowSpawned===visible&&s.shadowOnField===visible&&s.shadows.length===visible&&audit.enemies.filter(e=>e.id==='shadow').length===visible,{total:s.shadowTotal,spawned:s.shadowSpawned,onField:s.shadowOnField,enemies:audit.enemies.map(e=>e.id)});
  check('level '+level+' bosses spawn right of every player',s.shadowBirths.every(e=>e.x>e.playersRight+149)&&new Set(s.shadowBirths.map(e=>e.x)).size===visible,s.shadowBirths);
  if(level===24)check('final level starts as pure black beasts',s.phase==='shadow-final'&&s.fighters.length===0&&s.queued===0&&s.elitesAdded===0&&s.waves===0&&audit.enemies.every(e=>e.id==='shadow'));
  else if(s.arenaLevel)check('arena '+level+' keeps black beasts with dark armors only',s.fighters.length===4&&s.arenaRemaining===s.arenaTotal&&audit.enemies.every(e=>e.id==='shadow'||s.fighters.some(f=>f.name===e.name))&&s.waves===0);
  else {const native=await c('armorCampaignTestSpawn','bull2',false);check('ordinary level '+level+' retains native monster entry and waiting guardian',s.fighters.length===1&&s.fighters[0].waiting&&!s.onlyDark&&s.elitePerWave>0&&native.created);}
  if(visible){check('level '+level+' exposes the boss HUD',g.bossHud.visible&&g.bosses.length===visible&&(visible<2||g.bossHud.text.includes('× 2')),g.bossHud);}
  if([6,11,20,24].includes(level))await p.screenshot({path:path.join(out,'level-'+level+'.png')});
  report.levels.push({mode:'story',level,total:s.shadowTotal,births:s.shadowBirths});console.log('level '+level+' roster passed');
 }
 for(const level of [6,10,11,20,24]){
  await start(level,'double');const s=await state();check('co-op '+level+' uses the same requested black beast count',s.shadowTotal===expected(level)&&s.shadowOnField===(level===24?2:expected(level))&&s.shadowBirths.every(e=>e.x>e.playersRight),s.shadowBirths);
  if(level===20)check('co-op dark armor totals stay independent of the two bosses',s.arenaTotal===9&&s.arenaSpawned===5&&s.arenaReserve===4&&s.arenaRemaining===9);
 }
 // A guardian cannot activate until its black beasts have actually died.
 for(const level of [6,11,23]){
  await start(level);await c('armorTestNextStage');
  for(let n=0;n<65;n++){
   await c('armorCampaignTestKillWave',true);await restore();await wait(140);const s=await state(),audit=await c('armorCombatAudit');
   if(s.queued===0&&audit.enemies.every(e=>e.id==='shadow'||e.dead))break;
  }
  await wait(750);let s=await state();check('level '+level+' gate waits for surviving black beasts',s.phase==='finale-wait'&&s.shadowRemaining===expected(level)&&s.fighters[0].waiting,s.phase);
  if(expected(level)===2){await c('armorCampaignTestDefeatShadows',1);await wait(800);s=await state();check('level '+level+' still waits for the second beast',s.shadowRemaining===1&&s.phase==='finale-wait');}
  await c('armorCampaignTestDefeatShadows');await until('guardian');s=await state();check('level '+level+' guardian activates after all beasts die',s.shadowRemaining===0&&!s.fighters[0].waiting);
  await c('armorCampaignTestDefeat');await ready(level+1);s=await state();check('winning '+level+' creates the correct next-stage bosses',s.shadowTotal===expected(level+1)&&s.shadowSpawned===(level+1===24?2:expected(level+1)),{level:s.level,total:s.shadowTotal,spawned:s.shadowSpawned});
 }
 // Dark reinforcements must not count giant bosses against their own slots.
 for(const level of [10,15,20]){
  await start(level);let s=await state();
  for(let n=0;n<85;n++){
   await c('armorCampaignTestDefeat');await restore();await wait(160);s=await state();
   if(s.arenaReserve===0&&s.fighters.every(f=>!f.onStage))break;
  }
  check('arena '+level+' deploys all dark reinforcements beside black beasts',s.arenaSpawned===s.arenaTotal&&s.arenaRemaining===0&&s.shadowRemaining===expected(level)&&s.phase==='arena',s);
  await c('armorTestNextStage');await wait(400);check('arena '+level+' cannot skip living black beasts',(await state()).phase==='arena');
  await c('armorCampaignTestDefeatShadows');await ready(level+1);check('arena '+level+' proceeds after both enemy groups are defeated',(await state()).shadowTotal===expected(level+1));
 }
 for(const mode of ['story','double']){
  await start(24,mode);let s=await state();
  for(const id of ['goblin','bull2','darkYL','darkFY'])for(const component of [false,true]){
   const r=await c('armorCampaignTestSpawn',id,component);check('final '+mode+' rejects '+id+' '+(component?'timeline':'factory'),!r.created&&r.before===r.after,r);
  }
  check('final test panel rejects other monsters',(await c('armorTrainingMonster','bull2',1,1)).includes('只能添加暗影黑魔兽'));
  await c('armorTestNextStage');check('final cannot end while reserves exist',(await state()).phase==='shadow-final');
  await c('armorCampaignTestDefeatShadows',1);await wait(2600);await restore();s=await state();
  check('one surviving boss holds the current pair',s.shadowSpawned===2&&s.shadowOnField===1&&s.shadowReserve===finalTotal-2&&s.phase==='shadow-final',s.shadowSpawned);
  await c('armorSetPaused',true);await c('armorCampaignTestDefeatShadows');await wait(400);check('pause holds the pending final waves',(await state()).shadowSpawned===2);await c('armorSetPaused',false);
  while((s=await state()).shadowSpawned<finalTotal){
   const before=s.shadowSpawned;
   await c('armorCampaignTestDefeatShadows');
   await p.waitForFunction(before=>{const r=player.ruffle();r.callExternalInterface('armorTrainingRestore',1);r.callExternalInterface('armorTrainingRestore',2);return r.callExternalInterface('armorCampaignState').shadowSpawned>before;},before,{timeout:10000,polling:100});
   s=await state();const audit=await c('armorCombatAudit');
   check(mode+' final batch '+s.shadowSpawned+' contains only two black beasts',s.shadowSpawned===Math.min(finalTotal,before+2)&&s.shadowOnField===Math.min(2,finalTotal-before)&&audit.enemies.every(e=>e.id==='shadow')&&s.phase==='shadow-final',{spawned:s.shadowSpawned,remaining:s.shadowRemaining,ids:audit.enemies.map(e=>e.id)});
  }
  await c('armorCampaignTestDefeatShadows');await until('clear');s=await state();
  check(mode+' final requires every scheduled beast defeated',s.shadowRemaining===0&&s.shadowReserve===0&&s.shadowSpawned===finalTotal&&s.shadowBirths.length===finalTotal&&new Set(s.shadowBirths.map(e=>e.name)).size===finalTotal,s.shadowBirths);
  await p.waitForFunction(()=>{const r=player.ruffle(),s=r.callExternalInterface('armorCampaignState'),g=r.callExternalInterface('armorState');return s.completed===24&&!s.scenePresent&&g.p1===null;},null,{timeout:10000});
  const end=await game();report.finals.push({mode,total:finalTotal,page:end.page});check(mode+' final reaches the native victory flow',end.page!=='[object Sprite]',end.page);
 }
 await start(24);await c('armorTrainingStage',2);await ready(2);await wait(1600);const reset=await state();check('leaving final cancels its reserved bosses',reset.shadowTotal===0&&reset.shadowSpawned===0&&reset.shadows.length===0&&(await c('armorCombatAudit')).enemies.every(e=>e.id!=='shadow'));
 await start(11);await c('armorTrainingOpen',true);await wait(60);
 const box=await p.locator('ruffle-player').boundingBox(),scale=Math.min(box.width/660,box.height/460);
 const click=async(x,y)=>p.mouse.click(box.x+(box.width-660*scale)/2+x*scale,box.y+(box.height-460*scale)/2+y*scale);
 await click(556,126);await click(563,300);await wait(100);check('test panel selects final level',(await game()).testPanel.selectedLevel===24);await p.screenshot({path:path.join(out,'final-selector.png')});await c('armorTrainingOpen',false);
 const before=(await game()).p1.x;await p.keyboard.down('d');await wait(220);const moved=(await game()).p1.x;await p.keyboard.up('d');check('Emperor movement remains available with campaign bosses',moved>before&&(await c('armorInputAudit')).ownTick);
 await c('armorBack');await c('armorSelect',5,'pk',0);await wait(900);check('PvP stays outside the boss campaign',!(await state()).enabled&&(await c('armorCombatAudit')).enemies.length===0);
 check('no JavaScript or AVM2 errors',report.errors.length===0,report.errors);report.passed=true;
})().catch(async e=>{console.error(e);report.passed=false;report.failure=String(e);process.exitCode=1;if(p){try{report.state=await p.evaluate(()=>({game:player.ruffle().callExternalInterface('armorState'),campaign:player.ruffle().callExternalInterface('armorCampaignState')}));await p.screenshot({path:path.join(out,'failure.png')});}catch{}}}).finally(async()=>{
 fs.writeFileSync(path.join(out,'runtime-tests.json'),JSON.stringify(report,null,2)+'\n');console.log(JSON.stringify({passed:report.passed,checks:report.checks.length,levels:report.levels.length,finals:report.finals,errors:report.errors,failure:report.failure}));if(b)await b.close();
});
