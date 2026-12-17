const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const out=path.resolve('build/auto-campaign-qa'),report={checks:[],transitions:[],errors:[],fixture:'existing QA death hooks accelerate enemy removal; movement and transitions remain native'};let b,p;
function check(name,ok,detail){report.checks.push({name,passed:!!ok,detail});if(!ok)throw Error(name+': '+JSON.stringify(detail));}
(async()=>{
 b=await chromium.launch({headless:true,channel:'chrome'});p=await b.newPage({viewport:{width:960,height:720}});
 p.on('pageerror',e=>report.errors.push(String(e)));p.on('console',m=>{if(m.type()==='error'&&!m.text().includes('404'))report.errors.push(m.text());});
 const c=(n,...a)=>p.evaluate(([n,a])=>player.ruffle().callExternalInterface(n,...a),[n,a]),state=()=>c('armorCampaignState'),game=()=>c('armorState'),auto=()=>c('armorAutoState'),wait=ms=>p.waitForTimeout(ms);
 const ready=level=>p.waitForFunction(n=>{const s=player.ruffle().callExternalInterface('armorCampaignState');return s.level===n&&s.scenePresent&&s.navigation.ready;},level,{timeout:18000});
 const start=async(level,mode='story')=>{await c('armorBack');await c('armorAutoCombat',1,false);await c('armorAutoCombat',2,false);await c('armorSelect',5,mode,5,level);await ready(level);await wait(350);await c('armorTrainingCooldown',false);await c('armorTestEnergy',0);};
 const phase=name=>p.waitForFunction(name=>player.ruffle().callExternalInterface('armorCampaignState').phase===name,name,{timeout:15000});
 const walkNext=async(level,side=1)=>{
  const before=(await game())[side===1?'p1':'p2'],nav=(await state()).navigation,trace=[];
  const end=Date.now()+20000;
  while(Date.now()<end){const s=await state(),g=await game(),a=(await auto()).players[side-1];if(s.level!==level)break;
   trace.push({x:g[side===1?'p1':'p2']?.x,phase:s.phase,door:s.navigation.door,exitX:s.navigation.x,keys:a.keys,status:a.status});await wait(50);
  }
  await ready(level+1);const a=(await auto()).players[side-1];
  check('level '+level+' walks to the exit before changing stage',trace.length>2&&trace.some(x=>x.door)&&a.lastExit?.level===level&&Math.abs(a.lastExit.x-a.lastExit.doorX)<=36&&trace.some(x=>x.x>before.x+35),{exit:a.lastExit,tail:trace.slice(-12)});
  check('level '+level+' keeps campaign mode in the next scene',a.enabled&&a.mode==='campaign',a);
  report.transitions.push({from:level,to:level+1,side,fromX:before.x,exit:a.lastExit,trace});
 };
 await p.goto('http://127.0.0.1:61144/build/auto-campaign-qa/preview.html?test');await p.locator('#campaign-intro-close').click();await p.waitForFunction(()=>window.player?.armorCampaignState,null,{timeout:60000});
 for(const level of [1,4,23]){
  await start(level);await c('armorCampaignTestExit',600);await c('armorTestPosition',120);await c('armorAutoCombat',1,true,'campaign');await c('armorCampaignTestEnd');await phase('guardian');
  check('level '+level+' does not skip its dark guardian',(await state()).fighters.some(f=>f.hp>0));await c('armorCampaignTestDefeat');await phase('clear');
  await c('armorTestPosition',120);await c('armorTestNextStage');check('level '+level+' gate remains closed while player is far away',(await state()).level===level&&(await state()).phase==='clear');
  await walkNext(level);console.log('normal '+level+' exit passed');
 }
 for(const level of [5,10,15,20]){
  const coop=level===10,side=coop?2:1;await start(level,coop?'double':'story');if(coop){await c('armorTestPosition',90,370,1);await c('armorTestEnergy',0,2);}
  await c('armorAutoCombat',side,true,'campaign');const total=(await state()).arenaTotal;
  await c('armorTestNextStage');check('arena '+level+' blocks early exit',(await state()).phase==='arena');
  const deadline=Date.now()+22000;
  let pure=true;while(Date.now()<deadline){const s=await state();if(s.phase==='clear')break;pure=pure&&s.shadowTotal===0;await c('armorCampaignTestDefeat');await wait(160);}
  await phase('clear');let s=await state();check('arena '+level+' contains no black beasts',pure);check('arena '+level+' requires all dark armor reinforcements',s.arenaSpawned===total&&s.arenaReserve===0&&s.arenaRemaining===0,s);
  await c('armorTestPosition',120,370,side);if(coop)await c('armorTestPosition',90,370,1);
  await wait(350);check('arena '+level+' waits for the exit walk',(await state()).level===level);
  if(level===5){await wait(1250);await p.screenshot({path:path.join(out,'arena-exit.png')});}
  const p1x=coop?(await game()).p1.x:null;await walkNext(level,side);
  if(coop)check('P2-only automatic clearance leaves P1 automation disabled',!(await auto()).players[0].enabled&&p1x===90,p1x);
  console.log('arena '+level+' exit passed');
 }
 // Ordinary automatic combat retains the previous timed arena transition.
 await start(5);await c('armorAutoCombat',1,true,'battle');let deadline=Date.now()+20000;
 while(Date.now()<deadline&&(await state()).level===5){await c('armorCampaignTestDefeat');await wait(150);}
 await ready(6);check('normal auto mode retains the original progression',(await auto()).players[0].mode==='battle');
 await start(24);await c('armorAutoCombat',1,true,'campaign');const initial=await state();check('final level retains nine black beasts',initial.shadowTotal===9&&initial.shadowReserve===7);
 await c('armorTestNextStage');check('final cannot skip remaining waves',(await state()).phase==='shadow-final');
 deadline=Date.now()+45000;let last=initial;
 while(Date.now()<deadline){const s=await state(),g=await game();if(g.page.includes('Win'))break;last=s;await c('armorCampaignTestDefeatShadows');await wait(200);}
 await p.waitForFunction(()=>player.ruffle().callExternalInterface('armorState').page.includes('Win'),null,{timeout:10000});await wait(100);
 const final=await state();check('all nine bosses are required for victory',final.shadowSpawned===9&&final.shadowRemaining===0&&final.shadowBirths.length===9,final.shadowBirths.length);
 check('automatic campaign stops at actual victory',!(await auto()).players[0].enabled&&(await auto()).players[0].keys.length===0,(await auto()).players[0]);
 check('there is no level 25',final.completed===24&&final.level===24,final.level);await p.screenshot({path:path.join(out,'campaign-victory.png')});
 check('no runtime errors',report.errors.length===0,report.errors);report.passed=true;
})().catch(async e=>{report.passed=false;report.failure=String(e);process.exitCode=1;console.error(e);if(p)try{report.state=await p.evaluate(()=>({game:player.ruffle().callExternalInterface('armorState'),auto:player.ruffle().callExternalInterface('armorAutoState'),campaign:player.ruffle().callExternalInterface('armorCampaignState')}));await p.screenshot({path:path.join(out,'progress-failure.png')});}catch{}}).finally(async()=>{fs.writeFileSync(path.join(out,'progress-tests.json'),JSON.stringify(report,null,2)+'\n');console.log(JSON.stringify({passed:report.passed,checks:report.checks.length,transitions:report.transitions.length,failure:report.failure,errors:report.errors}));if(b)await b.close();});
