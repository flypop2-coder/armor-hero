const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const out=path.resolve('build/emperor-audio-v5-qa'),manifest=JSON.parse(fs.readFileSync('audio-assets/combat-v4/manifest.json')),emperorManifest=JSON.parse(fs.readFileSync('audio-assets/emperor-v5/manifest.json'));
const keys=new Set(manifest.clips.map(c=>c.key)),report={checks:[],skills:[],melee:[],errors:[]};let b,p;
function check(name,ok,detail){report.checks.push({name,passed:!!ok,detail});if(!ok)throw Error(name+': '+JSON.stringify(detail));}
(async()=>{
 b=await chromium.launch({headless:true,channel:'chrome',args:['--autoplay-policy=no-user-gesture-required']});p=await b.newPage({viewport:{width:960,height:720}});
 p.on('pageerror',e=>report.errors.push(String(e)));p.on('console',m=>{if(m.type()==='error'&&!m.text().includes('404'))report.errors.push(m.text());});
 await p.addInitScript(()=>{
  window.__captureRate=48000;window.__captureAudio=false;window.__capturedAudio=[];window.__audioProbe={peak:0,clipped:0,nearLimit:0,samples:0,energy:0,nonzero:0};const connect=AudioNode.prototype.connect,buses=new WeakMap();
  AudioNode.prototype.connect=function(destination,...args){
   if(destination instanceof AudioDestinationNode){let node=buses.get(this.context);if(!node){
    window.__captureRate=this.context.sampleRate;node=this.context.createScriptProcessor(2048,2,2);node.onaudioprocess=e=>{for(let ch=0;ch<e.outputBuffer.numberOfChannels;ch++){
     const a=e.inputBuffer.getChannelData(ch),z=e.outputBuffer.getChannelData(ch);z.set(a);if(ch===0&&window.__captureAudio)window.__capturedAudio.push(Array.from(a));for(let i=0;i<a.length;i++){const x=Math.abs(a[i]);__audioProbe.peak=Math.max(__audioProbe.peak,x);__audioProbe.clipped+=x>=.999?1:0;__audioProbe.nearLimit+=x>.88?1:0;__audioProbe.nonzero+=x>.001?1:0;__audioProbe.energy+=a[i]*a[i];}__audioProbe.samples+=a.length;}};
    buses.set(this.context,node);connect.call(node,destination);
   }connect.call(this,node,...args);return destination;}return connect.call(this,destination,...args);
  };
 });
 await p.goto('http://127.0.0.1:61144/build/emperor-audio-v5-qa/preview.html?test');await p.locator('#campaign-intro-close').click();await p.waitForFunction(()=>window.player?.armorAudioState,null,{timeout:60000});
 const c=(n,...a)=>p.evaluate(([n,a])=>player.ruffle().callExternalInterface(n,...a),[n,a]),state=()=>c('armorState'),audio=()=>c('armorAudioState'),wait=ms=>p.waitForTimeout(ms);
 const lastId=async()=>Math.max(0,...(await audio()).events.map(e=>e.id));
 const since=async(id,role)=>(await audio()).events.filter(e=>e.id>id&&e.event==='play'&&(!role||e.role===role));
 const focus=async()=>{const r=await p.locator('ruffle-player').boundingBox();await p.mouse.click(r.x+r.width*.65,r.y+r.height*.70);};
 const fixture=async(target=345)=>{await c('armorSetPaused',false);await c('armorTestSetup');await c('armorTestPosition',220);await c('armorTestEnemyPosition',target);await wait(60);};
 const idle=()=>p.waitForFunction(()=>{const s=player.ruffle().callExternalInterface('armorState');return s.p1?.action==='stand'&&s.xingtianEffects.length===0&&s.effects.length===0&&s.pulses.length===0&&s.smallShots.length===0;},null,{timeout:30000});
 const select=async(index)=>{await c('armorSelect',index,'story',1,1);await wait(700);await c('armorTrainingClear');await c('armorTrainingMonster','bull2',3,1);await fixture();await focus();};
 await c('armorMusicControl','off',1,true);check('new audio version loads',(await state()).version==='0.134.0'&&(await audio()).emperorRevision==='0.134.0');
 for(const [index,id] of [[5,'EM']]){
  await select(index);await fixture(900);let start=await lastId();await c('armorTestAction','sk_p1');await idle();let events=await since(start,id);
  check(id+' whiff has real swing only',events.some(e=>e.key===id+'_audio_swing_p1')&&!events.some(e=>/_audio_(impact|kick_impact|contact_|skill_impact|heavy|melee_)/.test(e.key)),events.map(e=>e.key));
  for(const action of ['sk_p1','sk_p2','sk_p3','sk_p4','sk_p5','sk_k1','sk_k5']){
   await fixture();const hp=(await state()).p1.enemies[0].hp;start=await lastId();const beginning=await c('armorTestAction',action);await idle();events=await since(start,id);const end=await state();
   const kind=action.includes('_k')?'k':'p',combo=Number(action.at(-1));
   check(id+' '+action+' swing cue matches action',events.some(e=>e.key===`${id}_audio_swing_${kind}${combo}`),events.map(e=>e.key));
   check(id+' '+action+' has contact or pulse cue',events.some(e=>/_audio_(impact|kick_impact|contact_|heavy|pulse)/.test(e.key)),events.map(e=>e.key));
   const impacts=events.filter(e=>/_audio_(impact|kick_impact|contact_|heavy)/.test(e.key));check(id+' '+action+' impact never precedes contact',impacts.every(e=>e.frame>=beginning.melee.hitAt),{hit:beginning.melee.hitAt,impacts});
   check(id+' '+action+' still damages its target',end.p1.enemies[0].hp<hp,{before:hp,after:end.p1.enemies[0].hp});report.melee.push({id,action,events,damage:hp-end.p1.enemies[0].hp});
   const swing=events.find(e=>e.key===`${id}_audio_swing_${kind}${combo}`);
   if(impacts.length)check(id+' '+action+' contact remains ahead of its swing at the native volume',impacts.every(e=>e.bus==='contact'&&e.mixGain>=swing.mixGain*1.4),{swing,impacts});
   if(action==='sk_k1'&&id!=='EM')check(id+' kick has a distinct contact sound',events.some(e=>e.key.includes('_kick_impact_')),events.map(e=>e.key));
  }
  for(let slot=0;slot<6;slot++){
   if(slot===2||slot===5)await p.evaluate(()=>{__capturedAudio=[];__captureAudio=true;});
   await fixture(slot===3&&index>=6?900:345);start=await lastId();check(id+' skill '+slot+' casts',await c('armorSkill',slot));
   await idle();events=await since(start,id);const expected=id==='EM'&&(slot===2||slot===5)?'_audio_phase_':index>=6&&id!=='XL'&&slot===4?'_audio_finisher_':'_audio_release_'+slot;
   check(id+' skill '+slot+' uses its release sound',events.some(e=>e.key.startsWith(id+expected)),events.map(e=>e.key));
   check(id+' skill '+slot+' uses bundled effects',events.filter(e=>e.key.includes('_audio_')&&!/_(voice|effort)_/.test(e.key)).every(e=>keys.has(e.key)),events.map(e=>e.key));
   if(index>=6&&id!=='XL'&&slot===4)check(id+' finisher has three separate weapon cues',[0,1,2].every(n=>events.some(e=>e.key===id+'_audio_finisher_'+n)),events.map(e=>e.key));
   if(index>=6&&slot===4)check(id+' finisher does not reuse teleport audio',!events.some(e=>e.key===id+'_audio_release_3'||e.key===id+'_audio_prepare_3'),events.map(e=>e.key));
   const a=await audio();check(id+' skill '+slot+' has no audio decode errors',a.errors.length===0,a.errors);report.skills.push({id,slot,events});
   const contacts=events.filter(e=>e.key.includes('_contact_'));
   if(contacts.length)check(id+' skill '+slot+' uses armor-specific contact timbre',contacts.every(e=>manifest.contactKinds[id].some(k=>e.key.startsWith(id+'_audio_contact_'+k+'_'))),contacts.map(e=>e.key));
   if(index>=6&&slot===4){
    const kinds=id==='XT'?['palm','blade','shot']:id==='FYA'?['kick','blade','arrow']:id==='JG'?['earth','drill','shot']:['cleave'];
    check(id+' finisher contact follows each weapon phase',kinds.every(k=>contacts.some(e=>e.key.startsWith(id+'_audio_contact_'+k+'_'))),contacts.map(e=>e.key));
   }
   if(id==='XL'&&slot===4)check('Shura slash release still lands on frame 69',events.some(e=>e.key==='XL_audio_release_4'&&e.frame===69),events);
   if(slot===2||slot===5){
    check('finisher '+slot+' plays its new original movie cue once',events.filter(e=>e.key==='EM_audio_voice_'+slot).length===1,events.map(e=>e.key));
    const clip=emperorManifest.clips.find(c=>c.key==='EM_audio_voice_'+slot);check('finisher '+slot+' uses the matching movie scene',clip.layers[0].source===(slot===2?'film-gates':'film-saints')&&!clip.layers[0].syntheticSpeech,clip.layers);
    const chunks=await p.evaluate(()=>{__captureAudio=false;return __capturedAudio.flat();}),rate=await p.evaluate(()=>__captureRate);
    const pcm=Buffer.alloc(chunks.length*2);chunks.forEach((x,i)=>pcm.writeInt16LE(Math.round(Math.max(-1,Math.min(1,x))*32767),i*2));
    const header=Buffer.alloc(44);header.write('RIFF');header.writeUInt32LE(36+pcm.length,4);header.write('WAVEfmt ',8);header.writeUInt32LE(16,16);header.writeUInt16LE(1,20);header.writeUInt16LE(1,22);header.writeUInt32LE(rate,24);header.writeUInt32LE(rate*2,28);header.writeUInt16LE(2,32);header.writeUInt16LE(16,34);header.write('data',36);header.writeUInt32LE(pcm.length,40);fs.writeFileSync(path.join(out,'skill-'+slot+'-live.wav'),Buffer.concat([header,pcm]));
   }
   if(id==='EM'&&slot===4){await c('armorSkill',4);await wait(550);}
   console.log(id+' skill '+slot+' audio passed');
  }
  await wait(1800);check(id+' completed cues release channels',!(await audio()).active.some(e=>e.role===id), (await audio()).active);
 }
 // Continuous K charging must have one loop, and key-up must end it cleanly.
 await select(5);await fixture(900);await focus();await p.keyboard.down('k');await wait(1300);
 let a=await audio();check('Emperor charge uses one continuous electric loop',a.active.filter(e=>e.key==='EM_audio_charge_loop'&&e.looping).length===1,a.active);
 await p.keyboard.up('k');await wait(1600);a=await audio();check('charge loop ends after key-up',!a.active.some(e=>e.key==='EM_audio_charge_loop'),a.active);
 await fixture();await c('armorSkill',0);await wait(160);await c('armorSetPaused',true);await wait(100);a=await audio();check('pause parks every effect channel',a.suspended&&a.active.every(e=>!e.playing),a.active);
 const paused=a.active.map(e=>({id:e.id,position:e.position}));await wait(200);check('paused playheads do not advance',JSON.stringify(paused)===JSON.stringify((await audio()).active.map(e=>({id:e.id,position:e.position}))));await c('armorSetPaused',false);await idle();
 // Two independent players plus native hit sparks must stay within the mixer budget.
 await c('armorSelect',5,'double',5,1);await wait(800);await c('armorTrainingClear');await c('armorTrainingMonster','bull2',3,1);await fixture();await c('armorTrainingRestore',2);await focus();start=await lastId();
 check('co-op skills cast together',await c('armorSkill',5,1)&&await c('armorSkill',2,2));let maxActive=0;
 for(let i=0;i<75;i++){a=await audio();maxActive=Math.max(maxActive,a.active.length);await wait(80);}
 events=await since(start);check('both co-op armor cue sets are present',events.some(e=>e.key==='EM_audio_voice_5')&&events.some(e=>e.key==='EM_audio_voice_2'),events.map(e=>e.key));check('co-op sound channel budget remains bounded',maxActive<=28,maxActive);
 await c('armorBack');await wait(100);check('scene exit cleans all combat channels',(await audio()).active.length===0,(await audio()).active);
 for(const index of [0,1]){await c('armorSelect',index,'story',1,1);await wait(700);await focus();start=await lastId();await p.keyboard.press('j');await wait(600);events=await since(start);check((index===0?'YL':'FY')+' gets no replacement armor cues',!events.some(e=>keys.has(e.key)),events.map(e=>e.key));await c('armorBack');}
 report.output=await p.evaluate(()=>__audioProbe);check('actual Web Audio output is non-silent',report.output.nonzero>44100&&report.output.energy>1,report.output);check('actual mixed output has no clipped samples',report.output.clipped===0&&report.output.peak<.99,report.output);
 check('background execution remains enabled',await p.evaluate(()=>RufflePlayer.config.backgroundExecutionMode==='mainThread'));
 check('no browser or audio runtime errors',report.errors.length===0&&(await audio()).errors.length===0,{browser:report.errors,audio:(await audio()).errors});report.passed=true;
})().catch(async e=>{report.passed=false;report.failure=String(e);process.exitCode=1;console.error(e);if(p)try{report.state=await p.evaluate(()=>({game:player.ruffle().callExternalInterface('armorState'),audio:player.ruffle().callExternalInterface('armorAudioState')}));}catch{}}).finally(async()=>{fs.writeFileSync(path.join(out,'runtime-tests.json'),JSON.stringify(report,null,2)+'\n');console.log(JSON.stringify({passed:report.passed,checks:report.checks.length,skills:report.skills.length,melee:report.melee.length,errors:report.errors,failure:report.failure,output:report.output}));if(b)await b.close();});
