const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const out=path.resolve('build/dark-arena-qa');const report={checks:[],errors:[],encounters:[]};let b,p;
function check(name,ok,detail){report.checks.push({name,passed:!!ok,detail});if(!ok)throw new Error(name+': '+JSON.stringify(detail));}
(async()=>{
 b=await chromium.launch({headless:true,channel:'chrome'});p=await b.newPage({viewport:{width:960,height:720}});
 p.on('pageerror',e=>report.errors.push(String(e)));p.on('console',m=>{if(m.type()==='error'&&!m.text().includes('404'))report.errors.push(m.text());});
 const c=(n,...a)=>p.evaluate(([n,a])=>player.ruffle().callExternalInterface(n,...a),[n,a]);
 const campaign=()=>c('armorCampaignState');const wait=ms=>p.waitForTimeout(ms);
 const until=phase=>p.waitForFunction(phase=>player.ruffle().callExternalInterface('armorCampaignState').phase===phase,phase,{timeout:15000});
 const rejectMonster=async(phase,component)=>{const result=await c('armorCampaignTestSpawn','bull2',component);check(phase+' rejects '+(component?'timeline':'direct')+' monster spawns',!result.created&&result.before===result.after,result);};
 await p.goto(process.env.GAME_URL||'http://127.0.0.1:61144/?test');
 await p.locator('#campaign-intro-close').click();await p.waitForFunction(()=>window.player?.armorCampaignTestExit,null,{timeout:60000});
 check('new build loads',(await c('armorState')).version==='0.128.2');
 for(const [mode,level,door] of [['story',5,true],['story',10,false],['story',15,true],['double',5,true]]){
  await c('armorBack');await c('armorSelect',5,mode,6);await until('normal');await wait(850);
  check(mode+' ordinary waves still spawn',(await c('armorCombatAudit')).enemies.length>0);
  const native=await c('armorCampaignTestSpawn','goblin',false);check('normal mode permits native monsters',native.created);
  await c('armorCampaignTestLevel',level);if(door)await c('armorCampaignTestExit',560);
  await c('armorTestNextStage');await c('armorCampaignTestEnd');
  await p.waitForFunction(()=>{const r=player.ruffle(),s=r.callExternalInterface('armorCampaignState');if(s.phase==='finale-wait')r.callExternalInterface('armorCampaignTestEnd');return s.phase==='guardian';},null,{timeout:15000,polling:150});
  let s=await campaign();check('guardian begins on the exit side',s.births.length===1&&(s.placement.hasDoor?Math.abs(s.births[0].x-s.placement.exitX)<=100:s.births[0].x>(s.placement.left+s.placement.right)/2),s);
  if(door)check('actual door sets the formation reference',s.placement.hasDoor&&Math.abs(s.placement.exitX-560)<1,s.placement);
  await rejectMonster('guardian',false);await rejectMonster('guardian',true);
  await c('armorCampaignTestDefeat');await until('arena-intro');
  await rejectMonster('arena-intro',false);await rejectMonster('arena-intro',true);
  await until('arena');s=await campaign();const count=mode==='double'?3:2;
  check(mode+' '+level+' uses the reduced enemy count',s.fighters.length===count,s.fighters.length);
  check('both dark armor types are present',new Set(s.fighters.map(f=>f.armor)).size===2);
  check('spawn positions are separated near the exit',s.births.every(f=>s.placement.hasDoor?Math.abs(f.x-s.placement.exitX)<=250:f.x>(s.placement.left+s.placement.right)/2)&&new Set(s.births.map(f=>f.x)).size===count,{births:s.births,placement:s.placement});
  const hero=(await c('armorState')).p1;check('players have room to approach',Math.min(...s.births.map(f=>f.x))-hero.x>=160,{hero:hero.x,births:s.births});
  await rejectMonster('arena',false);await rejectMonster('arena',true);
  await c('armorSetPaused',true);await rejectMonster('paused arena',false);
  const feedback=await c('armorTrainingMonster','bull2',1,1);check('test panel cannot mix ordinary monsters into the duel',feedback.includes('不能添加怪兽'),feedback);await c('armorSetPaused',false);
  await wait(3500);s=await campaign();const audit=await c('armorCombatAudit');
  check('delayed native waves cannot enter the duel',audit.enemies.length===count&&audit.enemies.every(e=>s.fighters.some(f=>f.name===e.name)),audit.enemies.map(e=>e.id));
  await p.screenshot({path:path.join(out,mode+'-'+level+'.png')});
  report.encounters.push({mode,level,count,placement:s.placement,births:s.births,blockedSpawns:s.blockedSpawns});
  await c('armorCampaignTestDefeat');await until('clear');await rejectMonster('clear',false);
  await until('normal');await wait(850);check('ordinary enemies return after the dark encounter',!(await campaign()).onlyDark&&(await c('armorCombatAudit')).enemies.some(e=>e.id!=='YL'&&e.id!=='FY'));
 }
 await c('armorBack');await c('armorSelect',0,'pk',1);await wait(700);check('PK remains outside the dark campaign',!(await campaign()).enabled);
 check('no JS or AVM2 runtime errors',report.errors.length===0,report.errors);report.passed=true;
})().catch(async e=>{report.passed=false;report.failure=String(e);console.error(e);if(p){report.state=await p.evaluate(()=>player.ruffle().callExternalInterface('armorCampaignState'));await p.screenshot({path:path.join(out,'failure.png')});}process.exitCode=1;}).finally(async()=>{
 fs.writeFileSync(path.join(out,'runtime-tests.json'),JSON.stringify(report,null,2)+'\n');console.log(JSON.stringify({passed:report.passed,checks:report.checks.length,encounters:report.encounters,errors:report.errors,failure:report.failure}));if(b)await b.close();
});
