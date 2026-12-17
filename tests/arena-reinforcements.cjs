const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const out=path.resolve('build/arena-reinforcements-qa');let b,p;
const report={checks:[],errors:[],encounters:[]};
function check(name,ok,detail){report.checks.push({name,passed:!!ok,detail});if(!ok)throw new Error(name+': '+JSON.stringify(detail));}
(async()=>{
 b=await chromium.launch({headless:true,channel:'chrome'});p=await b.newPage({viewport:{width:960,height:720}});
 p.on('pageerror',e=>report.errors.push(String(e)));p.on('console',m=>{if(m.type()==='error'&&!m.text().includes('404'))report.errors.push(m.text());});
 const c=(n,...a)=>p.evaluate(([n,a])=>player.ruffle().callExternalInterface(n,...a),[n,a]);
 const campaign=()=>c('armorCampaignState'),game=()=>c('armorState'),wait=ms=>p.waitForTimeout(ms);
 const until=(level,phase)=>p.waitForFunction(({level,phase})=>{const s=player.ruffle().callExternalInterface('armorCampaignState');return s.level===level&&s.phase===phase;},{level,phase},{timeout:16000});
 const click=async(x,y)=>{const r=await p.locator('ruffle-player').boundingBox(),s=Math.min(r.width/660,r.height/460);await p.mouse.click(r.x+(r.width-660*s)/2+x*s,r.y+(r.height-460*s)/2+y*s);};
 await p.goto(process.env.GAME_URL||'http://127.0.0.1:61144/build/arena-reinforcements-qa/preview.html?test');
 await p.locator('#campaign-intro-close').click();await p.waitForFunction(()=>window.player?.armorTrainingStage,null,{timeout:60000});
 check('new build loads',(await game()).version==='0.129.2');
 const list=await c('armorTrainingStages');
 check('only levels 5 10 15 20 are marked as dark duels',JSON.stringify(list.levels.filter(l=>l.arena).map(l=>l.level))==='[5,10,15,20]'&&list.total===24,list.levels);
 for(const mode of ['story','double']){
  await c('armorSelect',5,mode,6);await until(1,'normal');await wait(500);
  const expected=mode==='double'?[6,7,8,9]:[4,5,6,7];
  check(mode+' panel shows escalating totals',JSON.stringify((await c('armorTrainingStages')).levels.filter(l=>l.arena).map(l=>l.arenaEnemies))===JSON.stringify(expected));
  for(const level of [5,10,15,20]){
   await c('armorTrainingOpen',true);await wait(80);await click(556,126);await wait(80);
   const i=level-1;await click(88+(i%6)*95,194+Math.floor(i/6)*35);await wait(80);
   check(mode+' panel selects dark level '+level,(await game()).testPanel.selectedLevel===level);
   if(mode==='story'&&level===5)await p.screenshot({path:path.join(out,'level-selector.png')});
   await click(530,388);await until(level,'arena');await wait(150);
   let s=await campaign(),g=await game(),audit=await c('armorCombatAudit');const count=mode==='double'?5:4,total=3+level/5+(mode==='double'?2:0);
   check(mode+' '+level+' is an immediate standalone duel',s.arenaLevel&&s.arenaTotal===total&&s.arenaSpawned===count&&s.arenaReserve===total-count&&s.arenaRemaining===total&&s.fighters.length===count&&s.fighters.every(f=>f.onStage&&!f.guardian&&!f.waiting&&f.monochrome),s.fighters);
   check(mode+' '+level+' has never spawned monsters or elites',s.enemyBirths.length===0&&s.elitesAdded===0&&s.waves===0&&s.queued===0&&s.history.every(h=>h.phase==='arena'),s.history);
   check(mode+' '+level+' contains exactly the dark armor roster',audit.enemies.length===count&&audit.enemies.every(e=>s.fighters.some(f=>f.name===e.name)),audit.enemies.map(e=>e.id));
   check(mode+' '+level+' preserves players',g.mode===mode&&g.p1.id==='EM'&&(mode==='story'||g.p2.id==='XT'));
   check(mode+' '+level+' forms up to the right of the players',s.births.every(f=>f.x>Math.max(g.p1.x,g.p2?.x||0))&&new Set(s.births.map(f=>f.x)).size===count,{births:s.births,hero:g.p1.x,p2:g.p2?.x});
   for(const component of [false,true]){const r=await c('armorCampaignTestSpawn','bull2',component);check('arena '+level+' rejects '+(component?'timeline':'direct')+' monster entry',!r.created&&r.before===r.after,r);}
   check('arena '+level+' rejects test-panel monsters',(await c('armorTrainingMonster','bull2',1,1)).includes('不能添加怪兽'));
   await c('armorSetPaused',true);const frozen=(await campaign()).fighters;await wait(250);
   check('arena '+level+' pauses the armor AI',JSON.stringify(frozen.map(f=>[f.x,f.attacks]))===JSON.stringify((await campaign()).fighters.map(f=>[f.x,f.attacks])));await c('armorSetPaused',false);
   await wait(3500);s=await campaign();audit=await c('armorCombatAudit');
   check('arena '+level+' remains pure after native timers',audit.enemies.length===count&&audit.enemies.every(e=>s.fighters.some(f=>f.name===e.name)));
   check('arena '+level+' dark AI engages',s.fighters.some(f=>f.attacks>0),s.fighters.map(f=>({armor:f.armor,attacks:f.attacks,x:f.x})));
   if(level===5)await p.screenshot({path:path.join(out,mode+'-duel.png')});
   await c('armorTestNextStage');check('arena '+level+' blocks an early level exit',(await campaign()).phase==='arena');
   if(total>count)await c('armorSetPaused',true);
   await c('armorCampaignTestDefeat');
   if(total>count){
    s=await campaign();check('first batch cannot clear '+mode+' '+level,s.phase==='arena'&&s.arenaReserve>0&&s.arenaRemaining===s.arenaReserve,{phase:s.phase,reserve:s.arenaReserve,remaining:s.arenaRemaining});
    const deployed=s.arenaSpawned;await wait(300);check('pause freezes pending reinforcements',(await campaign()).arenaSpawned===deployed);await c('armorSetPaused',false);
    await p.waitForFunction(n=>player.ruffle().callExternalInterface('armorCampaignState').arenaSpawned>n,count,{timeout:6000});
    s=await campaign();check('reinforcements keep the same level active',s.phase==='arena'&&s.level===level&&s.arenaRemaining>0,s.arenaRemaining);
    const live=s.fighters.filter(f=>f.onStage&&!f.dead);check('reinforcements respect the active limit',live.length<=count,live.length);
   }
   await p.waitForFunction(()=>{const r=player.ruffle(),s=r.callExternalInterface('armorCampaignState');if(s.phase==='arena')r.callExternalInterface('armorCampaignTestDefeat');return s.phase==='clear';},null,{timeout:25000,polling:200});
   s=await campaign();
   check('all '+total+' opponents must be deployed and defeated',s.arenaSpawned===total&&s.arenaTotal===total&&s.arenaReserve===0&&s.arenaRemaining===0&&s.births.length===total&&new Set(s.births.map(f=>f.name)).size===total,{spawned:s.arenaSpawned,births:s.births.length,total});
   check('all reinforcements enter from the right',s.births.filter(f=>f.reinforcement).every(f=>f.x-f.playersRight>=169)&&s.births.filter(f=>f.reinforcement).length===total-count,s.births);
   check('all dark armor frames stay monochrome',s.fighters.every(f=>f.monochrome&&f.actionMonochrome));
   report.encounters.push({mode,level,total,initial:count,births:s.births,placement:s.placement});
   await until(level+1,'normal');await wait(700);s=await campaign();
   check('winning '+level+' goes directly to '+(level+1),!s.arenaLevel&&s.completed===level&&s.fighters.length===1&&s.fighters[0].waiting,s.level);
  }
  await c('armorBack');
 }
 await c('armorSelect',5,'story',1,20);await until(20,'arena');check('late level begins with reserves',(await campaign()).arenaReserve===3);
 await c('armorTrainingStage',2);await until(2,'normal');await wait(2000);
 let cancelled=await campaign();check('selecting another level cancels the old reserves',cancelled.arenaReserve===0&&cancelled.arenaTotal===0&&cancelled.fighters.length===1&&cancelled.fighters[0].waiting,cancelled.arenaReserve);
 await c('armorBack');await c('armorSelect',0,'pk',1);await wait(700);check('PK remains separate',!(await campaign()).enabled&&(await c('armorCombatAudit')).enemies.length===0);
 check('no JavaScript or AVM2 errors',report.errors.length===0,report.errors);report.passed=true;
})().catch(async e=>{report.passed=false;report.failure=String(e);console.error(e);if(p){report.state=await p.evaluate(()=>({campaign:player.ruffle().callExternalInterface('armorCampaignState'),game:player.ruffle().callExternalInterface('armorState')}));await p.screenshot({path:path.join(out,'failure.png')});}process.exitCode=1;}).finally(async()=>{
 fs.writeFileSync(path.join(out,'runtime-tests.json'),JSON.stringify(report,null,2)+'\n');console.log(JSON.stringify({passed:report.passed,checks:report.checks.length,encounters:report.encounters.length,errors:report.errors,failure:report.failure}));if(b)await b.close();
});
