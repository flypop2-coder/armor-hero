package
{
   import flash.display.MovieClip;
   import roleExt.Role;
   
   public class NativeArmorRole extends Role
   {
      
      private var pendingMove:String = "";
      
      private var pendingDirection:int = 0;
      
      private var pendingFrames:int = 0;
      
      private var pendingAttack:String = "";
      
      private var pendingAttackAdvance:Boolean = false;
      
      private var attackBufferFrames:int = 0;
      
      private var lastMelee:int = 0;
      
      private var meleeGrace:int = 0;
      
      private var audioClip:*;
      
      public function NativeArmorRole()
      {
         super();
      }
      
      public function skillSuperArmor() : Boolean
      {
         return !isDie && (roleName == "DT" || roleName == "HX" || roleName == "XA" || roleName == "EM") && action.indexOf("canon_") == 0;
      }
      
      override public function doHurt(hit:*, direction:*) : Boolean
      {
         if(!skillSuperArmor())
         {
            return super.doHurt(hit,direction);
         }
         var rate:Number = hit.damageRate ? Number(hit.damageRate) : 1;
         lifeCon.setLife(-Number(hit.damage) * Cfg.damage * rate);
         ArmorAudio.received(this);
         addPower(Number(hit.damage) * Cfg.powerInc1);
         Main.mainMc.armorImpact(this);
         if(isDie)
         {
            Main.mainMc.interruptEmperorSkill(this);
            clearLocomotionBuffer();
            actArr = [];
            actLinkArr = [];
            onFreezeEnd = null;
            onActEnd = null;
            f_frz = -1;
            moveCon.clearVar();
            actCon.doAction("die");
         }
         return true;
      }
      
      override public function setFreeze(frames:*) : *
      {
         if(!skillSuperArmor() || Number(frames) < 0)
         {
            return super.setFreeze(frames);
         }
      }
      
      public function requestLocomotion(name:String, direction:int = 0) : Boolean
      {
         if(isDie || isHurt || inAir || PageCfg.paused || action.indexOf("jump") == 0)
         {
            return false;
         }
         if(f_frz > 0 && !(act_mc is ArmorMeleeClip))
         {
            return false;
         }
         if(act_mc is ArmorMeleeClip)
         {
            cancelMelee();
            startLocomotion(name,direction);
            return true;
         }
         if(state == "attack")
         {
            if(!act_mc || act_mc.currentFrame < act_mc.totalFrames - 5)
            {
               return false;
            }
            pendingFrames = 7;
            pendingMove = name;
            pendingDirection = direction;
            return true;
         }
         startLocomotion(name,direction);
         return true;
      }
      
      private function startLocomotion(name:String, direction:int) : void
      {
         if(name != "jump")
         {
            pendingAttack = "";
            attackBufferFrames = 0;
         }
         if(name == "jump" && direction != 0)
         {
            name = action == "dash_f" && direction == dir ? "jump_far" : "jump_f";
            setDir(direction);
         }
         if(name == "dodge_f" && direction != 0)
         {
            setDir(direction);
         }
         lastMelee = 0;
         meleeGrace = 0;
         pendingMove = "";
         pendingFrames = 0;
         actArr = [];
         actLinkArr = [];
         actCon.doAction(name);
      }
      
      public function clearLocomotionBuffer() : void
      {
         pendingMove = "";
         pendingDirection = 0;
         pendingFrames = 0;
         pendingAttack = "";
         pendingAttackAdvance = false;
         attackBufferFrames = 0;
         lastMelee = 0;
         meleeGrace = 0;
         if(act_mc is ArmorMeleeClip)
         {
            ArmorMeleeClip(act_mc).queued = "";
            ArmorMeleeClip(act_mc).queuedAdvance = false;
         }
      }
      
      public function cancelMelee() : void
      {
         clearLocomotionBuffer();
         actArr = [];
         actLinkArr = [];
         if(act_mc is ArmorMeleeClip)
         {
            ArmorMeleeClip(act_mc).cancel();
            onFreezeEnd = null;
            onActEnd = null;
            f_frz = -1;
         }
      }
      
      public function exitMelee() : void
      {
         var active:Boolean = act_mc is ArmorMeleeClip;
         var airborne:Boolean = inAir;
         var vx:Number = Number(moveCon.Vx);
         var vy:Number = Number(moveCon.Vy);
         cancelMelee();
         if(active)
         {
            actCon.doAction(airborne ? "jump" : "stand");
            if(airborne)
            {
               act_mc.gotoAndPlay(4);
               moveCon.Vx = vx;
               moveCon.Vy = vy;
            }
         }
      }
      
      public function finishMeleeMovement() : Boolean
      {
         if(!pendingMove)
         {
            return false;
         }
         startLocomotion(pendingMove,pendingDirection);
         return true;
      }
      
      public function preferMeleeMovement(direction:int = 0) : void
      {
         if(act_mc is ArmorMeleeClip)
         {
            ArmorMeleeClip(act_mc).queued = "";
         }
         if(pendingMove == "jump")
         {
            if(direction)
            {
               pendingDirection = direction;
            }
         }
         else
         {
            pendingMove = "";
            pendingFrames = 0;
            pendingAttack = "";
            attackBufferFrames = 0;
         }
      }
      
      public function wantsMeleeRecovery() : Boolean
      {
         if(pendingMove)
         {
            return true;
         }
         if(!keyCon || inAir)
         {
            return false;
         }
         var intent:Object = keyCon.checkPressAction();
         return Boolean(intent) && (intent.act == "walk_f" || intent.act == "turn" || intent.act == "squat");
      }
      
      public function rememberMelee(combo:int) : void
      {
         lastMelee = inAir ? 0 : combo;
         meleeGrace = lastMelee > 0 ? 8 : 0;
      }
      
      public function requestMelee(kind:String, advancing:Boolean = false) : Boolean
      {
         if(isDie || isHurt || PageCfg.paused)
         {
            return false;
         }
         if(pendingMove == "jump" || !inAir && action.indexOf("jump") == 0)
         {
            pendingAttack = kind;
            pendingAttackAdvance = advancing;
            attackBufferFrames = 24;
            return true;
         }
         if(act_mc is ArmorMeleeClip)
         {
            pendingMove = "";
            pendingFrames = 0;
            ArmorMeleeClip(act_mc).requestNext(kind,advancing);
            return true;
         }
         if(state == "attack" || f_frz > 0)
         {
            return false;
         }
         beginMelee(kind,meleeGrace > 0 ? lastMelee % 5 + 1 : 1,advancing);
         return true;
      }
      
      public function beginMelee(kind:String, combo:int, advancing:Boolean = false) : void
      {
         actArr = [];
         actLinkArr = [];
         lastMelee = 0;
         meleeGrace = 0;
         var actionName:String = inAir ? (kind == "p" ? "sk_jump_p" : "sk_jump_k") : "sk_" + kind + combo;
         if(!inAir && advancing)
         {
            actionName = "sk_step_" + kind + (combo == 1 ? "" : String(combo));
         }
         actCon.doAction(actionName);
         if(act_mc is ArmorMeleeClip)
         {
            ArmorMeleeClip(act_mc).advancing = advancing && !inAir;
         }
      }
      
      public function requestMartial(actionName:String) : Boolean
      {
         if(isDie || isHurt || inAir || f_frz > 0 || PageCfg.paused || state == "attack")
         {
            return false;
         }
         lastMelee = 0;
         meleeGrace = 0;
         actArr = [];
         actLinkArr = [];
         actCon.doAction(actionName);
         return true;
      }
      
      override public function process(event:*) : *
      {
         var waiting:Boolean = f_frz > 0 || PageCfg.paused;
         var idleBefore:MovieClip = act_mc is ArmorIdleClip ? act_mc : null;
         var wrapIdle:Boolean = Boolean(idleBefore) && idleBefore.currentFrame == idleBefore.totalFrames;
         var result:* = super.process(event);
         if(!waiting && wrapIdle && act_mc === idleBefore && action == "stand")
         {
            idleBefore.gotoAndStop(1);
         }
         if(!waiting && audioClip !== act_mc)
         {
            audioClip = act_mc;
            ArmorAudio.motion(this,action);
         }
         if(!waiting)
         {
            if(isDie || isHurt || inAir || action.indexOf("canon_") == 0 || act_mc is EmperorGuardClip)
            {
               lastMelee = 0;
               meleeGrace = 0;
            }
            else if(meleeGrace > 0)
            {
               --meleeGrace;
            }
         }
         if(!waiting && act_mc is ArmorMeleeClip)
         {
            ArmorMeleeClip(act_mc).step();
         }
         if(!waiting && pendingMove)
         {
            if(isDie || isHurt || inAir || --pendingFrames <= 0)
            {
               clearLocomotionBuffer();
            }
            else if(state != "attack")
            {
               startLocomotion(pendingMove,pendingDirection);
            }
         }
         if(!waiting && pendingAttack)
         {
            if(isDie || isHurt || --attackBufferFrames <= 0)
            {
               pendingAttack = "";
               attackBufferFrames = 0;
            }
            else if(!pendingMove && (inAir || state != "attack" && action.indexOf("jump") != 0))
            {
               var next:String = pendingAttack;
               var advance:Boolean = pendingAttackAdvance;
               pendingAttack = "";
               attackBufferFrames = 0;
               beginMelee(next,1,advance);
            }
         }
         return result;
      }
      
      override public function onDie() : *
      {
         clearLocomotionBuffer();
         return super.onDie();
      }
      
      override public function setLife(value:Number, maximum:* = null, bar:* = null) : *
      {
         lifeCon = new ArmorLifeControl(this);
         lifeCon.stateBar = bar;
         lifeCon.onDie = onDie;
         lifeCon.lifeMax = maximum ? maximum : value;
         lifeCon.life = value;
      }
   }
}

