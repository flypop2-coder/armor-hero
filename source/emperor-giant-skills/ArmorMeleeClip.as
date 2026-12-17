package
{
   import flash.display.*;
   import flash.events.Event;
   
   public dynamic class ArmorMeleeClip extends MovieClip
   {
      
      public var profile:Object;
      
      public var queued:String = "";
      
      public var advancing:Boolean = false;
      
      public var queuedAdvance:Boolean = false;
      
      public var contacts:int = 0;
      
      private var previous:int = 0;
      
      private var hitbox:ArmorHitbox;
      
      private var launched:Boolean = false;
      
      private var ended:Boolean = false;
      
      private var hopStarted:Boolean = false;
      
      private var chargeFrames:int = 0;
      
      private var chargeTicks:int = 0;
      
      private var released:Boolean = false;
      
      private var chargeView:Sprite;
      
      private var chargeOrb:EmperorOrb;
      
      private var chargeRole:*;
      
      private var swung:Boolean = false;
      
      private var actionName:String = "";
      
      public function ArmorMeleeClip(p:Object)
      {
         super();
         profile = p;
         actionName = deriveActionName();
         this.isPlay = true;
         this.inf_mc = {
            "mcName":"armor_melee",
            "f_cancel":p.recovery
         };
         this.bodyInf_mc = {
            "hitable":true,
            "hardBody":false,
            "nohurt":false,
            "canPass":false
         };
         this.body_mc = new MovieClip();
         this.body_mc.graphics.beginFill(0);
         this.body_mc.graphics.drawRect(-23,-115,46,115);
         this.body_mc.graphics.endFill();
         this.body_mc.visible = false;
         addChild(this.body_mc);
         addEventListener(Event.REMOVED_FROM_STAGE,dispose);
      }
      
      private function deriveActionName() : String
      {
         var n:String = this.getQualifiedClassName ? String(this.getQualifiedClassName()) : "";
         var dot:int = n.lastIndexOf(".");
         return dot >= 0 ? n.substring(dot + 1) : n;
      }
      
      private function swingKind() : String
      {
         var name:String = this.actionName ? this.actionName : "";
         if(name.indexOf("sk_jump") == 0)
         {
            return "p";
         }
         return name.indexOf("_k") >= 0 ? "k" : "p";
      }
      
      private function get swingFrame() : int
      {
         var lead:int = int(profile.hit) - 2;
         return lead > 1 ? lead : 1;
      }
      
      public function get isCharging() : Boolean
      {
         return Boolean(profile.pulse) && !released && !launched && !ended && chargeFrames > 0;
      }
      
      public function preparePulse(held:Boolean) : void
      {
         if(!profile.pulse || launched || ended)
         {
            return;
         }
         if(!held)
         {
            released = true;
         }
         var pose:int = Math.max(1,int(profile.hit) - 1);
         this.isPlay = released || currentFrame < pose;
         if(!released && currentFrame > pose)
         {
            gotoAndStop(pose);
         }
      }
      
      private function showCharge(r:*) : void
      {
         if(!chargeView)
         {
            chargeView = new Sprite();
            chargeView.mouseEnabled = false;
            chargeView.mouseChildren = false;
            r.char_ld.addChild(chargeView);
            chargeOrb = new EmperorOrb(ArmorRoot.emperorEffectScale(r));
            chargeView.addChild(chargeOrb);
         }
         var hand:Object = profile.pulseOrigin;
         chargeView.x = r.px + r.dir * Number(hand.x) * r.scale;
         chargeView.y = r.py + r.pz + Number(hand.y) * r.scale;
         chargeOrb.radius = 14 * (1 + chargeFrames / 64 * 1.6) * ArmorRoot.emperorEffectScale(r);
         chargeOrb.draw(chargeTicks,true);
      }
      
      private function hideCharge() : void
      {
         if(chargeRole)
         {
            ArmorAudio.endCharge(chargeRole);
         }
         chargeRole = null;
         ArmorDisplay.release(chargeView);
         chargeView = null;
         chargeOrb = null;
      }
      
      public function step() : void
      {
         var r:* = this.roleCon;
         if(!r || ended || r.isDie || r.act_mc !== this)
         {
            return;
         }
         if(profile.pulse && !released && !launched && Main.mainMc.emperorPulseHeld(r))
         {
            ++chargeTicks;
            chargeFrames = Math.min(64,chargeFrames + 3);
            chargeRole = r;
            ArmorAudio.charge(r,chargeFrames / 64);
            if(currentFrame >= int(profile.hit) - 1)
            {
               this.isPlay = false;
               showCharge(r);
               previous = 0;
               return;
            }
         }
         var f:int = currentFrame;
         if(f == previous)
         {
            return;
         }
         previous = f;
         if(profile.hop && !hopStarted && !r.inAir && f >= int(profile.hop.at))
         {
            hopStarted = true;
            r.moveCon.start_move_Y1({
               "type":"Y1",
               "Vx":0,
               "Vy":Number(profile.hop.vy),
               "Va":0,
               "Vg":Number(profile.hop.gravity),
               "flag_end":"",
               "action_end":"",
               "action_link":""
            });
         }
         if(!swung && f >= swingFrame)
         {
            swung = true;
            ArmorAudio.swing(r,int(profile.combo),swingKind());
         }
         if(f >= profile.hit && !launched)
         {
            launched = true;
            hideCharge();
            ArmorAudio.melee(r,int(profile.combo),Boolean(profile.pulse),Boolean(profile.heavy));
            var boost:Number = r.roleName == "EM" ? Number(r.roleData.actList[r.action].damageRate) / 4.5 : 1;
            if(profile.pulse)
            {
               Main.mainMc.emperorPulse(r,{
                  "area":this.body_mc,
                  "damage":Number(profile.damage) / 90,
                  "hand":(profile.pulseReleaseOrigin ? profile.pulseReleaseOrigin : profile.pulseOrigin),
                  "charge":chargeFrames,
                  "visualPhase":chargeTicks
               });
            }
            else
            {
               hitbox = new ArmorHitbox(r,Number(profile.damage) * boost,profile.heavy,profile.reaction ? String(profile.reaction) : "",int(profile.hitStop));
            }
         }
         if(hitbox)
         {
            contacts = hitbox.contacts;
            var range:Number = profile.reach * r.scale / 1.2;
            hitbox.place(r.px,r.py + r.pz,r.dir == 1 ? -16 : -range,-120 * r.scale,range + 16,120 * r.scale + 18);
            var activeFrames:int = profile.activeFrames ? int(profile.activeFrames) : 4;
            if(f >= profile.hit + activeFrames)
            {
               hitbox.dispose();
               hitbox = null;
            }
         }
         if((!r.inAir || hopStarted) && (profile.driveFrames || f >= profile.hit - 2 && f <= profile.hit + 2))
         {
            var distance:Number = advancing ? Number(profile.advanceStep) : Number(profile.step);
            var weight:Number = Number(profile.driveFrames ? (profile.driveFrames[f] ? Number(profile.driveFrames[f]) : 0) : [0.12,0.24,0.3,0.22,0.12][f - profile.hit + 2]);
            var movement:Number = profile.drivePixels ? (profile.drivePixels[f] ? Number(profile.drivePixels[f]) : 0) : distance * weight;
            if(movement)
            {
               r.moveCon.doMoveX(ArmorCollision.limit(r,r.dir * movement));
            }
         }
         if(queued && f >= profile.chain)
         {
            finish(r,queued);
            return;
         }
         if(!r.inAir && f >= profile.recovery && r.wantsMeleeRecovery())
         {
            finish(r,"");
            return;
         }
         if(f >= totalFrames)
         {
            finish(r,"");
         }
      }
      
      public function requestNext(kind:String, advance:Boolean) : void
      {
         if(ended)
         {
            return;
         }
         queued = kind;
         queuedAdvance = advance;
         if(currentFrame >= profile.chain && this.roleCon.f_frz <= 0)
         {
            finish(this.roleCon,kind);
         }
      }
      
      public function cancel() : void
      {
         hideCharge();
         ended = true;
         queued = "";
         queuedAdvance = false;
         if(hitbox)
         {
            contacts = hitbox.contacts;
            hitbox.dispose();
            hitbox = null;
         }
      }
      
      private function finish(r:*, next:String) : void
      {
         ended = true;
         if(hitbox)
         {
            contacts = hitbox.contacts;
            hitbox.dispose();
            hitbox = null;
         }
         if(next)
         {
            r.beginMelee(next,int(profile.combo) % 5 + 1,queuedAdvance);
         }
         else
         {
            if(r.inAir)
            {
               r.exitMelee();
               return;
            }
            if(r.finishMeleeMovement())
            {
               return;
            }
            r.rememberMelee(int(profile.combo));
            r.actionSwitch({
               "end":"stand",
               "link":"",
               "isStop":false,
               "src":this
            });
         }
      }
      
      private function dispose(e:Event) : void
      {
         cancel();
      }
      
      public function snapshot() : Object
      {
         return {
            "contactStop":int(profile.hitStop),
            "electricPhase":chargeTicks,
            "chargeRadius":(chargeOrb ? chargeOrb.radius : 0),
            "charging":isCharging,
            "chargeFrames":chargeFrames,
            "chargeProgress":chargeFrames / 64,
            "chargeVisible":chargeView && chargeView.stage != null,
            "name":profile.name,
            "hitAt":profile.hit,
            "chainAt":profile.chain,
            "recoveryAt":profile.recovery,
            "damage":profile.damage,
            "reach":profile.reach,
            "step":(advancing ? profile.advanceStep : profile.step),
            "advancing":advancing,
            "combo":profile.combo,
            "queued":queued,
            "contacts":contacts,
            "phase":(currentFrame < profile.hit ? "蓄势" : (currentFrame < profile.hit + (profile.activeFrames ? int(profile.activeFrames) : 4) ? "命中" : "收招"))
         };
      }
   }
}

