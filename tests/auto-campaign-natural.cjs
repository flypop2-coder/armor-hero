const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const unlimited=process.env.UNLIMITED!=='0',coop=process.env.COOP==='1',suffix=(unlimited?'':'-default')+(coop?'-coop':'');
const out=path.resolve('build/auto-campaign-qa'),report={trace:[],errors:[],trainingOption:unlimited?'existing unlimited energy/cooldown':'ordinary energy and cooldown',enemyOrPositionOverrides:false};let b,p;
(async()=>{
 b=await chromium.launch({headless:true,channel:'chrome'});p=await b.newPage({viewport:{width:660,height:508}});p.on('pageerror',e=>report.errors.push(String(e)));
 const c=(n,...a)=>p.evaluate(([n,a])=>player.ruffle().callExternalInterface(n,...a),[n,a]);
 await p.goto('http://127.0.0.1:61144/build/auto-campaign-qa/preview.html?test');await p.locator('#campaign-intro-close').click();await p.waitForFunction(()=>window.player?.armorAutoState,null,{timeout:60000});
 await c('armorSelect',5,coop?'double':'story',5,1);await p.waitForTimeout(700);await c('armorTrainingCooldown',unlimited);await c('armorAutoCombat',1,true,'campaign');if(coop)await c('armorAutoCombat',2,true,'campaign');
 const start=Date.now();let nextLog=0;
 while(Date.now()-start<240000){
  const g=await c('armorState'),a=(await c('armorAutoState')).players[0],s=await c('armorCampaignState');
  const row={seconds:Math.round((Date.now()-start)/1000),level:s.level,phase:s.phase,hp:g.p1?.hp,x:g.p1?.x,action:g.p1?.action,status:a.status,attacks:a.attacks,skills:a.skills,evades:a.evades,enemies:g.p1?.enemies.map(e=>({id:e.id,hp:e.hp,x:e.x})),navigation:s.navigation};report.trace.push(row);
  if(row.seconds>=nextLog){console.log(JSON.stringify(row));nextLog=row.seconds+10;}
  if(g.p1&&g.p1.hp<=0)throw Error('Player died during natural first-stage run');
  if(a.evades!==0)throw Error('Campaign mode evaded');
  if(s.level>=2&&a.enabled&&a.mode==='campaign'&&a.target){report.passed=true;report.completedLevel=1;report.elapsedSeconds=row.seconds;await p.screenshot({path:path.join(out,'natural'+suffix+'-next-stage.png')});break;}
  await p.waitForTimeout(300);
 }
 if(!report.passed)throw Error('Natural clear did not reach the next stage in 240 seconds');
 if(report.errors.length)throw Error('Runtime errors');
})().catch(async e=>{report.passed=false;report.failure=String(e);process.exitCode=1;console.error(e);if(p)await p.screenshot({path:path.join(out,'natural'+suffix+'-failure.png')});}).finally(async()=>{fs.writeFileSync(path.join(out,'natural'+suffix+'-run.json'),JSON.stringify(report,null,2)+'\n');console.log(JSON.stringify({passed:report.passed,elapsedSeconds:report.elapsedSeconds,failure:report.failure}));if(b)await b.close();});
