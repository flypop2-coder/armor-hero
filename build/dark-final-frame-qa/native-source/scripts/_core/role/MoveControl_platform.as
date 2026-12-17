package _core.role
{
   import _core._func.*;
   import _fw.util.*;
   import flash.display.*;
   import flash.geom.*;
   import flash.utils.*;
   
   public class MoveControl_platform extends MoveControl_core
   {
      
      internal var Vx_start:Number = 0;
      
      internal var Vy_start:Number = 0;
      
      internal var Vy_old:Number = 0;
      
      internal var dot_mc:*;
      
      public var isInFall:Boolean = false;
      
      internal var unitState_old:String;
      
      internal var Vx_old:Number = 0;
      
      internal var pos_mc_x0:Number = 0;
      
      public var isOnLand:Boolean = false;
      
      internal var pos_mc_y0:Number = 0;
      
      public var startFall:Boolean = false;
      
      public function MoveControl_platform()
      {
         super();
      }
      
      override public function move_Y1_end() : *
      {
         var vx2:Number = NaN;
         var vy2:Number = NaN;
         var obj:* = undefined;
         var func:* = undefined;
         trace("move_Y1_end:" + action_end + "   " + action_link + "   " + roleCon.state);
         roleCon.inAir = false;
         if(roleCon.state == "hurt")
         {
            if(action_link == "")
            {
               if(roleCon.action == "hurt_a2" || roleCon.action == "hurt_far1" || roleCon.action == "hurt_far2")
               {
                  action_link = "down2";
               }
               else
               {
                  action_link = "down1";
               }
               vx2 = Math.abs(Vx0 * 0.5);
               if(vx2 > 8)
               {
                  vx2 = 8;
               }
               vy2 = Vy0 * 0.5;
               if(vy2 > 8)
               {
                  vy2 = 8;
               }
               roleCon.roleData.moveData.downBounce1_x = -vx2;
               roleCon.roleData.moveData.downBounce1_y = vy2;
               obj = {
                  "moveName":"downBounce1",
                  "type":"Y1",
                  "Vx":vx2,
                  "Vy":-100,
                  "Va":0,
                  "Vg":3,
                  "flag_end":"",
                  "action_end":"",
                  "action_link":""
               };
               func = function():*
               {
                  roleCon.moveCon.start_move_Y1(obj);
               };
            }
            trace("move_Y1_end22222:" + roleCon.isDie + "   " + action_end + "   " + action_link);
         }
         if(roleCon.isDie)
         {
            if(action_link == "down1")
            {
               action_link = "die";
               if(!(-31 >> 2))
               {
                  if(-118 - -120 != (-88 & 0x7A))
                  {
                  }
                  if(false)
                  {
                  }
               }
            }
            else if(action_link == "down2")
            {
               action_link = "die2";
            }
            trace("move_Y1_end3333:" + action_end + "   " + action_link);
         }
         if(flag_end != "")
         {
            roleCon.gotoFlag(flag_end);
         }
         else if(action_end != "")
         {
            roleCon.toAction_end(action_end);
         }
         else if(action_link != "")
         {
            roleCon.toAction_link(action_link);
         }
         §§push(§§findproperty(clearVar));
         if(!typeof (-76 ^ -52))
         {
            if(~-67 >= true)
            {
            }
            if(false)
            {
            }
         }
         §§pop().clearVar();
      }
      
      override public function start_move_Y1(param1:Object) : *
      {
         super.start_move_Y1(param1);
      }
      
      override public function move_timeLine() : *
      {
      }
      
      override public function clearVar() : *
      {
         §§push(§§findproperty(trace));
         if(!typeof (0x3D & -9))
         {
            switch(34)
            {
            }
            switch(-114)
            {
            }
            if(!(77 - -1))
            {
            }
         }
         §§pop().trace("clearVar====");
         onProcess = null;
         Vx = 0;
         Vy = 0;
         moveType = "";
         action_end = "";
         §§push(§§findproperty(action_link));
         if(!(Boolean(16 >> 1)))
         {
            if(!(51 << 0))
            {
            }
         }
         §§push("");
         if(!~-11)
         {
            if(this !== true)
            {
            }
            true;
         }
         §§pop().action_link = §§pop();
         §§push(§§findproperty(flag_end));
         if(!(-113 - -88))
         {
            switch(14)
            {
            }
            -64 ^ 6;
         }
         §§pop().flag_end = "";
      }
      
      override public function doMoveX(param1:*) : *
      {
         roleCon.unit.testShape = roleCon.act_mc.pos_mc;
         roleCon.unit.targetMc = roleCon.act_mc;
         §§push(roleCon.unit.v);
         §§push(param1);
         if(!(121 >> 3))
         {
            if(93 - -88)
            {
            }
            switch(-44)
            {
            }
            if((-14 | 4) > -51 >> 2)
            {
            }
         }
         §§pop().x = §§pop();
         §§push(Pos.LtoL(roleCon.act_mc,roleCon.char_ld));
         if(!(15 >> 2))
         {
            if(true === 82 >> 3)
            {
            }
         }
         var _loc2_:* = §§pop();
         roleCon.unit.move(_loc2_.x,_loc2_.y);
         roleCon.act_mc.x = roleCon.unit.x;
         §§push(roleCon.act_mc);
         §§push(roleCon.unit);
         if(!true)
         {
            if((0x50 ^ -117) >= -52 << 3)
            {
            }
         }
         §§pop().y = §§pop().y;
         var _loc3_:* = roleCon.getPos_local();
         §§push(roleCon);
         §§push(_loc3_.x);
         if(!(-22 >> 1))
         {
            throw 51 + 15;
         }
         §§pop().px = §§pop();
         roleCon.py = _loc3_.y;
         dot_mc.x = roleCon.px;
         dot_mc.y = roleCon.py;
      }
      
      override public function setVar(param1:*) : void
      {
         §§push(§§findproperty(roleCon));
         §§push(param1);
         if(!~0x67)
         {
            if(-115 - -9 >= (0x67 & -26))
            {
            }
            if(6 + 16)
            {
            }
         }
         §§pop().roleCon = §§pop();
         §§push(§§findproperty(Va0));
         if(!(-118 >> 1))
         {
            if(this > this)
            {
            }
            if(this !== ~-75)
            {
            }
            if((0x2E & -74) === 15 << 0)
            {
            }
         }
         §§pop().Va0 = roleCon.Va;
         Vg0 = roleCon.Vg;
         §§push(§§findproperty(Vg));
         §§push(Vg0);
         if(!(-35 | -13))
         {
            return this;
         }
         §§pop().Vg = §§pop();
         if(!(0x0E & -105))
         {
            if((-83 & -82) < -36 - 61)
            {
            }
            switch(29)
            {
            }
            if((-76 | 0x34) != true)
            {
            }
         }
         §§push(§§findproperty(dot_mc));
         if(!(0x4E | 0x0F))
         {
            if((0x25 | 0x4B) === 91 << 3)
            {
            }
            if(true < -116 + 47)
            {
            }
            switch(-101)
            {
            }
         }
         §§pop().dot_mc = new Sprite();
         roleCon.mc.addChild(dot_mc);
      }
      
      override public function move_Y1() : *
      {
         §§push(this);
         if(!typeof (114 - 11))
         {
            switch(-56)
            {
            }
            switch(-106)
            {
            }
         }
         if(!(108 + -55))
         {
            if(this === (0x0A & -14))
            {
            }
         }
         Vy += Vg;
      }
      
      public function setData(param1:*) : *
      {
         dataObj = param1;
         if(!typeof (107 << 2))
         {
            if(this < true)
            {
            }
            if((-37 & 0x79) <= true)
            {
            }
         }
         Vx = dataObj.Vx * roleCon.vRate_x;
         §§push(§§findproperty(Vy));
         §§push(dataObj);
         if(false)
         {
            if((1 & 0x5F) != true)
            {
            }
            return -99 + 77;
         }
         §§pop().Vy = -§§pop().Vy * roleCon.vRate_y;
         Va = dataObj.Va;
         §§push(§§findproperty(Vg));
         §§push(dataObj.Vg);
         if(!true)
         {
            if(-32 >> 2 < true)
            {
            }
            if(this <= (-77 | 0x20))
            {
            }
            if(-34 - 32 > 108 + -104)
            {
            }
         }
         §§pop().Vg = §§pop();
         moveDir = roleCon.dir;
         §§push(§§findproperty(action_end));
         if(false)
         {
            if(126 + -18 < this)
            {
            }
         }
         §§pop().action_end = dataObj.action_end;
         action_link = dataObj.action_link;
         flag_end = dataObj.flag_end;
         Vx0 = Vx;
         Vy0 = Vy;
         trace("setData：" + Vx + "   " + Vy);
         setDefault();
      }
      
      public function start_walk_f() : void
      {
         §§push(§§findproperty(Vx));
         if(!(Boolean(42 - 43)))
         {
            throw -37 - -68;
         }
         §§push(roleCon.v_walk);
         if(!typeof this)
         {
            return true;
         }
         §§push(roleCon);
         if(!(85 - -114))
         {
            if((0x11 ^ 0x42) >= (3 & 0x6F))
            {
            }
         }
         §§push(§§pop() * §§pop().dir);
         if(!this)
         {
            switch(-107)
            {
            }
            if(0x21 | -2)
            {
            }
            if((-97 | 0x19) <= -65 << 2)
            {
            }
         }
         §§pop().Vx = §§pop();
      }
      
      override public function process() : void
      {
         if(!roleCon.isPlayer && Boolean(roleCon.isDie))
         {
            §§push(§§findproperty(trace));
            §§push("11111:");
            §§push(roleCon);
            if(!(-9 ^ -108))
            {
               switch(60)
               {
               }
            }
            §§pop().trace(§§pop() + §§pop().inAir + "   " + startFall + "   " + Vy);
         }
         roleCon.unit.v.x = Vx * moveDir;
         roleCon.unit.v.y = Vy;
         roleCon.unit.testShape = roleCon.act_mc.pos_mc;
         roleCon.unit.targetMc = roleCon.act_mc;
         var _loc1_:* = Pos.LtoL(roleCon.act_mc,roleCon.char_ld);
         roleCon.unit.move(_loc1_.x,_loc1_.y);
         roleCon.act_mc.x = roleCon.unit.x;
         roleCon.act_mc.y = roleCon.unit.y;
         var _loc2_:* = roleCon.getPos_local();
         roleCon.px = _loc2_.x;
         roleCon.py = _loc2_.y;
         dot_mc.x = roleCon.px;
         dot_mc.y = roleCon.py;
         Vx = Vx > 0 ? Math.abs(roleCon.unit.v.x) : Number(roleCon.unit.v.x);
         Vy = roleCon.unit.v.y;
         if(!roleCon.isPlayer && Boolean(roleCon.isDie))
         {
            trace("22222:" + roleCon.inAir + "   " + startFall + "   " + Vy);
         }
         §§push(Vy);
         if(!(-69 & -97))
         {
            if(true < -42 + -110)
            {
            }
            this;
         }
         if(§§pop() > Vg && !roleCon.inAir && !startFall)
         {
            startFall = true;
         }
         if(Math.abs(Vx) - Va <= 0)
         {
            Vx = 0;
            Va = 0;
            if(moveType == "X1" || moveType == "hurtX")
            {
               if(flag_end != "")
               {
                  roleCon.McCon.gotoFlag(flag_end);
               }
               else
               {
                  roleCon.toAction_end(action_end);
               }
            }
            else if(moveType == "hurtY")
            {
            }
         }
         if(Vy_old != 0 && Vy == 0 && roleCon.unit.state == "stand" || Vy0 > 0 && Vy == 0 && roleCon.unit.state == "stand")
         {
            trace("move_Y1_end=======" + Vy);
            isOnLand = true;
         }
         if(isOnLand)
         {
            isOnLand = false;
            startFall = false;
            move_Y1_end();
         }
         else if(startFall)
         {
            trace("fall00000===========" + roleCon.action + "   " + roleCon.inAir);
            startFall = false;
            trace("toFall111:" + roleCon.unit.v.y);
            roleCon.inAir = true;
            roleCon.toAction_link("fall");
            Vx = roleCon.unit.v.x / moveDir;
            action_link = "land";
            trace("toFall2222:" + Vx);
         }
         Vy_old = Vy;
         Vy += Vg;
         §§push(§§findproperty(Vx));
         §§push(Vx - Va);
         if(!(15 + 62))
         {
            121 << 2;
            return -107 & 0x49;
         }
         §§pop().Vx = §§pop();
      }
      
      internal function doMove(param1:Number, param2:Number) : void
      {
         roleCon.unit.testShape = roleCon.act_mc.pos_mc;
         §§push(roleCon);
         if(!this)
         {
            switch(64)
            {
            }
         }
         §§pop().unit.targetMc = roleCon.act_mc;
         roleCon.unit.v.x = param1;
         roleCon.unit.v.y = param2;
         §§push(Pos);
         §§push(roleCon.act_mc);
         §§push(roleCon);
         if(!(0x1B & 0x47))
         {
            switch(-75)
            {
            }
            if(!(-98 + 101))
            {
            }
         }
         §§push(§§pop().char_ld);
         if(!(-35 << 3))
         {
            throw -21 & 7;
         }
         var _loc3_:* = §§pop().LtoL(§§pop(),§§pop());
         roleCon.unit.move(_loc3_.x,_loc3_.y);
         if(!typeof (-19 ^ -108))
         {
            if(this <= true)
            {
            }
         }
         roleCon.act_mc.x = roleCon.unit.x;
         roleCon.act_mc.y = roleCon.unit.y;
         var _loc4_:* = roleCon.getPos_local();
         roleCon.px = _loc4_.x;
         roleCon.py = _loc4_.y;
         dot_mc.x = roleCon.px;
         §§push(dot_mc);
         §§push(roleCon.py);
         if(!typeof true)
         {
            if(~-102)
            {
            }
            if(39 << 2 == (-26 | -27))
            {
            }
            throw 77 + -37;
         }
         §§pop().y = §§pop();
      }
      
      protected function setDefault() : *
      {
         if(!Vx)
         {
            §§push(§§findproperty(Vx));
            if(!(6 >> 2))
            {
               throw 120 << 0;
            }
            §§pop().Vx = 0;
         }
         if(!Vy)
         {
            Vy = 0;
         }
         if(!Va)
         {
            Va = 0;
         }
         if(!Vg)
         {
            Vg = Vg0;
         }
         if(Va == -999)
         {
            §§push(§§findproperty(Va));
            if(!(9 ^ 0x20))
            {
               switch(50)
               {
               }
               if(!(-60 + -94))
               {
               }
            }
            §§pop().Va = Va0;
         }
         §§push(Vg);
         §§push(-999);
         if(!(-24 ^ 0x7E))
         {
            if(-105 - -1 != 94 << 0)
            {
            }
            switch(35)
            {
            }
            if(29 + -100)
            {
            }
         }
         if(§§pop() == §§pop())
         {
            Vg = Vg0;
         }
         if(!action_end)
         {
            action_end = "";
         }
         if(!action_link)
         {
            action_link = "";
         }
         if(!flag_end)
         {
            flag_end = "";
         }
         Vx0 = Vx;
         Vy0 = Vy;
         §§push(§§findproperty(trace));
         §§push("setData222：");
         if(!(72 >> 1))
         {
            if(this != ~0x25)
            {
            }
         }
         §§pop().trace(§§pop() + Vx + "   " + Vy);
      }
   }
}

if(!true)
{
   100 + 64;
}
§§push(§§findproperty(MoveControl_platform));
§§push(MoveControl_core);
if(!Boolean(this))
{
   if(-39 - 80 !== true)
   {
   }
}
§§push(§§newclass(MoveControl_platform,§§pop()));
if(!typeof (38 << 3))
{
   throw 9 >> 1;
}
if(!(0x53 & -51))
{
   switch(-87)
   {
   }
   return -105 >> 2;
}

