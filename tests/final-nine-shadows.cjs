const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const out=path.resolve('build/xingtian-motion-v2-qa'),report={checks:[],finals:[],errors:[]};let b,p;
function check(name,ok,detail){report.checks.push({name,passed:!!ok,detail});if(!ok)throw Error(name+': '+JSON.stringify(detail));}
(async()=>{
 b=await chromium.launch({headless:true,channel:'chrome'});p=await b.newPage({viewport:{width:960,height:720}});
 p.on('pageerror',e=>report.errors.push(String(e)));p.on('console',m=>{if(m.type()==='error'&&!m.text().includes('404'))report.errors.push(m.text());});
 const c=(n,...a)=>p.evaluate(([n,a])=>player.ruffle().callExternalInterface(n,...a),[n,a]),state=()=>c('armorCampaignState'),game=()=>c('armorState');
 await p.goto('http://127.0.0.1:61144/build/xingtian-motion-v2-qa/preview.html?test');await p.locator('#campaign-intro-close').click();await p.waitForFunction(()=>window.player?.armorCampaignTestDefeatShadows,null,{timeout:60000});
 const info=await c('armorTrainingStages');check('final total is exactly nine',info.levels[23].shadowEnemies===9&&info.levels[23].shadowBatch===2&&info.levels[23].shadowOnly,info.levels[23]);
 check('earlier stage boss schedule unchanged',info.levels.slice(0,23).every(r=>r.shadowEnemies===(r.level>10?2:r.level>5?1:0)));
 for(const mode of ['story','double']){
  await c('armorSelect',5,mode,5,24);await p.waitForFunction(()=>player.ruffle().callExternalInterface('armorCampaignState').phase==='shadow-final',null,{timeout:15000});await p.waitForTimeout(500);
  let s=await state();check(mode+' opens with 2 and reserves 7',s.shadowSpawned===2&&s.shadowOnField===2&&s.shadowReserve===7,s.shadowSpawned);
  for(const id of ['bull2','darkYL','darkFY'])check(mode+' rejects '+id,!(await c('armorCampaignTestSpawn',id,false)).created);
  await c('armorTestNextStage');check(mode+' cannot skip reserved bosses',(await state()).phase==='shadow-final');
  await c('armorCampaignTestDefeatShadows',1);await p.waitForTimeout(2200);await c('armorTrainingRestore',1);await c('armorTrainingRestore',2);
  s=await state();check(mode+' survivor keeps next wave waiting',s.shadowSpawned===2&&s.shadowOnField===1&&s.shadowReserve===7,s.shadowRemaining);
  const batches=[2];
  while((s=await state()).shadowSpawned<9){
   const before=s.shadowSpawned;await c('armorCampaignTestDefeatShadows');
   await p.waitForFunction(before=>{const r=player.ruffle();r.callExternalInterface('armorTrainingRestore',1);r.callExternalInterface('armorTrainingRestore',2);return r.callExternalInterface('armorCampaignState').shadowSpawned>before;},before,{timeout:12000,polling:100});
   s=await state();const expected=Math.min(2,9-before);batches.push(s.shadowOnField);
   check(mode+' batch '+batches.length+' exact roster',s.shadowOnField===expected&&s.shadowSpawned===before+expected&&s.shadowReserve===9-s.shadowSpawned&&(await c('armorCombatAudit')).enemies.every(e=>e.id==='shadow'),{spawned:s.shadowSpawned,onField:s.shadowOnField,reserve:s.shadowReserve});
  }
  check(mode+' batches are 2 2 2 2 1',JSON.stringify(batches)==='[2,2,2,2,1]',batches);await p.screenshot({path:path.join(out,'final-last-single-'+mode+'.png')});
  await c('armorCampaignTestDefeatShadows');await p.waitForFunction(()=>player.ruffle().callExternalInterface('armorCampaignState').phase==='clear',null,{timeout:12000});s=await state();
  check(mode+' all nine required for clear',s.shadowRemaining===0&&s.shadowReserve===0&&s.shadowBirths.length===9&&new Set(s.shadowBirths.map(e=>e.name)).size===9,s.shadowBirths.length);
  await p.waitForFunction(()=>{let r=player.ruffle(),s=r.callExternalInterface('armorCampaignState'),g=r.callExternalInterface('armorState');return s.completed===24&&!s.scenePresent&&g.p1===null;},null,{timeout:10000});
  const end=await game();check(mode+' reaches actual victory',end.page.includes('Win'),end.page);report.finals.push({mode,batches,page:end.page});
  await c('armorBack');
 }
 check('no runtime errors',report.errors.length===0,report.errors);report.passed=true;
})().catch(e=>{report.failure=String(e);report.passed=false;process.exitCode=1;console.error(e);}).finally(async()=>{fs.writeFileSync(path.join(out,'final-nine-tests.json'),JSON.stringify(report,null,2)+'\n');console.log(JSON.stringify(report));if(b)await b.close();});
