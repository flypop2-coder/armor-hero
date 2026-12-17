const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const out=path.resolve('build/emperor-stage-input-qa');const report={checks:[],errors:[],probes:{},levels:[],transitions:[]};let b,p;
function check(name,ok,detail){report.checks.push({name,passed:!!ok,detail});if(!ok)throw new Error(name+': '+JSON.stringify(detail));}
(async()=>{
 b=await chromium.launch({headless:true,channel:'chrome'});p=await b.newPage({viewport:{width:960,height:720}});
 p.on('pageerror',e=>report.errors.push(String(e)));p.on('console',m=>{if(m.type()==='error'&&!m.text().includes('404'))report.errors.push(m.text());});
 const c=(n,...a)=>p.evaluate(([n,a])=>player.ruffle().callExternalInterface(n,...a),[n,a]);
 const state=()=>c('armorState'),input=side=>c('armorInputAudit',side||1),wait=ms=>p.waitForTimeout(ms);
 const focus=async()=>{const box=await p.locator('ruffle-player').boundingBox();await p.mouse.click(box.x+box.width/2,box.y+box.height-10);};
 const load=async file=>{await p.goto('http://127.0.0.1:61144/build/emperor-stage-input-qa/'+file+'?test');await p.locator('#campaign-intro-close').click();await p.waitForFunction(()=>window.player?.armorInputAudit,null,{timeout:60000});};
 const ready=level=>p.waitForFunction(level=>{const s=player.ruffle().callExternalInterface('armorCampaignState');return s.level===level&&['normal','arena'].includes(s.phase)&&s.scenePresent;},level,{timeout:15000});
 const start=async(mode='story',level=1,second=1)=>{
  await c('armorBack');await c('armorSelect',5,mode,second,level);
  if(mode==='pk')await p.waitForFunction(()=>{const s=player.ruffle().callExternalInterface('armorState');return s.mode==='pk'&&s.p1?.id==='EM';});else await ready(level);
  await wait(180);await focus();await c('armorTestEnemyPosition',1500);await c('armorTestPosition',300);
 };
 const motion=async(side=1)=>{
  const right=side===1?'d':'ArrowRight',left=side===1?'a':'ArrowLeft',who=side===1?'p1':'p2';
  const before=(await state())[who];await p.keyboard.down(right);await wait(230);const r=(await state())[who],ri=await input(side);await p.keyboard.up(right);await wait(100);
  await p.keyboard.down(left);await wait(260);const l=(await state())[who],li=await input(side);await p.keyboard.up(left);await wait(140);const end=(await state())[who];
  return {from:before.x,right:r.x,left:l.x,afterRelease:end.x,rightAction:r.action,leftAction:l.action,endAction:end.action,inputRight:ri,inputLeft:li};
 };
 for(const revision of ['before','after']){
  await load('probe-'+revision+'.html');await start();
  const rebind=await c('armorStageInputProbe','rebind');const move=await motion();
  await p.keyboard.press('j');await wait(90);const punch=(await state()).p1;await wait(650);
  report.probes[revision]={rebind,move,punch:punch.action};
  if(revision==='before')check('baseline reproduces working J but dead A/D after listener rebind',rebind.ancestorTick&&!rebind.ownTick&&move.right===move.from&&move.left===move.from&&punch.action.startsWith('sk_p'),report.probes[revision]);
  else check('local listener rebind restores A/D while retaining J',rebind.ownTick&&move.right>move.from&&move.left<move.right&&punch.action.startsWith('sk_p'),report.probes[revision]);
  await start();await p.keyboard.down('d');await wait(100);await c('armorStageInputProbe','lateInit');await wait(250);const late=await input();report.probes[revision].lateInit=late;
  check(revision+' delayed init '+(revision==='before'?'exposes':'repairs')+' lost held key',late.human['68']===true&&late.right===(revision==='after'),late);await p.keyboard.up('d');await wait(130);
  if(revision==='after'){
   await c('armorStageInputProbe','reattach');const reattached=await motion();check('reattached native controller recovers A/D',reattached.right>reattached.from&&reattached.left<reattached.right,reattached);
   await c('armorStageInputProbe','dropTick');await wait(70);check('a missing movement poll repairs on the next update',(await input()).ownTick,await input());
   await p.keyboard.down('j');await c('armorStageInputProbe','lateInit');await wait(1000);const heldAttack=await state();check('input resync does not replay held J',heldAttack.p1.action==='stand'&&heldAttack.p1.melee===null,heldAttack.p1.action);await p.keyboard.up('j');
  }
 }
 await load('preview.html');check('release build loads 0.130.6',(await state()).version==='0.130.6');
 await start();
 for(let level=1;level<=24;level++){
  if(level>1){await c('armorTrainingStage',level);await ready(level);}
  // Send movement immediately when the new level appears, including the
  // native 30ms initialization window. No test action resets the player.
  await c('armorTestEnemyPosition',1500);await c('armorTestPosition',300);const moved=await motion();
  check('selected level '+level+' moves both ways and releases',moved.right>moved.from+10&&moved.left<moved.right-10&&moved.endAction==='stand'&&moved.inputRight.ready&&moved.inputRight.ownTick,{level,...moved});
  report.levels.push({level,...moved});console.log('selected level '+level+' passed');
 }
 // Keep a real browser D key held through normal campaign transitions.
 await start();
 for(let from=1;from<=5;from++){
  await c('armorTestNextStage');await c('armorCampaignTestEnd');
  await p.waitForFunction(()=>{const r=player.ruffle(),s=r.callExternalInterface('armorCampaignState');if(['normal','finale-wait'].includes(s.phase))r.callExternalInterface('armorCampaignTestEnd');if(['guardian','arena'].includes(s.phase))r.callExternalInterface('armorCampaignTestDefeat');return s.phase==='clear';},null,{timeout:18000,polling:90});
  await p.keyboard.down('d');await ready(from+1);const before=await state();await wait(350);const moving=await state(),i=await input();
  await p.keyboard.up('d');await wait(150);const stopped=await state();
  const detail={from,to:from+1,x:before.p1.x,moved:moving.p1.x,action:moving.p1.action,input:i,stopped:stopped.p1.action};
  check(from+' to '+(from+1)+' retains held movement and releases',moving.p1.x>before.p1.x+10&&i.right&&i.ready&&i.ownTick&&stopped.p1.action==='stand',detail);report.transitions.push(detail);console.log('transition '+from+' to '+(from+1)+' passed');
 }
 for(const level of [5,10,20]){
  await start('double',level,5);await c('armorTestPosition',150,370,1);await c('armorTestPosition',400,370,2);await c('armorTestEnemyPosition',1500,370,2);
  const first=await motion(1),second=await motion(2);check('co-op level '+level+' both Emperors move independently',first.right>first.from&&first.left<first.right&&second.right>second.from&&second.left<second.right,{first,second});
 }
 await start('pk',1,0);await c('armorTestEnemyPosition',600);
 await p.keyboard.down('d');await wait(100);await c('armorSetPaused',true);const paused=await state();await wait(180);check('pause still stops movement',(await state()).p1.x===paused.p1.x);await p.keyboard.up('d');await c('armorSetPaused',false);await wait(130);check('resume does not revive a released direction',!(await input()).right&&(await state()).p1.action==='stand');
 const resumed=await motion();check('fresh A/D works after pause',resumed.right>resumed.from&&resumed.left<resumed.right,resumed);
 await p.keyboard.down('k');await wait(250);check('K charge still works',(await state()).p1.melee?.charging);await p.keyboard.up('k');await wait(700);check('K release still emits its projectile',(await state()).pulseLog.length===1);
 await p.keyboard.press('l');await wait(100);check('Emperor guard still works',(await state()).p1.clip==='EmperorGuardClip'||(await state()).p1.action==='dodge_f');await wait(800);
 await c('armorTestSetup');await c('armorTestEnergy',900);check('Emperor U still casts',await c('armorSkill',0));await wait(1300);
 const ending=await motion();check('walking recovers after Emperor skill',ending.right>ending.from&&ending.left<ending.right,ending);
 await p.screenshot({path:path.join(out,'verified-game.png')});
 check('no JavaScript or AVM2 runtime errors',report.errors.length===0,report.errors);report.passed=true;
})().catch(async e=>{console.error(e);report.passed=false;report.failure=String(e);process.exitCode=1;if(p){try{report.state=await p.evaluate(()=>({game:player.ruffle().callExternalInterface('armorState'),input:player.ruffle().callExternalInterface('armorInputAudit')}));await p.screenshot({path:path.join(out,'failure.png')});}catch{}}}).finally(async()=>{
 fs.writeFileSync(path.join(out,'runtime-tests.json'),JSON.stringify(report,null,2)+'\n');console.log(JSON.stringify({passed:report.passed,checks:report.checks.length,levels:report.levels.length,transitions:report.transitions.length,probes:report.probes,errors:report.errors,failure:report.failure}));if(b)await b.close();
});
