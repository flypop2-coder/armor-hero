/* Local/mobile browser preview of the same Douyin adapter and game core. */
(() => {
 const handlers={},store=new Map();let first=true;const nativeFetch=window.fetch.bind(window);
 const deliver=(name,event)=>{for(const fn of handlers[name]||[])fn(event);};
 const on=name=>fn=>(handlers[name]||=[]).push(fn);
 const safeProbe=document.createElement('div');safeProbe.style.cssText='position:fixed;visibility:hidden;pointer-events:none;padding:env(safe-area-inset-top) env(safe-area-inset-right) env(safe-area-inset-bottom) env(safe-area-inset-left)';document.body.append(safeProbe);
 const systemInfo=()=>{const s=getComputedStyle(safeProbe);return{windowWidth:innerWidth,windowHeight:innerHeight,pixelRatio:devicePixelRatio,platform:navigator.platform,safeArea:{left:parseFloat(s.paddingLeft)||0,top:parseFloat(s.paddingTop)||0,right:innerWidth-(parseFloat(s.paddingRight)||0),bottom:innerHeight-(parseFloat(s.paddingBottom)||0)}};};
 const tt={
  getSystemInfoSync:systemInfo,
  createCanvas(){const c=document.createElement('canvas');if(first){first=false;document.getElementById('game').append(c);}return c;},createImage:()=>new Image(),
  getAudioContext:()=>new (window.AudioContext||window.webkitAudioContext)(),
  request({url,success,fail}){nativeFetch(url).then(async r=>success({data:await r.arrayBuffer(),statusCode:r.status,header:Object.fromEntries(r.headers)})).catch(fail);},
  getStorageSync:k=>{try{return localStorage.getItem(k);}catch{return store.get(k);}},setStorageSync(k,v){try{localStorage.setItem(k,v);}catch{store.set(k,v);}},removeStorageSync:k=>localStorage.removeItem(k),getStorageInfoSync:()=>({keys:Object.keys(localStorage)}),
  onTouchStart:on('start'),onTouchMove:on('move'),onTouchEnd:on('end'),onTouchCancel:on('cancel'),onWindowResize:on('resize'),onHide:on('hide'),onShow:on('show'),
  showLoading({title}){document.getElementById('load-status').textContent=title+'…';},hideLoading(){},
  showToast({title}){console.info(title);},showModal({content}){document.getElementById('loading').hidden=false;document.getElementById('load-status').textContent=content;}
 };
 const root=document.getElementById('game');
 // A plain touch surface keeps long presses off the canvas image itself.
 const surface=document.createElement('div');surface.id='touch-surface';surface.setAttribute('aria-label','游戏触控区域');root.append(surface);
 const prevent=e=>{if(e.cancelable)e.preventDefault();};
 for(const name of ['touchstart','touchmove','touchend'])root.addEventListener(name,prevent,{passive:false,capture:true});
 for(const name of ['contextmenu','selectstart','dragstart','gesturestart'])root.addEventListener(name,e=>{prevent(e);e.stopPropagation();},{capture:true,passive:false});
 const pointers=new Map();
 const touch=e=>({identifier:e.pointerId,clientX:e.clientX,clientY:e.clientY});
 root.addEventListener('pointerdown',e=>{e.preventDefault();pointers.set(e.pointerId,touch(e));root.setPointerCapture(e.pointerId);deliver('start',{changedTouches:[touch(e)]});});
 root.addEventListener('pointermove',e=>{if(e.buttons||e.pointerType==='touch'){e.preventDefault();deliver('move',{changedTouches:[touch(e)]});}});
 root.addEventListener('pointerup',e=>{e.preventDefault();pointers.delete(e.pointerId);deliver('end',{changedTouches:[touch(e)]});});
 root.addEventListener('pointercancel',e=>{pointers.delete(e.pointerId);deliver('cancel',{changedTouches:[touch(e)]});});
 root.addEventListener('lostpointercapture',e=>{const t=pointers.get(e.pointerId);if(t){pointers.delete(e.pointerId);deliver('cancel',{changedTouches:[t]});}});
 window.addEventListener('resize',()=>deliver('resize',{}));
 window.addEventListener('blur',()=>deliver('hide',{}));window.addEventListener('focus',()=>deliver('show',{}));
 document.addEventListener('visibilitychange',()=>deliver(document.hidden?'hide':'show',{}));
 const host={...window,performance,console,TextEncoder,TextDecoder,URL,
  setTimeout:setTimeout.bind(window),clearTimeout:clearTimeout.bind(window),setInterval:setInterval.bind(window),clearInterval:clearInterval.bind(window),
  requestAnimationFrame:requestAnimationFrame.bind(window),cancelAnimationFrame:cancelAnimationFrame.bind(window),
  TTWebAssembly:{Module:WebAssembly.Module,Instance:WebAssembly.Instance,Memory:WebAssembly.Memory,Table:WebAssembly.Table,Global:WebAssembly.Global,
   instantiate:async(path,imports)=>{
    if(typeof path!=='string')return WebAssembly.instantiate(path,imports);
    const response=await nativeFetch(path);if(!response.ok)throw Error('引擎下载失败：'+response.status);
    if(WebAssembly.instantiateStreaming&&response.headers.get('content-type')?.split(';')[0].trim()==='application/wasm')return WebAssembly.instantiateStreaming(response,imports);
    return WebAssembly.instantiate(await response.arrayBuffer(),imports);
   }}
 };
 window.browserTT=tt;window.browserHost=host;window.deliverMobileTouch=deliver;
})();
