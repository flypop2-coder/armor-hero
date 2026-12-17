package _core.role
{
   import _core.*;
   import _core._func.*;
   import _core._hitCheck.*;
   import _core.effLoader.*;
   import _core.keyControl.*;
   import _core.mcObj.*;
   import _core.role.AI.*;
   import _core.role.action.*;
   import _core.role.move.*;
   import _core.skObjCommon.*;
   import _fw.util.*;
   import colorChange.ColorChanger;
   import flash.display.*;
   import flash.events.*;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.utils.*;
   
   public class RoleControl extends MovieClip
   {
      
      public var act_f:Number;
      
      public var McCon:MCControl;
      
      public var px:int;
      
      public var isHit:Boolean = false;
      
      public var bodyHei:int = 100;
      
      public var class_SkObjLoader:*;
      
      public var class_AIControl:*;
      
      public var Vy_jump:Number = 35;
      
      public var py:int;
      
      public var roleName:String;
      
      public var pz:int;
      
      public var action:String = "stand";
      
      public var AICon:*;
      
      public var powerCon:PowerControl;
      
      public var bodyWid_half:int = 50;
      
      public var isHero:Boolean;
      
      public var class_RoleData:*;
      
      public var class_LifeControl:*;
      
      public var moveCon2:MoveControl_timeline;
      
      public var moveCon3:MoveControl_area;
      
      public var act_mc:MovieClip;
      
      public var actArr:Array;
      
      public var actFunc:*;
      
      public var inControl:Boolean = true;
      
      public var dir:int = 1;
      
      public var state:String = "stand";
      
      public var class_AIData:*;
      
      public var keyCon:KeyControl;
      
      public var isPlayer:Boolean;
      
      public var opp:RoleControl;
      
      public var Va:Number = 3;
      
      public var Vg:Number;
      
      public var class_MCControl:*;
      
      public var v_dash_f:Number = 10;
      
      public var lifeCon:LifeControl;
      
      public var damageRate:Number = 1;
      
      public var hurtCon:HurtControl;
      
      public var hitCon:HitControl;
      
      public var isDie:Boolean = false;
      
      public var vRate_x:Number = 1;
      
      public var vRate_y:Number = 1.3;
      
      public var char_ld:MovieClip;
      
      public var class_StateControl:*;
      
      public var comboCon:*;
      
      public var actLinkArr:Array;
      
      public var isUseDataMC:Boolean = false;
      
      public var px0:int;
      
      public var showName:String = "";
      
      public var stateCon:StateControl;
      
      public var oppArr:Array;
      
      public var headShowName:*;
      
      public var startAction:String = "stand";
      
      public var roleData:*;
      
      public var class_KeyControl:*;
      
      public var scale:Number = 1;
      
      public var moveTimeLine:Move2;
      
      public var class_ActionFunc:*;
      
      public var pos_mc:*;
      
      public var Vx_jump:Number = 17;
      
      public var damage:Number;
      
      public var class_ComboControl:*;
      
      public var dataCon:DataControl;
      
      public var hitCount_mc:*;
      
      public var skObjCon:SkObjLoader;
      
      public var actCon:ActionControl;
      
      public var class_HitControl:*;
      
      public var swfMC:*;
      
      public var mc:MovieClip;
      
      public var class_ActionControl:*;
      
      public var onFreezeEnd:Function;
      
      public var callBack_die:Function;
      
      public var onActEnd:Function;
      
      public var actHistory:Array;
      
      public var Vx_jumpFar:Number = 25;
      
      public var skObjSwfName:String;
      
      public var stateBar:*;
      
      public var landY:Number = 0;
      
      public var f_frz:Number = -1;
      
      public var preName:String;
      
      public var class_HurtControl:*;
      
      public var moveCon:*;
      
      public var class_DataControl:*;
      
      public var class_MoveControl:*;
      
      public var v_walk:Number = 5;
      
      public var inAir:Boolean = false;
      
      public function RoleControl()
      {
         §§push(§§findproperty(oppArr));
         if(false)
         {
            throw ~0x22;
         }
         §§pop().oppArr = [];
         Vg = Cfg.Vg;
         if(!Boolean(this))
         {
            if(true < (0x74 & -37))
            {
            }
            if(64 << 0 > 109 - 77)
            {
            }
            switch(-11)
            {
            }
         }
         actArr = [];
         actLinkArr = [];
         §§push(§§findproperty(actHistory));
         §§push([]);
         if(!typeof (-125 ^ -57))
         {
            if(~-97 == 79 >> 0)
            {
            }
            true;
         }
         §§pop().actHistory = §§pop();
         super();
      }
      
      public function addPower_attack(param1:int) : void
      {
         var _loc2_:* = NaN;
         if(powerCon)
         {
            §§push(roleData.actList);
            if(!typeof (69 + -23))
            {
               switch(112)
               {
               }
               switch(114)
               {
               }
               if(!(0x1E & 0x18))
               {
               }
            }
            if(§§pop()[action].hasOwnProperty("powerIncRate"))
            {
               §§push(0);
               if(!true)
               {
                  switch(81)
                  {
                  }
               }
               _loc2_ = §§pop();
               _loc2_ = Number(roleData.actList[action].powerIncRate);
               powerCon.addPower(param1 * _loc2_);
            }
            else if(roleData.actList[action].level < 30 || Cfg.isPKmode)
            {
               powerCon.addPower(param1);
            }
         }
      }
      
      public function checkComboActive(param1:String, param2:String) : Boolean
      {
         §§push(this);
         if(!Boolean(~-17))
         {
            if(~0x42 <= -13 << 2)
            {
            }
            switch(-37)
            {
            }
            switch(19)
            {
            }
         }
         §§push(roleData);
         if(!this)
         {
            switch(-40)
            {
            }
         }
         if(§§pop().isComboActiveAll)
         {
            return true;
         }
         if(roleData.comboActiveList[param1])
         {
            if(roleData.comboActiveList[param1].indexOf(param2) == -1)
            {
               return false;
            }
            if(!(Boolean(42 + -124)))
            {
               return 30 + -79;
            }
            return true;
         }
         return false;
      }
      
      public function setInf(param1:*, param2:*, param3:*, param4:*) : *
      {
         if(!(-128 << 0))
         {
            if(-27 + -6 == (0x10 & -104))
            {
            }
            switch(79)
            {
            }
            return -32 ^ -109;
         }
         moveCon.setPos(param1,param2);
         if(param3 != action)
         {
            §§push(actCon);
            if(!(-116 | 0x22))
            {
               -71 << 0;
               if(-119 << 1)
               {
               }
            }
            §§pop().toAction(param3);
         }
         if(!typeof true)
         {
            switch(-29)
            {
            }
         }
         §§push(act_mc);
         if(!(-103 ^ -82))
         {
            switch(4)
            {
            }
            switch(25)
            {
            }
         }
         §§pop().gotoAndStop(param4);
      }
      
      public function setAI() : void
      {
         if(!class_AIControl)
         {
            class_AIControl = AIControl;
         }
         AICon = new class_AIControl();
         AICon.setVar(this);
         if(!class_AIData)
         {
            class_AIData = AIData;
         }
         var _loc1_:* = new class_AIData();
         if(!~-68)
         {
            -124 + 8;
            if(~0x7B > true)
            {
            }
            switch(25)
            {
            }
         }
         AICon.init(_loc1_);
         AICon.start();
      }
      
      public function toAction_end(param1:String, param2:Number = 1) : *
      {
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         §§push(null);
         if(!(92 >> 3))
         {
            if(!(-82 >> 2))
            {
            }
            if(!~-51)
            {
            }
         }
         var _loc5_:String = §§pop();
         if(param1 == "")
         {
            return;
         }
         clearAction();
         if(param1 == "remove")
         {
            remove();
            return;
         }
         if(Cfg.isPlatformMode)
         {
            if(inAir)
            {
            }
         }
         if(Cfg.isCheckSide)
         {
            _loc3_ = CheckSideByRole.call(this);
            moveCon.changeSide(_loc3_);
         }
         if(isPlayer)
         {
            §§push(keyCon.checkPressAction());
            if(!typeof (-37 & 0x42))
            {
               if(!(17 + 26))
               {
               }
            }
            _loc4_ = §§pop();
            if(_loc4_.act)
            {
               toAction(_loc4_.act,"normal",_loc4_.dir);
               if(false)
               {
                  switch(-84)
                  {
                  }
               }
            }
            else
            {
               if(!this)
               {
                  if((-62 | -127) <= -115 >> 3)
                  {
                  }
                  return -116 ^ 0x1F;
               }
               toAction_link(param1);
            }
         }
         else
         {
            _loc5_ = AICon.checkAct();
         }
         if(onActEnd != null)
         {
            if(!(Boolean(116 >> 0)))
            {
               if(71 - -128 >= true)
               {
               }
            }
            onActEnd();
            onActEnd = null;
            return;
         }
      }
      
      public function onDie() : *
      {
         if(!(-95 | 0x3C))
         {
            if(!(-108 >> 2))
            {
            }
            switch(94)
            {
            }
            if(!(-3 << 2))
            {
            }
         }
         §§push(§§findproperty(isDie));
         §§push(true);
         if(!(-39 << 2))
         {
            if(37 + 112 !== -13 - -78)
            {
            }
            if(true !== -123 + 59)
            {
            }
            switch(-65)
            {
            }
         }
         §§pop().isDie = §§pop();
         if(!(Boolean(0x4F & -74)))
         {
            switch(113)
            {
            }
            switch(-14)
            {
            }
         }
         §§push(§§findproperty(trace));
         if(!Boolean(~0x58))
         {
            if(19 - 99 == -42 >> 3)
            {
            }
            if(!(-106 ^ 0x4A))
            {
            }
            switch(-123)
            {
            }
         }
         §§push("DIE===============");
         if(!typeof (0x2A & -49))
         {
            switch(-6)
            {
            }
         }
         §§pop().trace(§§pop());
      }
      
      public function decPower(param1:Number) : void
      {
         §§push(powerCon);
         if(false)
         {
            switch(38)
            {
            }
            switch(-97)
            {
            }
            if(81 >> 0 < -84 >> 0)
            {
            }
         }
         if(§§pop())
         {
            §§push(powerCon.power - param1);
            if(false)
            {
               if(-124 ^ -115)
               {
               }
            }
            §§push(0);
            if(!typeof this)
            {
               if(125 - 17)
               {
               }
            }
            if(§§pop() < §§pop())
            {
               if(!(-75 - -8))
               {
                  switch(1)
                  {
                  }
                  if(49 << 1 <= true)
                  {
                  }
               }
               return;
            }
            powerCon.power -= param1;
            return;
         }
      }
      
      public function move_Y1(param1:Object) : *
      {
         §§push(GameMain.self.inPlayBack);
         if(false)
         {
            true;
         }
         if(§§pop())
         {
            return;
         }
         var _loc2_:* = param1;
         _loc2_.Vx = param1.Vx * dir;
         §§push(_loc2_);
         §§push(param1.Vy);
         if(!(-103 << 2))
         {
            if(true < 41 << 1)
            {
            }
         }
         §§push(-§§pop());
         if(!(-65 & 0x31))
         {
            if(-89 - -33)
            {
            }
            if(true > (-66 ^ 0x72))
            {
            }
            -124 >> 3;
         }
         §§pop().Vy = §§pop();
         if(_loc2_.Va == -999)
         {
            _loc2_.Va = Va;
         }
         if(_loc2_.Vg == -999)
         {
            _loc2_.Vg = Vg;
         }
         moveCon.start_move_Y1(_loc2_);
      }
      
      public function setSkObj(param1:MovieClip) : *
      {
         if(!typeof (121 << 3))
         {
            if(-125 << 0 > this)
            {
            }
            if(false)
            {
            }
            throw true;
         }
         §§push(skObjCon);
         §§push(param1);
         if(!(Boolean(53 << 0)))
         {
            return ~-79;
         }
         §§pop().init(§§pop(),this);
      }
      
      public function get isHurt() : Boolean
      {
         §§push(action);
         if(!typeof (0x23 | -80))
         {
            true;
            switch(-125)
            {
            }
         }
         §§push("hurt_b1");
         if(!(Boolean(14 - -87)))
         {
            switch(-13)
            {
            }
         }
         var _temp_1:* = §§pop() == §§pop();
         §§push(_temp_1);
         if(!_temp_1)
         {
            if(!this)
            {
               true;
               if((-62 ^ 0x0B) < true)
               {
               }
               switch(-39)
               {
               }
            }
            §§pop();
            §§push(action == "hurt_a1");
         }
         if(§§pop())
         {
            if(!(Boolean(26 + -114)))
            {
               if(this === (0x28 & -83))
               {
               }
            }
            return true;
         }
         return false;
      }
      
      public function get isFreeze() : Boolean
      {
         §§push(this);
         if(!typeof (2 | 0x2E))
         {
            switch(-97)
            {
            }
         }
         §§push(f_frz);
         §§push(0);
         if(!(33 - -78))
         {
            if(true === -1 - -75)
            {
            }
            switch(-63)
            {
            }
         }
         if(§§pop() > §§pop() || FrameControl.fNum > 0)
         {
            if(!true)
            {
               switch(8)
               {
               }
               return 35 >> 1;
            }
            return true;
         }
         return false;
      }
      
      public function setLife(param1:Number, param2:* = null, param3:* = null) : *
      {
         §§push(this);
         if(false)
         {
            switch(-42)
            {
            }
         }
         lifeCon = new LifeControl(this);
         §§push(lifeCon);
         §§push(param3);
         if(!Boolean(this))
         {
            if(26 >> 3 <= this)
            {
            }
         }
         §§pop().stateBar = §§pop();
         if(!param2)
         {
            param2 = param1;
         }
         lifeCon.onDie = onDie;
         if(!typeof this)
         {
            switch(-95)
            {
            }
            return this;
         }
         lifeCon.lifeMax = param2;
         lifeCon.life = param1;
      }
      
      public function process(param1:*) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:* = undefined;
         §§push(FrameControl);
         if(!(0x61 | -53))
         {
            switch(-41)
            {
            }
            if(this === -76 >> 3)
            {
            }
            if(46 >> 2 >= -79 + 41)
            {
            }
         }
         if(§§pop().fNum > 0)
         {
            return;
         }
         if(f_frz > 0)
         {
            var _loc4_:* = §§findproperty(f_frz);
            var _loc5_:Number = _loc4_.f_frz - 1;
            _loc4_.f_frz = _loc5_;
            if(isHurt)
            {
               moveCon.move_hitFrezze();
            }
            return;
         }
         if(f_frz == 0)
         {
            if(Boolean(onFreezeEnd))
            {
               onFreezeEnd();
            }
            f_frz = -1;
            moveCon.init_move_hitFrezze();
         }
         act_f = act_mc.currentFrame;
         McCon.process();
         actCon.process();
         moveCon.process();
         moveCon2.process();
         if(AICon)
         {
            AICon.process();
         }
         if(actArr.length > 0)
         {
            _loc3_ = actArr.shift();
            toAction(_loc3_[0],_loc3_[1],_loc3_[2]);
         }
         else if(actLinkArr.length > 0)
         {
            toAction_link(actLinkArr.shift());
         }
      }
      
      public function remove() : *
      {
         trace("remove===============");
         if(this.isHero)
         {
            §§push(Boolean(keyCon));
            if(!(-95 & -99))
            {
               if((-120 & -105) != -47 >> 3)
               {
               }
            }
            if(§§pop() && Boolean(keyCon.stage))
            {
               removeChild(keyCon);
            }
         }
         else
         {
            if(!typeof (110 >> 3))
            {
               if(97 >> 3 <= true)
               {
               }
            }
            GameMain.checkAddItem(this);
            mc.parent.removeChild(mc);
            parent.removeChild(this);
         }
         GameMain.self.removeChar(this);
         if(isDie && callBack_die != null)
         {
            callBack_die();
         }
      }
      
      public function checkSkillActive(param1:String) : Boolean
      {
         if(roleData.isActionActiveAll)
         {
            if(!(43 >> 2))
            {
               switch(47)
               {
               }
               switch(42)
               {
               }
            }
            return true;
         }
         §§push(roleData.actionActiveList.indexOf(param1));
         §§push(-1);
         if(!true)
         {
            if((0x46 & 0x56) >= -17 - -107)
            {
            }
            if(this == -66 + -94)
            {
            }
            throw 0x51 & 0x2B;
         }
         if(§§pop() == §§pop())
         {
            if(!this)
            {
               if((0x15 | 0x2E) <= true)
               {
               }
               switch(-119)
               {
               }
            }
            return false;
         }
         return true;
      }
      
      public function setPos(param1:Number, param2:Number) : void
      {
         §§push(this);
         if(!(-5 << 2))
         {
            if(true > true)
            {
            }
            if(true >= ~-8)
            {
            }
         }
         if(!typeof true)
         {
            switch(-95)
            {
            }
         }
         §§push(moveCon);
         if(false)
         {
            switch(-67)
            {
            }
         }
         §§push(param1);
         if(!~-66)
         {
            if(28 - -124 >= 123 + 9)
            {
            }
         }
         §§pop().setPos(§§pop(),param2);
      }
      
      public function addObj(param1:*, param2:String, param3:String = "") : void
      {
         §§push(Pos.LtoL(param1,GameMain.skObj_ld));
         if(!typeof (-5 >> 3))
         {
            switch(75)
            {
            }
            if(12 + -103 <= 57 >> 0)
            {
            }
         }
         var _loc4_:* = §§pop();
         if(param3 == "")
         {
            if(GameMain.srcMap[skObjSwfName])
            {
               §§push(skObjSwfName);
               if(!(80 >> 1))
               {
                  switch(-115)
                  {
                  }
                  if(true == (0x3A & 0x51))
                  {
                  }
                  if(~-111)
                  {
                  }
               }
               param3 = §§pop();
            }
            else
            {
               §§push(roleName);
               if(!(0x2F | 0x11))
               {
                  throw 62 + -45;
               }
               param3 = §§pop();
            }
         }
         skObjCon.addObj(param2,_loc4_.x,_loc4_.y,dir,param3);
      }
      
      public function toAction(param1:String, param2:String = "noraml", param3:Number = 0) : *
      {
         var _loc4_:* = undefined;
         var _loc5_:* = undefined;
         var _loc6_:* = undefined;
         if(param1.indexOf("|") != -1)
         {
            _loc4_ = param1.split("|");
            _loc5_ = _loc4_[0];
            _loc6_ = _loc4_[1];
            if(_loc5_ != "")
            {
               actCon.toAction(_loc5_,param2,param3);
            }
            if(_loc6_ != "")
            {
               gotoFlag(_loc6_);
            }
         }
         else
         {
            §§push(actCon);
            if(!this)
            {
               if(22 << 2 > 52 >> 0)
               {
               }
            }
            §§push(param1);
            §§push(param2);
            if(!(39 + 76))
            {
               if(91 << 3 >= true)
               {
               }
            }
            §§push(param3);
            if(!Boolean(~0x56))
            {
               if(-10 + -26 <= 123 >> 1)
               {
               }
               if(-102 >> 3)
               {
               }
               if(-83 | -98)
               {
               }
            }
            §§pop().toAction(§§pop(),§§pop(),§§pop());
         }
      }
      
      public function preAction() : *
      {
      }
      
      public function getComboData2(param1:String) : *
      {
         §§push(this);
         if(!(Boolean(42 >> 3)))
         {
            switch(-102)
            {
            }
            this;
            if(125 << 2)
            {
            }
         }
         var _loc2_:* = roleData.comboDataArray;
         §§push(§§findproperty(trace));
         §§push("getComboData：：：：：：：：：：：：" + param1);
         if(!(-36 << 2))
         {
            switch(95)
            {
            }
         }
         §§pop().trace(§§pop() + "   " + _loc2_ + "   " + roleData.comboData2.comboName);
         if(_loc2_)
         {
            return _loc2_;
         }
         return null;
      }
      
      public function setDir(param1:int) : *
      {
         §§push(§§findproperty(dir));
         if(!(69 - -120))
         {
            return 23 - 32;
         }
         §§pop().dir = param1;
         §§push(Boolean(act_mc) && Boolean(act_mc.stage));
         if(!(-74 >> 2))
         {
            switch(-96)
            {
            }
         }
         if(§§pop())
         {
            §§push(act_mc);
            §§push(scale);
            if(!true)
            {
               if(!(70 + 52))
               {
               }
               if((0x39 | 9) < this)
               {
               }
            }
            §§push(§§pop() * dir);
            if(!typeof ~0x10)
            {
               if((-36 | -67) >= ~0x30)
               {
               }
            }
            §§pop().scaleX = §§pop();
         }
      }
      
      public function getState(param1:String) : String
      {
         if(!(Boolean(49 + -8)))
         {
            switch(-95)
            {
            }
            switch(-74)
            {
            }
            switch(106)
            {
            }
         }
         §§push(roleData);
         if(!typeof (3 + -125))
         {
            return 97 << 0;
         }
         §§push(§§pop().actList);
         if(!typeof (-45 << 3))
         {
            if(43 + -105 == -53 - -104)
            {
            }
         }
         var _loc2_:Object = §§pop();
         §§push(_loc2_);
         if(!typeof this)
         {
            switch(-35)
            {
            }
         }
         if(!§§pop()[param1])
         {
            return "none";
         }
         §§push(_loc2_);
         if(!(-26 & -5))
         {
            switch(-115)
            {
            }
         }
         return §§pop()[param1].state[0];
      }
      
      public function clearAction() : *
      {
         §§push(§§findproperty(action));
         if(!(Boolean(-6 ^ 0x75)))
         {
            if(77 << 2 != ~0x21)
            {
            }
         }
         §§push("stand");
         if(!typeof ~-32)
         {
            if(-112 >> 0 > (0x7D ^ -39))
            {
            }
            if(!(112 - 13))
            {
            }
         }
         §§pop().action = §§pop();
         §§push(§§findproperty(state));
         §§push("normal");
         if(true)
         {
         }
         §§pop().state = §§pop();
         inAir = false;
         if(this)
         {
         }
         isHit = false;
      }
      
      public function updateOppList(param1:*) : void
      {
         §§push(this);
         if(!(-120 | -128))
         {
            if(-63 - -35 >= true)
            {
            }
         }
         §§push(§§findproperty(oppArr));
         §§push(param1);
         if(false)
         {
            if(!(-40 ^ -116))
            {
            }
            if(~0x0C === (-20 ^ 0x1A))
            {
            }
         }
         §§pop().oppArr = §§pop();
         if(!(-86 ^ -88))
         {
            switch(-8)
            {
            }
         }
         if(this.isHero)
         {
            if(!(17 + 53))
            {
               switch(54)
               {
               }
               if(!(-36 + -70))
               {
               }
               if(!this)
               {
               }
            }
            §§push(§§findproperty(trace));
            §§push("updateOppList:");
            if(!(0x5F ^ 0x79))
            {
               return 31 + 119;
            }
            §§pop().trace(§§pop() + this + "====" + oppArr);
         }
      }
      
      public function move_pos(param1:*) : *
      {
         §§push(§§findproperty(MovePosCon));
         if(!(Boolean(-58 ^ 0x11)))
         {
            if(85 - -101 <= 4 + -99)
            {
            }
         }
         §§push(param1);
         if(!this)
         {
            switch(91)
            {
            }
            return -44 & 0x60;
         }
         §§push(new §§pop().MovePosCon(§§pop(),this));
         if(!~-68)
         {
            switch(-97)
            {
            }
         }
         §§push(§§pop());
         if(false)
         {
            if(~0 < true)
            {
            }
            switch(-42)
            {
            }
         }
         var _loc2_:* = §§pop();
         act_mc.addChild(_loc2_);
      }
      
      public function toAction_link(param1:String) : *
      {
         §§push(undefined);
         if(!(106 << 3))
         {
            switch(-53)
            {
            }
            -78 << 2;
         }
         var _loc2_:* = §§pop();
         var _loc3_:* = undefined;
         var _loc4_:* = undefined;
         if(!param1)
         {
            if(!typeof (0x6C ^ 0x0F))
            {
               switch(-100)
               {
               }
               if((0x0D ^ 0x7F) != 75 << 1)
               {
               }
               return -45 << 1;
            }
            return;
         }
         if(param1.indexOf("|") != -1)
         {
            _loc2_ = param1.split("|");
            _loc3_ = _loc2_[0];
            _loc4_ = _loc2_[1];
            if(_loc3_ != "")
            {
               §§push(actCon);
               §§push(_loc3_);
               §§push("link");
               if(!(36 + -19))
               {
                  switch(-2)
                  {
                  }
                  -117 & 0x31;
                  switch(30)
                  {
                  }
               }
               §§pop().toAction(§§pop(),§§pop());
            }
            if(_loc4_ != "")
            {
               gotoFlag(_loc4_);
            }
            trace("toAction_link:" + _loc3_ + "   " + _loc4_);
         }
         else
         {
            actCon.toAction(param1,"link");
         }
      }
      
      public function addPower(param1:int) : void
      {
         §§push(this);
         if(!typeof (-46 >> 3))
         {
            if((0x17 ^ -116) < (-93 | 0x1A))
            {
            }
            throw -51 >> 2;
         }
         if(powerCon)
         {
            powerCon.addPower(param1);
            if(!~-34)
            {
               59 + -117;
               switch(-63)
               {
               }
               return -58 | 0x34;
            }
         }
         if(!~0x6A)
         {
            throw -84 >> 1;
         }
         if(param1 < 1000)
         {
            §§push(GameManager);
            §§push(GameManager);
            if(!typeof (0x5A ^ 0x3E))
            {
               switch(27)
               {
               }
               if((-46 ^ -68) == ~0x4A)
               {
               }
               switch(22)
               {
               }
            }
            §§push(§§pop().score + param1);
            if(!true)
            {
               switch(65)
               {
               }
            }
            §§pop().score = §§pop();
         }
      }
      
      public function get isDown() : Boolean
      {
         §§push(action);
         if(!(-37 >> 1))
         {
            return -124 | -98;
         }
         §§push("down1");
         if(!typeof true)
         {
            switch(110)
            {
            }
            if(true <= this)
            {
            }
            return 0x2B ^ 0x64;
         }
         if(§§pop() == §§pop())
         {
            if(!typeof this)
            {
               if((0x0B & -39) > true)
               {
               }
               if(~0x76)
               {
               }
            }
            return true;
         }
         return false;
      }
      
      public function doHit(param1:*) : *
      {
         if(param1.isSkObj)
         {
            var _temp_1:* = param1.isSkObjStop == true;
            §§push(_temp_1);
            if(_temp_1)
            {
               §§pop();
               §§push(f_frz);
               §§push(0);
               if(!(Boolean(49 >> 3)))
               {
                  if(!this)
                  {
                  }
                  -10 >> 0;
                  if(this >= (-50 | -5))
                  {
                  }
               }
               §§push(§§pop() < §§pop());
               if(!typeof ~0x69)
               {
                  switch(32)
                  {
                  }
               }
            }
            if(§§pop())
            {
               §§push(param1.area._parent.mcCon);
               if(!typeof (-17 & 0x4A))
               {
                  -64 ^ -84;
               }
               §§pop().setFreeze(param1.stopTime);
            }
         }
         else
         {
            §§push(param1.roleNotStop == true);
            if(!~-112)
            {
               if(true > (-35 ^ 0x76))
               {
               }
            }
            var _temp_2:* = !§§pop();
            §§push(_temp_2);
            if(_temp_2)
            {
               §§pop();
               §§push(f_frz < 0);
               if(!(-99 ^ 0x7F))
               {
                  if(!(0x5B & -41))
                  {
                  }
               }
            }
            if(§§pop())
            {
               setFreeze(param1.stopTime);
               if(act_mc.onHit)
               {
                  act_mc.onHit();
               }
            }
         }
      }
      
      public function actionSwitch(param1:Object) : void
      {
         §§push(this);
         if(!typeof this)
         {
            if(true <= ~0x7A)
            {
            }
         }
         if(param1.src != act_mc)
         {
            return;
         }
         if(param1.end != "")
         {
            act_mc.isPlay = true;
            toAction_end(param1.end);
         }
         else
         {
            §§push(param1.link);
            §§push("");
            if(!typeof (30 << 0))
            {
               if((0x1A & -90) < this)
               {
               }
               throw this;
            }
            if(§§pop() != §§pop())
            {
               act_mc.isPlay = true;
               toAction_link(param1.link);
            }
            else if(param1.isStop)
            {
               act_mc.isPlay = false;
            }
            else if(param1.goto)
            {
               act_mc.isPlay = true;
               gotoFlag(param1.goto);
            }
         }
      }
      
      public function init() : void
      {
         mc = new MovieClip();
         char_ld.addChildAt(mc,0);
         char_ld.mouseEnabled = false;
         char_ld.mouseChildren = false;
         if(Cfg.isPlatformMode)
         {
            class_MoveControl = MoveControl_platform;
         }
         if(Cfg.isAreaMode)
         {
            class_MoveControl = MoveControl_area;
            class_KeyControl = KeyControl_area;
         }
         if(!class_ActionControl)
         {
            class_ActionControl = ActionControl;
         }
         if(!class_MoveControl)
         {
            class_MoveControl = MoveControl_line;
         }
         if(!class_StateControl)
         {
            class_StateControl = StateControl;
         }
         if(!class_KeyControl)
         {
            class_KeyControl = KeyControl;
         }
         if(!class_HitControl)
         {
            class_HitControl = HitControl;
         }
         if(!class_HurtControl)
         {
            class_HurtControl = HurtControl;
         }
         if(!class_MCControl)
         {
            class_MCControl = MCControl;
         }
         if(!class_SkObjLoader)
         {
            class_SkObjLoader = SkObjLoader;
         }
         if(!class_DataControl)
         {
            class_DataControl = DataControl;
         }
         if(!class_LifeControl)
         {
            class_LifeControl = LifeControl;
         }
         if(!class_ActionFunc)
         {
            class_ActionFunc = ActionFunc_core;
         }
         if(!class_RoleData)
         {
            class_RoleData = DataCommon;
         }
         actCon = new class_ActionControl();
         moveCon = new class_MoveControl();
         stateCon = new class_StateControl();
         hurtCon = new class_HurtControl();
         if(!true)
         {
            if((0x5C ^ 0x20) > true)
            {
            }
            if(61 << 2 > (-48 & -58))
            {
            }
         }
         McCon = new class_MCControl();
         skObjCon = new class_SkObjLoader();
         actFunc = new class_ActionFunc();
         dataCon = new class_DataControl();
         roleData = new class_RoleData();
         moveCon2 = new MoveControl_timeline(this);
         if(isUseDataMC)
         {
         }
         actFunc.setVar(this);
         actCon.setVar(this,actFunc);
         moveCon.setVar(this);
         if(!typeof (65 + 44))
         {
            switch(118)
            {
            }
            throw true;
         }
         stateCon.setVar(this);
         hurtCon.setVar(this);
         §§push(McCon);
         if(!typeof ~-49)
         {
            switch(-25)
            {
            }
            if(-55 - 99 == this)
            {
            }
         }
         §§pop().setVar(this);
         roleData.setVar(this);
         damage = Cfg.damage * damageRate;
      }
      
      public function moveStart(param1:Object) : *
      {
         §§push(GameMain.self);
         if(!(Boolean(0x61 & 0x3E)))
         {
            throw true;
         }
         if(§§pop().inPlayBack)
         {
            return;
         }
         var _loc2_:* = ObjectFunc.copy(param1);
         §§push(_loc2_);
         if(!typeof (0x2A & 0x5B))
         {
            return 0x3E ^ 0x41;
         }
         §§push(§§pop().Vx);
         §§push(String);
         if(!(-122 - 38))
         {
            return -18 << 3;
         }
         if(§§pop() is §§pop())
         {
            §§push(_loc2_);
            if(!this)
            {
               switch(8)
               {
               }
            }
            §§pop().Vx = roleData.moveData[_loc2_.Vx];
         }
         if(_loc2_.Vy is String)
         {
            §§push(_loc2_);
            §§push(roleData);
            if(!(0x55 & -46))
            {
               switch(-62)
               {
               }
               switch(-109)
               {
               }
            }
            §§pop().Vy = §§pop().moveData[_loc2_.Vy];
         }
         if(param1.type == "Y1")
         {
            moveCon.start_move_Y1(_loc2_);
         }
         else if(param1.type == "X1")
         {
            moveCon.start_move_X1(_loc2_);
         }
      }
      
      public function getPos_local() : *
      {
         §§push(undefined);
         if(!(Boolean(-17 >> 1)))
         {
            if(28 + -84 >= (0x41 | -93))
            {
            }
            if(-110 >> 0 !== -43 - -126)
            {
            }
         }
         var _loc1_:* = §§pop();
         if(!this)
         {
            switch(-3)
            {
            }
            if(~-61 !== true)
            {
            }
         }
         if(Boolean(act_mc.pos_mc) && Boolean(act_mc.pos_mc.stage))
         {
            _loc1_ = Pos.LtoL(act_mc.pos_mc,char_ld);
            §§push(_loc1_);
            if(!typeof (-62 & -51))
            {
               if((0x51 ^ -82) > ~-28)
               {
               }
            }
            return §§pop();
         }
         if(!(Boolean(-28 << 3)))
         {
            switch(-85)
            {
            }
            if(~4 > (-86 | 0x1D))
            {
            }
            switch(-112)
            {
            }
         }
         §§push(Pos.LtoL(act_mc,char_ld));
         if(false)
         {
            switch(-121)
            {
            }
         }
         return §§pop();
      }
      
      public function getPos() : *
      {
         §§push(undefined);
         if(!(Boolean(60 >> 1)))
         {
            return 85 - -24;
         }
         §§push(§§pop());
         if(!this)
         {
            5 | -79;
         }
         var _loc1_:* = §§pop();
         §§push("x");
         §§push(px);
         if(!typeof true)
         {
            switch(-8)
            {
            }
            switch(105)
            {
            }
         }
         §§push("y");
         if(!typeof true)
         {
            switch(-123)
            {
            }
            if(~-99 <= -50 - -117)
            {
            }
         }
         §§push(null);
         if(!typeof ~0x1F)
         {
            98 + -48;
            throw 22 << 1;
         }
         return §§pop();
      }
      
      public function getSkillPower(param1:String) : int
      {
         var _loc2_:int = 0;
         if(typeof (58 + -43))
         {
         }
         §§push(roleData.actList);
         if(!true)
         {
            switch(111)
            {
            }
         }
         §§push(§§pop()[param1]);
         if(false)
         {
            if(~0x6F < (-124 ^ 0x2A))
            {
            }
         }
         if(§§pop().hasOwnProperty("powerDec"))
         {
            §§push(int(roleData.actList[param1].powerDec));
            if(!typeof ~-98)
            {
               switch(-73)
               {
               }
            }
            return §§pop();
         }
         if(!(-28 | -67))
         {
            if(true >= 30 >> 1)
            {
            }
            ~0x1A;
            switch(110)
            {
            }
         }
         return 0;
      }
      
      public function doHurt(param1:*, param2:*) : Boolean
      {
         if(!~-93)
         {
            if(~0x50 > 84 >> 2)
            {
            }
            switch(126)
            {
            }
            return true;
         }
         §§push(hurtCon.doHurt(param1,param2));
         if(!typeof ~0x2B)
         {
            if(-126 - -102 > this)
            {
            }
            if(true === true)
            {
            }
         }
         if(§§pop())
         {
            setFreeze(param1.stopTime);
            if(!(Boolean(-31 | -103)))
            {
               if(-96 + 107)
               {
               }
            }
            return true;
         }
         if(!(-28 >> 0))
         {
            if(true < 34 + 120)
            {
            }
            if(0x4D | 0x15)
            {
            }
         }
         return false;
      }
      
      public function addLife(param1:int) : void
      {
         §§push(this);
         if(!(-49 - -4))
         {
            switch(-47)
            {
            }
         }
         if(!(0x53 & -47))
         {
            switch(67)
            {
            }
         }
         §§push(lifeCon);
         if(!(0x33 & 0x43))
         {
            throw 0x13 & 0x5E;
         }
         if(§§pop())
         {
            lifeCon.setLife(param1);
            if(!(Boolean(0x1A & 0x62)))
            {
               if((0x63 & -94) === (-33 ^ -107))
               {
               }
               switch(-3)
               {
               }
               switch(9)
               {
               }
            }
         }
      }
      
      public function checkDecPower(param1:Number) : Boolean
      {
         §§push(powerCon);
         if(!typeof (79 << 0))
         {
            switch(116)
            {
            }
            if(this >= (0x12 ^ 0x72))
            {
            }
         }
         if(§§pop())
         {
            if(!(Boolean(-80 ^ 0x6E)))
            {
               if(this)
               {
               }
               if(false)
               {
               }
            }
            if(powerCon.power - param1 < 0)
            {
               if(!typeof (-58 & -110))
               {
                  switch(-58)
                  {
                  }
               }
               return false;
            }
            return true;
         }
         return true;
      }
      
      public function reset() : *
      {
         §§push(§§findproperty(px));
         if(!(119 >> 0))
         {
            -119 - 52;
            throw -80 & -79;
         }
         §§push(px0);
         if(!(54 << 1))
         {
            switch(-44)
            {
            }
            switch(-64)
            {
            }
         }
         §§pop().px = §§pop();
         if(!(0x14 ^ -57))
         {
            if(-101 - -104)
            {
            }
            return this;
         }
         py = landY;
         pz = 0;
         toAction("stand");
      }
      
      public function checkNear(param1:*, param2:*) : *
      {
         var _loc3_:* = undefined;
         var _loc4_:* = undefined;
         var _loc5_:int = 0;
         var _loc6_:* = oppArr;
         while(§§hasnext(_loc6_,_loc5_))
         {
            §§push(_loc6_);
            if(!(Boolean(-6 >> 3)))
            {
               if(!(-52 << 0))
               {
               }
               return -108 & -102;
            }
            §§push(_loc5_);
            if(!(Boolean(106 >> 2)))
            {
               switch(67)
               {
               }
            }
            _loc3_ = §§nextvalue(§§pop(),§§pop());
            _loc4_ = _loc3_.act_mc.body_mc;
            §§push(§§findproperty(trace));
            §§push("checkNear======" + param1 + "   " + _loc4_ + "   ");
            §§push(param2);
            if(!(Boolean(-19 - 10)))
            {
               if(-56 + 51 > -103 + -108)
               {
               }
               if(true < 125 - 13)
               {
               }
            }
            §§pop().trace(§§pop() + §§pop());
            if(param1.hitTestObject(_loc4_))
            {
               actHistory.pop();
               toAction_link(param2);
               return true;
            }
         }
         if(!typeof ~-21)
         {
            if(~-116 == 4 - -81)
            {
            }
            throw true;
         }
      }
      
      public function getRec() : Rectangle
      {
         §§push(act_mc);
         if(!(Boolean(0x48 | 0x5D)))
         {
            switch(44)
            {
            }
         }
         §§push(§§pop().body_mc);
         §§push(act_mc);
         if(!typeof true)
         {
            if(-21 - -125 == true)
            {
            }
            switch(-77)
            {
            }
         }
         return §§pop().getRect(§§pop().parent);
      }
      
      public function setVar(param1:MovieClip, param2:Number, param3:Number, param4:String, param5:int) : void
      {
         if(!(-34 << 2))
         {
            if(true < (0x30 | 6))
            {
            }
         }
         §§push(§§findproperty(char_ld));
         if(!(0x50 & 0x5F))
         {
            switch(-108)
            {
            }
            if(this)
            {
            }
            if(0x6A & -83)
            {
            }
         }
         §§pop().char_ld = param1;
         roleName = param4;
         if(!typeof (-109 & -19))
         {
            if(-18 << 2 > -18 << 2)
            {
            }
            if(22 >> 1 < true)
            {
            }
         }
         px = param2;
         px0 = px;
         landY = param3;
         py = landY;
         pz = 0;
         dir = param5;
      }
      
      public function initAction(param1:String = "") : void
      {
         if(param1 == "")
         {
            param1 = roleData.startAction;
         }
         state = getState(param1);
         action = param1;
         actCon.doAction(param1);
         if(!(0x2B & 0x56))
         {
            if(116 - -65 > true)
            {
            }
            if(-31 << 0)
            {
            }
            94 >> 1;
         }
         §§push(§§findproperty(trace));
         §§push("initAction======================" + roleName + "   ");
         §§push(param1);
         if(!Boolean(~-90))
         {
            if(this <= 113 >> 1)
            {
            }
            switch(-50)
            {
            }
         }
         §§push(§§pop() + §§pop());
         if(!(Boolean(0x7A & 0x64)))
         {
            if(~0x64 <= (0x4A | 0x29))
            {
            }
            if(-91 - 70 > ~-32)
            {
            }
            switch(98)
            {
            }
         }
         §§push(§§pop() + "  ");
         §§push(state);
         if(!typeof (-118 | 0x2E))
         {
            if(37 >> 0 >= (0x6B ^ -48))
            {
            }
         }
         §§pop().trace(§§pop() + §§pop());
      }
      
      public function checkHit(param1:Object) : *
      {
         §§push(this);
         if(false)
         {
            if(!(-64 | 0x2C))
            {
            }
            if((-65 & -34) > 87 - -70)
            {
            }
         }
         if(ClassLink["GameMain"].self.inPlayBack)
         {
            return;
         }
         if(!Boolean(~-42))
         {
            if(true >= -74 << 1)
            {
            }
            return -122 & 0x55;
         }
         §§push(§§findproperty(isHit));
         if(!(76 + 2))
         {
            return -20 & -91;
         }
         §§pop().isHit = false;
         if(!this)
         {
            switch(-41)
            {
            }
         }
         §§push(HitCheckControl);
         §§push(param1);
         §§push(this);
         if(!(0x7A | 0x51))
         {
            switch(4)
            {
            }
            switch(120)
            {
            }
         }
         §§pop().addCheck(§§pop(),§§pop());
      }
      
      public function getAct_now() : String
      {
         §§push(this);
         if(!~0x76)
         {
            switch(-52)
            {
            }
         }
         if(!(-119 | -68))
         {
            if(125 << 0 < true)
            {
            }
         }
         §§push(actHistory);
         if(!true)
         {
            throw -11 | 0x40;
         }
         §§push(actHistory.length);
         if(!(-112 - 64))
         {
            if((0x0C ^ 0x37) > (-83 ^ 0x0E))
            {
            }
            0x6A | -8;
         }
         return §§pop()[§§pop() - 1];
      }
      
      public function gotoFlag(param1:*) : *
      {
         var flag:*;
         §§push(§§newactivation());
         if(!typeof (87 + -17))
         {
            if(0x5E | -117)
            {
            }
            if(this)
            {
            }
         }
         if(!Boolean(~0x7A))
         {
            if(0x28 | -86)
            {
            }
            switch(84)
            {
            }
         }
         §§pop().§§slot[1] = param1;
         if(isFreeze)
         {
            onFreezeEnd = function():*
            {
               onFreezeEnd = null;
               gotoFlag(flag);
            };
            return;
         }
         §§push(McCon);
         if(false)
         {
            switch(102)
            {
            }
         }
         if(!(-58 & 0x22))
         {
            switch(98)
            {
            }
         }
         §§pop().gotoFlag(§§pop().§§slot[1]);
      }
      
      public function checkCombo1(param1:*, param2:*) : *
      {
         §§push(isPlayer);
         if(!(Boolean(-100 - 115)))
         {
            if(56 >> 1 <= (-110 ^ -30))
            {
            }
            switch(5)
            {
            }
         }
         if(§§pop())
         {
            §§push(comboCon);
            §§push(param1);
            §§push(param2);
            if(!(-67 - -119))
            {
               if(true >= this)
               {
               }
               switch(-67)
               {
               }
            }
            §§pop().setCombo1(§§pop(),§§pop());
         }
         else
         {
            AICon.setCombo1(param1,param2);
            if(!(-4 - -117))
            {
               return this;
            }
         }
         §§push(§§findproperty(trace));
         §§push("checkCombo1");
         if(!(Boolean(67 - 69)))
         {
            if(~0x50 < (0x20 ^ 0x77))
            {
            }
            switch(109)
            {
            }
         }
         §§pop().trace(§§pop());
      }
      
      public function changeColor(param1:Object) : *
      {
         §§push(§§findproperty(trace));
         if(!typeof (23 - 26))
         {
            this;
            if(13 << 2 > true)
            {
            }
         }
         §§pop().trace("changeColor:::" + param1.type,param1.delay,param1.repeat);
         §§push(ColorChanger);
         §§push(mc);
         §§push(param1);
         if(!typeof (-122 - 37))
         {
            switch(104)
            {
            }
         }
         §§push(§§pop().type);
         §§push(param1.delay);
         if(!(95 >> 3))
         {
            switch(93)
            {
            }
         }
         §§pop().changeColor(§§pop(),§§pop(),§§pop(),param1.repeat);
      }
      
      public function setFreeze(param1:*) : *
      {
         f_frz = param1;
      }
      
      protected function e_remove(param1:Event) : void
      {
      }
      
      public function setActHistory(param1:*) : *
      {
         §§push(actHistory);
         if(!typeof (0x18 & -16))
         {
            if(!this)
            {
            }
         }
         §§push(param1);
         if(!(Boolean(96 - 42)))
         {
            if((-90 ^ -62) >= true)
            {
            }
         }
         §§pop().push(§§pop());
         §§push(actHistory);
         if(!(-29 ^ -94))
         {
            switch(27)
            {
            }
         }
         if(§§pop().length > 10)
         {
            actHistory.shift();
         }
      }
      
      public function superStart(param1:*, param2:*, param3:*, param4:*, param5:*) : *
      {
         var objName:*;
         var pt:*;
         var swfName:*;
         var bgEffName:*;
         var frame:*;
         var bgEff_mc:MovieClip = null;
         var src:* = param1;
         §§push(§§newactivation());
         §§push(param2);
         if(!typeof (-19 - 96))
         {
            if(-1 + 12 > -114 - -52)
            {
            }
         }
         §§pop().§§slot[2] = §§pop();
         bgEffName = param3;
         frame = param4;
         swfName = param5;
         pt = Pos.LtoL(src,ClassLink["GameMain"].eff_ld);
         FrameControl.freeze(frame);
         if(objName != "")
         {
            if(false)
            {
               if(12 << 0 != true)
               {
               }
               if(true >= ~-39)
               {
               }
            }
            EffLoader.self.addObj(objName,pt.x,pt.y,dir,swfName,true);
         }
         if(bgEffName != "")
         {
            §§push(§§newactivation());
            §§push(EffLoaderBG);
            if(!Boolean(~0x49))
            {
               switch(-50)
               {
               }
               if(this < this)
               {
               }
               switch(-48)
               {
               }
            }
            §§push(§§pop().self);
            §§push(§§newactivation());
            if(!(Boolean(17 << 0)))
            {
               if(-69 << 2 >= this)
               {
               }
               switch(12)
               {
               }
            }
            §§pop().§§slot[7] = §§pop().addObj(§§pop().§§slot[3],0,0,1);
            bgEff_mc.roleName = roleName;
            GameMain.sceneView_mc.hideLayersExcept(GameMain.view_ld);
            FrameControl.onFreezeEnd = function():void
            {
               bgEff_mc.stop();
               bgEff_mc.parent.removeChild(bgEff_mc);
               GameMain.sceneView_mc.showAllLayers();
            };
            trace("superStart::::::" + bgEff_mc.roleName);
         }
      }
      
      public function checkNoPower(param1:String) : Boolean
      {
         §§push(this);
         if(!typeof ~0x7A)
         {
            return -42 << 0;
         }
         var _loc2_:int = 0;
         §§push(roleData.actList[param1]);
         §§push("powerDec");
         if(!this)
         {
            if((0x7B ^ -123) <= (0x36 | -63))
            {
            }
            switch(-75)
            {
            }
            return this;
         }
         if(§§pop().hasOwnProperty(§§pop()))
         {
            _loc2_ = int(roleData.actList[param1].powerDec);
            §§push(powerCon.power);
            §§push(_loc2_);
            if(!this)
            {
               if(-38 | -105)
               {
               }
               switch(-124)
               {
               }
               switch(92)
               {
               }
            }
            if(§§pop() - §§pop() < 0)
            {
               return true;
            }
            §§push(powerCon);
            §§push(powerCon.power - _loc2_);
            if(!typeof this)
            {
               throw -111 & 0x5C;
            }
            §§pop().power = §§pop();
            return false;
         }
         return false;
      }
      
      public function moveStart_timeline(param1:Object) : void
      {
         §§push(this);
         if(!Boolean(~-16))
         {
            switch(-97)
            {
            }
         }
         if(param1.Vx is String)
         {
            §§push(param1);
            §§push(roleData.moveData[param1.Vx]);
            if(!(-117 | 0x61))
            {
               if(true > (-109 ^ 0x0B))
               {
               }
               throw 11 >> 2;
            }
            §§push(vRate_x);
            if(!(0x51 | -26))
            {
               if(true <= true)
               {
               }
               switch(63)
               {
               }
               ~0x34;
            }
            §§pop().Vx = §§pop() * §§pop();
         }
         moveCon2.start(param1);
      }
      
      public function getComboData(param1:String) : *
      {
         §§push(roleData.comboData[param1]);
         if(!(0x5A ^ 9))
         {
            if(true <= (-18 ^ 0x6E))
            {
            }
         }
         var _loc2_:* = §§pop();
         §§push(§§findproperty(trace));
         §§push("getComboData：：：：：：：：：：：：" + param1 + "   ");
         §§push(_loc2_);
         if(!typeof (84 >> 0))
         {
            switch(-65)
            {
            }
            if(false)
            {
            }
         }
         §§pop().trace(§§pop() + §§pop() + "   " + roleData.comboData.comboName);
         if(false)
         {
            switch(105)
            {
            }
            throw this;
         }
         if(_loc2_)
         {
            return _loc2_;
         }
         if(!typeof (47 + -41))
         {
            if((0x78 ^ -28) > -22 - -1)
            {
            }
            throw 82 << 1;
         }
         return null;
      }
      
      protected function getOppList() : *
      {
      }
      
      public function getAct_last() : String
      {
         trace("actHistory:" + actHistory);
         if(actHistory.length - 2 < 0)
         {
            §§push("");
            if(!~-34)
            {
               switch(-102)
               {
               }
               if(~0x57 >= (0x43 & 0x17))
               {
               }
               return -40 & -127;
            }
            return §§pop();
         }
         §§push(actHistory);
         §§push(actHistory);
         if(!(-46 & -72))
         {
            if(true !== true)
            {
            }
         }
         §§push(§§pop().length);
         if(!(Boolean(0x15 ^ 0x51)))
         {
            return -66 - 50;
         }
         §§push(2);
         if(!~0x41)
         {
            if((-43 ^ 0x35) <= (0x36 | 0x56))
            {
            }
            switch(20)
            {
            }
         }
         return §§pop()[§§pop() - §§pop()];
      }
      
      public function setPower(param1:int, param2:int, param3:* = null) : *
      {
         if(!true)
         {
            if((0x35 ^ 0x1A) > (-14 ^ 0x7D))
            {
            }
         }
         §§push(§§findproperty(powerCon));
         §§push(§§findproperty(PowerControl));
         if(!(Boolean(-96 >> 2)))
         {
            if((-106 ^ 0x6F) < true)
            {
            }
            if(~-62 >= -97 >> 0)
            {
            }
            if(!this)
            {
            }
         }
         §§pop().powerCon = new §§pop().PowerControl(this);
         powerCon.stateBar = param3;
         param3.stepPower = 100;
         powerCon.power = param1;
         §§push(powerCon);
         if(!typeof (57 + 123))
         {
            switch(-8)
            {
            }
            if(0x5C & -121)
            {
            }
            switch(-82)
            {
            }
         }
         §§push(param2);
         if(!(104 >> 0))
         {
            switch(105)
            {
            }
            if(~0x79)
            {
            }
            if(76 >> 3 === true)
            {
            }
         }
         §§pop().powerMax = §§pop();
      }
      
      public function getV() : *
      {
      }
      
      public function getActionPre() : *
      {
         return keyCon.checkPressAction();
      }
      
      public function doTurn() : *
      {
         if(!typeof (-27 | 0x3D))
         {
            if((0x21 | 0x7C) < true)
            {
            }
         }
         §§push(§§findproperty(dir));
         if(!(16 >> 3))
         {
            switch(50)
            {
            }
         }
         §§push(dir);
         if(!Boolean(~-96))
         {
            if(!(78 << 1))
            {
            }
            if(true !== (-12 & 0x68))
            {
            }
            if((-62 | 0x3E) >= (0x45 & -62))
            {
            }
         }
         §§push(-§§pop());
         if(!(-121 - 82))
         {
            switch(-95)
            {
            }
            if(-123 - -12 == 73 - -117)
            {
            }
         }
         §§pop().dir = §§pop();
      }
      
      public function setPlayer(param1:Object, param2:int = 1) : void
      {
         §§push(this);
         if(Boolean(-95 & -64))
         {
         }
         isPlayer = true;
         keyCon = new class_KeyControl();
         this.addChild(keyCon);
         keyCon.roleCon = this;
         roleData.setKeyMap(param1);
         §§push(keyCon);
         §§push(param1);
         §§push(roleData.keyMapArr);
         §§push(roleData.keyMapObj);
         if(!typeof true)
         {
            switch(14)
            {
            }
         }
         §§pop().init(§§pop(),§§pop(),§§pop());
         if(!class_ComboControl)
         {
            class_ComboControl = ComboControl;
         }
         comboCon = new class_ComboControl();
         comboCon.setVar(this);
      }
      
      public function getPos_global() : *
      {
         §§push(undefined);
         if(!typeof ~0x6A)
         {
            throw true;
         }
         var _loc1_:* = §§pop();
         §§push(act_mc);
         if(!this)
         {
            true;
         }
         if(Boolean(§§pop().pos_mc) && Boolean(act_mc.pos_mc.stage))
         {
            §§push(Pos);
            §§push(act_mc);
            if(!(70 - 120))
            {
               if(~0x50 > 119 - 10)
               {
               }
               return ~0x46;
            }
            _loc1_ = §§pop().LtoG(§§pop().pos_mc);
            if(!(Boolean(-2 | 0x29)))
            {
               switch(-83)
               {
               }
               switch(-6)
               {
               }
               return this;
            }
         }
         else
         {
            §§push(Pos);
            if(!true)
            {
               if((0x3E ^ -87) != 65 >> 3)
               {
               }
               if(~-78 >= 23 >> 1)
               {
               }
               if(~-107 > true)
               {
               }
            }
            _loc1_ = §§pop().LtoG(act_mc);
         }
         return _loc1_;
      }
      
      public function bulletControl(param1:Object) : *
      {
      }
   }
}

§§push(this);
if(!Boolean(~-102))
{
   true;
   if(true >= -2 + 76)
   {
   }
   switch(19)
   {
   }
}
§§push(§§findproperty(RoleControl));
§§push(InteractiveObject);
if(!(Boolean(0x33 & -1)))
{
   switch(-5)
   {
   }
}
if(!(-47 - -40))
{
   switch(31)
   {
   }
}
§§push(§§newclass(RoleControl,MovieClip));
if(!(-84 | 0x20))
{
   if(!(-102 - 50))
   {
   }
}

