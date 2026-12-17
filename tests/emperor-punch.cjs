const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const out=path.resolve('build/emperor-punch-qa');const report={checks:[],errors:[],actions:[]};let b,p;
function check(name,ok,detail){report.checks.push({name,passed:!!ok,detail});if(!ok)throw new Error(name+': '+JSON.stringify(detail));}
(async()=>{
 b=await chromium.launch({headless:true,channel:'chrome'});p=await b.newPage({viewport:{width:960,height:720}});
 p.on('pageerror',e=>report.errors.push(String(e)));
 p.on('console',m=>{if(m.type()==='error'&&!m.text().includes('404'))report.errors.push(m.text())});
 const c=(name,...args)=>p.evaluate(([name,args])=>player.ruffle().callExternalInterface(name,...args),[name,args]);
 const state=()=>c('armorState');
 const wait=ms=>p.waitForTimeout(ms);
 const tap=async key=>{await c('armorTestInput',key,true);await wait(20);await c('armorTestInput',key,false);};
 const ready=async target=>{
  // Fresh actors prevent a previous finisher's airborne victim from remaining
  // frozen above the next test's hitbox.
  await c('armorBack');await c('armorSelect',5,'pk',0);await wait(200);
  await c('armorTestSetup');await c('armorTestPosition',200);await c('armorTestEnemyPosition',target);
 };
 await p.goto(process.env.GAME_URL||'http://127.0.0.1:61144/build/emperor-punch-qa/preview.html?test');
 await p.locator('#campaign-intro-close').click();await p.waitForFunction(()=>window.player?.armorState,null,{timeout:60000});
 check('new build reports 0.128.1',(await state()).version==='0.128.1');
 await c('armorSelect',5,'pk',0);await wait(700);
 for(const action of ['sk_p1','sk_p2','sk_p3','sk_p4','sk_p5','sk_step_p','sk_step_p2','sk_step_p3','sk_step_p4','sk_step_p5']){
  await ready(280);const before=(await state()).p2.hp;
  const start=await c('armorTestAction',action);
  check(action+' starts with its original contact timing',start.action===action&&start.melee.hitAt===4&&start.melee.damage>0,start.melee);
  await p.waitForFunction(()=>player.ruffle().callExternalInterface('armorState').p1.action==='stand',null,{timeout:4000});
  const s=await state();check(action+' hits and returns to idle',s.p2.hp<before,{damage:before-s.p2.hp,action:s.p1.action});
  report.actions.push({action,frames:start.totalFrames,hitAt:start.melee.hitAt,damage:before-s.p2.hp});
 }
 await ready(580);await tap(74);const combo=[];
 for(let n=1;n<=5;n++){
  await p.waitForFunction(n=>{const r=player.ruffle().callExternalInterface('armorState').p1;return r.action==='sk_p'+n&&r.frame>=4},n,{timeout:3000});
  combo.push((await state()).p1.melee.combo);if(n<5)await tap(74);
 }
 check('five consecutive J presses produce the complete combo',combo.join(',')==='1,2,3,4,5',combo);
 await p.waitForFunction(()=>player.ruffle().callExternalInterface('armorState').p1.action==='stand');
 await ready(580);await c('armorTestInput',68,true);await tap(74);
 await p.waitForFunction(()=>player.ruffle().callExternalInterface('armorState').p1.action==='sk_step_p');
 check('forward plus J uses the repaired advancing punch',true);await c('armorTestInput',68,false);await wait(600);
 await ready(580);await c('armorTestInput',65,true);await wait(150);await c('armorTestInput',65,false);await wait(150);
 await tap(74);const left=await state();check('punch remains mirrored while facing left',left.p1.dir===-1&&left.p1.action.startsWith('sk_p'),{dir:left.p1.dir,action:left.p1.action});await wait(600);
 await c('armorTestAction','walk_f');check('held-frame walk retains 24 timeline frames',(await state()).p1.totalFrames===24);
 await c('armorTestAction','stand');await c('armorTestEnergy',900);check('Emperor skill still casts',await c('armorSkill',0));await wait(900);
 await c('armorBack');await c('armorSelect',5,'story');await wait(900);check('campaign reinforcements remain enabled',(await c('armorCampaignState')).elitesAdded>=2);
 check('no JS or AVM2 runtime errors',report.errors.length===0,report.errors);report.passed=true;
})().catch(async e=>{report.passed=false;report.failure=String(e);console.error(e);if(p)await p.screenshot({path:path.join(out,'failure.png')});process.exitCode=1;}).finally(async()=>{
 fs.writeFileSync(path.join(out,'runtime-tests.json'),JSON.stringify(report,null,2)+'\n');console.log(JSON.stringify({passed:report.passed,checks:report.checks.length,actions:report.actions,errors:report.errors,failure:report.failure}));if(b)await b.close();
});
