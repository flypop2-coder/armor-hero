const {chromium}=require(process.env.PLAYWRIGHT_MODULE || 'playwright');
const fs=require('fs');
(async()=>{
 const browser=await chromium.launch({headless:true,channel:'chrome'}),p=await browser.newPage({viewport:{width:960,height:720}});
 const checks=[],errors=[],darkSamples=[];p.on('pageerror',e=>errors.push(e.message));
 const call=(name,...args)=>p.evaluate(([name,args])=>player.ruffle().callExternalInterface(name,...args),[name,args]);
 const check=(name,ok,detail)=>{checks.push({name,passed:!!ok,detail});console.log(name,!!ok);if(!ok)throw Error(name)};
 try{
  await p.goto('http://127.0.0.1:61144/desktop.html?test');await p.waitForFunction(()=>window.player?.armorActivity,null,{timeout:120000});
  if(await p.locator('#campaign-intro[open]').count())await p.locator('#campaign-intro-close').click();
  check('release version',(await call('armorState')).version==='0.135.3');
  await call('armorSelect',5,'story',1,1);await p.waitForTimeout(400);const clockStart=(await call('armorState')).tick;await p.waitForTimeout(2100);const elapsed=(await call('armorState')).tick-clockStart;check('logic follows 32 Hz without duplicate or dropped updates',elapsed>=61&&elapsed<=72,{elapsed});
  const seeded=await call('armorPerformanceQueueProbe','seed');check('orphan queue fixture is present',seeded.active===1&&seeded.offstage===2,seeded);
  await p.waitForTimeout(4500);const swept=await call('armorPerformanceQueueProbe','state');check('retired controllers cleared while live effect stays attached',swept.active===1&&swept.offstage===0&&swept.pruned>=2,swept);await call('armorPerformanceQueueProbe','clear');
  for(const level of [1,6,10,20,24]){
   await call('armorSelect',5,'story',1,level);await p.waitForTimeout(450);await call('armorTestEnemyPosition',1500);await call('armorTestPosition',300);
   await p.locator('ruffle-player').click({position:{x:80,y:470}});
   const x=(await call('armorState')).p1.x;await p.keyboard.down('d');await p.waitForTimeout(250);await p.keyboard.up('d');
   const right=(await call('armorState')).p1.x;await p.keyboard.down('a');await p.waitForTimeout(250);await p.keyboard.up('a');
   const left=(await call('armorState')).p1.x;
   check('movement survives stage '+level,right>x+5&&left<right-5,{x,right,left});
   const scene=await call('armorSceneAudit');check('map uses shared texture '+level,scene.maps.length>0&&scene.maps.every(m=>m.sharedTexture&&m.tiles<=8),scene.maps);
   await p.screenshot({path:'build/performance-qa/scene-'+level+'.png'});
  }
  // Force dark Wind Eagle's real actions and inspect every browser frame.
  await call('armorBack');await call('armorSelect',5,'story',1,1);await p.waitForTimeout(400);
  await call('armorTestNextStage');await call('armorCampaignTestEnd');
  await p.waitForFunction(()=>{const r=player.ruffle(),s=r.callExternalInterface('armorCampaignState');if(s.phase==='finale-wait')r.callExternalInterface('armorCampaignTestEnd');return s.phase==='guardian'},null,{timeout:15000});
  check('guardian is Wind Eagle',(await call('armorCampaignState')).fighters[0].armor==='FY');
  for(const action of ['sk_s1','sk_s2','sk_s3','sk_quan1','sk_p4_2','sk_jump_k']){
   await call('armorTestSetup');await call('armorTrainingRestore',1);await call('armorTestPosition',120);await call('armorTestEnemyPosition',430);await call('armorCampaignTestDarkAction',action);
   const result=await p.evaluate(action=>new Promise(resolve=>{const began=performance.now();let checked=0,seen=false,terminal=false,nonGray=0,maxTracked=0;
    function tick(){const s=player.ruffle().callExternalInterface('armorCampaignState');const a=s.visuals.active;checked++;seen||=a.some(v=>v.clip==='FY_'+action);terminal||=a.some(v=>v.armor==='FY'&&v.kind==='action'&&v.frame===v.totalFrames);nonGray+=a.filter(v=>!v.gray).length;maxTracked=Math.max(maxTracked,s.visuals.tracked);if(performance.now()-began>=5000)return resolve({checked,seen,terminal,nonGray,maxTracked,offstage:s.visuals.offstage});requestAnimationFrame(tick)}tick();}),action);
   darkSamples.push({action,...result});check('dark skill stays monochrome '+action,result.seen&&result.terminal&&result.nonGray===0&&result.maxTracked<60&&result.offstage===0,result);
  }
  await call('armorSelect',5,'story',1,6);await p.waitForTimeout(400);await call('armorTrainingCooldown',true);await call('armorAutoCombat',1,true,'campaign');
  const old=(await call('armorState')).tick;
  await p.evaluate(()=>{Object.defineProperties(document,{hidden:{configurable:true,value:true},visibilityState:{configurable:true,value:'hidden'}});document.dispatchEvent(new Event('visibilitychange'))});
  await p.waitForTimeout(2200);const hidden=await call('armorState');
  check('background game keeps running',hidden.tick>old+35&&!hidden.paused);check('background audio stays enabled',(await call('armorAudioState')).focused);
  await call('armorSetPaused',true,'user');const paused=(await call('armorState')).tick;await p.waitForTimeout(800);check('manual pause remains effective',(await call('armorState')).tick===paused);
  await p.evaluate(()=>{Object.defineProperties(document,{hidden:{configurable:true,value:false},visibilityState:{configurable:true,value:'visible'}});document.dispatchEvent(new Event('visibilitychange'))});
  check('refocus preserves manual pause',(await call('armorState')).paused);
  await call('armorBack');check('activity snapshot returns menu',!(await call('armorActivity')).playing);
  check('no JavaScript errors',errors.length===0,errors);
 }finally{fs.writeFileSync('build/performance-qa/regression.json',JSON.stringify({checks,darkSamples,errors},null,2));await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
