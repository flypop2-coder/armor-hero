/* Registration is scoped to the game directory, including when hosted under a prefix. */
(()=>{
 const worker=new URL('../game-cache-sw.js',document.currentScript.src);
 const localBase=new URL('./',worker);
 window.armorAssetUrl=path=>new URL(path,localBase).href;
 window.armorAssetCacheReady=(async()=>{
  if(!('serviceWorker' in navigator)||!window.isSecureContext)return false;
  try{
   const registration=await navigator.serviceWorker.register(worker,{scope:new URL('./',worker).pathname,updateViaCache:'none'});
   const pending=registration.installing||registration.waiting;
   if(pending&&pending.state!=='activated')await new Promise(resolve=>{
    const finish=()=>{pending.removeEventListener('statechange',changed);clearTimeout(timer);resolve();};
    const changed=()=>{if(pending.state==='activated'||pending.state==='redundant')finish();};
    const timer=setTimeout(finish,2000);pending.addEventListener('statechange',changed);changed();
   });
   await Promise.race([navigator.serviceWorker.ready,new Promise(resolve=>setTimeout(resolve,2000))]);
   if(!navigator.serviceWorker.controller)await new Promise(resolve=>{
    const finish=()=>{navigator.serviceWorker.removeEventListener('controllerchange',finish);clearTimeout(timer);resolve();};
    const timer=setTimeout(finish,1500);navigator.serviceWorker.addEventListener('controllerchange',finish);
   });
   return !!navigator.serviceWorker.controller;
  }catch{return false;}
 })();
})();
