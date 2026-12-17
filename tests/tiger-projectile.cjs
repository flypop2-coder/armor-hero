const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const out=path.resolve('build/tiger-pulse-qa');let b,p;
const report={checks:[],captures:[],errors:[]};
function check(name,ok,detail){report.checks.push({name,passed:!!ok,detail});if(!ok)throw new Error(name+': '+JSON.stringify(detail));}
(async()=>{
 b=await chromium.launch({headless:true,channel:'chrome'});p=await b.newPage({viewport:{width:960,height:720}});
 p.on('pageerror',e=>report.errors.push(String(e)));p.on('console',m=>{if(m.type()==='error'&&!m.text().includes('404'))report.errors.push(m.text());});
 const c=(n,...a)=>p.evaluate(([n,a])=>player.ruffle().callExternalInterface(n,...a),[n,a]);
 const state=()=>c('armorState'),wait=ms=>p.waitForTimeout(ms);
 const ready=async(target=580)=>{
  await c('armorBack');await c('armorSelect',2,'pk',0);await wait(220);
  await c('armorTestSetup');await c('armorTestPosition',230);await c('armorTestEnemyPosition',target);
 };
 const idle=()=>p.waitForFunction(()=>player.ruffle().callExternalInterface('armorState').p1.action==='stand',null,{timeout:5000});
 const focus=async()=>{const r=await p.locator('ruffle-player').boundingBox();await p.mouse.click(r.x+r.width/2,r.y+r.height-20);};
 const tap=async key=>{await p.keyboard.down(key);await wait(20);await p.keyboard.up(key);};
 const frame=async(target,file)=>{
  const s=await p.evaluate(target=>new Promise((resolve,reject)=>{
   const start=performance.now();function sample(){const s=player.ruffle().callExternalInterface('armorState');
    if(s.p1.action==='canon_3'&&s.p1.frame===target){player.ruffle().suspend();resolve(s);return;}
    if(performance.now()-start>3000){reject(new Error('Missed frame '+target));return;}requestAnimationFrame(sample);
   }player.ruffle().resume();sample();
  }),target);
  await wait(70);await p.locator('ruffle-player').evaluate(el=>el.shadowRoot?.querySelector('#play-button')?.style.setProperty('display','none','important'));
  await p.screenshot({path:path.join(out,file)});report.captures.push({file,action:s.p1.action,frame:s.p1.frame,scale:s.p1.scale,dir:s.p1.dir,shots:s.smallShots});return s;
 };
 await p.goto(process.env.GAME_URL||'http://127.0.0.1:61144/build/tiger-pulse-qa/preview.html?test');
 if(await p.locator('#campaign-intro').isVisible())await p.locator('#campaign-intro-close').click();
 await p.waitForFunction(()=>window.player?.armorState,null,{timeout:60000});
 check('new build reports 0.130.1',(await state()).version==='0.130.1');
 await ready();await focus();await tap('q');
 const start=await state();check('physical Q starts the intended Earth Tiger projectile',start.p1.id==='DT'&&start.p1.action==='canon_3'&&start.p1.totalFrames===18,{role:start.p1.id,action:start.p1.action,frames:start.p1.totalFrames});
 for(const f of [3,5,7,11,15]){
  const s=await frame(f,`after-release-${f}.png`);
  check('frame '+f+' retains actor scale and planted world position',s.p1.scale===1.2&&s.p1.x===230&&s.p1.y===370,{scale:s.p1.scale,x:s.p1.x,y:s.p1.y});
  if(f<7)check('frame '+f+' does not release early',s.smallShots.length===0,s.smallShots);
  if(f===7)check('frame 7 releases one original projectile',s.smallShots.length===1&&s.smallShots[0].damage===24&&s.smallShots[0].originX===298.4&&s.smallShots[0].originY===278.8,s.smallShots);
 }
 await p.evaluate(()=>player.ruffle().resume());await idle();await p.screenshot({path:path.join(out,'after-return-to-idle.png')});
 check('complete animation returns to idle',(await state()).p1.action==='stand');
 await ready(440);await focus();const hp=(await state()).p2.hp;await tap('q');
 await p.waitForFunction(()=>player.ruffle().callExternalInterface('armorState').p2.hp<1000,null,{timeout:3000});await idle();
 check('projectile still deals its original 24 damage',hp-(await state()).p2.hp===24,hp-(await state()).p2.hp);
 await ready(70);await focus();await p.keyboard.down('a');await wait(100);await p.keyboard.up('a');await wait(100);await tap('q');
 const left=await frame(7,'after-left-release.png');check('left-facing release is mirrored',left.p1.dir===-1&&left.smallShots.length===1&&left.smallShots[0].originX<left.p1.x,left.smallShots);
 await p.evaluate(()=>player.ruffle().resume());await idle();
 await ready();await focus();await p.keyboard.down('q');await wait(1200);await p.keyboard.up('q');
 let s=await state();const shotCount=s.smallShots.length+s.smallLog.length;
 check('holding Q releases only once',shotCount===1,shotCount);await idle();
 await ready();await c('armorSkill',3);await frame(5,'before-pause.png');await c('armorSetPaused',true);await p.evaluate(()=>player.ruffle().resume());await wait(260);
 s=await state();check('pause holds the windup without firing',s.paused&&s.p1.frame===5&&s.smallShots.length===0,{paused:s.paused,frame:s.p1.frame,shots:s.smallShots.length});
 await c('armorSetPaused',false);await p.waitForFunction(()=>player.ruffle().callExternalInterface('armorState').smallShots.length===1,null,{timeout:3000});check('resume releases the pending shot',true);await idle();
 await ready();await focus();await tap('k');s=await state();check('K retains the existing leg attack',s.p1.action==='sk_k1'&&s.p1.melee.damage===20&&s.p1.melee.hitAt===6,{action:s.p1.action,melee:s.p1.melee});await idle();
 await c('armorTestEnergy',900);check('Earth Tiger main skill still casts',await c('armorSkill',0));await wait(1000);
 await c('armorBack');await c('armorSelect',5,'pk',0);await wait(250);await c('armorTestSetup');
 const em=await c('armorTestAction','sk_p1');check('new Emperor punch remains present',em.action==='sk_p1'&&em.melee.hitAt===4&&em.totalFrames===11);await idle();
 await c('armorBack');await c('armorSelect',2,'story');await wait(800);const levels=await c('armorTrainingStages');
 check('all 24 levels and expanded dark armies remain',levels.total===24&&JSON.stringify(levels.levels.filter(l=>l.arena).map(l=>l.arenaEnemies))==='[4,5,6,7]');
 check('no JavaScript or AVM2 errors',report.errors.length===0,report.errors);report.passed=true;
})().catch(async e=>{report.passed=false;report.failure=String(e);console.error(e);if(p)await p.screenshot({path:path.join(out,'failure.png')});process.exitCode=1;}).finally(async()=>{
 fs.writeFileSync(path.join(out,'runtime-tests.json'),JSON.stringify(report,null,2)+'\n');console.log(JSON.stringify({passed:report.passed,checks:report.checks.length,captures:report.captures.length,errors:report.errors,failure:report.failure}));if(b)await b.close();
});
