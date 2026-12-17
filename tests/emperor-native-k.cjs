const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const out=path.resolve('build/emperor-unified-qa/k-tests');fs.mkdirSync(out,{recursive:true});
const report={checks:[],errors:[],baseline:{},updated:{}};let b,p;
function check(name,ok,detail){report.checks.push({name,passed:!!ok,detail});if(!ok)throw new Error(name+': '+JSON.stringify(detail));}
(async()=>{
 b=await chromium.launch({headless:true,channel:'chrome'});p=await b.newPage({viewport:{width:960,height:720}});
 p.on('pageerror',e=>report.errors.push(String(e)));p.on('console',m=>{if(m.type()==='error'&&!m.text().includes('404'))report.errors.push(m.text());});
 const c=(n,...a)=>p.evaluate(([n,a])=>player.ruffle().callExternalInterface(n,...a),[n,a]);
 const state=()=>c('armorState'),wait=ms=>p.waitForTimeout(ms);
 const load=async url=>{await p.goto(url);if(await p.locator('#campaign-intro').isVisible())await p.locator('#campaign-intro-close').click();await p.waitForFunction(()=>window.player?.armorState,null,{timeout:60000});};
 const ready=async(target=320)=>{await c('armorBack');await c('armorSelect',5,'pk',0);await wait(220);await c('armorTestSetup');await c('armorTestPosition',200);await c('armorTestEnemyPosition',target);};
 const idle=()=>p.waitForFunction(()=>player.ruffle().callExternalInterface('armorState').p1.action==='stand',null,{timeout:5000});
 const focus=async()=>{const r=await p.locator('ruffle-player').boundingBox();await p.mouse.click(r.x+r.width/2,r.y+r.height-20);};
 const tap=async key=>{await p.keyboard.down(key);await wait(20);await p.keyboard.up(key);};
 const profile=r=>({frames:r.totalFrames,...Object.fromEntries(['name','hitAt','chainAt','recoveryAt','damage','reach','step','contactStop'].map(k=>[k,r.melee[k]]))});
 const shot=async(action,frame,file)=>{
  await p.evaluate(({action,frame})=>new Promise((resolve,reject)=>{const start=performance.now();function sample(){const s=player.ruffle().callExternalInterface('armorState');
   if(s.p1.action===action&&s.p1.frame===frame){player.ruffle().suspend();resolve();return;}
   if(performance.now()-start>3000){reject(new Error('Missed '+action+' '+frame));return;}requestAnimationFrame(sample);
  }player.ruffle().resume();sample();}),{action,frame});
  await wait(70);await p.locator('ruffle-player').evaluate(el=>el.shadowRoot?.querySelector('#play-button')?.style.setProperty('display','none','important'));await p.screenshot({path:path.join(out,file)});await p.evaluate(()=>player.ruffle().resume());
 };
 const actions=['sk_k1','sk_k2','sk_k3','sk_k4','sk_k5','sk_step_k','sk_step_k2','sk_step_k3','sk_step_k4','sk_step_k5'];
 for(const revision of ['baseline','updated']){
  await load(revision==='baseline'?'http://127.0.0.1:61144/build/emperor-consistency-qa/preview.html?test':(process.env.GAME_URL||'http://127.0.0.1:61144/build/emperor-unified-qa/preview.html?test'));
  check(revision+' build loads',(await state()).version===(revision==='baseline'?'0.130.3':'0.130.4'));
  for(const action of actions){
   await ready();const hp=(await state()).p2.hp,start=await c('armorTestAction',action);await idle();await wait(400);const s=await state();
   const value={profile:profile(start),damage:hp-s.p2.hp,pulses:s.pulseLog.map(log=>({action:log.action,frame:log.frame,damage:log.damage,charge:log.charge,handX:Number(((log.x-log.actorX)/log.scale/log.dir).toFixed(3)),handY:Number(((log.y-log.actorY)/log.scale).toFixed(3))}))};
   report[revision][action]=value;
   if(revision==='updated'){
    check(action+' retains timing and damage profile',JSON.stringify(value.profile)===JSON.stringify(report.baseline[action].profile),value.profile);
    check(action+' retains actual damage and projectile attachment',JSON.stringify({damage:value.damage,pulses:value.pulses})===JSON.stringify({damage:report.baseline[action].damage,pulses:report.baseline[action].pulses}),value);
   }
  }
 }
 // Actual K hold/release exercises the filtered charge pose in a stopped
 // timeline, where display-object replacement regressions are most visible.
 await ready(480);await focus();await p.keyboard.down('k');await wait(950);let s=await state();
 check('holding K reaches a fully charged windup',s.p1.melee?.charging&&s.p1.melee.chargeFrames===64&&s.p1.frame===s.p1.melee.hitAt-1&&s.pulseLog.length===0,s.p1.melee);
 await p.screenshot({path:path.join(out,'full-charge.png')});await p.keyboard.up('k');
 await p.waitForFunction(()=>player.ruffle().callExternalInterface('armorState').pulseLog.length===1,null,{timeout:3000});s=await state();
 check('release fires once at full strength',s.pulseLog.length===1&&s.pulseLog[0].charge===1&&s.pulseLog[0].damage===report.baseline.sk_k1.pulses[0].damage*2,s.pulseLog);
 await idle();await p.waitForFunction(()=>player.ruffle().callExternalInterface('armorState').p2.hp<1000,null,{timeout:3000});
 check('charged orb hits normally',1000-(await state()).p2.hp===report.baseline.sk_k1.pulses[0].damage*2,(await state()).p2.hp);
 await ready(580);await focus();await p.keyboard.down('k');await wait(180);await c('armorSetPaused',true);const paused=await state();await wait(230);s=await state();
 // Existing clearKeys() deliberately cancels a held charge on pause.
 check('pause retains the original charge cancellation',s.paused&&s.p1.action==='stand'&&s.p1.melee===null&&s.pulseLog.length===0);
 await p.keyboard.up('k');await c('armorSetPaused',false);await wait(220);s=await state();check('resume does not emit the cancelled charge',s.p1.action==='stand'&&s.pulseLog.length===0);
 await focus();await tap('k');await p.waitForFunction(()=>player.ruffle().callExternalInterface('armorState').pulseLog.length===1,null,{timeout:3000});s=await state();check('a fresh K press works after cancelling charge',s.pulseLog[0].charge<.1,s.pulseLog);await idle();
 await ready(70);await focus();await p.keyboard.down('a');await wait(120);await p.keyboard.up('a');await wait(120);await p.keyboard.down('k');await wait(250);s=await state();
 check('left-facing charge stays mirrored',s.p1.dir===-1&&s.p1.melee.charging);await p.screenshot({path:path.join(out,'left-charge.png')});await p.keyboard.up('k');await p.waitForFunction(()=>player.ruffle().callExternalInterface('armorState').pulseLog.length===1,null,{timeout:3000});
 s=await state();check('left-facing release stays at the original hand point',s.pulseLog[0].dir===-1&&s.pulseLog[0].x<s.pulseLog[0].actorX,s.pulseLog[0]);await idle();
 await ready(580);await focus();await p.keyboard.down('d');await tap('k');s=await state();check('D plus K retains the advancing kick',s.p1.action==='sk_step_k');await p.keyboard.up('d');await idle();
 await ready(450);await focus();await tap('w');await p.waitForFunction(()=>player.ruffle().callExternalInterface('armorState').p1.inAir,null,{timeout:2000});await tap('k');
 await p.waitForFunction(()=>player.ruffle().callExternalInterface('armorState').pulseLog.some(l=>l.action==='sk_jump_k'),null,{timeout:3000});check('airborne K still releases its orb',true);await p.screenshot({path:path.join(out,'air-k.png')});await idle();
 await ready(580);await focus();await p.keyboard.down('s');await tap('j');s=await state();check('crouching J remains a distinct native action',s.p1.action==='sk_crouch_p');await p.keyboard.up('s');await idle();
 for(let n=1;n<=5;n++){
  await ready(580);const action='sk_k'+n,start=await c('armorTestAction',action);await shot(action,start.melee.hitAt,`k${n}-release.png`);await idle();
 }
 check('no JavaScript or AVM2 errors',report.errors.length===0,report.errors);report.passed=true;
})().catch(async e=>{report.passed=false;report.failure=String(e);console.error(e);if(p)await p.screenshot({path:path.join(out,'failure.png')});process.exitCode=1;}).finally(async()=>{
 fs.writeFileSync(path.join(out,'runtime-tests.json'),JSON.stringify(report,null,2)+'\n');console.log(JSON.stringify({passed:report.passed,checks:report.checks.length,errors:report.errors,failure:report.failure}));if(b)await b.close();
});
