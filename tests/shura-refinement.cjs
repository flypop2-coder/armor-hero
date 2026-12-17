const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const out=path.resolve('build/shura-refinement-qa');
const report={checks:[],captures:[],traces:{},errors:[]};let browser,page;
function check(name,ok,detail){report.checks.push({name,passed:!!ok,detail});if(!ok)throw Error(name+': '+JSON.stringify(detail));}
(async()=>{
 browser=await chromium.launch({headless:true,channel:'chrome',args:['--autoplay-policy=no-user-gesture-required']});
 page=await browser.newPage({viewport:{width:1120,height:820}});
 page.on('pageerror',e=>report.errors.push(String(e)));page.on('console',m=>{if(m.type()==='error'&&!m.text().includes('404'))report.errors.push(m.text());});
 const call=(n,...a)=>page.evaluate(([n,a])=>player.ruffle().callExternalInterface(n,...a),[n,a]);
 const state=()=>call('armorState'),wait=ms=>page.waitForTimeout(ms);
 const focus=async()=>{const r=await page.locator('ruffle-player').boundingBox();await page.mouse.click(r.x+r.width*.65,r.y+r.height*.70);};
 const load=async url=>{await page.goto(url);if(await page.locator('#campaign-intro').isVisible())await page.locator('#campaign-intro-close').click();await page.waitForFunction(()=>window.player?.armorAudioState,null,{timeout:60000});};
 const fixture=async(target=345)=>{await call('armorSetPaused',false);await call('armorTestSetup');await call('armorTestPosition',220);await call('armorTestEnemyPosition',target);await wait(60);};
 const select=async(index=9)=>{await call('armorSelect',index,'story',1,1);await wait(650);await call('armorTrainingClear');await call('armorTrainingMonster','bull2',3,1);await fixture(850);await focus();};
 const idle=()=>page.waitForFunction(()=>{let s=player.ruffle().callExternalInterface('armorState');return s.p1?.action==='stand'&&s.xingtianEffects.length===0;},null,{timeout:12000});
 const trace=()=>page.evaluate(()=>new Promise((resolve,reject)=>{
  const start=performance.now(),frames=[];let previous=-1;
  function sample(){const s=player.ruffle().callExternalInterface('armorState'),r=s.p1;
   if(r.action==='stand'&&s.xingtianEffects.length===0&&frames.length){resolve({elapsedMs:performance.now()-start,frames,end:s});return;}
   if(r.action==='canon_4'&&r.frame!==previous){frames.push({frame:r.frame,totalFrames:r.totalFrames,tick:s.tick,scale:r.scale,x:r.x,hp:r.enemies[0].hp,effect:s.xingtianEffects[0]});previous=r.frame;}
   if(performance.now()-start>10000){reject(Error('Finisher failed to complete'));return;}requestAnimationFrame(sample);
  }sample();
 }));
 const shot=async(target,file)=>{
  const s=await page.evaluate(target=>new Promise((resolve,reject)=>{
   const start=performance.now();function sample(){const s=player.ruffle().callExternalInterface('armorState');
    if(s.p1.action==='canon_4'&&s.p1.frame===target){player.ruffle().suspend();resolve(s);return;}
    if(performance.now()-start>5000){reject(Error('Missed finisher frame '+target));return;}requestAnimationFrame(sample);
   }player.ruffle().resume();sample();
  }),target);
  await wait(70);await page.locator('ruffle-player').evaluate(el=>el.shadowRoot?.querySelector('#play-button')?.style.setProperty('display','none','important'));
  await page.screenshot({path:path.join(out,file)});report.captures.push({file,frame:s.p1.frame,dir:s.p1.dir,effect:s.xingtianEffects[0]});return s;
 };
 await load('http://127.0.0.1:61144/build/pure-dark-arena-qa/preview.html?test');await select();
 report.before=(await call('armorCombatAudit')).controllers.find(r=>r.id==='XL');
 await page.screenshot({path:path.join(out,'helmet-before.png')});
 await load('http://127.0.0.1:61144/build/shura-refinement-qa/preview.html?test');
 check('version 0.131.2 loads',(await state()).version==='0.131.2');await select();
 report.after=(await call('armorCombatAudit')).controllers.find(r=>r.id==='XL');
 check('physical body dimensions are unchanged',JSON.stringify(report.before.body)===JSON.stringify(report.after.body),{before:report.before.body,after:report.after.body});
 check('player scale remains 1.2',(await state()).p1.scale===1.2);
 await page.screenshot({path:path.join(out,'helmet-after.png')});
 let x=(await state()).p1.x;await page.keyboard.down('d');await wait(160);await page.keyboard.up('d');check('actual D moves Shura',(await state()).p1.x>x);
 for(const key of ['j','k']){await fixture();let hp=(await state()).p1.enemies[0].hp;await page.keyboard.press(key);await wait(950);check('actual '+key.toUpperCase()+' still hits',(await state()).p1.enemies[0].hp<hp);}
 for(let slot=0;slot<4;slot++){
  await fixture(slot===3?850:345);const s0=await state(),hp=s0.p1.enemies[0].hp;
  check('Shura skill '+slot+' casts',await call('armorSkill',slot));await wait(150);let active=await state();
  check('Shura skill '+slot+' keeps its renderer',active.xingtianEffects[0]?.visualStyle==='pixel-v2',active.xingtianEffects[0]);
  await page.screenshot({path:path.join(out,'XL-skill-'+slot+'.png')});await idle();
  const end=await state();if(slot!==3)check('Shura skill '+slot+' keeps its damage',hp-end.p1.enemies[0].hp===s0.p1.skillBar[slot].damage,{actual:hp-end.p1.enemies[0].hp,expected:s0.p1.skillBar[slot].damage});
  else check('Shura teleport still relocates',end.p1.x!==s0.p1.x);
 }
 await fixture();const s0=await state(),hp=s0.p1.enemies[0].hp;
 const audioStart=Math.max(0,...(await call('armorAudioState')).events.map(e=>e.id));
 check('new finisher casts',await call('armorSkill',4));let start=await state();
 check('finisher retains 110 frames',start.p1.totalFrames===110,start.p1.totalFrames);
 check('finisher retains 750 energy cost',start.p1.energy>=150&&start.p1.energy<=153,start.p1.energy);
 report.traces.right=await trace();const traceRight=report.traces.right;
 const firstHit=traceRight.frames.find(f=>f.hp<hp);
 check('first damage matches contact drawing at frame 69',firstHit&&firstHit.frame>=69&&firstHit.frame<=71,firstHit);
 check('finisher keeps exact 1050 damage',hp-traceRight.end.p1.enemies[0].hp===1050,{before:hp,after:traceRight.end.p1.enemies[0].hp});
 check('new pixel renderer is active',traceRight.frames.some(f=>f.effect?.visualStyle==='pixel-shura-v3'&&f.effect.pixelScale===2));
 check('all six visual phases execute',['刀匕合戟','举戟','聚能','挥戟','灭绝劈','收势'].every(v=>traceRight.frames.some(f=>f.effect?.sequenceStage===v)));
 check('body scale stays constant through the finisher',traceRight.frames.every(f=>f.scale===1.2));
  check('every sampled pose follows the skill clock',traceRight.frames.every(f=>f.effect&&f.frame===Math.max(1,f.effect.age)),traceRight.frames.filter(f=>!f.effect||f.frame!==Math.max(1,f.effect.age)));
 const sound=(await call('armorAudioState')).events.filter(e=>e.id>audioStart&&e.event==='play'&&e.role==='XL');report.finisherAudio=sound;
 const release=sound.find(e=>e.key==='XL_audio_release_4');
 check('finisher electric slash audio stays aligned to contact',release&&release.frame>=69&&release.frame<=71,release);
 check('finisher recovers to stand and clears effects',traceRight.end.p1.action==='stand'&&traceRight.end.xingtianEffects.length===0&&traceRight.end.p1.hitable);
 x=(await state()).p1.x;await page.keyboard.down('d');await wait(140);await page.keyboard.up('d');check('movement works immediately after recovery',(await state()).p1.x>x);
 check('finisher cooldown still blocks immediate recast',!(await call('armorSkill',4)));
 await fixture(850);await call('armorSkill',4);
 for(const frame of [3,8,14,19,24,31,39,47,56,64,67,69,77,86,95,103])await shot(frame,'right-'+frame+'.png');
 await page.evaluate(()=>player.ruffle().resume());await idle();
 await fixture(60);await focus();await page.keyboard.down('a');await wait(130);await page.keyboard.up('a');await wait(80);await call('armorTestPosition',310);await call('armorTestEnemyPosition',170);
 check('actual A turns left',(await state()).p1.dir===-1);const leftHP=(await state()).p1.enemies[0].hp;await call('armorSkill',4);
 await shot(56,'left-charge.png');const left=await shot(69,'left-contact.png');check('left-facing contact keeps the same timeline',left.p1.dir===-1&&left.p1.totalFrames===110);
 await page.evaluate(()=>player.ruffle().resume());await idle();check('left-facing finisher hits for 1050',leftHP-(await state()).p1.enemies[0].hp===1050);
 await fixture(850);await call('armorSkill',4);await shot(47,'paused-charge.png');await call('armorSetPaused',true);await page.evaluate(()=>player.ruffle().resume());const paused=await state();await wait(250);
 check('pause freezes both pose and new VFX',(await state()).p1.frame===paused.p1.frame&&(await state()).xingtianEffects[0].age===paused.xingtianEffects[0].age);await call('armorSetPaused',false);await idle();
 await fixture(850);await call('armorSkill',4);await wait(250);await call('armorBack');check('exiting during charge clears effects',(await state()).xingtianEffects.length===0);
 await select(6);await fixture();const xtHP=(await state()).p1.enemies[0].hp;await call('armorSkill',4);await wait(400);
 check('Xingtian finisher retains its renderer',(await state()).xingtianEffects[0]?.visualStyle==='pixel-v2');await idle();check('Xingtian finisher retains 720 damage',xtHP-(await state()).p1.enemies[0].hp===720);
 const stages=await call('armorTrainingStages');check('dark arenas still have no Black Beasts',[5,10,15,20].every(n=>stages.levels[n-1].shadowEnemies===0));check('level 24 still has nine Black Beasts',stages.levels[23].shadowEnemies===9);
 await call('armorSelect',9,'double',9,1);await wait(700);await call('armorTrainingClear');await call('armorTrainingMonster','bull2',3,1);await fixture(850);await call('armorTrainingRestore',2);await focus();
 await page.keyboard.press('r');check('actual R casts the refined finisher',(await state()).p1.action==='canon_4');
 check('second player can cast the same finisher',await call('armorSkill',4,2));await wait(200);
 check('co-op keeps two independent pixel finisher sequences',(await state()).xingtianEffects.length===2&&(await state()).xingtianEffects.every(e=>e.visualStyle==='pixel-shura-v3'));
 await idle();check('both co-op Shuras recover to stand',(await state()).p1.action==='stand'&&(await state()).p2.action==='stand');
 await call('armorBack');await wait(100);check('no remaining combat audio channels',(await call('armorAudioState')).active.length===0);
 check('no browser or audio errors',report.errors.length===0&&(await call('armorAudioState')).errors.length===0,report.errors);report.passed=true;
})().catch(async e=>{report.passed=false;report.failure=String(e);process.exitCode=1;console.error(e);if(page)try{report.failureState=await page.evaluate(()=>player.ruffle().callExternalInterface('armorState'));await page.screenshot({path:path.join(out,'failure.png')});}catch{}}).finally(async()=>{
 fs.writeFileSync(path.join(out,'runtime-tests.json'),JSON.stringify(report,null,2)+'\n');console.log(JSON.stringify({passed:report.passed,checks:report.checks.length,captures:report.captures.length,errors:report.errors,failure:report.failure}));if(browser)await browser.close();
});
