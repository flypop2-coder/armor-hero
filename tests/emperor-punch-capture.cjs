const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
(async()=>{
 const b=await chromium.launch({headless:true,channel:'chrome'});
 const p=await b.newPage({viewport:{width:960,height:720}});
 const out=path.resolve('build/emperor-punch-qa',process.env.CAPTURE_NAME||'before-runtime');fs.mkdirSync(out,{recursive:true});
 const c=(name,...args)=>p.evaluate(([name,args])=>player.ruffle().callExternalInterface(name,...args),[name,args]);
 try{
  await p.goto(process.env.GAME_URL||'http://127.0.0.1:61144/?test');
  if(await p.locator('#campaign-intro').isVisible())await p.mouse.click(8,8);
  await p.waitForFunction(()=>window.player?.armorState,null,{timeout:60000});
  await c('armorSelect',5,'pk',0);await p.waitForTimeout(600);
  await c('armorTestPosition',180);await c('armorTestPosition',570,370,2);
  await c('armorTestAction','sk_p1');
  const frames=[];
  for(const f of [2,3,4,5,6,7,8,9,10]){
   await p.evaluate(target=>new Promise((resolve,reject)=>{
    const started=performance.now();const sample=()=>{
     const s=player.ruffle().callExternalInterface('armorState');
     if(s.p1.action==='sk_p1'&&s.p1.frame>=target){player.ruffle().suspend();resolve(s.p1);return;}
     if(performance.now()-started>3000){reject(new Error('Missed frame '+target));return;}
     requestAnimationFrame(sample);
    };player.ruffle().resume();sample();
   }),f);
   await p.waitForTimeout(60);
   await p.locator('ruffle-player').evaluate(el=>el.shadowRoot?.querySelector('#play-button')?.style.setProperty('display','none','important'));
   const s=await c('armorState');frames.push({requested:f,frame:s.p1.frame,x:s.p1.x,melee:s.p1.melee});
   await p.screenshot({path:path.join(out,String(f)+'.png'),clip:{x:140,y:260,width:340,height:345}});
  }
  fs.writeFileSync(path.join(out,'frames.json'),JSON.stringify(frames,null,2));console.log(frames.map(x=>({frame:x.frame,x:x.x})));
 }finally{await b.close();}
})().catch(e=>{console.error(e);process.exitCode=1});
