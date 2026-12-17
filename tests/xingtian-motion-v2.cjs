const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const out=path.resolve('build/xingtian-motion-v2-qa'),report={checks:[],skills:[],melee:[],errors:[]};let browser,page;
function check(name,ok,details){report.checks.push({name,passed:!!ok,details});if(!ok)throw Error(name+': '+JSON.stringify(details));}
(async()=>{
 browser=await chromium.launch({headless:true,channel:'chrome'});page=await browser.newPage({viewport:{width:1120,height:820}});
 page.on('pageerror',e=>report.errors.push(String(e)));page.on('console',m=>{if(m.type()==='error'&&!m.text().includes('404'))report.errors.push(m.text());});
 const call=(n,...a)=>page.evaluate(([n,a])=>player.ruffle().callExternalInterface(n,...a),[n,a]);const state=()=>call('armorState');const wait=ms=>page.waitForTimeout(ms);
 await page.goto('http://127.0.0.1:61144/build/xingtian-motion-v2-qa/preview.html?test');await page.locator('#campaign-intro-close').click();
 await page.waitForFunction(()=>window.player?.armorState,null,{timeout:60000});
 check('version 0.130.8 loads',(await state()).version==='0.130.8');
 const fixture=async()=>{await call('armorTestSetup');await call('armorTestPosition',220);await call('armorTestEnemyPosition',345);await wait(60);};
 const idle=()=>page.waitForFunction(()=>{let s=player.ruffle().callExternalInterface('armorState');return s.p1?.action==='stand'&&s.xingtianEffects.length===0;},null,{timeout:12000});
 for(const [index,id] of [[6,'XT'],[7,'FYA'],[8,'JG'],[9,'XL']]){
  await call('armorSelect',index,'story',1,1);await page.waitForFunction(id=>player.ruffle().callExternalInterface('armorState').p1?.id===id,id,{timeout:15000});await wait(500);
  await call('armorTrainingClear');await call('armorTrainingMonster','bull2',3,1);await fixture();await call('armorTestEnemyPosition',900);
  const canvas=await page.locator('ruffle-player').boundingBox();await page.mouse.click(canvas.x+canvas.width*.6,canvas.y+canvas.height*.7);await wait(180);
  await page.screenshot({path:path.join(out,id+'-idle.png')});
  const beforeX=(await state()).p1.x;await page.keyboard.down('d');await wait(160);await page.keyboard.up('d');check(id+' actual D input moves',(await state()).p1.x>beforeX);
  await fixture();let before=(await state()).p1.enemies[0].hp;await page.keyboard.press('j');await wait(900);
  check(id+' actual J input hits',(await state()).p1.enemies[0].hp<before);
  await fixture();before=(await state()).p1.enemies[0].hp;await page.keyboard.press('k');await wait(1000);
  check(id+' actual K input hits',(await state()).p1.enemies[0].hp<before);
  if(id!=='XL')for(const kind of ['p','k'])for(let combo=1;combo<=5;combo++){
   await fixture();const s0=await state(),hp=s0.p1.enemies[0].hp;
   const started=await call('armorTestAction','sk_'+kind+combo);check(id+' '+kind+combo+' starts',!!started?.melee);
   await page.waitForFunction(()=>{const s=player.ruffle().callExternalInterface('armorState');return s.p1?.melee?.contacts>0;},null,{timeout:3000});
   const hit=await state();if(combo===1)await page.screenshot({path:path.join(out,id+'-'+kind+'-contact.png')});
   await idle();const end=await state(),damage=hp-end.p1.enemies[0].hp;
   check(id+' '+kind+combo+' retains profile damage',damage===started.melee.damage,{damage,expected:started.melee.damage});report.melee.push({id,kind,combo,damage,frames:started.totalFrames});
  }
  for(let slot=0;slot<5;slot++){
   await fixture();if(slot===3)await call('armorTestEnemyPosition',900);const s0=await state(),hp=s0.p1.enemies[0].hp;
   check(id+' skill '+slot+' casts',await call('armorSkill',slot));
   await page.waitForFunction(()=>player.ruffle().callExternalInterface('armorState').xingtianEffects.length>0,null,{timeout:3000});
   if(slot===0){await call('armorSetPaused',true);const a=await state();await wait(180);const b=await state();check(id+' VFX obey pause',a.tick===b.tick&&a.xingtianEffects[0].age===b.xingtianEffects[0].age);await call('armorSetPaused',false);}
   const captureAge=slot===4?(id==='XL'?72:55):slot===3?8:slot===2?15:slot===0?12:14;
   await page.waitForFunction(age=>player.ruffle().callExternalInterface('armorState').xingtianEffects.some(e=>e.age>=age),captureAge,{timeout:8000});
   const active=await state();check(id+' skill '+slot+' pixel renderer active',active.xingtianEffects[0]?.visualStyle==='pixel-v2'&&active.xingtianEffects[0]?.pixelScale===2,active.xingtianEffects[0]);
   await page.screenshot({path:path.join(out,id+'-skill-'+slot+'.png')});await idle();
   const end=await state(),damage=hp-end.p1.enemies[0].hp,log=end.xingtianLog.filter(e=>e.role===id&&e.slot===slot).at(-1);
   if(slot!==3)check(id+' skill '+slot+' retains exact hit damage',damage===s0.p1.skillBar[slot].damage,{damage,expected:s0.p1.skillBar[slot].damage,log});
   else if(id==='XT'||id==='XL')check(id+' teleport still changes position',log.from!==log.to,log);
   check(id+' skill '+slot+' cleans up and returns to stand',end.p1.action==='stand'&&end.xingtianEffects.length===0&&end.p1.hitable);
   report.skills.push({id,slot,damage,log});console.log(id+' skill '+slot+' passed');
  }
  await fixture();await call('armorTestEnemyPosition',900);await page.keyboard.press('w');await wait(180);const jump=await state();check(id+' jump remains available',jump.p1.inAir||jump.p1.pz<0,jump.p1.action);await wait(1600);
  await call('armorSkill',4);await wait(220);await call('armorBack');await wait(100);check(id+' exiting during skill disposes effect',(await state()).xingtianEffects.length===0);
 }
 await call('armorSelect',6,'double',9,1);await wait(900);await call('armorTrainingClear');await call('armorTrainingMonster','bull2',3,1);await fixture();await call('armorTrainingRestore',2);
 check('co-op XT and enlarged XL both spawn',(await state()).p1.id==='XT'&&(await state()).p2.id==='XL');
 check('co-op skills cast simultaneously',await call('armorSkill',0,1)&&await call('armorSkill',0,2));await wait(350);check('both co-op pixel effects render',(await state()).xingtianEffects.length===2);await page.screenshot({path:path.join(out,'co-op.png')});
 await call('armorBack');check('co-op effects clean up',(await state()).xingtianEffects.length===0);
 check('no browser or AVM2 errors',report.errors.length===0,report.errors);report.passed=true;
})().catch(async e=>{report.passed=false;report.failure=String(e);process.exitCode=1;console.error(e);if(page)try{report.state=await page.evaluate(()=>player.ruffle().callExternalInterface('armorState'));await page.screenshot({path:path.join(out,'runtime-failure.png')});}catch{}}).finally(async()=>{fs.writeFileSync(path.join(out,'runtime-tests.json'),JSON.stringify(report,null,2)+'\n');console.log(JSON.stringify({passed:report.passed,checks:report.checks.length,skills:report.skills.length,melee:report.melee.length,errors:report.errors,failure:report.failure}));if(browser)await browser.close();});
