// Native monster deaths and movement must reach the already-existing guardian,
// without calling the transition/end-of-level QA shortcuts.
const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const out=path.resolve('build/right-spawn-qa');let b,p;
const report={checks:[],runs:[],errors:[]};
const check=(name,ok,detail)=>{report.checks.push({name,passed:!!ok,detail});if(!ok)throw new Error(name);};
(async()=>{
 b=await chromium.launch({headless:true,channel:'chrome'});p=await b.newPage({viewport:{width:960,height:720}});
 p.on('pageerror',e=>report.errors.push(String(e)));p.on('console',m=>{if(m.type()==='error'&&!m.text().includes('404'))report.errors.push(m.text());});
 const c=(n,...a)=>p.evaluate(([n,a])=>player.ruffle().callExternalInterface(n,...a),[n,a]);
 await p.goto(process.env.GAME_URL||'http://127.0.0.1:61144/build/right-spawn-qa/preview.html?test');
 await p.locator('#campaign-intro-close').click();await p.waitForFunction(()=>window.player?.armorCampaignTestKillWave,null,{timeout:60000});
 for(const mode of ['story','double']){
  await c('armorBack');await c('armorSelect',5,mode,6);
  await p.waitForFunction(()=>player.ruffle().callExternalInterface('armorCampaignState').phase==='normal');
  // Both players' native input controllers are installed on the first ticks.
  await p.waitForTimeout(900);
  const initial=await c('armorCampaignState'),guard=initial.fighters[0];let s=initial;
  await c('armorTestInput',68,true);if(mode==='double')await c('armorTestInput',39,true);
  for(let i=0;i<150&&s.phase!=='guardian';i++){
   await c('armorCampaignTestKillWave');await c('armorTrainingRestore',1);if(mode==='double')await c('armorTrainingRestore',2);
   await p.waitForTimeout(400);s=await c('armorCampaignState');
  }
  await c('armorTestInput',68,false);if(mode==='double')await c('armorTestInput',39,false);
  check(mode+' native deaths and traversal reach the guardian',s.phase==='guardian',{phase:s.phase,game:await c('armorState')});
  check(mode+' activates the original waiting actor',s.fighters[0].name===guard.name&&!s.fighters[0].waiting&&s.births.length===1);
  check(mode+' complete map has only right-side monster births',s.enemyBirths.length>3&&s.enemyBirths.every(e=>e.x>e.playersRight),s.enemyBirths);
  await p.screenshot({path:path.join(out,'native-flow-'+mode+'.png')});report.runs.push({mode,initial:guard,final:s});
 }
 check('native flow has no JS/AVM2 errors',report.errors.length===0,report.errors);report.passed=true;
})().catch(async e=>{report.passed=false;report.failure=String(e);process.exitCode=1;if(p){report.state=await p.evaluate(()=>player.ruffle().callExternalInterface('armorCampaignState'));await p.screenshot({path:path.join(out,'flow-failure.png')});}}).finally(async()=>{
 fs.writeFileSync(path.join(out,'native-flow-tests.json'),JSON.stringify(report,null,2)+'\n');console.log(JSON.stringify({passed:report.passed,checks:report.checks.length,errors:report.errors,failure:report.failure}));if(b)await b.close();
});
