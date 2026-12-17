const {chromium}=require(process.env.PLAYWRIGHT_MODULE);
const fs=require('fs');
(async()=>{
 const browser=await chromium.launch({headless:true,channel:'chrome'});
 const page=await browser.newPage({viewport:{width:844,height:390}});
 const errors=[];
 page.on('console',m=>{if(['error','warning'].includes(m.type())||m.text().startsWith('AS:'))console.log(m.type(),m.text().slice(0,1600));});
 page.on('pageerror',e=>{errors.push(e.stack);console.log('PAGEERROR',e.stack.slice(0,2000));});
 try {
  await page.goto('http://127.0.0.1:61144/手机版/web/?test');
  await page.waitForFunction(()=>window.armorMobile||document.getElementById('load-status').textContent.startsWith('加载失败'),null,{timeout:60000});
  if(!await page.evaluate(()=>!!window.armorMobile))throw Error(await page.locator('#load-status').innerText());
  console.log('BOOT',await page.evaluate(()=>armorMobile.call('armorState')?.version));
  await page.waitForTimeout(1500);
  await page.screenshot({path:'手机版/qa/lobby.png'});
  await page.evaluate(()=>armorMobile.call('armorSelect',5,'story',1,1));
  await page.waitForFunction(()=>armorMobile.call('armorState').p1?.id==='EM'&&armorMobile.call('armorMobileState').controls.length>10);
  await page.waitForTimeout(600);
  const state=await page.evaluate(()=>({state:armorMobile.call('armorState'),mobile:armorMobile.call('armorMobileState'),scene:armorMobile.call('armorSceneAudit'),renderer:armorMobile.handle.renderer_name()}));
  fs.writeFileSync('手机版/qa/boot.json',JSON.stringify({errors,...state},null,2));
  console.log('GAME',JSON.stringify({mobile:state.mobile,renderer:state.renderer}));
  await page.screenshot({path:'手机版/qa/battle.png'});
 } catch(e){console.error(e.stack);console.log('FAILSTATE',JSON.stringify(await page.evaluate(()=>window.armorMobile?{state:armorMobile.call('armorState'),mobile:armorMobile.call('armorMobileState'),errors:armorMobile.errors,available:[...armorMobile.available]}:null)).slice(0,8000));process.exitCode=1;}
 finally{await page.screenshot({path:'手机版/qa/boot.png'});await browser.close();}
})().catch(e=>{console.error(e);process.exit(1)});
