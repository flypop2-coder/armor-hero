// Repeatable real-game soak: same scenes, skills and viewport before/after.
const {chromium}=require(process.env.PLAYWRIGHT_MODULE || 'playwright');
const fs=require('fs');
const out=process.env.PERF_OUT||'build/performance-qa/before';
const duration=Number(process.env.PERF_SECONDS||120);
fs.mkdirSync(out,{recursive:true});
(async()=>{
 const browser=await chromium.launch({channel:'chrome',headless:true});
 try{for(const platform of (process.env.PERF_PLATFORM||'desktop,mobile').split(',')){
  const context=await browser.newContext({viewport:platform==='mobile'?{width:844,height:390}:{width:1280,height:800},deviceScaleFactor:2,serviceWorkers:'block'});
  const p=await context.newPage(),errors=[];p.on('pageerror',e=>errors.push(e.message));
  await p.addInitScript(()=>{
   const samples=[],gl={created:0,deleted:0,readbacks:0,readbackMs:0,uploads:0};let last=0;
   function frame(t){if(last)samples.push(t-last);last=t;requestAnimationFrame(frame)}requestAnimationFrame(frame);
   for(const [key,fn] of [['createTexture',()=>gl.created++],['deleteTexture',()=>gl.deleted++],['texImage2D',()=>gl.uploads++]]){
    const original=WebGL2RenderingContext.prototype[key];WebGL2RenderingContext.prototype[key]=function(...args){fn();return original.apply(this,args)};
   }
   const read=WebGL2RenderingContext.prototype.readPixels;WebGL2RenderingContext.prototype.readPixels=function(...args){const t=performance.now();try{return read.apply(this,args)}finally{gl.readbacks++;gl.readbackMs+=performance.now()-t}};
   window.perfSample=()=>{const a=samples.splice(0).sort((a,b)=>a-b);return{frames:a.length,medianMs:a[Math.floor(a.length*.5)],p95Ms:a[Math.floor(a.length*.95)],longFrames:a.filter(t=>t>50).length,gl:{...gl}}};
  });
  const call=(name,...args)=>p.evaluate(({name,args,platform})=>platform==='mobile'?armorMobile.call(name,...args):player.ruffle().callExternalInterface(name,...args),{name,args,platform});
  const url=platform==='mobile'?'手机版/web/index.html':'desktop.html';
  await p.goto('http://127.0.0.1:61144/'+url+'?test');
  await p.waitForFunction(platform=>platform==='mobile'?window.armorMobile?.ready:window.player?.armorState,platform,{timeout:120000});
  if(platform==='desktop'&&await p.locator('#campaign-intro[open]').count())await p.locator('#campaign-intro-close').click();
  await call('armorSelect',5,'story',1,6);await p.waitForTimeout(1500);
  await call('armorTrainingCooldown',true);await call('armorAutoCombat',1,true,'battle');
  const cdp=await context.newCDPSession(p);await cdp.send('Performance.enable');
  const records=[];let begin=Date.now(),next=begin+10000,scene=0;
  await p.evaluate(()=>perfSample());
  while(Date.now()-begin<duration*1000){
   await p.waitForTimeout(1000);
   if(Date.now()>=next){
    const state=await call('armorState');
    const metric=(await cdp.send('Performance.getMetrics')).metrics;
    const sample={seconds:Math.round((Date.now()-begin)/1000),tick:state.tick,stage:state.stage,action:state.p1?.action,effects:state.effects.length,pulses:state.pulses.length,...await p.evaluate(()=>perfSample()),metrics:Object.fromEntries(metric.filter(m=>['JSHeapUsedSize','Nodes','TaskDuration','ScriptDuration'].includes(m.name)).map(m=>[m.name,m.value]))};
    records.push(sample);console.log(platform,JSON.stringify(sample));next+=10000;
    await call('armorTrainingRestore');
    if(records.length%3===0&&Date.now()-begin+1000<duration*1000){scene++;await call('armorSelect',5,'story',1,[6,20,24][scene%3]);await p.waitForTimeout(500);await call('armorAutoCombat',1,true,'battle');}
   }
  }
  await p.screenshot({path:out+'/'+platform+'.png'});
  const audit=await call('armorRuntimeAudit');
  fs.writeFileSync(out+'/'+platform+'.json',JSON.stringify({platform,seconds:duration,records,audit,errors},null,2));
  await context.close();
 }}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exit(1)});
