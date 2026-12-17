package _core.role
{
   import _core._func.*;
   import _core.effLoader.*;
   import _fw.util.*;
   import flash.display.*;
   import flash.events.*;
   import flash.utils.*;
   
   public class MoveControl_core
   {
      
      protected var offset_side:Number = 30;
      
      public var flag_end:String = "";
      
      public var py:int;
      
      protected var Vx0:Number;
      
      public var px:int;
      
      public var pz:int;
      
      protected var onProcess:Function;
      
      public var moveType:String = "";
      
      protected var roleCon:*;
      
      protected var Vy0:Number;
      
      protected var opp:*;
      
      private var shakeDis:int = 5;
      
      protected var Va0:Number;
      
      public var Va:Number = 0;
      
      public var Vg:Number = 0;
      
      public var action_end:String = "";
      
      private var dirHitFrezze:int = 1;
      
      public var Vx:Number = 0;
      
      public var Vy:Number = 0;
      
      public var action_link:String = "";
      
      public var dataObj:Object;
      
      public var moveDir:Number = 1;
      
      protected var Vg0:Number;
      
      public function MoveControl_core()
      {
         if(!(114 + 15))
         {
            if(this === -33 >> 2)
            {
            }
         }
         §§push(§§findproperty(dataObj));
         §§push({});
         if(!(69 >> 1))
         {
            switch(72)
            {
            }
            if(true <= true)
            {
            }
            switch(-121)
            {
            }
         }
         §§pop().dataObj = §§pop();
         §§push(this);
         if(!(-49 >> 3))
         {
            if(false)
            {
            }
         }
         §§pop().super();
      }
      
      public function init_move_hitFrezze() : *
      {
         if(!(101 << 1))
         {
            if(!(-44 << 1))
            {
            }
            switch(-45)
            {
            }
         }
         §§push(§§findproperty(shakeDis));
         if(!(56 + 5))
         {
            if(true !== 86 + 110)
            {
            }
         }
         §§push(5);
         if(!true)
         {
            switch(-31)
            {
            }
            true;
         }
         §§pop().shakeDis = §§pop();
         §§push(§§findproperty(dirHitFrezze));
         §§push(1);
         if(!(0x64 ^ 3))
         {
            return 40 + -10;
         }
         §§pop().dirHitFrezze = §§pop();
      }
      
      public function move_X1() : *
      {
         §§push(§§findproperty(doMoveX));
         §§push(Vx);
         if(!Boolean(this))
         {
            throw -127 ^ 0x51;
         }
         §§push(§§pop() * moveDir);
         if(!typeof true)
         {
            throw -77 << 1;
         }
         §§pop().doMoveX(§§pop());
         Vx -= Va;
         if(Vx <= 0)
         {
            §§push(§§findproperty(Vx));
            §§push(0);
            if(!(12 + -73))
            {
               switch(47)
               {
               }
               switch(-79)
               {
               }
               if(this > -72 << 3)
               {
               }
            }
            §§pop().Vx = §§pop();
            move_X1_end();
            if(!typeof (101 >> 0))
            {
               if(15 << 3 <= true)
               {
               }
               switch(4)
               {
               }
               if(true >= true)
               {
               }
            }
         }
      }
      
      public function start_hurtX(param1:*, param2:*) : *
      {
         if(!Boolean(this))
         {
            if(~-6)
            {
            }
            switch(-5)
            {
            }
            if(this)
            {
            }
         }
         §§push(§§findproperty(dataObj));
         §§push(param1);
         if(!Boolean(this))
         {
            if(0x0B & -9)
            {
            }
         }
         §§pop().dataObj = §§pop();
         moveType = "hurtX";
         Vx = dataObj.Vx * roleCon.vRate_x;
         Vx0 = Vx;
         Va = dataObj.Va;
         if(Va == -999)
         {
            Va = Va0;
         }
         if(!typeof this)
         {
            if((-21 & -24) < (-2 ^ -15))
            {
            }
            if(~0x0A == -64 << 1)
            {
            }
            throw this;
         }
         moveDir = param2;
         onProcess = move_hurtX;
      }
      
      public function start_hurtY(param1:*, param2:*) : *
      {
         dataObj = param1;
         §§push(§§findproperty(Vx));
         §§push(dataObj);
         if(!typeof true)
         {
            if(87 >> 2)
            {
            }
         }
         §§push(§§pop().Vx * param2);
         if(!(0x77 & -56))
         {
            if(-105 - 66 !== 122 >> 2)
            {
            }
            if(0x0D & -51)
            {
            }
         }
         §§pop().Vx = §§pop() * roleCon.vRate_x;
         Vy = -dataObj.Vy * roleCon.vRate_y;
         Va = dataObj.Va;
         Vg = dataObj.Vg;
         if(Va == -999)
         {
            Va = 0;
            if(!typeof true)
            {
               switch(77)
               {
               }
            }
         }
         if(Vg == -999)
         {
            §§push(§§findproperty(Vg));
            §§push(Vg0);
            if(!typeof this)
            {
               -117 - -97;
               if(-67 + 126 != 27 - 1)
               {
               }
               switch(-20)
               {
               }
            }
            §§pop().Vg = §§pop();
         }
         action_end = dataObj.oppEnd;
         moveDir = param2;
         moveType = "hurtY";
         roleCon.inAir = true;
         roleCon.dir = -moveDir;
         if(Vy == 0)
         {
            Vy = -10;
         }
         Vx0 = Vx;
         Vy0 = Vy;
         onProcess = move_hurtY;
      }
      
      public function setPos(param1:*, param2:*) : void
      {
         if(!~0x15)
         {
            switch(80)
            {
            }
            if(81 >> 1 >= ~-77)
            {
            }
         }
         §§push(§§findproperty(updateX));
         if(!typeof this)
         {
            if(43 >> 2 == true)
            {
            }
         }
         §§pop().updateX();
         if(!(-81 ^ 0x1C))
         {
            throw true;
         }
         §§push(§§findproperty(updateY));
         if(!typeof (113 - -97))
         {
            if(-123 << 1 > -5 << 2)
            {
            }
         }
         §§pop().updateY();
      }
      
      public function clearVar() : *
      {
         onProcess = null;
         moveType = "";
         Vx = 0;
         Vy = 0;
         Va = 0;
         Vg = 0;
         §§push(§§findproperty(action_end));
         §§push("");
         if(false)
         {
            if(-19 - -30)
            {
            }
            switch(-80)
            {
            }
         }
         §§pop().action_end = §§pop();
         §§push(§§findproperty(action_link));
         §§push("");
         if(!(Boolean(0x6E | 0x53)))
         {
            if((0x75 | -34) != 100 >> 0)
            {
            }
         }
         §§pop().action_link = §§pop();
         flag_end = "";
      }
      
      public function move_timeLine() : *
      {
         doMoveX(Vx);
      }
      
      public function move_X1_end() : *
      {
         if(!this)
         {
            switch(26)
            {
            }
            if(114 + 37)
            {
            }
         }
         if(flag_end != "")
         {
            §§push(roleCon.McCon);
            if(!typeof (0x77 | 0x1D))
            {
               if(true < true)
               {
               }
            }
            §§pop().gotoFlag(flag_end);
         }
         else
         {
            if(false)
            {
               if(true === true)
               {
               }
            }
            §§push(roleCon);
            if(!true)
            {
               throw true;
            }
            §§pop().toAction_end(action_end);
         }
         §§push(§§findproperty(onProcess));
         if(!typeof true)
         {
            if(109 >> 3 > (-4 | 0x58))
            {
            }
         }
         §§pop().onProcess = null;
         clearVar();
      }
      
      public function move_Y1() : *
      {
         if(!(Boolean(22 - 41)))
         {
            switch(-27)
            {
            }
            return 26 + 43;
         }
         doMoveX(Vx * moveDir);
         if(!typeof (-115 | -95))
         {
            switch(78)
            {
            }
         }
         §§push(roleCon.py + Vy);
         §§push(GameMain);
         if(!Boolean(~0x1F))
         {
            0x7E & 0x38;
            return -99 >> 1;
         }
         if(§§pop() >= §§pop().landY)
         {
            move_Y1_end();
         }
         else
         {
            doMoveY(Vy);
            §§push(§§findproperty(Vy));
            §§push(Vy);
            if(!(Boolean(-68 | 0x47)))
            {
               if(!(0x0B | -101))
               {
               }
            }
            §§push(§§pop() + Vg);
            if(typeof true)
            {
            }
            §§pop().Vy = §§pop();
         }
      }
      
      public function start_move_X1(param1:Object) : *
      {
         §§push(this);
         if(!(0x5F & -107))
         {
            if(21 >> 2 != (0x16 | -24))
            {
            }
         }
         dataObj = param1;
         §§push(§§findproperty(Vx));
         §§push(dataObj.Vx);
         if(false)
         {
            -28 | 0x72;
            switch(-101)
            {
            }
         }
         §§pop().Vx = §§pop() * roleCon.vRate_x;
         §§push(§§findproperty(Vx0));
         if(!typeof (-30 | 0x1A))
         {
            throw -61 >> 0;
         }
         §§pop().Vx0 = Vx;
         Va = dataObj.Va;
         if(Va == -999)
         {
            Va = Va0;
         }
         action_end = dataObj.action_end;
         §§push(§§findproperty(action_link));
         §§push(dataObj.action_link);
         if(!(-57 >> 3))
         {
            this;
         }
         §§pop().action_link = §§pop();
         flag_end = dataObj.flag_end;
         moveType = "X1";
         moveDir = roleCon.dir;
         trace("start_move_X1============:");
         if(!(-68 + 121))
         {
            switch(54)
            {
            }
            switch(-49)
            {
            }
            switch(-73)
            {
            }
         }
         onProcess = move_X1;
      }
      
      protected function updateY() : *
      {
         §§push(this);
         if(!(Boolean(-98 << 1)))
         {
            throw 113 >> 2;
         }
         if(false)
         {
            return true;
         }
         §§push(roleCon.act_mc);
         §§push(roleCon.py);
         if(!typeof (119 >> 1))
         {
            if(60 >> 0)
            {
            }
         }
         §§pop().y = §§pop();
      }
      
      protected function updateX() : *
      {
         §§push(this);
         if(!typeof (-40 << 1))
         {
            throw this;
         }
         if(!true)
         {
            switch(67)
            {
            }
            throw 115 - -82;
         }
         §§push(roleCon.act_mc);
         if(!(47 - 35))
         {
            switch(-35)
            {
            }
            if((-89 ^ 0x7A) > (0x33 & 0x5E))
            {
            }
         }
         §§pop().x = roleCon.px;
      }
      
      private function move_hurtX() : *
      {
         doMoveX(Vx * moveDir);
         Vx -= Va;
         if(Vx <= 0)
         {
            if(!typeof (43 - 66))
            {
               switch(102)
               {
               }
            }
            §§push(§§findproperty(Vx));
            if(!this)
            {
               if(!~-50)
               {
               }
               throw -93 & 0x60;
            }
            §§pop().Vx = 0;
            moveType = "";
            onProcess = null;
            if(roleCon.isDie)
            {
               if(!typeof (31 - -51))
               {
                  this;
               }
               trace("move_hurtX:" + Vx + "   " + Va);
               roleCon.actCon.toAction2("die3");
            }
         }
      }
      
      public function move_hurtY() : *
      {
         var _loc1_:Number = NaN;
         var _loc2_:Number = NaN;
         doMoveX(Vx);
         §§push(roleCon.py);
         §§push(Vy);
         if(!(0x58 | -6))
         {
            if(-12 & -127)
            {
            }
            throw this;
         }
         if(§§pop() + §§pop() >= GameMain.landY)
         {
            _loc1_ = Math.abs(Vx * 0.5);
            if(_loc1_ > 8)
            {
               _loc1_ = 8;
            }
            _loc2_ = Vy * 0.5;
            §§push(_loc2_);
            if(!true)
            {
               switch(107)
               {
               }
               switch(27)
               {
               }
               switch(-39)
               {
               }
            }
            if(§§pop() > 8)
            {
               _loc2_ = 8;
            }
            §§push(roleCon.roleData.moveData);
            §§push(-_loc1_);
            if(!(8 - 9))
            {
               switch(-80)
               {
               }
            }
            §§pop().downBounce1_x = §§pop();
            roleCon.roleData.moveData.downBounce1_y = _loc2_;
            move_hurtY_end();
         }
         else
         {
            doMoveY(Vy);
            Vy += Vg;
         }
      }
      
      public function move_Y1_end() : *
      {
         roleCon.inAir = false;
         roleCon.py = GameMain.landY;
         roleCon.act_mc.y = roleCon.py;
         if(flag_end != "")
         {
            roleCon.gotoFlag(flag_end);
         }
         else
         {
            §§push(action_end);
            if(!typeof (77 + 120))
            {
               switch(4)
               {
               }
               101 << 1;
               switch(2)
               {
               }
            }
            if(§§pop() != "")
            {
               if(!Boolean(this))
               {
                  if((-83 & 8) != true)
                  {
                  }
               }
               roleCon.toAction_end(action_end);
            }
            else if(action_link != "")
            {
               §§push(roleCon);
               if(!(-24 << 0))
               {
                  switch(21)
                  {
                  }
                  if(35 >> 1 !== (-73 ^ 0x76))
                  {
                  }
                  switch(-9)
                  {
                  }
               }
               §§pop().toAction_link(action_link);
            }
         }
         clearVar();
      }
      
      public function movePos(param1:*, param2:*) : *
      {
         §§push(this);
         if(!(0x75 & 0x31))
         {
            switch(43)
            {
            }
         }
         var _loc4_:* = undefined;
         param1 *= roleCon.scale;
         §§push(param2 * roleCon.scale);
         if(!(Boolean(-11 >> 0)))
         {
            switch(26)
            {
            }
            if((0x6F ^ 0x2D) !== 121 - -73)
            {
            }
         }
         param2 = §§pop();
         var _loc3_:* = ArmorArena.check(roleCon,param1);
         roleCon.px += _loc3_;
         roleCon.py += param2;
         if(_loc3_ != param1)
         {
            §§push(_loc3_ - param1);
            if(!(Boolean(-55 << 0)))
            {
               switch(51)
               {
               }
               this;
               return 31 - 18;
            }
            _loc4_ = §§pop();
            roleCon.act_mc.x += _loc4_;
         }
      }
      
      public function start_move_Y1(param1:Object) : *
      {
         dataObj = param1;
         Vx = dataObj.Vx * roleCon.vRate_x;
         §§push(§§findproperty(Vy));
         if(!(-20 & -69))
         {
            if(false)
            {
            }
         }
         §§pop().Vy = -dataObj.Vy * roleCon.vRate_y;
         Va = dataObj.Va;
         Vg = dataObj.Vg;
         if(Va == -999)
         {
            §§push(§§findproperty(Va));
            if(!typeof (9 - 108))
            {
               switch(54)
               {
               }
               if(16 >> 2 != (0x2D & -12))
               {
               }
               throw 13 - 127;
            }
            §§pop().Va = Va0;
         }
         if(Vg == -999)
         {
            Vg = Vg0;
         }
         if(Vy == 0)
         {
            Vy = -10;
         }
         §§push(§§findproperty(action_end));
         §§push(dataObj);
         if(!(Boolean(0x0A | -89)))
         {
            if((-51 & 0x2F) == true)
            {
            }
            if(88 << 1 < true)
            {
            }
            return true;
         }
         §§pop().action_end = §§pop().action_end;
         action_link = dataObj.action_link;
         §§push(§§findproperty(flag_end));
         §§push(dataObj);
         if(!Boolean(~0x5D))
         {
            0x49 ^ -46;
         }
         §§pop().flag_end = §§pop().flag_end;
         moveType = "Y1";
         moveDir = roleCon.dir;
         roleCon.inAir = true;
         Vx0 = Vx;
         Vy0 = Vy;
         onProcess = move_Y1;
      }
      
      public function doMoveX(param1:*) : *
      {
         §§push(ArmorArena);
         §§push(roleCon);
         §§push(param1);
         if(!(Boolean(-46 - -15)))
         {
            if((0x7A & -87) <= 32 >> 2)
            {
            }
         }
         var _loc2_:* = §§pop().check(§§pop(),§§pop());
         if(Boolean(roleCon.act_mc.pos_mc) && Boolean(roleCon.act_mc.pos_mc.stage))
         {
            if(!typeof ~-108)
            {
               92 >> 1;
               if(65 >> 3 !== -108 >> 0)
               {
               }
            }
            roleCon.px += _loc2_;
            if(!typeof ~0x1E)
            {
               switch(-87)
               {
               }
               switch(96)
               {
               }
            }
            §§push(roleCon.act_mc);
            §§push(roleCon.act_mc.x);
            if(!(-80 | -113))
            {
               -105 | 3;
               if((0x4B & -79) < 39 - 46)
               {
               }
               if(44 >> 0 >= (0x68 & 0x52))
               {
               }
            }
            §§pop().x = §§pop() + _loc2_;
         }
         else
         {
            §§push(roleCon);
            §§push(roleCon.px);
            if(!typeof (52 >> 3))
            {
               if(-28 << 0 > (0x36 & -93))
               {
               }
               if(-91 - -30)
               {
               }
            }
            §§pop().px = §§pop() + _loc2_;
            roleCon.act_mc.x = roleCon.px;
         }
      }
      
      protected function doMoveY(param1:*) : *
      {
         if(Boolean(roleCon.act_mc.pos_mc) && Boolean(roleCon.act_mc.pos_mc.stage))
         {
            if(!(Boolean(-109 + -57)))
            {
               if(~0x43)
               {
               }
               if(122 >> 0 < 115 + 105)
               {
               }
            }
            roleCon.py += param1;
            §§push(roleCon.act_mc);
            §§push(roleCon);
            if(!(-8 | 0x10))
            {
               if(-6 - 126)
               {
               }
            }
            §§push(§§pop().act_mc.y);
            if(!(109 << 1))
            {
               switch(-43)
               {
               }
               if(!(0x19 & -29))
               {
               }
            }
            §§pop().y = §§pop() + param1;
         }
         else
         {
            roleCon.py += param1;
            roleCon.act_mc.y = roleCon.py;
         }
      }
      
      public function move_hurtY_end() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = undefined;
         roleCon.inAir = false;
         if(!(Boolean(-29 - 84)))
         {
            switch(-128)
            {
            }
            throw this;
         }
         §§push(roleCon);
         §§push(GameMain.landY);
         if(!(Boolean(97 - -34)))
         {
            switch(-30)
            {
            }
         }
         §§pop().py = §§pop();
         roleCon.act_mc.y = roleCon.py;
         onProcess = null;
         if(action_end == "")
         {
            var _temp_2:* = roleCon.action == "hurt_a2" || roleCon.action == "hurt_far1";
            §§push(_temp_2);
            if(!_temp_2)
            {
               §§pop();
               §§push(roleCon);
               if(!(111 - -40))
               {
                  return -78 - -44;
               }
               §§push(§§pop().action == "hurt_far2");
            }
            if(§§pop())
            {
               action_end = "down2";
            }
            else
            {
               action_end = "down1";
            }
         }
         if(roleCon.isDie)
         {
            if(action_end == "down1")
            {
               action_end = "die";
            }
            else if(action_end == "down2")
            {
               action_end = "die2";
            }
            if(!roleCon.isHero)
            {
               _loc1_ = roleCon.act_mc.body_mc;
               _loc2_ = Pos.LtoL(_loc1_,ClassLink["GameMain"].eff_ld);
               EffLoader.self.addObj("eff_bodyBoom1",_loc2_.x,_loc2_.y,roleCon.dir);
               roleCon.remove();
            }
         }
         roleCon.toAction_link(action_end);
         action_end = "";
         clearVar();
      }
      
      public function setVar(param1:*) : void
      {
         roleCon = param1;
         §§push(§§findproperty(Va0));
         if(false)
         {
            switch(-36)
            {
            }
         }
         §§pop().Va0 = roleCon.Va;
         if(!(Boolean(94 - 27)))
         {
            switch(-63)
            {
            }
            if(-36 - -20 === (0x75 & 0x4F))
            {
            }
         }
         Vg0 = roleCon.Vg;
      }
      
      public function setVar2(param1:*) : void
      {
         opp = param1;
      }
      
      public function process() : void
      {
         §§push(this);
         if(!(29 << 1))
         {
            switch(71)
            {
            }
            if((-78 & 0x2A) > (-127 | -9))
            {
            }
         }
         if(Boolean(onProcess))
         {
            §§push(§§findproperty(onProcess));
            if(!typeof (0x6F | -71))
            {
               if((-28 & -96) <= (0x71 & 0x42))
               {
               }
               return 0x2D | -103;
            }
            §§pop().onProcess();
            if(!~-19)
            {
               switch(11)
               {
               }
               switch(-97)
               {
               }
            }
         }
      }
      
      public function move_hitFrezze() : *
      {
         if(dirHitFrezze == 1)
         {
            §§push(§§findproperty(dirHitFrezze));
            if(!true)
            {
               switch(127)
               {
               }
               0x37 | -40;
            }
            §§pop().dirHitFrezze = -1;
            roleCon.act_mc.x += shakeDis;
         }
         else
         {
            dirHitFrezze = 1;
            §§push(roleCon.act_mc);
            §§push(roleCon.act_mc.x);
            §§push(shakeDis);
            if(!(Boolean(0x27 | 0x1B)))
            {
               switch(100)
               {
               }
            }
            §§pop().x = §§pop() - §§pop();
         }
         §§push(§§findproperty(shakeDis));
         if(!Boolean(~-37))
         {
            switch(-35)
            {
            }
            switch(12)
            {
            }
            throw 15 >> 2;
         }
         --§§pop().shakeDis;
         if(shakeDis < 1)
         {
            shakeDis = 1;
         }
      }
   }
}

§§push(this);
if(!(41 - 72))
{
   if(true != -108 - 17)
   {
   }
}
§§push(§§findproperty(MoveControl_core));
if(!typeof (-32 >> 2))
{
   if(this)
   {
   }
}
§§push(§§newclass(MoveControl_core,Object));
if(!(Boolean(-4 - 88)))
{
   10 - 23;
   switch(-4)
   {
   }
   switch(-24)
   {
   }
}

