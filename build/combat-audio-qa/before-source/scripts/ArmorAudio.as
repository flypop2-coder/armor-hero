package
{
   import _fw.SoundControl;
   import flash.events.Event;
   import flash.external.ExternalInterface;
   import flash.media.Sound;
   import flash.media.SoundChannel;
   import flash.media.SoundMixer;
   import flash.media.SoundTransform;
   import flash.utils.Dictionary;
   import flash.utils.getDefinitionByName;
   import flash.utils.getQualifiedClassName;
   import flash.utils.getTimer;
   
   public class ArmorAudio
   {
      
      private static var music:Sound;
      
      private static var musicChannel:SoundChannel;
      
      private static var musicClass:Class;
      
      private static var musicPosition:Number = 0;
      
      private static var sounds:Object = {};
      
      private static var entries:Array = [];
      
      private static var history:Array = [];
      
      private static var suspended:Boolean = false;
      
      private static var focused:Boolean = true;
      
      private static var wasPlaying:Boolean = false;
      
      private static var duck:Number = 1;
      
      private static var serial:int = 0;
      
      private static var musicStarts:int = 0;
      
      private static var musicLoops:int = 0;
      
      private static var errors:Array = [];
      
      private static var mixerReady:Boolean = false;
      
      private static var accents:Dictionary = new Dictionary(true);
      
      private static var impacts:Dictionary = new Dictionary(true);
      
      private static var receivedHits:Dictionary = new Dictionary(true);
      
      private static var nativeSounds:Dictionary = new Dictionary(true);
      
      private static var musicObserved:Number = -1;
      
      private static var musicAdvancedAt:int = 0;
      
      private static var musicRecoveries:int = 0;
      
      private static var musicMode:String = "auto";
      
      private static var musicLevel:Number = 1;
      
      private static var loopMusic:Boolean = true;
      
      private static var musicFinished:Boolean = false;
      
      private static var musicSuspended:Boolean = false;
      
      private static var musicPreview:Boolean = false;
      
      private static var browserStateKey:String = "";
      
      public function ArmorAudio()
      {
         super();
      }
      
      public static function musicSettings(mode:String = "", level:Number = -1, looping:Boolean = true) : Object
      {
         if(mode == "auto" || mode == "local" || mode == "off")
         {
            musicMode = mode;
         }
         if(level >= 0 && !isNaN(level))
         {
            musicLevel = Math.max(0,Math.min(1,level));
         }
         loopMusic = looping;
         if(loopMusic && musicFinished)
         {
            musicPosition = 0;
            musicFinished = false;
         }
         if(musicMode != "auto")
         {
            parkMusic();
         }
         else
         {
            resumeMusic();
         }
         if(musicChannel)
         {
            musicChannel.soundTransform = new SoundTransform(musicGain());
         }
         syncBrowser();
         return musicInfo();
      }
      
      public static function musicInfo() : Object
      {
         return {
            "mode":musicMode,
            "volume":musicLevel,
            "loop":loopMusic,
            "playing":wasPlaying,
            "paused":suspended,
            "preview":musicPreview,
            "focused":focused,
            "muted":SoundControl.musicMute,
            "finished":musicFinished
         };
      }
      
      private static function syncBrowser() : void
      {
         var state:Object = musicInfo();
         var key:String = [musicMode,musicLevel,loopMusic,wasPlaying,suspended,musicPreview,focused,SoundControl.musicMute,musicFinished].join("|");
         if(key == browserStateKey)
         {
            return;
         }
         browserStateKey = key;
         if(ExternalInterface.available)
         {
            try
            {
               ExternalInterface.call("armorMusicSync",state);
            }
            catch(error:Error)
            {
            }
         }
      }
      
      public static function playMusic(value:*) : void
      {
         if(!mixerReady)
         {
            SoundMixer.soundTransform = new SoundTransform(0.62);
            mixerReady = true;
         }
         var c:Class = value is String ? getDefinitionByName(value) as Class : value as Class;
         if(!c)
         {
            return;
         }
         if(musicClass === c && music)
         {
            return;
         }
         stopMusic();
         SoundControl.stopMusic();
         musicClass = c;
         music = new c();
         ++musicStarts;
         resumeMusic();
      }
      
      private static function resumeMusic() : void
      {
         if(!music || musicChannel || musicSuspended || musicMode != "auto" || musicFinished)
         {
            return;
         }
         musicChannel = music.play(musicPosition,0,new SoundTransform(musicGain()));
         if(musicChannel)
         {
            musicChannel.addEventListener(Event.SOUND_COMPLETE,musicComplete);
            musicObserved = musicChannel.position;
            musicAdvancedAt = getTimer();
         }
      }
      
      private static function parkMusic() : void
      {
         if(!musicChannel)
         {
            return;
         }
         musicPosition = musicChannel.position;
         musicChannel.removeEventListener(Event.SOUND_COMPLETE,musicComplete);
         musicChannel.stop();
         musicChannel = null;
      }
      
      private static function musicComplete(e:Event) : void
      {
         if(e.currentTarget !== musicChannel)
         {
            return;
         }
         musicChannel.removeEventListener(Event.SOUND_COMPLETE,musicComplete);
         musicChannel = null;
         if(loopMusic)
         {
            musicPosition = 0;
            ++musicLoops;
            resumeMusic();
         }
         else
         {
            musicPosition = music.length;
            musicFinished = true;
            syncBrowser();
         }
      }
      
      public static function stopMusic() : void
      {
         parkMusic();
         music = null;
         musicClass = null;
         musicPosition = 0;
         musicFinished = false;
      }
      
      private static function musicGain() : Number
      {
         return SoundControl.musicMute || musicMode != "auto" ? 0 : SoundControl.musicVolume * 0.68 * duck * musicLevel;
      }
      
      public static function focus(value:Boolean) : void
      {
         focused = value;
      }
      
      private static function log(event:String, key:String, role:* = null, entry:Object = null) : void
      {
         history.push({
            "event":event,
            "key":key,
            "role":(role ? role.roleName : ""),
            "player":(role ? role.name : ""),
            "time":getTimer(),
            "id":(entry ? entry.id : 0),
            "position":(entry ? entry.position : 0),
            "duration":(entry ? entry.sound.length : 0)
         });
         if(history.length > 240)
         {
            history.shift();
         }
      }
      
      private static function removeAt(i:int, reason:String) : void
      {
         var entry:Object = entries[i];
         if(entry.channel)
         {
            entry.channel.removeEventListener(Event.SOUND_COMPLETE,complete);
            entry.channel.stop();
         }
         log(reason,entry.key,entry.role,entry);
         entries.splice(i,1);
      }
      
      private static function complete(e:Event) : void
      {
         var i:int = entries.length - 1;
         while(i >= 0)
         {
            if(entries[i].channel === e.currentTarget)
            {
               entries[i].position = entries[i].sound.length;
               removeAt(i,"complete");
               return;
            }
            i--;
         }
      }
      
      public static function clear() : void
      {
         var i:int = entries.length - 1;
         while(i >= 0)
         {
            removeAt(i,"scene");
            i--;
         }
         duck = 1;
      }
      
      public static function update(playing:Boolean, paused:Boolean, preview:Boolean = false) : void
      {
         if(wasPlaying && !playing)
         {
            clear();
            stopMusic();
         }
         wasPlaying = playing;
         musicPreview = preview && playing;
         var holdMusic:Boolean = !focused || paused && !musicPreview;
         if(holdMusic != musicSuspended)
         {
            musicSuspended = holdMusic;
            if(musicSuspended)
            {
               parkMusic();
            }
            else
            {
               resumeMusic();
            }
         }
         var next:Boolean = !focused || paused;
         if(next != suspended)
         {
            suspended = next;
            for each(var item in entries)
            {
               if(suspended && item.channel)
               {
                  item.position = item.channel.position;
                  if(item.looping)
                  {
                     item.position %= item.sound.length;
                  }
                  item.channel.removeEventListener(Event.SOUND_COMPLETE,complete);
                  item.channel.stop();
                  item.channel = null;
               }
               else if(!suspended)
               {
                  startEntry(item);
               }
            }
         }
         var speaking:Boolean = false;
         var i:int = entries.length - 1;
         for(; i >= 0; i--)
         {
            var entry:Object = entries[i];
            var r:* = entry.role;
            if(!playing && entry.type != "native")
            {
               removeAt(i,"scene");
            }
            else if(SoundControl.soundMute)
            {
               removeAt(i,"mute");
            }
            else
            {
               if(entry.ending && !suspended)
               {
                  entry.fade = Math.max(0,entry.fade - 0.18);
                  if(entry.fade == 0)
                  {
                     removeAt(i,"charge_end");
                     continue;
                  }
               }
               if(!entry.channel && !suspended)
               {
                  startEntry(entry);
               }
               if(entry.channel && entry.type == "voice" && entry.priority >= 2 && entry.sound.length >= 800)
               {
                  speaking = true;
               }
               if(entry.channel)
               {
                  entry.channel.soundTransform = new SoundTransform(entryGain(entry));
               }
            }
         }
         var goal:Number = speaking ? 0.82 : 1;
         duck += (goal - duck) * 0.12;
         if(music && !musicChannel && !musicSuspended)
         {
            resumeMusic();
         }
         if(playing && music && musicChannel && !musicSuspended)
         {
            var now:int = getTimer();
            var pos:Number = musicChannel.position;
            if(pos > musicObserved)
            {
               musicObserved = pos;
               musicAdvancedAt = now;
            }
            else if(now - musicAdvancedAt > 750)
            {
               var resumeAt:Number = (Math.max(0,musicObserved) + now - musicAdvancedAt) % Math.max(1,music.length);
               parkMusic();
               musicPosition = resumeAt;
               ++musicRecoveries;
               resumeMusic();
            }
         }
         if(musicChannel)
         {
            musicChannel.soundTransform = new SoundTransform(musicGain());
         }
         syncBrowser();
      }
      
      private static function startEntry(entry:Object) : void
      {
         if(suspended || entry.channel || entry.position >= entry.sound.length)
         {
            return;
         }
         if(entry.type == "voice")
         {
            for each(var other in entries)
            {
               if(other !== entry && other.role === entry.role && other.type == "voice")
               {
                  if(other.channel || other.id < entry.id)
                  {
                     return;
                  }
               }
            }
         }
         entry.channel = entry.sound.play(entry.position,entry.looping ? 1000000 : 0,new SoundTransform(entryGain(entry)));
         if(entry.channel)
         {
            entry.channel.addEventListener(Event.SOUND_COMPLETE,complete);
            log(entry.started ? "resume" : "play",entry.key,entry.role,entry);
            entry.started = true;
         }
      }
      
      private static function entryGain(entry:Object) : Number
      {
         var peers:int = 0;
         var speaking:Boolean = false;
         for each(var other in entries)
         {
            if(other.channel || other === entry)
            {
               if(other.type == entry.type)
               {
                  peers++;
               }
               if(other.type == "voice" && other.priority >= 2)
               {
                  speaking = true;
               }
            }
         }
         var mix:Number = entry.type == "voice" ? 1 / Math.sqrt(Math.max(1,peers)) : Math.min(1,Math.sqrt(2 / Math.max(1,peers)));
         if((entry.type == "fx" || entry.type == "native") && speaking)
         {
            mix *= 0.42;
         }
         return entry.gain * SoundControl.soundVolume * mix * (entry.ending ? entry.fade : 1);
      }
      
      private static function play(r:*, key:String, type:String, priority:int = 1, gain:Number = 1, looping:Boolean = false, pack:String = "") : void
      {
         var full:String;
         var roleVoices:int;
         var sameKey:int;
         var i:int;
         var old:Object;
         var customCount:int;
         var counted:Object;
         var c:Class;
         var entry:Object;
         var active:Object;
         if(!r || !r.stage || r.isDie || PageCfg.paused || !focused || SoundControl.soundMute)
         {
            return;
         }
         full = (pack.length > 0 ? pack : r.roleName) + "_audio_" + key;
         if(!ArmorAudioData.clips[full])
         {
            return;
         }
         roleVoices = 0;
         sameKey = 0;
         i = entries.length - 1;
         while(i >= 0)
         {
            old = entries[i];
            if(old.role === r && old.type == type)
            {
               if(old.key == full)
               {
                  sameKey++;
               }
               if(type == "voice")
               {
                  roleVoices++;
                  if(priority < 2 || old.key == full)
                  {
                     log("coalesce",full,r);
                     return;
                  }
               }
            }
            i--;
         }
         customCount = 0;
         for each(counted in entries)
         {
            if(counted.type != "native")
            {
               customCount++;
            }
         }
         if(customCount >= 16 || roleVoices >= 3 || sameKey >= 3)
         {
            log("busy",full,r);
            return;
         }
         try
         {
            if(!sounds[full])
            {
               c = getDefinitionByName(full) as Class;
               sounds[full] = new c();
            }
            entry = {
               "id":++serial,
               "key":full,
               "role":r,
               "sound":sounds[full],
               "channel":null,
               "position":0,
               "type":type,
               "priority":priority,
               "gain":gain,
               "started":false,
               "looping":looping,
               "ending":false,
               "fade":1
            };
            entries.push(entry);
            startEntry(entry);
            for each(active in entries)
            {
               if(active.channel)
               {
                  active.channel.soundTransform = new SoundTransform(entryGain(active));
               }
            }
            if(!entry.channel)
            {
               log("queue",full,r,entry);
            }
         }
         catch(error:Error)
         {
            errors.push(full + ": " + error.message);
            if(errors.length > 16)
            {
               errors.shift();
            }
         }
      }
      
      public static function cast(r:*, slot:int) : void
      {
         if(r.roleName != "EM" || slot == 2 || slot == 4 || slot == 5)
         {
            play(r,"voice_" + slot,"voice",2,2.2);
         }
         if(r.roleName != "EM" || slot != 3)
         {
            play(r,"prepare_" + slot,"fx",1,1.15);
         }
      }
      
      public static function release(r:*, slot:int) : void
      {
         play(r,"release_" + slot,"fx",2,1.45);
      }
      
      public static function phase(r:*, name:String) : void
      {
         play(r,"phase_" + name,"fx",2,1.5);
      }
      
      public static function melee(r:*, combo:int, pulse:Boolean, heavy:Boolean) : void
      {
         effort(r);
         play(r,pulse ? "pulse" : (heavy ? "heavy" : "melee_" + combo % 2),"fx",1,1.5);
      }
      
      private static function effort(r:*) : void
      {
         if(!r || r.roleName == "EM")
         {
            return;
         }
         var now:int = getTimer();
         var rec:Object = accents[r];
         if(!rec)
         {
            rec = {
               "next":0,
               "time":-1000
            };
            accents[r] = rec;
         }
         if(now - rec.time < 650)
         {
            return;
         }
         play(r,"effort_" + rec.next,"voice",1,1.3);
         rec.next = (rec.next + 1) % 3;
         rec.time = now;
      }
      
      public static function impact(r:*) : void
      {
         if(!r || !r.isHero)
         {
            return;
         }
         var now:int = getTimer();
         var rec:Object = impacts[r];
         if(!rec)
         {
            rec = {
               "time":-1000,
               "next":0
            };
            impacts[r] = rec;
         }
         if(now - int(rec.time) < 110)
         {
            return;
         }
         rec.time = now;
         var key:String = rec.next == 0 ? "impact" : "impact_" + rec.next;
         rec.next = (rec.next + 1) % 3;
         if(!ArmorAudioData.clips[r.roleName + "_audio_" + key])
         {
            key = "impact";
         }
         play(r,key,"fx",2,1.15);
      }
      
      public static function motion(r:*, name:String) : void
      {
         if(name.indexOf("jump") == 0)
         {
            effort(r);
         }
         else if(name == "dodge_f")
         {
            play(r,"dodge","fx",1,1.45);
         }
      }
      
      public static function guard(r:*) : void
      {
         play(r,"guard_hit","fx",2,1.8);
      }
      
      public static function received(r:*) : void
      {
         if(!r || !r.isHero)
         {
            return;
         }
         var now:int = getTimer();
         var rec:Object = receivedHits[r];
         if(!rec)
         {
            rec = {
               "time":-1000,
               "next":0
            };
            receivedHits[r] = rec;
         }
         if(now - int(rec.time) < 130)
         {
            return;
         }
         rec.time = now;
         play(r,"received_" + rec.next,"fx",2,1.1,false,"HERO");
         rec.next = (rec.next + 1) % 2;
      }
      
      public static function charge(r:*, progress:Number) : void
      {
         for each(var e in entries)
         {
            if(e.role === r && e.key == "EM_audio_charge_loop" && !e.ending)
            {
               e.gain = 0.7 + 0.3 * progress;
               return;
            }
         }
         play(r,"charge_loop","fx",1,0.7,true);
      }
      
      public static function endCharge(r:*) : void
      {
         for each(var e in entries)
         {
            if(e.role === r && e.key == "EM_audio_charge_loop")
            {
               e.ending = true;
            }
         }
      }
      
      public static function playSound(value:*) : void
      {
         var c:Class;
         var sound:Sound;
         var key:String;
         var count:int;
         var same:int;
         var old:Object;
         var entry:Object;
         if(!focused || SoundControl.soundMute)
         {
            return;
         }
         try
         {
            c = value is String ? getDefinitionByName(value) as Class : value as Class;
            if(!c)
            {
               return;
            }
            if(!nativeSounds[c])
            {
               nativeSounds[c] = new c();
            }
            sound = nativeSounds[c];
            key = "native:" + getQualifiedClassName(sound);
            count = 0;
            same = 0;
            for each(old in entries)
            {
               if(old.type == "native")
               {
                  count++;
                  if(old.key == key)
                  {
                     same++;
                  }
               }
            }
            if(count >= 12 || same >= 2)
            {
               log("native_busy",key);
               return;
            }
            entry = {
               "id":++serial,
               "key":key,
               "role":null,
               "sound":sound,
               "channel":null,
               "position":0,
               "type":"native",
               "priority":0,
               "gain":1,
               "started":false,
               "looping":false,
               "ending":false,
               "fade":1
            };
            entries.push(entry);
            startEntry(entry);
         }
         catch(error:Error)
         {
            errors.push("native: " + error.message);
            if(errors.length > 16)
            {
               errors.shift();
            }
         }
      }
      
      public static function testInterruptMusic() : void
      {
         if(musicChannel)
         {
            musicChannel.stop();
         }
      }
      
      public static function testPressure() : void
      {
         var i:int = 0;
         while(i < 6)
         {
            for each(var name in ["snd_hit1","snd_fire1","snd_attackAir1","snd_attackAir2","snd_挥刀11","snd_挥刀12","snd_fire_boom","snd_game_super2","snd_super1"])
            {
               playSound(name);
            }
            i++;
         }
      }
      
      public static function snapshot() : Object
      {
         var active:Array = [];
         for each(var e in entries)
         {
            active.push({
               "id":e.id,
               "key":e.key,
               "role":(e.role ? e.role.roleName : ""),
               "player":(e.role ? e.role.name : ""),
               "type":e.type,
               "position":(e.channel ? e.channel.position : e.position),
               "duration":e.sound.length,
               "playing":e.channel != null,
               "queued":!e.started,
               "looping":e.looping,
               "ending":e.ending
            });
         }
         return {
            "musicChannels":(musicChannel ? 1 : 0),
            "musicPosition":(musicChannel ? musicChannel.position : musicPosition),
            "musicStarts":musicStarts,
            "musicLoops":musicLoops,
            "musicRecoveries":musicRecoveries,
            "musicGain":musicGain(),
            "duck":duck,
            "suspended":suspended,
            "focused":focused,
            "musicMute":SoundControl.musicMute,
            "soundMute":SoundControl.soundMute,
            "active":active,
            "events":history.concat(),
            "errors":errors.concat(),
            "assets":ArmorAudioData.count
         };
      }
   }
}

