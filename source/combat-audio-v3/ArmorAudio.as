package {
 import flash.media.Sound;
 import flash.media.SoundChannel;
 import flash.media.SoundTransform;
 import flash.media.SoundMixer;
 import flash.events.Event;
 import flash.external.ExternalInterface;
 import flash.utils.getDefinitionByName;
 import flash.utils.getTimer;
 import flash.utils.Dictionary;
 import flash.utils.getQualifiedClassName;
 import _fw.SoundControl;
 /** Independent music plus complete, bounded polyphonic character sounds. */
 public class ArmorAudio {
  private static var music:Sound;
  private static var musicChannel:SoundChannel;
  private static var musicClass:Class;
  private static var musicPosition:Number=0;
  private static var sounds:Object={};
  private static var entries:Array=[];
  private static var history:Array=[];
  private static var suspended:Boolean=false;
  private static var focused:Boolean=true;
  private static var wasPlaying:Boolean=false;
  private static var duck:Number=1;
  private static var serial:int=0;
  private static var musicStarts:int=0;
  private static var musicLoops:int=0;
  private static var errors:Array=[];
  private static var mixerReady:Boolean=false;
  private static var accents:Dictionary=new Dictionary(true);
  private static var impacts:Dictionary=new Dictionary(true);
  private static var receivedHits:Dictionary=new Dictionary(true);
  private static var nativeSounds:Dictionary=new Dictionary(true);
  private static var musicObserved:Number=-1;
  private static var musicAdvancedAt:int=0;
  private static var musicRecoveries:int=0;
  private static var musicMode:String="auto";
  private static var musicLevel:Number=1;
  private static var loopMusic:Boolean=true;
  private static var musicFinished:Boolean=false;
  private static var musicSuspended:Boolean=false;
  private static var musicPreview:Boolean=false;
  private static var browserStateKey:String="";
  private static function enhanced(r:*):Boolean {return r&&["DT","HX","XA","EM","XT","FYA","JG","XL"].indexOf(r.roleName)>=0;}
  public static function musicSettings(mode:String="",level:Number=-1,looping:Boolean=true):Object {
   if(mode=="auto"||mode=="local"||mode=="off")musicMode=mode;
   if(level>=0&&!isNaN(level))musicLevel=Math.max(0,Math.min(1,level));
   loopMusic=looping;
   if(loopMusic&&musicFinished){musicPosition=0;musicFinished=false;}
   if(musicMode!="auto")parkMusic();else resumeMusic();
   if(musicChannel)musicChannel.soundTransform=new SoundTransform(musicGain());
   syncBrowser();return musicInfo();
  }
  public static function musicInfo():Object {return {mode:musicMode,volume:musicLevel,loop:loopMusic,playing:wasPlaying,paused:suspended,preview:musicPreview,focused:focused,muted:SoundControl.musicMute,finished:musicFinished};}
  private static function syncBrowser():void {
   var state:Object=musicInfo();
   var key:String=[musicMode,musicLevel,loopMusic,wasPlaying,suspended,musicPreview,focused,SoundControl.musicMute,musicFinished].join("|");
   if(key==browserStateKey)return;browserStateKey=key;
   if(ExternalInterface.available)try{ExternalInterface.call("armorMusicSync",state);}catch(error:Error){}
  }
  public static function playMusic(value:*):void {
   // Leave headroom for original timeline sounds as well as the new voices.
   // Per-clip gain alone cannot bound their combined output during a finisher.
   if(!mixerReady){SoundMixer.soundTransform=new SoundTransform(.62);mixerReady=true;}
   var c:Class=value is String?getDefinitionByName(value) as Class:value as Class;
   if(!c)return;
   if(musicClass===c&&music)return;
   stopMusic();SoundControl.stopMusic();musicClass=c;music=new c();
   musicStarts++;resumeMusic();
  }
  private static function resumeMusic():void {
   if(!music||musicChannel||musicSuspended||musicMode!="auto"||musicFinished)return;
   musicChannel=music.play(musicPosition,0,new SoundTransform(musicGain()));
   if(musicChannel){musicChannel.addEventListener(Event.SOUND_COMPLETE,musicComplete);musicObserved=musicChannel.position;musicAdvancedAt=getTimer();}
  }
  private static function parkMusic():void {
   if(!musicChannel)return;
   musicPosition=musicChannel.position;
   musicChannel.removeEventListener(Event.SOUND_COMPLETE,musicComplete);musicChannel.stop();musicChannel=null;
  }
  private static function musicComplete(e:Event):void {
   if(e.currentTarget!==musicChannel)return;
   musicChannel.removeEventListener(Event.SOUND_COMPLETE,musicComplete);musicChannel=null;
   if(loopMusic){musicPosition=0;musicLoops++;resumeMusic();}else{musicPosition=music.length;musicFinished=true;syncBrowser();}
  }
  public static function stopMusic():void {parkMusic();music=null;musicClass=null;musicPosition=0;musicFinished=false;}
  private static function musicGain():Number {return SoundControl.musicMute||musicMode!="auto"?0:SoundControl.musicVolume*.68*duck*musicLevel;}
  public static function focus(value:Boolean):void {focused=value;}
  private static function log(event:String,key:String,role:* = null,entry:Object=null):void {
   history.push({event:event,key:key,role:role?role.roleName:"",player:role?role.name:"",time:getTimer(),action:role?role.action:"",frame:role&&role.act_mc?role.act_mc.currentFrame:0,id:entry?entry.id:0,position:entry?entry.position:0,duration:entry?entry.sound.length:0});
   if(history.length>240)history.shift();
  }
  private static function removeAt(i:int,reason:String):void {
   var entry:Object=entries[i];
   if(entry.channel){entry.channel.removeEventListener(Event.SOUND_COMPLETE,complete);entry.channel.stop();}
   log(reason,entry.key,entry.role,entry);entries.splice(i,1);
  }
  private static function complete(e:Event):void {
   for(var i:int=entries.length-1;i>=0;i--)if(entries[i].channel===e.currentTarget){entries[i].position=entries[i].sound.length;removeAt(i,"complete");return;}
  }
  public static function clear():void {for(var i:int=entries.length-1;i>=0;i--)removeAt(i,"scene");duck=1;}
  public static function update(playing:Boolean,paused:Boolean,preview:Boolean=false):void {
   if(wasPlaying&&!playing){clear();stopMusic();}wasPlaying=playing;
   musicPreview=preview&&playing;
   var holdMusic:Boolean=!focused||paused&&!musicPreview;
   if(holdMusic!=musicSuspended){musicSuspended=holdMusic;if(musicSuspended)parkMusic();else resumeMusic();}
   var next:Boolean=!focused||paused;
   if(next!=suspended){
    suspended=next;
    for each(var item:Object in entries){
     if(suspended&&item.channel){item.position=item.channel.position;if(item.looping)item.position%=item.sound.length;item.channel.removeEventListener(Event.SOUND_COMPLETE,complete);item.channel.stop();item.channel=null;}
     else if(!suspended)startEntry(item);
    }
   }
   var speaking:Boolean=false;
   for(var i:int=entries.length-1;i>=0;i--){
    var entry:Object=entries[i];var r:* =entry.role;
    // A hit reaction or a second punch must not chop an already-started sound.
    // Scene exit/mute still owns cancellation; pause preserves the playhead.
    if(!playing&&entry.type!="native"){removeAt(i,"scene");continue;}
    if(SoundControl.soundMute){removeAt(i,"mute");continue;}
    if(entry.ending&&!suspended){entry.fade=Math.max(0,entry.fade-.18);if(entry.fade==0){removeAt(i,"charge_end");continue;}}
    if(!entry.channel&&!suspended)startEntry(entry);
    if(entry.channel&&entry.type=="voice"&&entry.priority>=2&&entry.sound.length>=800)speaking=true;
    if(entry.channel)entry.channel.soundTransform=new SoundTransform(entryGain(entry));
   }
   // Gain is eased independently of native volume settings.
   var goal:Number=speaking ? .82:1;duck+=(goal-duck)*.12;
   // If the native mixer temporarily refused a channel, retry without
   // resetting the saved music position or restarting an existing channel.
   if(music&&!musicChannel&&!musicSuspended)resumeMusic();
   // A non-null SoundChannel can have been stopped/evicted by the backend.
   // Retry from the musical playhead rather than leaving a stale handle forever.
   if(playing&&music&&musicChannel&&!musicSuspended){
    var now:int=getTimer();var pos:Number=musicChannel.position;
    if(pos>musicObserved){musicObserved=pos;musicAdvancedAt=now;}
    else if(now-musicAdvancedAt>750){
     var resumeAt:Number=(Math.max(0,musicObserved)+now-musicAdvancedAt)%Math.max(1,music.length);
     parkMusic();musicPosition=resumeAt;musicRecoveries++;resumeMusic();
    }
   }
   if(musicChannel)musicChannel.soundTransform=new SoundTransform(musicGain());
   syncBrowser();
  }
  private static function startEntry(entry:Object):void {
   if(suspended||entry.channel||entry.position>=entry.sound.length)return;
   if(entry.type=="voice")for each(var other:Object in entries)if(other!==entry&&other.role===entry.role&&other.type=="voice"){
    if(other.channel||other.id<entry.id)return;
   }
   entry.channel=entry.sound.play(entry.position,entry.looping?1000000:0,new SoundTransform(entryGain(entry)));
   if(entry.channel){entry.channel.addEventListener(Event.SOUND_COMPLETE,complete);log(entry.started?"resume":"play",entry.key,entry.role,entry);entry.started=true;}
  }
  private static function entryGain(entry:Object):Number {
   var peers:int=0;var speaking:Boolean=false;
   for each(var other:Object in entries)if(other.channel||other===entry){if(other.type==entry.type)peers++;if(other.type=="voice"&&other.priority>=2)speaking=true;}
   var mix:Number=entry.type=="voice"?1/Math.sqrt(Math.max(1,peers)):Math.min(1,Math.sqrt(2/Math.max(1,peers)));
   if((entry.type=="fx"||entry.type=="native")&&speaking)mix*=.42;
   return entry.gain*SoundControl.soundVolume*mix*(entry.ending?entry.fade:1);
  }
  private static function play(r:*,key:String,type:String,priority:int=1,gain:Number=1,looping:Boolean=false,pack:String=""):void {
   if(!r||!r.stage||r.isDie||PageCfg.paused||!focused||SoundControl.soundMute)return;
   var full:String=(pack.length>0?pack:r.roleName)+"_audio_"+key;
   if(!ArmorAudioData.clips[full])return;
   var roleVoices:int=0;var sameKey:int=0;
   for(var i:int=entries.length-1;i>=0;i--){
    var old:Object=entries[i];
    if(old.role===r&&old.type==type){
     if(old.key==full)sameKey++;
     if(type=="voice"){
      roleVoices++;
      if(priority<2||old.key==full){log("coalesce",full,r);return;}
     }
    }
   }
   // Admit overlapping effects, never steal a channel halfway through a cue.
   // Repeated same-frame contacts are coalesced before exhausting Flash's mixer.
   var customCount:int=0;for each(var counted:Object in entries)if(counted.type!="native")customCount++;
   if(customCount>=16||roleVoices>=3||sameKey>=3){log("busy",full,r);return;}
   try {
    if(!sounds[full]){var c:Class=getDefinitionByName(full) as Class;sounds[full]=new c();}
    var entry:Object={id:++serial,key:full,role:r,sound:sounds[full],channel:null,position:0,type:type,priority:priority,gain:gain,started:false,looping:looping,ending:false,fade:1};
    entries.push(entry);startEntry(entry);
    for each(var active:Object in entries)if(active.channel)active.channel.soundTransform=new SoundTransform(entryGain(active));
    if(!entry.channel)log("queue",full,r,entry);
   }catch(error:Error){errors.push(full+": "+error.message);if(errors.length>16)errors.shift();}
  }
  public static function cast(r:*,slot:int):void {
   // Only verified Emperor dialogue is speech. No enemy battle grunts in U/I/Q.
   if(r.roleName!="EM"||slot==2||slot==4||slot==5)play(r,"voice_"+slot,"voice",2,2.2);
   if(r.roleName!="EM"||slot!=3)play(r,"prepare_"+slot,"fx",1,enhanced(r) ? .8:1.15);
  }
  public static function release(r:*,slot:int):void {play(r,"release_"+slot,"fx",2,enhanced(r)?1.05:1.45);}
  public static function phase(r:*,name:String):void {play(r,"phase_"+name,"fx",2,enhanced(r)?1.08:1.5);}
  public static function skillBeat(r:*,slot:int,mode:String,beat:int):void {
   if(slot==4&&["XT","FYA","JG"].indexOf(r.roleName)>=0){play(r,"finisher_"+Math.min(2,beat),"fx",2,1.08);return;}
   release(r,slot);
  }
  // The native melee clip already calls this two frames before contact.
  // Use its owner's real action so kicks and airborne kicks keep their timbre.
  public static function swing(r:*,combo:int,kind:String="p"):void {
   if(!enhanced(r))return;
   var action:String=String(r.action);kind=action.indexOf("_k")>=0?"k":"p";
   play(r,"swing_"+kind+Math.max(1,Math.min(5,combo)),"fx",1,.9);
  }
  public static function melee(r:*,combo:int,pulse:Boolean,heavy:Boolean):void {
   effort(r);
   if(enhanced(r)){if(pulse)play(r,"pulse","fx",2,1.05);return;}
   play(r,pulse?"pulse":heavy?"heavy":"melee_"+(combo%2),"fx",1,1.5);
  }
  private static function effort(r:*):void {
   if(!r||r.roleName=="EM")return;
   var now:int=getTimer();var rec:Object=accents[r];
   if(!rec){rec={next:0,time:-1000};accents[r]=rec;}
   if(now-rec.time<650)return;
   play(r,"effort_"+rec.next,"voice",1,1.3);rec.next=(rec.next+1)%3;rec.time=now;
  }
  public static function impact(r:*,kind:String="skill"):void {
   if(!r||!r.isHero)return;var now:int=getTimer();
   var rec:Object=impacts[r];if(!rec){rec={time:-1000,next:0};impacts[r]=rec;}
   if(now-int(rec.time)<110)return;
   rec.time=now;var key:String=rec.next==0?"impact":"impact_"+rec.next;
   if(enhanced(r)&&kind=="skill")key="skill_impact_"+rec.next;
   if(enhanced(r)&&kind=="melee"&&r.act_mc is ArmorMeleeClip&&ArmorMeleeClip(r.act_mc).profile.heavy)key="heavy";
   rec.next=(rec.next+1)%3;
   if(!ArmorAudioData.clips[r.roleName+"_audio_"+key])key="impact";
   play(r,key,"fx",2,enhanced(r)?1.05:1.15);
  }
  public static function motion(r:*,name:String):void {
   if(name.indexOf("jump")==0)effort(r);
   else if(name=="dodge_f")play(r,"dodge","fx",1,enhanced(r) ? .9:1.45);
  }
  public static function guard(r:*):void {play(r,"guard_hit","fx",2,enhanced(r)?1.05:1.8);}
  public static function received(r:*):void {
   if(!r||!r.isHero)return;var now:int=getTimer();var rec:Object=receivedHits[r];
   if(!rec){rec={time:-1000,next:0};receivedHits[r]=rec;}
   if(now-int(rec.time)<130)return;rec.time=now;
   play(r,"received_"+rec.next,"fx",2,enhanced(r) ? .9:1.1,false,enhanced(r)?r.roleName:"HERO");rec.next=(rec.next+1)%2;
  }
  public static function charge(r:*,progress:Number):void {
   for each(var e:Object in entries)if(e.role===r&&e.key=="EM_audio_charge_loop"&&!e.ending){e.gain=.7+.3*progress;return;}
   play(r,"charge_loop","fx",1,.7,true);
  }
  public static function endCharge(r:*):void {
   for each(var e:Object in entries)if(e.role===r&&e.key=="EM_audio_charge_loop")e.ending=true;
  }
  // Native Flash hit sparks previously escaped every channel budget. Keep
  // them on a bounded bus too: 12 native + 16 expansion + 1 music < 32.
  public static function playSound(value:*):void {
   if(!focused||SoundControl.soundMute)return;
   try {
    var c:Class=value is String?getDefinitionByName(value) as Class:value as Class;if(!c)return;
    if(!nativeSounds[c])nativeSounds[c]=new c();var sound:Sound=nativeSounds[c];
    var key:String="native:"+getQualifiedClassName(sound);var count:int=0;var same:int=0;
    for each(var old:Object in entries)if(old.type=="native"){count++;if(old.key==key)same++;}
    if(count>=12||same>=2){log("native_busy",key);return;}
    var entry:Object={id:++serial,key:key,role:null,sound:sound,channel:null,position:0,type:"native",priority:0,gain:1,started:false,looping:false,ending:false,fade:1};
    entries.push(entry);startEntry(entry);
   }catch(error:Error){errors.push("native: "+error.message);if(errors.length>16)errors.shift();}
  }
  public static function testInterruptMusic():void {if(musicChannel)musicChannel.stop();}
  public static function testPressure():void {
   for(var i:int=0;i<6;i++)for each(var name:String in ["snd_hit1","snd_fire1","snd_attackAir1","snd_attackAir2","snd_挥刀11","snd_挥刀12","snd_fire_boom","snd_game_super2","snd_super1"])playSound(name);
  }
  public static function snapshot():Object {
   var active:Array=[];for each(var e:Object in entries)active.push({id:e.id,key:e.key,role:e.role?e.role.roleName:"",player:e.role?e.role.name:"",type:e.type,position:e.channel?e.channel.position:e.position,duration:e.sound.length,playing:e.channel!=null,queued:!e.started,looping:e.looping,ending:e.ending});
   return {combatRevision:"0.131.0",enhancedArmors:["DT","HX","XA","EM","XT","FYA","JG","XL"],musicChannels:musicChannel?1:0,musicPosition:musicChannel?musicChannel.position:musicPosition,musicStarts:musicStarts,musicLoops:musicLoops,musicRecoveries:musicRecoveries,musicGain:musicGain(),duck:duck,suspended:suspended,focused:focused,musicMute:SoundControl.musicMute,soundMute:SoundControl.soundMute,active:active,events:history.concat(),errors:errors.concat(),assets:ArmorAudioData.count};
  }
 }
}
