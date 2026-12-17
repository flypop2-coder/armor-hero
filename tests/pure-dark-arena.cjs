const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const out=path.resolve('build/pure-dark-arena-qa'),report={checks:[],arenas:[],errors:[]};let b,p;
function check(name,ok,detail){report.checks.push({name,passed:!!ok,detail});if(!ok)throw Error(name+': '+JSON.stringify(detail));}
(async()=>{
 b=await chromium.launch({headless:true,channel:'chrome'});p=await b.newPage({viewport:{width:960,height:720}});
 p.on('pageerror',e=>report.errors.push(String(e)));p.on('console',m=>{if(m.type()==='error'&&!m.text().includes('404'))report.errors.push(m.text());});
 const c=(n,...a)=>p.evaluate(([n,a])=>player.ruffle().callExternalInterface(n,...a),[n,a]),state=()=>c('armorCampaignState'),game=()=>c('armorState');
 const ready=level=>p.waitForFunction(level=>{const s=player.ruffle().callExternalInterface('armorCampaignState');return s.level===level&&s.scenePresent&&['normal','arena','shadow-final'].includes(s.phase);},level,{timeout:15000});
 const start=async(level,mode='story')=>{await c('armorBack');await c('armorSelect',5,mode,5,level);await ready(level);await p.waitForTimeout(300);};
 await p.goto('http://127.0.0.1:61144/build/pure-dark-arena-qa/preview.html?test');
 check('intro excludes black beasts from dark arenas',(await p.locator('#campaign-intro').innerText()).includes('黑暗对决关不出现黑魔兽'));await p.locator('#campaign-intro-close').click();await p.waitForFunction(()=>window.player?.armorCampaignState,null,{timeout:60000});
 check('version 0.131.1 loads',(await game()).version==='0.131.1');
 const expected=n=>n===24?9:n%5===0?0:n>10?2:n>5?1:0;
 const info=await c('armorTrainingStages');check('all 24 level counts match the revised schedule',info.total===24&&info.levels.every(x=>x.shadowEnemies===expected(x.level)),info.levels.map(x=>x.shadowEnemies));
 for(const mode of ['story','double'])for(const level of [5,10,15,20]){
  await start(level,mode);let s=await state();const count=3+level/5+(mode==='double'?2:0),cap=mode==='double'?5:4;
  check(mode+' '+level+' has the original dark armor count',s.arenaTotal===count&&s.arenaSpawned===Math.min(count,cap)&&s.arenaRemaining===count,{total:s.arenaTotal,spawned:s.arenaSpawned});
  check(mode+' '+level+' has zero black beasts',s.shadowTotal===0&&s.shadowSpawned===0&&s.shadowReserve===0&&s.shadowRemaining===0&&s.shadows.length===0&&s.shadowBirths.length===0,s.shadows);
  const audit=await c('armorCombatAudit');check(mode+' '+level+' contains only dark armor actors',audit.enemies.length>0&&audit.enemies.every(e=>s.fighters.some(f=>f.name===e.name))&&!(await game()).bossHud.visible,audit.enemies.map(e=>e.id));
  for(const component of [false,true]){const r=await c('armorCampaignTestSpawn','shadow',component);check(mode+' '+level+' rejects black beast '+(component?'timeline':'factory'),!r.created&&r.before===r.after,r);}
  check(mode+' '+level+' rejects ordinary monster',!(await c('armorCampaignTestSpawn','bull2',false)).created);
  check(mode+' '+level+' test panel cannot add black beasts',(await c('armorTrainingMonster','shadow',1,1)).includes('本关不能添加'));
  await c('armorTestNextStage');check(mode+' '+level+' waits for dark armors',(await state()).phase==='arena');
  if(mode==='story'&&level===20)await p.screenshot({path:path.join(out,'arena20.png')});
  let last=s;
  for(let i=0;i<140;i++){
   const now=await state();if(now.level!==level)break;last=now;
   await c('armorCampaignTestDefeat');await c('armorTrainingRestore',1);if(mode==='double')await c('armorTrainingRestore',2);await p.waitForTimeout(120);
  }
  await ready(level+1);s=await state();
  check(mode+' '+level+' deploys and clears every dark armor',last.arenaSpawned===count&&last.arenaReserve===0&&last.arenaRemaining===0&&last.shadowTotal===0,{spawned:last.arenaSpawned,reserve:last.arenaReserve,remaining:last.arenaRemaining});
  check(mode+' '+level+' advances without a missing boss blocking it',s.level===level+1&&s.shadowTotal===expected(level+1),{level:s.level,bosses:s.shadowTotal});
  report.arenas.push({mode,level,armors:count,blackBeasts:0,next:s.level});console.log(mode+' arena '+level+' passed');
 }
 for(const level of [6,9,11,14,16,19,21,23,24]){
  await start(level);const s=await state();check('level '+level+' retains its black beast roster',s.shadowTotal===expected(level)&&s.shadowOnField===(level===24?2:expected(level)),{total:s.shadowTotal,onField:s.shadowOnField});
  if(level===24)check('final remains nine black beasts in pairs',s.shadowTotal===9&&s.shadowReserve===7&&s.shadowBatch===2&&s.shadowOnly&&s.fighters.length===0);
 }
 await start(20);await c('armorTrainingOpen',true);await p.waitForTimeout(100);const box=await p.locator('ruffle-player').boundingBox(),scale=Math.min(box.width/660,box.height/460);
 await p.mouse.click(box.x+(box.width-660*scale)/2+556*scale,box.y+(box.height-460*scale)/2+126*scale);await p.waitForTimeout(100);await p.screenshot({path:path.join(out,'arena-selector.png')});
 check('test panel arena details have no black beasts',(await c('armorTrainingStages')).levels.filter(x=>x.arena).every(x=>x.shadowEnemies===0));
 check('new combat audio remains installed',(await c('armorAudioState')).combatRevision==='0.131.0'&&(await c('armorAudioState')).assets===317);
 check('no JavaScript or AVM2 errors',report.errors.length===0,report.errors);report.passed=true;
})().catch(async e=>{report.failure=String(e);report.passed=false;process.exitCode=1;console.error(e);if(p)try{report.state=await p.evaluate(()=>player.ruffle().callExternalInterface('armorCampaignState'));await p.screenshot({path:path.join(out,'failure.png')});}catch{}}).finally(async()=>{fs.writeFileSync(path.join(out,'runtime-tests.json'),JSON.stringify(report,null,2)+'\n');console.log(JSON.stringify({passed:report.passed,checks:report.checks.length,arenas:report.arenas.length,failure:report.failure,errors:report.errors}));if(b)await b.close();});
