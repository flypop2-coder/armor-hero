const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
let b,p;const report={checks:[],errors:[]};
const check=(name,ok,detail)=>{report.checks.push({name,passed:!!ok,detail});if(!ok)throw new Error(name);};
(async()=>{
 b=await chromium.launch({headless:true,channel:'chrome'});p=await b.newPage();p.on('pageerror',e=>report.errors.push(String(e)));p.on('console',m=>{if(m.type()==='error'&&!m.text().includes('404'))report.errors.push(m.text());});
 const c=(n,...a)=>p.evaluate(([n,a])=>player.ruffle().callExternalInterface(n,...a),[n,a]);
 await p.goto(process.env.GAME_URL||'http://127.0.0.1:61144/build/stage-select-qa/preview.html?test');await p.locator('#campaign-intro-close').click();
 await p.waitForFunction(()=>window.player?.armorTrainingStage,null,{timeout:60000});await c('armorSelect',5,'story',1,24);
 await p.waitForFunction(()=>player.ruffle().callExternalInterface('armorCampaignState').level===24);await p.waitForTimeout(600);await c('armorTestInput',68,true);
 await p.waitForFunction(()=>{const s=player.ruffle().callExternalInterface('armorCampaignState');return s.waves>0&&s.queued>0;},null,{timeout:20000});await c('armorTestInput',68,false);
 let s=await c('armorCampaignState');const scheduled=s.queued+s.elitesAdded;
 check('late wave has queued elite reinforcements',s.queued>0&&scheduled>=9,{queued:s.queued,added:s.elitesAdded});
 await c('armorTestNextStage');s=await c('armorCampaignState');check('exit request retains queued elites',s.phase==='finale-wait'&&s.queued>0,s.queued);
 for(let i=0;i<60&&s.phase!=='guardian';i++){await c('armorCampaignTestKillWave');await c('armorTrainingRestore',1);await p.waitForTimeout(250);s=await c('armorCampaignState');}
 check('guardian waits until every queued elite has spawned and died',s.phase==='guardian'&&s.queued===0&&s.elitesAdded===scheduled,{phase:s.phase,added:s.elitesAdded,scheduled,queued:s.queued});
 check('all finale enemies are dark armor',(await c('armorCombatAudit')).enemies.every(e=>e.id==='YL'||e.id==='FY'));
 check('no runtime exceptions',report.errors.length===0,report.errors);report.passed=true;
})().catch(e=>{report.passed=false;report.failure=String(e);process.exitCode=1;}).finally(async()=>{fs.writeFileSync(path.resolve('build/stage-select-qa/queue-tests.json'),JSON.stringify(report,null,2)+'\n');console.log(JSON.stringify(report));if(b)await b.close();});
