const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const out=path.resolve(process.env.COMBO_REPORT_DIR||'build/emperor-combo-qa');
const expectedVersion=process.env.GAME_VERSION||'0.130.0';
fs.mkdirSync(out,{recursive:true});
const report={checks:[],errors:[],actions:[],captures:[]};let b,p;
function check(name,ok,detail){report.checks.push({name,passed:!!ok,detail});if(!ok)throw new Error(name+': '+JSON.stringify(detail));}
(async()=>{
 b=await chromium.launch({headless:true,channel:'chrome'});p=await b.newPage({viewport:{width:960,height:720}});
 p.on('pageerror',e=>report.errors.push(String(e)));
 p.on('console',m=>{if(m.type()==='error'&&!m.text().includes('404'))report.errors.push(m.text())});
 const c=(name,...args)=>p.evaluate(([name,args])=>player.ruffle().callExternalInterface(name,...args),[name,args]);
 const state=()=>c('armorState'),wait=ms=>p.waitForTimeout(ms);
 const ready=async target=>{
  await c('armorBack');await c('armorSelect',5,'pk',0);await wait(200);
  await c('armorTestSetup');await c('armorTestPosition',200);await c('armorTestEnemyPosition',target);
 };
 const idle=()=>p.waitForFunction(()=>player.ruffle().callExternalInterface('armorState').p1.action==='stand',null,{timeout:4000});
 const tap=async()=>{await p.keyboard.down('j');await wait(20);await p.keyboard.up('j');};
 const focus=async()=>{const box=await p.locator('ruffle-player').boundingBox();await p.mouse.click(box.x+box.width/2,box.y+box.height-20);};
 const frameShot=async(action,frame,filename)=>{
  const s=await p.evaluate(({action,frame})=>new Promise((resolve,reject)=>{
   const started=performance.now();
   const sample=()=>{
    const s=player.ruffle().callExternalInterface('armorState').p1;
    if(s.action===action&&s.frame===frame){player.ruffle().suspend();resolve(s);return;}
    if(performance.now()-started>3000){reject(new Error('Missed '+action+' frame '+frame));return;}
    requestAnimationFrame(sample);
   };player.ruffle().resume();sample();
  }),{action,frame});
  await wait(70);
  await p.locator('ruffle-player').evaluate(el=>el.shadowRoot?.querySelector('#play-button')?.style.setProperty('display','none','important'));
  await p.screenshot({path:path.join(out,filename)});
  report.captures.push({file:filename,action:s.action,frame:s.frame,x:s.x,hitAt:s.melee.hitAt,dir:s.dir});
  return s;
 };
 await p.goto(process.env.GAME_URL||'http://127.0.0.1:61144/build/emperor-combo-qa/preview.html?test');
 if(await p.locator('#campaign-intro').isVisible())await p.locator('#campaign-intro-close').click();
 await p.waitForFunction(()=>window.player?.armorState,null,{timeout:60000});
 check('new build reports '+expectedVersion,(await state()).version===expectedVersion);
 const old=JSON.parse(fs.readFileSync('build/emperor-punch-qa/runtime-tests.json','utf8'));
 for(const action of ['sk_p1','sk_p2','sk_p3','sk_p4','sk_p5','sk_step_p','sk_step_p2','sk_step_p3','sk_step_p4','sk_step_p5']){
  await ready(280);const before=(await state()).p2.hp;
  const start=await c('armorTestAction',action),previous=old.actions.find(a=>a.action===action);
  check(action+' retains contact and total frames',start.action===action&&start.melee.hitAt===4&&start.totalFrames===previous.frames,start.melee);
  await idle();const s=await state(),damage=before-s.p2.hp;
  check(action+' retains damage and returns to idle',damage===previous.damage,{damage,previous:previous.damage,action:s.p1.action});
  report.actions.push({action,frames:start.totalFrames,hitAt:start.melee.hitAt,damage});
 }
 // Browser keyboard events exercise the actual J mapping and input buffer.
 await ready(580);await focus();await tap();const combo=[];
 for(let n=1;n<=5;n++){
  await p.waitForFunction(n=>{const r=player.ruffle().callExternalInterface('armorState').p1;return r.action==='sk_p'+n&&r.frame>=4},n,{timeout:3000});
  combo.push((await state()).p1.melee.combo);if(n<5)await tap();
 }
 check('physical J key chains all five punches',combo.join(',')==='1,2,3,4,5',combo);await idle();
 await ready(580);await focus();await p.keyboard.down('d');await tap();
 check('physical D plus J uses advancing punch',(await state()).p1.action==='sk_step_p');await p.keyboard.up('d');await idle();
 await ready(580);await focus();await p.keyboard.down('a');await wait(120);await p.keyboard.up('a');await wait(120);await tap();
 const left=await frameShot('sk_p1',4,'left-contact.png');
 check('left-facing punch mirrors at contact',left.dir===-1);await p.evaluate(()=>player.ruffle().resume());await idle();
 // Paused renderer captures prove all five distinct drawings reach contact.
 for(let n=1;n<=5;n++){
  await ready(580);await c('armorTestAction','sk_p'+n);
  await frameShot('sk_p'+n,2,`p${n}-anticipation.png`);
  await frameShot('sk_p'+n,4,`p${n}-contact.png`);
  await frameShot('sk_p'+n,7,`p${n}-recovery.png`);
  await p.evaluate(()=>player.ruffle().resume());await idle();
 }
 check('all five actions show contact on their damage frame',report.captures.filter(s=>s.file.startsWith('p')&&s.file.endsWith('-contact.png')).every(s=>s.frame===s.hitAt));
 await c('armorTestAction','walk_f');check('held walk still contains 24 frames',(await state()).p1.totalFrames===24);
 await c('armorTestAction','stand');await c('armorTestEnergy',900);check('Emperor U skill still casts',await c('armorSkill',0));await wait(1200);
 await c('armorBack');await c('armorSelect',5,'story');await wait(900);
 let campaign=await c('armorCampaignState');check('ordinary levels retain elites and waiting guardian',campaign.elitesAdded>=2&&campaign.fighters.some(f=>f.waiting));
 const levels=await c('armorTrainingStages');
 check('24 levels retain dark encounters at 5 10 15 20',levels.total===24&&JSON.stringify(levels.levels.filter(l=>l.arena).map(l=>l.level))==='[5,10,15,20]');
 check('increased dark opponent totals are preserved',JSON.stringify(levels.levels.filter(l=>l.arena).map(l=>l.arenaEnemies))==='[4,5,6,7]');
 await c('armorTrainingStage',20);await wait(800);campaign=await c('armorCampaignState');
 check('dark level 20 retains four active plus three reserves and no monsters',campaign.phase==='arena'&&campaign.arenaTotal===7&&campaign.arenaReserve===3&&campaign.elitesAdded===0&&campaign.enemyBirths.length===0,campaign.arenaTotal);
 check('no JS or AVM2 errors',report.errors.length===0,report.errors);report.passed=true;
})().catch(async e=>{report.passed=false;report.failure=String(e);console.error(e);if(p)await p.screenshot({path:path.join(out,'failure.png')});process.exitCode=1;}).finally(async()=>{
 fs.writeFileSync(path.join(out,'runtime-tests.json'),JSON.stringify(report,null,2)+'\n');
 console.log(JSON.stringify({passed:report.passed,checks:report.checks.length,captures:report.captures.length,errors:report.errors,failure:report.failure}));if(b)await b.close();
});
