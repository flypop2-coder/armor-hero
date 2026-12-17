'use strict';
const config=require('./config');
const {install}=require('./adapter');
const {createTouch}=require('./touch');
const coreFactory=require('./engine/core');

async function startupStep(host, label, timeout, run) {
  let timer;
  try {
    return await Promise.race([
      Promise.resolve().then(run),
      new Promise((_, reject) => {
        timer = host.setTimeout(() => reject(Error('超时')), timeout);
      })
    ]);
  } catch (error) {
    const detail = error?.message || error?.errMsg || String(error);
    throw Error(label + '：' + detail);
  } finally {
    host.clearTimeout(timer);
  }
}

function createSidebarPrompt(tt, isMainMenu) {
  let shown = false;
  let supported = false;
  let foreground = true;
  let openedFromSidebar = false;

  function show() {
    if (shown || !supported || !foreground || openedFromSidebar || !isMainMenu()) return;
    shown = true;
    tt.showModal({
      title: '从侧边栏继续玩',
      content: '下次打开抖音，点首页左上角的侧边栏，就能找到最近玩过的小游戏。',
      confirmText: '去侧边栏',
      cancelText: '继续游戏',
      success({confirm}) {
        if (!confirm) return;
        tt.navigateToScene({
          scene: 'sidebar',
          fail() { tt.showToast?.({title: '暂时无法打开侧边栏', icon: 'none'}); }
        });
      }
    });
  }

  return {
    start() {
      if (typeof tt.checkScene !== 'function' || typeof tt.navigateToScene !== 'function'
          || typeof tt.showModal !== 'function') return;
      tt.checkScene({
        scene: 'sidebar',
        success({isExist}) {
          supported = isExist === true;
          show();
        }
      });
    },
    onShow(entry) {
      foreground = true;
      openedFromSidebar = entry?.location === 'sidebar_card';
      show();
    },
    onHide() { foreground = false; },
    show
  };
}

async function start(tt,global,options=config) {
  const env=install(tt,global);
  const available=new Set(),errors=[];
  let handle;
  const call=(name,...args)=>available.has(name)?handle.call_exposed_callback(name,args):null;
  let gameReady = false;
  const sidebar = createSidebarPrompt(tt, () =>
    gameReady && call('armorState')?.page === '[object MainMenuPage]');
  tt.onShow?.(sidebar.onShow);
  tt.onHide?.(sidebar.onHide);
  const host={
    onCallbackAvailable:name=>available.add(name),setMetadata(){},hideSplashScreen(){},
    getObjectId:()=> 'armor-mobile',isVirtualKeyboardFocused:()=>false,openVirtualKeyboard(){},closeVirtualKeyboard(){},callFSCommand:()=>false,
    displayMessage:message=>console.warn(message),displayUnsupportedVideo:()=>{},displayClipboardModal:()=>{},displayRestoredFromBfcacheMessage:()=>{},
    displayRootMovieDownloadFailedMessage:(_,message)=>{throw Error(message);},
    panic:error=>{errors.push(String(error));console.error(error);tt.showModal?.({title:'游戏运行异常',content:'请重新进入游戏。'+String(error),showCancel:false});}
  };
  env.external.armorMusicOpen=()=>tt.showToast?.({title:'正在播放游戏原版配乐',icon:'none'});
  env.external.armorMusicClose=()=>{};
  if (options.requestReward) env.external.armorRequestReward=options.requestReward;
  if(!options.swfUrl)throw Error('尚未配置游戏资源地址：请在 config.js 填入已部署的 HTTPS swfUrl。');
  tt.showLoading?.({title:'加载铠甲',mask:true});
  const core=coreFactory(env);
  const [,swfBytes]=await Promise.all([
    startupStep(global, '初始化游戏引擎', 45000, () => core.init({module_or_path:options.wasmPath})),
    startupStep(global, '下载游戏资源', 60000, () => env.readGameAsset(options.swfUrl))
  ]);
  const builder=new core.RuffleInstanceBuilder();
  // BitmapData.draw (maps, sprite silhouettes, dark armor) needs the modern backend.
  builder.setAllowScriptAccess(true);builder.setPreferredRenderer('wgpu-webgl');builder.setDeviceFontRenderer('canvas');
  builder.setLogLevel(options.testMode?'info':'error');builder.setShowMenu(false);builder.setOpenUrlMode('deny');builder.setLetterbox('off');builder.setQuality('low');
  handle=await startupStep(global, '启动 WebGL 渲染', 20000, () => builder.build(env.root,host));
  if(handle.renderer_name()!=='wgpu-webgl')throw Error('当前环境缺少此游戏需要的 WebGL 2 渲染能力，请更新抖音后重试。');
  if(options.testMode)handle.set_trace_observer(text=>console.log('AS:',text));
  await startupStep(global, '打开游戏内容', 30000, async () => {
    await handle.load_data(new Uint8Array(swfBytes),{armorTest:options.testMode?'1':'0'},'armor-mobile.swf');
    handle.play();
  });
  const controls=createTouch(call,env.pointer);
  const ready=await new Promise((resolve,reject)=>{const began=Date.now();const timer=global.setInterval(()=>{
    if(available.has('armorMobileState')){global.clearInterval(timer);resolve(true);}
    else if(errors.length||Date.now()-began>45000){global.clearInterval(timer);reject(Error(errors[0]||'游戏初始化超时'));}
  },50);});
  function viewport(){
    const info=tt.getSystemInfoSync(),w=info.windowWidth||info.screenWidth,h=info.windowHeight||info.screenHeight,safe=info.safeArea;
    controls.clear();env.resize(w,h);
    call('armorMobileViewport',w,h,safe?.left||0,safe?.top||0,safe?Math.max(0,w-safe.right):0,safe?Math.max(0,h-safe.bottom):0);
    controls.update(call('armorMobileState'));
  }
  viewport();tt.hideLoading?.();
  gameReady = true;
  sidebar.start();
  tt.onTouchStart(e=>{handle.audio_context()?.resume?.();controls.start(e);});
  tt.onTouchMove(e=>controls.move(e));tt.onTouchEnd(e=>controls.end(e));tt.onTouchCancel(e=>controls.cancel(e));
  tt.onWindowResize?.(viewport);
  // The host may suspend a mini game. Drop fingers on hide; never leave walking stuck.
  tt.onHide?.(()=>controls.clear());tt.onShow?.(()=>{controls.clear();viewport();handle.audio_context()?.resume?.();});
  const poll=global.setInterval(()=>{
    controls.update(call('armorMobileState'));
    sidebar.show();
  },70);
  const api={ready,call,handle,env,controls,errors,available,destroy(){
    gameReady=false;
    tt.offShow?.(sidebar.onShow);
    tt.offHide?.(sidebar.onHide);
    global.clearInterval(poll);controls.clear();handle.destroy();
  }};
  return api;
}
module.exports={start,createSidebarPrompt,startupStep};
if(typeof tt!=='undefined'&&typeof GameGlobal!=='undefined'){
  const runtime = {
    nativeMiniGame: true,
    performance: GameGlobal.performance,
    TextEncoder: GameGlobal.TextEncoder,
    TextDecoder: GameGlobal.TextDecoder,
    URL: GameGlobal.URL,
    WebAssembly: GameGlobal.WebAssembly,
    TTWebAssembly: typeof TTWebAssembly === 'undefined' ? GameGlobal.TTWebAssembly : TTWebAssembly,
    setTimeout, clearTimeout, setInterval, clearInterval,
    requestAnimationFrame, cancelAnimationFrame
  };
  start(tt,runtime).then(game=>{GameGlobal.armorMobile=game;}).catch(error=>{
    console.error(error);
    tt.hideLoading?.();
    tt.showModal({title:'暂时无法启动',content:String(error.message||error).slice(0,240),showCancel:false});
  });
}
