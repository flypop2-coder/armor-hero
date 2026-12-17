const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const out=path.resolve('build/stage-select-qa');let b,p;
const report={checks:[],errors:[],selected:[],difficulty:[]};
function check(name,ok,detail){report.checks.push({name,passed:!!ok,detail});if(!ok)throw new Error(name+': '+JSON.stringify(detail));}
(async()=>{
 b=await chromium.launch({headless:true,channel:'chrome'});p=await b.newPage({viewport:{width:960,height:720}});
 p.on('pageerror',e=>report.errors.push(String(e)));p.on('console',m=>{if(m.type()==='error'&&!m.text().includes('404'))report.errors.push(m.text());});
 const c=(n,...a)=>p.evaluate(([n,a])=>player.ruffle().callExternalInterface(n,...a),[n,a]);
 const state=()=>c('armorCampaignState'),game=()=>c('armorState'),wait=ms=>p.waitForTimeout(ms);
 const click=async(x,y)=>{const box=await p.locator('ruffle-player').boundingBox(),s=Math.min(box.width/660,box.height/460);await p.mouse.click(box.x+(box.width-660*s)/2+x*s,box.y+(box.height-460*s)/2+y*s);};
 const normal=level=>p.waitForFunction(n=>{const s=player.ruffle().callExternalInterface('armorCampaignState');return s.phase==='normal'&&s.level===n;},level,{timeout:15000});
 const choose=async level=>{
  await c('armorTrainingOpen',true);await wait(80);await click(556,126);await wait(80);
  const i=level-1;await click(88+(i%6)*95,194+Math.floor(i/6)*35);await wait(80);
  check('panel selects '+level,(await game()).testPanel.selectedLevel===level);
  if(level===24)await p.screenshot({path:path.join(out,'level-selector-24.png')});
  await click(530,388);await normal(level);await wait(400);
 };
 await p.goto(process.env.GAME_URL||'http://127.0.0.1:61144/build/stage-select-qa/preview.html?test');
 await p.locator('#campaign-intro-close').click();await p.waitForFunction(()=>window.player?.armorTrainingStage,null,{timeout:60000});
 check('new version loads',(await game()).version==='0.129.0');
 await c('armorSelect',5,'story');await normal(1);await wait(800);
 const info=await c('armorTrainingStages');check('exactly 24 selectable stages',info.total===24&&info.levels.length===24);
 check('elite reinforcements increase across the campaign',info.levels.every((s,i)=>!i||s.elites>=info.levels[i-1].elites)&&info.levels[23].elites>info.levels[0].elites,info.levels.map(s=>s.elites));
 const initial=await state();
 for(const invalid of [0,-1,25,99])check('rejects stage '+invalid,!(await c('armorTrainingStage',invalid)).ok&&(await state()).fighters[0].name===initial.fighters[0].name);
 for(let level=1;level<=24;level++){
  await choose(level);const s=await state(),g=await game(),audit=await c('armorCombatAudit');
  check('stage '+level+' loads its assigned map and preserves armor',g.stage===info.levels[level-1].stage&&g.p1.id==='EM'&&g.mode==='story'&&!g.paused&&!g.testPanel.open,{stage:g.stage,hero:g.p1.id,mode:g.mode,paused:g.paused});
  check('stage '+level+' has one waiting guardian',s.maxLevel===24&&s.fighters.length===1&&s.fighters[0].waiting&&s.fighters[0].onStage&&!s.fighters[0].inEnemyRoster,s.fighters);
  check('stage '+level+' cleans up previous guardians',audit.controllers.filter(r=>r.id==='YL'||r.id==='FY').length===1,audit.controllers.map(r=>r.id));
  check('stage '+level+' keeps monster births on the right',s.enemyBirths.every(e=>e.x>e.playersRight));
  report.selected.push({level,stage:g.stage,guardian:s.fighters[0].name,elites:s.elitePerWave,cap:s.enemyLimit});
 }
 for(const level of [1,12,24]){
  await c('armorTrainingStage',level);await normal(level);await wait(700);
  if(!(await state()).waves){await c('armorTestInput',68,true);try{await p.waitForFunction(()=>player.ruffle().callExternalInterface('armorCampaignState').waves>0,null,{timeout:20000});}finally{await c('armorTestInput',68,false);}}
  await wait(2600);let s=await state();
  check('stage '+level+' schedules the advertised elite count',s.elitesAdded+s.queued>=s.elitePerWave,{added:s.elitesAdded,queued:s.queued,perWave:s.elitePerWave});
  report.difficulty.push({level,actualAdded:s.elitesAdded,queued:s.queued,kinds:s.eliteKinds});
  if(level===24){check('late stages favor high-tier bulls',s.eliteKinds.filter(k=>k==='bull3').length>=3,s.eliteKinds);await p.screenshot({path:path.join(out,'level-24-elite-wave.png')});}
 }
 check('late stages actually add more elites than the opening',report.difficulty[2].actualAdded>report.difficulty[0].actualAdded,report.difficulty);
 await c('armorBack');await c('armorSelect',5,'double',6);await normal(1);await wait(600);await choose(20);
 let g=await game(),s=await state();check('co-op selection keeps both chosen armors',g.mode==='double'&&g.p1.id==='EM'&&g.p2.id==='XT',{mode:g.mode,p1:g.p1.id,p2:g.p2.id});
 check('co-op gets one more elite per wave',s.elitePerWave===info.levels[19].elites+1,s.elitePerWave);
 await c('armorTestNextStage');await c('armorCampaignTestEnd');
 await p.waitForFunction(()=>{const r=player.ruffle(),s=r.callExternalInterface('armorCampaignState');if(s.phase==='finale-wait')r.callExternalInterface('armorCampaignTestEnd');return s.phase==='guardian';},null,{timeout:15000});
 await c('armorCampaignTestDefeat');await p.waitForFunction(()=>player.ruffle().callExternalInterface('armorCampaignState').phase==='arena',null,{timeout:15000});
 s=await state();check('stage 20 keeps the three-armor co-op duel',s.fighters.length===3&&(await c('armorCombatAudit')).enemies.length===3);
 await c('armorTrainingStage',24);await normal(24);check('selecting a stage exits the old dark encounter',!(await state()).onlyDark&&(await state()).fighters[0].waiting);
 await c('armorBack');await c('armorSelect',0,'pk',1);await wait(800);
 check('PK has no campaign-level selector action',!(await c('armorTrainingStages')).available&&!(await c('armorTrainingStage',24)).ok&&(await game()).mode==='pk');
 check('no JavaScript or AVM2 runtime errors',report.errors.length===0,report.errors);report.passed=true;
})().catch(async e=>{report.passed=false;report.failure=String(e);console.error(e);if(p){report.state=await p.evaluate(()=>({campaign:player.ruffle().callExternalInterface('armorCampaignState'),game:player.ruffle().callExternalInterface('armorState')}));await p.screenshot({path:path.join(out,'failure.png')});}process.exitCode=1;}).finally(async()=>{
 fs.writeFileSync(path.join(out,'runtime-tests.json'),JSON.stringify(report,null,2)+'\n');console.log(JSON.stringify({passed:report.passed,checks:report.checks.length,selected:report.selected.length,errors:report.errors,failure:report.failure}));if(b)await b.close();
});
