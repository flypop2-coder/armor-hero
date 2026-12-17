const fs=require('node:fs'),{chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const report={checks:[],errors:[],visibilityFixture:'Controlled hidden/visible events drive the real Ruffle background worker; automation reports both physical tabs visible.'};let browser;
function check(name,ok,detail){report.checks.push({name,passed:!!ok,detail});if(!ok)throw Error(name+': '+JSON.stringify(detail));}
(async()=>{
 browser=await chromium.launch({headless:true,channel:'chrome'});const context=await browser.newContext({viewport:{width:660,height:508}}),p=await context.newPage();
 p.on('pageerror',e=>report.errors.push(String(e)));
 await p.addInitScript(()=>{
  window.__output={energy:0,samples:0};const connect=AudioNode.prototype.connect,buses=new WeakMap();
  AudioNode.prototype.connect=function(dest,...args){
   if(dest instanceof AudioDestinationNode){let probe=buses.get(this.context);if(!probe){
    probe=this.context.createScriptProcessor(2048,2,2);probe.onaudioprocess=e=>{for(let c=0;c<2;c++){const x=e.inputBuffer.getChannelData(c);e.outputBuffer.getChannelData(c).set(x);for(const v of x)__output.energy+=v*v;__output.samples+=x.length;}};
    buses.set(this.context,probe);connect.call(probe,dest);
   }connect.call(this,probe,...args);return dest;}return connect.call(this,dest,...args);
  };
 });
 const c=(name,...args)=>p.evaluate(([n,a])=>player.ruffle().callExternalInterface(n,...a),[name,args]),audio=()=>c('armorAudioState'),state=()=>c('armorState'),music=()=>p.evaluate(()=>armorMusic.snapshot()),wait=ms=>new Promise(r=>setTimeout(r,ms));
 const visibility=value=>p.evaluate(hidden=>{Object.defineProperties(document,{hidden:{configurable:true,value:hidden},visibilityState:{configurable:true,value:hidden?'hidden':'visible'}});document.dispatchEvent(new Event('visibilitychange'));window.dispatchEvent(new Event(hidden?'blur':'focus'));},value);
 const output=()=>p.evaluate(()=>({...__output}));
 await p.goto('http://127.0.0.1:61144/desktop.html?test');await p.waitForFunction(()=>window.player?.armorAudioState,null,{timeout:60000});
 await c('armorSelect',5,'story',1,1);await wait(900);await p.mouse.click(450,350);await c('armorTrainingClear');await c('armorTestSetup');
 await p.evaluate(()=>player.ruffle().volume=.57);const initial=await audio(),tick=(await state()).tick;
 await visibility(true);const before=await output();await wait(2200);let a=await audio(),after=await output();
 check('native BGM playhead continues while hidden',a.musicPosition>initial.musicPosition+1000&&a.musicChannels===1,{before:initial.musicPosition,after:a.musicPosition});
 check('hidden native BGM produces actual audio',after.energy>before.energy+.1,{energy:after.energy-before.energy});
 check('focus no longer suspends audio',a.focused&&!a.suspended&&!a.musicMute&&!a.soundMute,a.focused);
 check('game continues in background',(await state()).tick>tick+30&&!(await state()).paused);
 check('chosen master volume is preserved',await p.evaluate(()=>Math.abs(player.ruffle().volume-.57)<.001));
 await c('armorMusicControl','off',1,true);await wait(400);const fxBefore=await output();const lastId=Math.max(0,...(await audio()).events.map(e=>e.id));
 await c('armorSkill',5);await wait(5200);a=await audio();after=await output();
 check('new skill voices and effects start while hidden',a.events.some(e=>e.id>lastId&&e.event==='play'&&e.key==='EM_audio_voice_5')&&a.events.some(e=>e.id>lastId&&e.event==='play'&&e.key==='EM_audio_release_5'));
 check('combat effects remain audible with BGM disabled',after.energy>fxBefore.energy+.1,{energy:after.energy-fxBefore.energy});
 const other=await context.newPage();await other.goto('http://127.0.0.1:61144/');await other.evaluate(()=>{const ch=new BroadcastChannel('armor-hero-audio');ch.postMessage({type:'claim',id:'background-audio-test'});ch.close();});await wait(300);
 check('another tab cannot steal this game audio',(await audio()).focused&&await p.evaluate(()=>player.ruffle().volume>.5));await other.close();
 await visibility(false);await p.evaluate(()=>armorMusicOpen());await p.locator('[data-group="emperor"]').click();await p.locator('[data-track="em-victory"] .music-play').click();
 await p.locator('#music-volume').fill('37');await p.locator('#music-volume').dispatchEvent('input');await p.locator('#music-resume').click();
 await p.waitForFunction(()=>armorMusic.snapshot().playing,null,{timeout:12000});const m=await music();await visibility(true);await wait(2200);let later=await music();
 check('selected soundtrack keeps playing in background',later.playing&&later.position>m.position+1.4,{before:m.position,after:later.position,selection:later.selection});
 check('music volume stays at user setting',later.volume===.37,later.volume);
 await c('armorSetPaused',true,'user');await wait(250);const paused=await music(),pausedTick=(await state()).tick;await wait(700);
 check('manual pause still parks all audio',(await audio()).suspended&&!(await music()).playing&&(await music()).position===paused.position);
 await visibility(false);await wait(300);check('returning to foreground does not cancel manual pause',(await state()).paused&&(await state()).tick===pausedTick);
 await c('armorSetPaused',false,'user');await wait(600);check('manual resume restarts soundtrack',(await music()).playing);
 // The native speaker button mutes music and effects independently of focus.
 await p.mouse.click(606,445);await wait(250);a=await audio();check('native mute button takes effect',a.musicMute&&a.soundMute,{musicMute:a.musicMute,soundMute:a.soundMute});
 await visibility(true);await wait(400);await visibility(false);await wait(300);a=await audio();check('focus changes preserve user mute',a.musicMute&&a.soundMute);
 await p.mouse.click(606,445);await wait(250);check('user can unmute again',!(await audio()).musicMute&&!(await audio()).soundMute);
 await p.evaluate(()=>armorMusicOpen());await p.locator('#music-off').click();await p.locator('#music-resume').click();await visibility(true);await wait(500);check('explicit music off stays off',(await music()).selection==='off'&&!(await music()).playing);
 await p.evaluate(()=>window.dispatchEvent(new Event('pagehide')));await wait(150);check('leaving page still suspends audio',!(await audio()).focused&&(await audio()).suspended);
 await p.evaluate(()=>window.dispatchEvent(new Event('pageshow')));await wait(150);check('restoring page restores audio availability',(await audio()).focused&&!(await audio()).suspended);
 check('no runtime errors',report.errors.length===0&&(await audio()).errors.length===0,{browser:report.errors,audio:(await audio()).errors});report.passed=true;
})().catch(e=>{report.passed=false;report.failure=String(e);process.exitCode=1;}).finally(async()=>{fs.writeFileSync('build/background-audio-qa/runtime-tests.json',JSON.stringify(report,null,2)+'\n');console.log(JSON.stringify({passed:report.passed,checks:report.checks.length,failure:report.failure,errors:report.errors}));await browser?.close();});
