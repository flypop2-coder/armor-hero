package roleExt.EM
{
   import flash.display.MovieClip;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import roleData.Data_EM;
   
   public class Role_EM extends NativeArmorRole
   {
      
      private var guardCooldown:int = 0;
      
      private var guardClip:EmperorGuardClip;
      
      public function Role_EM()
      {
         super();
         isHero = true;
         scale = 1.2;
         preName = "EM";
         class_RoleData = Data_EM;
         class_ActionFunc = ActionFunc;
         class_MoveControl = ArmorSolidMovement;
         damageRate = 4.5;
         vRate_x = 1.23;
         vRate_y = 1.3;
      }
      
      public function resetGuardCooldown() : void
      {
         guardCooldown = 0;
      }
      
      override public function onDie() : *
      {
         var shielding:Boolean = act_mc is EmperorGuardClip;
         guardCooldown = 0;
         clearLocomotionBuffer();
         var result:* = super.onDie();
         if(shielding)
         {
            actArr = [];
            actLinkArr = [];
            moveCon.clearVar();
            actCon.doAction("die");
         }
         return result;
      }
      
      public function guardState() : Object
      {
         var info:Object = act_mc is EmperorGuardClip ? EmperorGuardClip(act_mc).snapshot() : {
            "name":"极光盾",
            "active":false,
            "remaining":0,
            "blocks":0,
            "flash":0,
            "stationary":true
         };
         info.cooldown = guardCooldown;
         return info;
      }
      
      override public function requestLocomotion(name:String, direction:int = 0) : Boolean
      {
         if(name == "dodge_f")
         {
            if(isDie || isHurt || inAir || PageCfg.paused || action.indexOf("jump") == 0)
            {
               return false;
            }
            if(act_mc is EmperorGuardClip)
            {
               return true;
            }
            cancelMelee();
            clearLocomotionBuffer();
            moveCon.clearVar();
            actArr = [];
            actLinkArr = [];
            onFreezeEnd = null;
            onActEnd = null;
            f_frz = -1;
            Main.mainMc.interruptEmperorSkill(this);
            if(direction != 0)
            {
               setDir(direction);
            }
            actCon.doAction("dodge_f");
            guardCooldown = 0;
            return true;
         }
         return super.requestLocomotion(name,direction);
      }
      
      override public function doHurt(hit:*, direction:*) : Boolean
      {
         if(isDie)
         {
            return false;
         }
         if(act_mc is EmperorGuardClip && EmperorGuardClip(act_mc).block(int(direction)))
         {
            return true;
         }
         var rate:Number = hit.damageRate ? Number(hit.damageRate) : 1;
         lifeCon.setLife(-Number(hit.damage) * Cfg.damage * rate);
         ArmorAudio.received(this);
         addPower(Number(hit.damage) * Cfg.powerInc1);
         Main.mainMc.armorImpact(this);
         return true;
      }
      
      override public function setFreeze(frames:*) : *
      {
         if(Number(frames) < 0 || isDie)
         {
            super.setFreeze(frames);
         }
      }
      
      override public function doHit(hit:*) : *
      {
         if(act_mc is ArmorMeleeClip && hit.hitName == "armor_melee" && !hit.roleNotStop)
         {
            if(f_frz < 0)
            {
               super.setFreeze(hit.stopTime);
            }
            return;
         }
         return super.doHit(hit);
      }
      
      override public function process(event:*) : *
      {
         if(!PageCfg.paused && guardCooldown > 0)
         {
            --guardCooldown;
         }
         if(!PageCfg.paused && act_mc is EmperorGuardClip)
         {
            EmperorGuardClip(act_mc).prepare(Main.mainMc.emperorGuardHeld(this));
            if(EmperorGuardClip(act_mc).active)
            {
               guardCooldown = Math.max(guardCooldown,14);
            }
         }
         if(!PageCfg.paused && f_frz <= 0 && act_mc is ArmorMeleeClip)
         {
            ArmorMeleeClip(act_mc).preparePulse(Main.mainMc.emperorPulseHeld(this));
         }
         var result:* = super.process(event);
         if(act_mc is EmperorGuardClip)
         {
            if(guardClip !== act_mc)
            {
               guardClip = act_mc as EmperorGuardClip;
               guardCooldown = 24;
               moveCon.clearVar();
            }
            if(!PageCfg.paused)
            {
               guardClip.step();
            }
         }
         else
         {
            guardClip = null;
         }
         if(!isDie && act_mc)
         {
            if(!act_mc.bodyInf_mc)
            {
               act_mc.bodyInf_mc = {
                  "hitable":true,
                  "hardBody":true,
                  "nohurt":false,
                  "canPass":false
               };
            }
            act_mc.bodyInf_mc.canPass = false;
         }
         return result;
      }
      
      override public function checkHit(hit:Object) : *
      {
         if(action.indexOf("sk_k") == 0 || action == "sk_fk" || action == "sk_turn_k" || action == "sk_jump_k" || action == "sk_dfk" || action == "sk_fdfk")
         {
            Main.mainMc.emperorPulse(this,hit);
            return;
         }
         if(scale > 1.25 && action.indexOf("sk_") == 0 && hit.area)
         {
            var original:MovieClip = hit.area as MovieClip;
            var box:Rectangle = original.getBounds(original);
            var floor:Point = original.globalToLocal(act_mc.localToGlobal(new Point(0,0)));
            var force:MovieClip = new MovieClip();
            force.alpha = 0;
            force.mouseEnabled = false;
            force.graphics.beginFill(16777215);
            force.graphics.drawRect(box.x,box.y,box.width,Math.max(box.height,floor.y - box.y));
            force.graphics.endFill();
            original.addChild(force);
            hit.area = force;
         }
         return super.checkHit(hit);
      }
   }
}

