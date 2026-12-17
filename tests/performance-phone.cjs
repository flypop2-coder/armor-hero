// Uses only the game tab on the connected Android test phone; never closes its browser.
const fs=require('fs');
(async()=>{
 const tabs=await(await fetch('http://127.0.0.1:9223/json/list')).json();
 const tab=tabs.find(t=>t.type==='page'&&t.url.startsWith('http://127.0.0.1:61144/')&&t.url.includes('web/index.html'));
 if(!tab)throw Error('No local game test tab');
 const ws=new WebSocket(tab.webSocketDebuggerUrl),pending=new Map();let seq=0;
 await new Promise((resolve,reject)=>{ws.onopen=resolve;ws.onerror=reject});
 ws.onmessage=e=>{const r=JSON.parse(e.data);if(r.id&&pending.has(r.id)){const f=pending.get(r.id);pending.delete(r.id);r.error?f.reject(Error(r.error.message)):f.resolve(r.result)}};
 const send=(method,params={})=>new Promise((resolve,reject)=>{const id=++seq;pending.set(id,{resolve,reject});ws.send(JSON.stringify({id,method,params}))});
 const evaluate=async expression=>{const r=await send('Runtime.evaluate',{expression,returnByValue:true,awaitPromise:true,userGesture:true});if(r.exceptionDetails)throw Error(r.exceptionDetails.text);return r.result.value};
 const wait=ms=>new Promise(r=>setTimeout(r,ms));
 const reports=[];
 try{
 await send('Page.enable');await send('Performance.enable');await send('Network.enable');await send('Network.setBypassServiceWorker',{bypass:true});await send('Network.setCacheDisabled',{cacheDisabled:true});
 // Keep identical viewport/orientation while measuring the actual phone GPU.
 await send('Emulation.setDeviceMetricsOverride',{width:932,height:430,deviceScaleFactor:3,mobile:true});
 for(const revision of (process.env.PHONE_REVISIONS||'before,after').split(',')){
  const url='http://127.0.0.1:61144/'+(revision==='before'?'build/web-publish/':'')+'%E6%89%8B%E6%9C%BA%E7%89%88/web/index.html?test';
  await send('Page.navigate',{url});
  let ready=false;for(let n=0;n<120;n++){await wait(1000);ready=await evaluate('!!window.armorMobile?.ready');if(ready)break}if(!ready)throw Error('Phone load timed out');
  await evaluate(`armorMobile.call('armorSelect',5,'story',1,6);armorMobile.call('armorTrainingCooldown',true);armorMobile.handle.audio_context()?.resume();`);await wait(1200);await evaluate(`armorMobile.call('armorAutoCombat',1,true,'battle')`);
  await evaluate(`window.phoneFrames=[];window.phoneLast=0;window.phoneFrame=t=>{if(phoneLast)phoneFrames.push(t-phoneLast);phoneLast=t;requestAnimationFrame(phoneFrame)};requestAnimationFrame(phoneFrame);`);
  const records=[];
  const intervals=Number(process.env.PHONE_INTERVALS||12);
  for(let i=0;i<intervals;i++){
   await wait(10000);
   const sample=await evaluate(`(()=>{const a=phoneFrames.splice(0).sort((a,b)=>a-b);const s=armorMobile.call('armorState');return{tick:s.tick,frames:a.length,p95Ms:a[Math.floor(a.length*.95)],longFrames:a.filter(t=>t>50).length,hidden:document.hidden,viewport:[innerWidth,innerHeight],canvas:[armorMobile.env.primaryCanvas().width,armorMobile.env.primaryCanvas().height]}})()`);
   const metrics=(await send('Performance.getMetrics')).metrics;sample.metrics=Object.fromEntries(metrics.filter(m=>['JSHeapUsedSize','TaskDuration','ScriptDuration'].includes(m.name)).map(m=>[m.name,m.value]));sample.seconds=(i+1)*10;
   records.push(sample);console.log(revision,JSON.stringify(sample));
   await evaluate(`armorMobile.call('armorTrainingRestore')`);
   if((i+1)%3===0&&i+1<intervals){const stage=[6,20,24][Math.floor((i+1)/3)%3];await evaluate(`armorMobile.call('armorSelect',5,'story',1,${stage})`);await wait(500);await evaluate(`armorMobile.call('armorAutoCombat',1,true,'battle')`)}
  }
  const audit=await evaluate(`({runtime:armorMobile.call('armorRuntimeAudit'),scene:armorMobile.call('armorSceneAudit'),dark:armorMobile.call('armorCampaignState').visuals})`);
  reports.push({revision,records,audit});
  fs.writeFileSync('build/performance-qa/phone-'+revision+'.json',JSON.stringify(reports.at(-1),null,2));
 }
 await evaluate(`armorMobile.call('armorBack')`);
 }finally{await send('Emulation.clearDeviceMetricsOverride');ws.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
