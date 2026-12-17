const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const out=path.resolve('build/tiger-palm-qa');let b,p;
const report={checks:[],captures:[],traces:{},errors:[]};
function check(name,ok,detail){report.checks.push({name,passed:!!ok,detail});if(!ok)throw new Error(name+': '+JSON.stringify(detail));}
(async()=>{
 b=await chromium.launch({headless:true,channel:'chrome'});p=await b.newPage({viewport:{width:960,height:720}});
 p.on('pageerror',e=>report.errors.push(String(e)));p.on('console',m=>{if(m.type()==='error'&&!m.text().includes('404'))report.errors.push(m.text());});
 const c=(n,...a)=>p.evaluate(([n,a])=>player.ruffle().callExternalInterface(n,...a),[n,a]);
 const state=()=>c('armorState'),wait=ms=>p.waitForTimeout(ms);
 const load=async url=>{await p.goto(url);if(await p.locator('#campaign-intro').isVisible())await p.locator('#campaign-intro-close').click();await p.waitForFunction(()=>window.player?.armorState,null,{timeout:60000});};
 const ready=async(target=580)=>{await c('armorBack');await c('armorSelect',2,'pk',0);await wait(230);await c('armorTestSetup');await c('armorTestPosition',230);await c('armorTestEnemyPosition',target);};
 const focus=async()=>{const r=await p.locator('ruffle-player').boundingBox();await p.mouse.click(r.x+r.width/2,r.y+r.height-20);};
 const tapO=async()=>{await focus();await p.keyboard.down('o');await wait(20);await p.keyboard.up('o');};
 const idle=()=>p.waitForFunction(()=>player.ruffle().callExternalInterface('armorState').p1.action==='stand',null,{timeout:5000});
 const trace=()=>p.evaluate(()=>new Promise((resolve,reject)=>{
  const began=performance.now(),frames=[];let previous=-1;
  function sample(){const s=player.ruffle().callExternalInterface('armorState'),r=s.p1;
   if(r.action==='stand'&&frames.length){resolve({elapsedMs:performance.now()-began,frames,end:{tick:s.tick,hp:s.p2.hp,energy:r.energy,cooldown:r.cooldowns[2]}});return;}
   if(r.action==='canon_2'&&r.frame!==previous){frames.push({frame:r.frame,totalFrames:r.totalFrames,tick:s.tick,x:r.x,y:r.y,pz:r.pz,scale:r.scale,hp:s.p2.hp,effects:s.effects.map(e=>({age:e.age,phase:e.phase,hitbox:e.hitbox,contacts:e.contacts}))});previous=r.frame;}
   if(performance.now()-began>5000){reject(new Error('Palm failed to complete'));return;}requestAnimationFrame(sample);
  }sample();
 }));
 const shot=async(target,file)=>{
  const s=await p.evaluate(target=>new Promise((resolve,reject)=>{const start=performance.now();function sample(){const s=player.ruffle().callExternalInterface('armorState');
   if(s.p1.action==='canon_2'&&s.p1.frame===target){player.ruffle().suspend();resolve(s);return;}
   if(performance.now()-start>3000){reject(new Error('Missed palm frame '+target));return;}requestAnimationFrame(sample);
  }player.ruffle().resume();sample();}),target);
  await wait(70);await p.locator('ruffle-player').evaluate(el=>el.shadowRoot?.querySelector('#play-button')?.style.setProperty('display','none','important'));
  await p.screenshot({path:path.join(out,file)});report.captures.push({file,frame:s.p1.frame,dir:s.p1.dir,scale:s.p1.scale,effects:s.effects});return s;
 };
 await load(process.env.BASELINE_URL||'http://127.0.0.1:61144/build/tiger-pulse-qa/preview.html?test');
 check('baseline is the preceding build',(await state()).version==='0.130.1');await ready();await tapO();report.traces.before=await trace();
 check('baseline retains 72 frames',report.traces.before.frames[0].totalFrames===72);
 await load(process.env.GAME_URL||'http://127.0.0.1:61144/build/tiger-palm-qa/preview.html?test');
 check('new build reports 0.130.2',(await state()).version==='0.130.2');await ready();await tapO();
 const start=await state();check('physical O starts the shortened Earth Tiger palm',start.p1.id==='DT'&&start.p1.action==='canon_2'&&start.p1.totalFrames===40,{action:start.p1.action,frames:start.p1.totalFrames});
 check('original 300 energy cost remains',start.p1.energy>=600&&start.p1.energy<=604,start.p1.energy);
 report.traces.after=await trace();
 check('full animation completes at least 25 percent sooner',report.traces.after.elapsedMs<report.traces.before.elapsedMs*.75,{beforeMs:report.traces.before.elapsedMs,afterMs:report.traces.after.elapsedMs});
 const launch=report.traces.after.frames.find(f=>f.effects.some(e=>e.hitbox));
 check('impact starts on the full palm drawing',launch&&launch.frame===18,launch);
 check('actor size stays constant through the entire move',report.traces.after.frames.every(f=>f.scale===1.2));
 const endX=(await state()).p1.x;await p.keyboard.down('d');await wait(130);await p.keyboard.up('d');
 check('movement responds immediately after recovery',(await state()).p1.x>endX,{before:endX,after:(await state()).p1.x});await wait(350);
 check('effects clear after recovery',(await state()).effects.length===0);
 const energy=(await state()).p1.energy;check('cooldown still blocks an immediate second palm',!(await c('armorSkill',2))&&(await state()).p1.energy===energy);
 await ready(360);const hp=(await state()).p2.hp;await tapO();report.traces.hit=await trace();
 check('palm keeps its original 240 damage',hp-report.traces.hit.end.hp===240,{before:hp,after:report.traces.hit.end.hp});
 const firstDamage=report.traces.hit.frames.find(f=>f.hp<hp);check('damage cannot precede palm contact',firstDamage&&firstDamage.frame>=18,firstDamage);
 await ready();await tapO();
 for(const f of [3,7,10,13,15,18,22,26,31,36])await shot(f,`after-${f}.png`);
 await p.evaluate(()=>player.ruffle().resume());await idle();
 await ready(70);await focus();await p.keyboard.down('a');await wait(100);await p.keyboard.up('a');await wait(100);await tapO();
 const left=await shot(18,'after-left-impact.png');check('left-facing airborne palm mirrors correctly',left.p1.dir===-1&&left.p1.totalFrames===40);await p.evaluate(()=>player.ruffle().resume());await idle();
 await ready();await tapO();await shot(13,'pause-at-apex.png');await c('armorSetPaused',true);await p.evaluate(()=>player.ruffle().resume());await wait(250);
 const paused=await state();check('pause freezes the shorter airborne phase',paused.paused&&paused.p1.frame===13,{paused:paused.paused,frame:paused.p1.frame});await c('armorSetPaused',false);await idle();check('resume finishes without getting stuck',true);await wait(450);
 await c('armorTestEnergy',900);check('corrected Q projectile remains usable',await c('armorSkill',3));check('Q still uses its 18-frame action',(await state()).p1.action==='canon_3'&&(await state()).p1.totalFrames===18);await idle();
 check('no JavaScript or AVM2 errors',report.errors.length===0,report.errors);report.passed=true;
})().catch(async e=>{report.passed=false;report.failure=String(e);console.error(e);if(p)await p.screenshot({path:path.join(out,'failure.png')});process.exitCode=1;}).finally(async()=>{
 fs.writeFileSync(path.join(out,'runtime-tests.json'),JSON.stringify(report,null,2)+'\n');console.log(JSON.stringify({passed:report.passed,checks:report.checks.length,captures:report.captures.length,errors:report.errors,failure:report.failure}));if(b)await b.close();
});
