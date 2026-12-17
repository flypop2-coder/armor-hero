const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const dir=path.resolve(__dirname,'../build/startup-walk-qa');
const report={checks:[],errors:[],walks:[]};let browser;
(async()=>{
 browser=await chromium.launch({headless:true,channel:'chrome',args:['--autoplay-policy=no-user-gesture-required']});
 const p=await browser.newPage({viewport:{width:960,height:720}});
 p.on('pageerror',e=>report.errors.push(String(e)));
 p.on('console',m=>{if(m.type()==='error'&&!m.text().includes('404'))report.errors.push(m.text())});
 await p.addInitScript(()=>{window.bootPages=[];window.bootTimer=setInterval(()=>{
  if(window.player?.armorState){let s=player.ruffle().callExternalInterface('armorState');if(!bootPages.length||bootPages.at(-1).page!==s.page)bootPages.push({time:performance.now(),page:s.page});}
 },16);});
 await p.goto(process.env.GAME_URL||'http://127.0.0.1:61144/?test');
 if(await p.locator("#campaign-intro").isVisible())await p.mouse.click(8,8);
 await p.waitForFunction(()=>window.player?.armorState,{timeout:60000});
 const call=(n,...a)=>p.evaluate(([n,a])=>player.ruffle().callExternalInterface(n,...a),[n,a]);
 const wait=t=>p.waitForTimeout(t),state=()=>call('armorState');
 const check=(name,ok,detail)=>{report.checks.push({name,passed:!!ok,detail});if(!ok)console.log('FAIL',name,detail)};
 let s=await state();check('startup directly shows main menu',s.page==='[object MainMenuPage]',s.page);
 await wait(400);report.bootPages=await p.evaluate(()=>{clearInterval(bootTimer);return bootPages});
 check('no startup cutscene observed',report.bootPages.every(x=>x.page!=='[object StartMoviePage]'),report.bootPages);
 await p.screenshot({path:path.join(dir,'main-menu.png')});
 for(const mode of ['story','double','pk']){
  const started=Date.now();await call('armorMenu',mode);const l=await call('armorLobbyState');s=await state();
  check(mode+': roster is ready in the same call',l.active&&l.buttons.length===10&&s.page==='[object FastArmorSelectPage]',{ms:Date.now()-started,page:s.page});
  if(mode==='story')await p.screenshot({path:path.join(dir,'instant-selector.png')});
  await p.mouse.click(140,602); // Emperor, first card in second row.
  if(mode!=='story'){
   let second=await call('armorLobbyState');check(mode+': second player phase',second.phase===2&&second.firstChoice===5,second.firstChoice);
   await p.mouse.click(330,602); // Xingtian.
  }
  await wait(1300);s=await state();check(mode+': selected actors enter game',s.p1?.id==='EM'&&(mode==='story'||s.p2?.id==='XT'),{p1:s.p1?.id,p2:s.p2?.id});
  if(mode==='story'){
   await call('armorTestEnemyPosition',1000);await p.mouse.click(800,520);
   for(const key of ['d','a']){
    await call('armorTestPosition',300);let x=(await state()).p1.x;
    await p.keyboard.down(key);await wait(140);let active=await state();
    check(key+': Emperor walks',active.p1.action==='walk_f'||active.p1.action==='walk_b',active.p1.action);
    let samples=[];
    for(let i=0;i<10;i++){let t=await state();samples.push({frame:t.p1.frame,x:t.p1.x,action:t.p1.action});await wait(32);}
    await call('armorSetPaused',true);let paused=await state();await wait(150);let still=await state();
    check(key+': pause stops walk and motion',paused.p1.frame===still.p1.frame&&paused.p1.x===still.p1.x);
    await call('armorSetPaused',false);await p.keyboard.up(key);await wait(150);
    let end=await state();check(key+': move direction and release',key==='d'?end.p1.x>x:end.p1.x<x,{from:x,to:end.p1.x});
    check(key+': returns to stand',end.p1.action==='stand',end.p1.action);report.walks.push({key,samples});
   }
   await call('armorTestSetup');await call('armorTestPosition',200);await call('armorTestEnemyPosition',290);
   await p.keyboard.press('j');await wait(120);s=await state();check('Emperor punch still works',s.p1.action.indexOf('sk_p')===0,s.p1.action);
   await wait(600);await call('armorTestEnergy',900);check('Emperor skill still casts',await call('armorSkill',0));
   await wait(1300);await call('armorTestNextStage');await wait(1600);s=await state();
   check('level change retains Emperor',s.p1?.id==='EM'&&s.stage!=='blade1',s.stage);
  }
  await call('armorBack');await wait(450);check(mode+': back to menu',(await state()).page==='[object MainMenuPage]');
 }
 check('no runtime errors',report.errors.length===0,report.errors);
 report.passed=report.checks.every(x=>x.passed);fs.writeFileSync(path.join(dir,'runtime-tests.json'),JSON.stringify(report,null,2));
 console.log(JSON.stringify({passed:report.passed,checks:report.checks.length,failed:report.checks.filter(x=>!x.passed)},null,2));
 await browser.close();if(!report.passed)process.exitCode=1;
})().catch(async e=>{console.error(e);if(browser)await browser.close();process.exitCode=1});
