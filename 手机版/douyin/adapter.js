/* Small browser surface for the bundled Ruffle core. No web-view or DOM runtime. */
'use strict';
const {createNativePresenter}=require('./native-present');
function install(tt, host) {
  const info = tt.getSystemInfoSync();
  const size = {width: info.windowWidth || info.screenWidth, height: info.windowHeight || info.screenHeight};
  // Native readback uses logical resolution to bound GPU transfer cost.
  const pixelRatio = host.nativeMiniGame ? 1 : Math.min(info.pixelRatio || 1, 1.25, 1280 / Math.max(size.width, size.height));
  const timers = host;
  const define = (object, key, value) => Object.defineProperty(object, key, {value, configurable:true, writable:true});
  class Events {
    constructor() { this.listeners = {}; }
    addEventListener(type, fn) { (this.listeners[type] ||= new Set()).add(fn); }
    removeEventListener(type, fn) { this.listeners[type]?.delete(fn); }
    dispatchEvent(event) {
      event.target ||= this; event.currentTarget = this;
      event.preventDefault ||= function(){ this.defaultPrevented = true; };
      event.stopPropagation ||= function(){ this.stopped = true; };
      event.stopImmediatePropagation ||= function(){ this.stopped = this.immediate = true; };
      for (const fn of [...(this.listeners[event.type] || [])]) { fn.call(this,event); if(event.immediate)break; }
      if(event.bubbles && !event.stopped && this.parentNode)this.parentNode.dispatchEvent(event);
      return !event.defaultPrevented;
    }
  }
  const style = () => ({setProperty(k,v){this[k]=v;},removeProperty(k){delete this[k];}});
  class Element extends Events {
    constructor(tag='div') {
      super();this.tagName=tag.toUpperCase();this.nodeName=this.tagName;this.nodeType=1;
      this.style=style();this.children=[];this.childNodes=this.children;this.attributes={};this.isConnected=true;
      this.classList={add(){},remove(){},contains(){return false;},toggle(){}};
    }
    appendChild(child){child.remove?.();this.children.push(child);child.parentNode=child.parentElement=this;return child;}
    removeChild(child){this.children=this.children.filter(x=>x!==child);this.childNodes=this.children;child.parentNode=child.parentElement=null;return child;}
    remove(){this.parentNode?.removeChild(this);}
    setAttribute(k,v){this.attributes[k]=String(v);}
    getAttribute(k){return this.attributes[k]??null;}
    removeAttribute(k){delete this.attributes[k];}
    contains(child){return child===this||this.children.some(x=>x===child||x.contains?.(child));}
    focus(){document.activeElement=this;this.dispatchEvent({type:'focusin',bubbles:true});}
    blur(){document.activeElement=null;this.dispatchEvent({type:'focusout',bubbles:true});}
    querySelector(q){return this.querySelectorAll(q)[0]||null;}
    querySelectorAll(q){return this.children.flatMap(c=>[...(q==='canvas'&&c.__canvas?[c]:q==='#'+c.id?[c]:[]),...(c.querySelectorAll?.(q)||[])]);}
    getBoundingClientRect(){return {x:0,y:0,left:0,top:0,right:size.width,bottom:size.height,width:size.width,height:size.height};}
    get clientWidth(){return size.width;}
    get clientHeight(){return size.height;}
    get offsetWidth(){return size.width;}
    get offsetHeight(){return size.height;}
    getRootNode(){return document;}
    get ownerDocument(){return document;}
    setPointerCapture(){}
    releasePointerCapture(){}
  }
  let primary=null, presenter=null;
  let displayCanvas=null, displayContext=null;
  if(host.nativeMiniGame) {
    displayCanvas=tt.createCanvas();
    displayCanvas.width=Math.round(size.width*pixelRatio);
    displayCanvas.height=Math.round(size.height*pixelRatio);
    displayContext=displayCanvas.getContext('2d');
  }
  function canvas() {
    const c=tt.createCanvas(); const events=new Events();
    for(const key of ['addEventListener','removeEventListener','dispatchEvent'])define(c,key,events[key].bind(c));
    define(c,'listeners',events.listeners);define(c,'__canvas',true);define(c,'nodeType',1);
    define(c,'tagName','CANVAS');define(c,'style',style());define(c,'attributes',{});
    define(c,'parentNode',null);define(c,'parentElement',null);
    for(const key of ['setAttribute','getAttribute','removeAttribute','focus','blur','getRootNode','setPointerCapture','releasePointerCapture','remove'])define(c,key,Element.prototype[key]);
    Object.defineProperty(c,'ownerDocument',{get:()=>document,configurable:true});
    Object.defineProperty(c,'clientWidth',{get:()=>c===primary?size.width:c.width,configurable:true});
    Object.defineProperty(c,'clientHeight',{get:()=>c===primary?size.height:c.height,configurable:true});
    define(c,'getBoundingClientRect',()=>({x:0,y:0,left:0,top:0,right:c.clientWidth,bottom:c.clientHeight,width:c.clientWidth,height:c.clientHeight}));
    const get=c.getContext.bind(c);
    define(c,'getContext',(type,options)=>{
      const context=get(type,options);
      if(context){try{define(context,'__contextKind',type);}catch{}}
      if(context && host.nativeMiniGame && c===primary && type==='webgl2' && !presenter) {
        presenter=createNativePresenter(context,c,displayCanvas,displayContext);
      }
      if(context&&type==='2d'&&!context.__armorMetrics){
        const measure=context.measureText.bind(context);context.__armorMetrics=true;
        context.measureText=text=>{const m=measure(text),px=parseFloat(context.font.match(/[\d.]+px/)?.[0])||16;return {width:m.width,actualBoundingBoxLeft:m.actualBoundingBoxLeft??0,actualBoundingBoxRight:m.actualBoundingBoxRight??m.width,actualBoundingBoxAscent:m.actualBoundingBoxAscent??px*.8,actualBoundingBoxDescent:m.actualBoundingBoxDescent??px*.2,fontBoundingBoxAscent:m.fontBoundingBoxAscent??px*.9,fontBoundingBoxDescent:m.fontBoundingBoxDescent??px*.25};};
      }
      return context;
    });
    if(!primary){primary=c;c.width=Math.round(size.width*pixelRatio);c.height=Math.round(size.height*pixelRatio);}
    return c;
  }
  const window=new Events();
  function requestFrame(callback) {
    return timers.requestAnimationFrame(time => {
      callback(time);
      presenter?.present();
    });
  }
  const document=new Element('document'); document.nodeType=9;document.parentNode=window;
  document.documentElement=new Element('html');document.body=new Element('body');
  document.documentElement.parentNode=document;document.body.parentNode=document.documentElement;
  document.head=new Element('head');document.readyState='complete';document.hidden=false;document.visibilityState='visible';
  document.title='铠甲勇士';document.URL='https://armor.local/game.swf';document.baseURI=document.URL;
  document.createElement=(tag)=>tag==='canvas'?canvas():tag==='img'?tt.createImage():new Element(tag);
  document.createElementNS=(_,tag)=>document.createElement(tag);
  document.createTextNode=text=>({nodeType:3,textContent:text});
  document.hasFocus=()=>true;
  document.fonts={ready:Promise.resolve(),check:()=>true,add(){},load:()=>Promise.resolve([])};
  const location={href:document.URL,origin:'https://armor.local',protocol:'https:',host:'armor.local',hostname:'armor.local',pathname:'/game.swf',search:'',hash:''};
  const localStorage={
    getItem(k){try{const v=tt.getStorageSync('armor:'+k);return v===''||v==null?null:String(v);}catch{return null;}},
    setItem(k,v){tt.setStorageSync('armor:'+k,String(v));},removeItem(k){tt.removeStorageSync('armor:'+k);},
    key(i){return (tt.getStorageInfoSync?.().keys||[]).filter(k=>k.startsWith('armor:'))[i]?.slice(6)||null;},
    get length(){return (tt.getStorageInfoSync?.().keys||[]).filter(k=>k.startsWith('armor:')).length;}
  };
  const nativePerformance = host.performance;
  const performance = {
    now: typeof nativePerformance?.now === 'function' ? nativePerformance.now.bind(nativePerformance) : Date.now,
    mark: typeof nativePerformance?.mark === 'function' ? nativePerformance.mark.bind(nativePerformance) : () => {},
    measure: typeof nativePerformance?.measure === 'function' ? nativePerformance.measure.bind(nativePerformance) : () => {}
  };
  function AudioContext() {
    const a=tt.getAudioContext ? tt.getAudioContext() : tt.createWebAudioContext();
    if(!a)throw Error('当前抖音版本未提供 WebAudio，请更新抖音');
    a.addEventListener ||= ()=>{}; a.removeEventListener ||= ()=>{};
    // Stereo is optional in this game; a centered gain preserves the PCM mix.
    a.createStereoPanner ||= ()=>{const n=a.createGain();n.pan={value:0,setValueAtTime(){}};return n;};
    return a;
  }
  class Response {
    constructor(data,url='',status=200,headers={}){this.data=data;this.url=url;this.status=status;this.ok=status>=200&&status<300;this.type='basic';this.statusText=String(status);this.headers={get:k=>headers[k]||headers[k.toLowerCase()]||null};}
    async arrayBuffer(){return this.data instanceof ArrayBuffer?this.data:this.data.buffer.slice(this.data.byteOffset,this.data.byteOffset+this.data.byteLength);}
    async text(){return new TextDecoder().decode(await this.arrayBuffer());}
  }
  function fetch(url){return new Promise((resolve,reject)=>{
    tt.request({url:String(url),responseType:'arraybuffer',success:r=>resolve(new Response(r.data,String(url),r.statusCode,r.header)),fail:reject});
  });}
  function readGameAsset(url) {
    if (typeof tt.downloadFile !== 'function' || typeof tt.getFileSystemManager !== 'function') {
      return fetch(url).then(response => {
        if (!response.ok) throw Error('HTTP ' + response.status);
        return response.arrayBuffer();
      });
    }
    return new Promise((resolve, reject) => {
      tt.downloadFile({
        url,
        timeout: 55000,
        fail: reject,
        success({statusCode, tempFilePath}) {
          if (statusCode !== 200 || !tempFilePath) {
            reject(Error('HTTP ' + statusCode));
            return;
          }
          tt.getFileSystemManager().readFile({
            filePath: tempFilePath,
            success({data}) { resolve(data); },
            fail: reject
          });
        }
      });
    });
  }
  class TextEncoder {
    encode(text=''){const bytes=[];for(const c of String(text)){let p=c.codePointAt(0);if(p>=0xd800&&p<=0xdfff)p=0xfffd;if(p<128)bytes.push(p);else if(p<2048)bytes.push(192|p>>6,128|p&63);else if(p<65536)bytes.push(224|p>>12,128|p>>6&63,128|p&63);else bytes.push(240|p>>18,128|p>>12&63,128|p>>6&63,128|p&63);}return new Uint8Array(bytes);}
    encodeInto(text,dest){let read=0,written=0;for(const c of text){const b=this.encode(c);if(written+b.length>dest.length)break;dest.set(b,written);written+=b.length;read+=c.length;}return {read,written};}
  }
  class TextDecoder {
    decode(bytes=new Uint8Array()){bytes=new Uint8Array(bytes.buffer||bytes,bytes.byteOffset||0,bytes.byteLength);let out='';for(let i=0;i<bytes.length;){let c=bytes[i++];if(c<128){}else if(c<224)c=(c&31)<<6|bytes[i++]&63;else if(c<240)c=(c&15)<<12|(bytes[i++]&63)<<6|bytes[i++]&63;else c=(c&7)<<18|(bytes[i++]&63)<<12|(bytes[i++]&63)<<6|bytes[i++]&63;out+=String.fromCodePoint(c);}return out;}
  }
  const types={};
  const type=(name,test)=>{const C=class {};Object.defineProperty(C,Symbol.hasInstance,{value:test});types[name]=C;};
  type('Window',x=>x===window);type('HTMLDocument',x=>x===document);
  type('Node',x=>!!x?.nodeType);type('HTMLElement',x=>x instanceof Element||!!x?.__canvas);
  type('HTMLCanvasElement',x=>!!x?.__canvas);type('CanvasRenderingContext2D',x=>x?.__contextKind==='2d');
  type('OffscreenCanvasRenderingContext2D',x=>x?.__contextKind==='2d');
  type('WebGLRenderingContext',x=>x?.__contextKind==='webgl'||x?.__contextKind==='experimental-webgl');
  type('WebGL2RenderingContext',x=>x?.__contextKind==='webgl2');
  for(const [name,tag] of Object.entries({HTMLInputElement:'INPUT',HTMLTextAreaElement:'TEXTAREA',HTMLButtonElement:'BUTTON',HTMLAnchorElement:'A',HTMLFormElement:'FORM'}))type(name,x=>x?.tagName===tag);
  for(const name of ['ShadowRoot','Gamepad','GamepadButton'])type(name,()=>false);
  class ResizeObserver {constructor(fn){this.fn=fn;this.active=false;observers.add(this);}observe(target){this.target=target;this.active=true;this.fire();}unobserve(){this.active=false;}disconnect(){this.active=false;observers.delete(this);}fire(){if(this.active)this.fn([{target:this.target,contentRect:this.target.getBoundingClientRect(),devicePixelContentBoxSize:[{inlineSize:size.width*pixelRatio,blockSize:size.height*pixelRatio}]}]);}}
  const observers=new Set();
  Object.assign(window,{window,self:window,document,location,localStorage,sessionStorage:localStorage,devicePixelRatio:pixelRatio,
    navigator:{userAgent:'DouyinMiniGame',language:'zh-CN',languages:['zh-CN'],platform:info.platform||'Android',maxTouchPoints:5,hardwareConcurrency:2,getGamepads:()=>[]},
    performance,console,AudioContext,webkitAudioContext:AudioContext,
    setTimeout:timers.setTimeout,clearTimeout:timers.clearTimeout,setInterval:timers.setInterval,clearInterval:timers.clearInterval,
    requestAnimationFrame:host.nativeMiniGame ? requestFrame : timers.requestAnimationFrame,
    cancelAnimationFrame:timers.cancelAnimationFrame,
    getComputedStyle:el=>({getPropertyValue:k=>el.style[k]||'',fontFamily:'sans-serif',fontSize:'16px',position:'static',...el.style}),
    matchMedia:()=>({matches:false,addListener(){},addEventListener(){},removeEventListener(){}}),
    ResizeObserver,OffscreenCanvas:function(w,h){const c=canvas();c.width=w;c.height=h;return c;},TextEncoder:host.TextEncoder||TextEncoder,TextDecoder:host.TextDecoder||TextDecoder,
    fetch,Response,Request:class Request{},URL:host.URL,WebAssembly:host.TTWebAssembly||host.WebAssembly,
    ...types});
  Object.defineProperties(window,{innerWidth:{get:()=>size.width},innerHeight:{get:()=>size.height}});
  document.defaultView=window;document.location=location;
  window.globalThis=window;window.global=window;
  const env=window;
  env.readGameAsset=readGameAsset;
  env.external={};
  env.callExternalInterface=(name,args)=>{
    if(!/^[A-Za-z_$][\w$]*(\.[A-Za-z_$][\w$]*)*$/.test(name))return null;
    const pieces=name.split('.');let owner=env.external;for(const p of pieces.slice(0,-1))owner=owner?.[p];
    const fn=owner?.[pieces.at(-1)];return typeof fn==='function'?fn.apply(owner,args):null;
  };
  env.resize=(w,h)=>{size.width=w;size.height=h;for(const o of observers)o.fire();window.dispatchEvent({type:'resize'});};
  env.primaryCanvas=()=>primary;
  env.root=new Element('div');document.body.appendChild(env.root);
  env.pointer=(type,touch)=>{
    if(!primary)return;
    if(type==='pointerdown'){env.root.focus();env.pointer('pointerenter',touch);env.pointer('pointermove',touch);}
    primary.dispatchEvent({type,bubbles:true,pointerId:touch.identifier||1,pointerType:'touch',isPrimary:true,button:0,buttons:type==='pointerup'?0:1,clientX:touch.clientX??touch.x,clientY:touch.clientY??touch.y,offsetX:touch.clientX??touch.x,offsetY:touch.clientY??touch.y,pageX:touch.clientX??touch.x,pageY:touch.clientY??touch.y,pressure:.5,preventDefault(){},stopPropagation(){this.stopped=true;}});
  };
  return env;
}
module.exports={install};
