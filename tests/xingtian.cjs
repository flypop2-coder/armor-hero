/* Native Ruffle integration checks: real damage, pause, costs, input and cleanup. */
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const root=path.resolve(__dirname,'..'),out=path.join(root,'build/xingtian-qa');
const report={checks:[],skills:[],errors:[]};
let browser;
(async()=>{
 browser=await chromium.launch({headless:true,channel:'chrome',args:['--autoplay-policy=no-user-gesture-required']});
 const page=await browser.newPage({viewport:{width:960,height:720}});
 page.on('pageerror',e=>report.errors.push(String(e)));
 page.on('console',m=>{if(m.type()==='error'&&!m.text().includes('404'))report.errors.push(m.text())});
 await page.goto(process.env.GAME_URL||'http://127.0.0.1:8873/?test');
 if(await page.locator("#campaign-intro").isVisible())await page.mouse.click(8,8);
 await page.waitForFunction(()=>window.player?.armorState,{timeout:60000});
 const call=(name,...args)=>page.evaluate(([n,a])=>player.ruffle().callExternalInterface(n,...a),[name,args]);
 const state=()=>call('armorState');
 const wait=ms=>page.waitForTimeout(ms);
 const check=(ok,name,details)=>{report.checks.push({name,passed:!!ok,details});if(!ok)console.log('FAIL',name,JSON.stringify(details));};
 await call('armorTrainingCooldown',false);
 await call('armorMenu','story');await wait(1800);
 const lobby=await call('armorLobbyState');check(lobby.active&&lobby.buttons.length===10,'ten selectable roles',lobby.buttons.map(b=>b.id));
 await page.screenshot({path:path.join(out,'selector.png')});
 for(const [index,id] of [[6,'XT'],[7,'FYA'],[8,'JG'],[9,'XL']]){
  await call('armorSelect',index,'story',1);await wait(1500);await page.mouse.click(800,520);
  let s=await state();check(s.p1?.id===id&&s.p1.skillBar.length===5,`${id}: native spawn and five skills`,s.p1?.id);
  await call('armorTestSetup');await call('armorTestEnemyPosition',1000);await wait(80);
  await page.screenshot({path:path.join(out,`${id}-idle.png`)});
  let x=(await state()).p1.x;
  await page.keyboard.down('d');await wait(220);await page.keyboard.up('d');await wait(150);
  s=await state();check(s.p1.x>x,`${id}: keyboard movement`,{from:x,to:s.p1.x});
  await call('armorTestPosition',200);await call('armorTestEnemyPosition',315);
  const beforeM=(await state()).p1.enemies.reduce((n,e)=>n+e.hp,0);
  await page.keyboard.press('j');await wait(900);s=await state();
  check(s.p1.enemies.reduce((n,e)=>n+e.hp,0)<beforeM,`${id}: J deals damage`);
  await page.keyboard.press('k');await wait(1000);s=await state();check(s.p1.action==='stand',`${id}: K returns to neutral`,s.p1.action);
  await page.keyboard.press('w');await wait(220);s=await state();check(s.p1.inAir||s.p1.pz<0,`${id}: jump`,{action:s.p1.action,z:s.p1.pz});await wait(1800);
  for(let slot=0;slot<5;slot++){
   await call('armorTestSetup');await call('armorTestPosition',200);await call('armorTestEnemyPosition',325);await wait(100);
   let before=await state(),hp=before.p1.enemies.reduce((n,e)=>n+e.hp,0);
   const ok=await call('armorSkill',slot);
   check(ok,`${id}: cast ${slot}`);
   await wait(slot===4?400:250);
   let active=await state();
   check(active.p1.energy<900,`${id}: skill ${slot} spends energy`,active.p1.energy);
   if(slot===0){
    await call('armorSetPaused',true);const paused=await state();await wait(200);let after=await state();
    check(paused.tick===after.tick&&paused.xingtianEffects[0]?.age===after.xingtianEffects[0]?.age,`${id}: pause freezes skill`);
    check(!(await call('armorSkill',1)),`${id}: cannot cast while paused`);await call('armorSetPaused',false);
   }
   await page.screenshot({path:path.join(out,`${id}-skill-${slot}.png`)});
   await wait(slot===4?4900:slot===3&&id==='JG'?2800:2200);
   let after=await state();const damage=hp-after.p1.enemies.reduce((n,e)=>n+e.hp,0);
   const log=after.xingtianLog.filter(e=>e.role===id&&e.slot===slot).at(-1);
   report.skills.push({id,slot,damage,log,action:after.p1.action,energy:after.p1.energy});
   if(slot!==3)check(damage===before.p1.skillBar[slot].damage,`${id}: skill ${slot} hits enemy`,{damage,log});
   if(slot===4&&id!=='XL')check(log?.phases.length===3,`${id}: three original sealing phases`,log?.phases);
   if(slot===3&&(id==='XT'||id==='XL'))check(log&&log.from!==log.to,`${id}: legal spatial movement`,log);
   check(after.xingtianEffects.length===0,`${id}: skill ${slot} disposes hitboxes`,after.xingtianEffects);
   check(after.p1.action==='stand',`${id}: skill ${slot} completes`,after.p1.action);
  }
  await call('armorTestSetup');await call('armorTestEnergy',0);check(!(await call('armorSkill',4)),`${id}: insufficient energy blocks finisher`);
  await call('armorTestSetup');await call('armorTestEnemyPosition',1000);
  const a=await state();await call('armorSkill',0);check(!(await call('armorSkill',0)),`${id}: repeated cast blocked`);
  await call('armorBack');await wait(300);s=await state();check(s.xingtianEffects.length===0,`${id}: scene exit cleans effects`);
 }
 // Damage reduction, including real damage during the defensive skill.
 await call('armorSelect',8,'story',1);await wait(1300);await call('armorTestSetup');await call('armorTestEnemyPosition',1000);await call('armorSkill',3);await wait(100);
 let s=await state(),hp=s.p1.hp;await call('armorTestDamage',100);await wait(100);s=await state();
 check(hp-s.p1.hp===25,'Kongo guard reduces incoming 100 damage to 25',{hp,remaining:s.p1.hp});
 // Two new armors together, including the second player's mapped skill keys.
 await call('armorSelect',6,'double',9);await wait(1600);await page.mouse.click(800,520);await call('armorTrainingCooldown',true);
 s=await state();check(s.p1?.id==='XT'&&s.p2?.id==='XL','two new armors in co-op');
 await page.keyboard.press('4');await wait(200);s=await state();check(s.p2.action==='canon_0','second player 4 uses Shura weapon',s.p2.action);
 await wait(2200);await call('armorTestNextStage');await wait(2000);s=await state();
 check(s.stage!=='blade1'&&s.p1?.id==='XT'&&s.p2?.id==='XL','co-op survives level change',{stage:s.stage,p1:s.p1?.id,p2:s.p2?.id});
 await page.screenshot({path:path.join(out,'co-op.png')});
 await call('armorTrainingCooldown',false);
 // Original role factory and Emperor special features still work.
 await call('armorSelect',2,'double',5);await wait(1500);s=await state();check(s.p1?.id==='DT'&&s.p2?.id==='EM','original roles still spawn');
 await call('armorTestEnemyPosition',1000);await page.screenshot({path:path.join(out,'original-roles.png')});
 const audio=await call('armorAudioState');check(audio.errors.length===0,'no audio errors',audio.errors);
 check(report.errors.length===0,'no browser/Ruffle errors',report.errors);
 report.passed=report.checks.every(x=>x.passed);
 fs.writeFileSync(path.join(out,'runtime-tests.json'),JSON.stringify(report,null,2));
 console.log(JSON.stringify({passed:report.passed,checks:report.checks.length,failed:report.checks.filter(x=>!x.passed),skills:report.skills.length,errors:report.errors},null,2));
 await browser.close();if(!report.passed)process.exitCode=1;
})().catch(async e=>{console.error(e);report.fatal=String(e);fs.writeFileSync(path.join(out,'runtime-tests.json'),JSON.stringify(report,null,2));if(browser)await browser.close();process.exitCode=1;});
