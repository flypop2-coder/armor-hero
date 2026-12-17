package _core.role
{
   import _fw.util.*;
   import flash.display.*;
   import flash.events.KeyboardEvent;
   
   public class ActionControl
   {
      
      protected var act_mc:*;
      
      protected var actLink:*;
      
      protected var actFunc:*;
      
      protected var roleDomain:*;
      
      protected var roleCon:*;
      
      public function ActionControl()
      {
         super();
      }
      
      protected function toAction1(param1:String, param2:Number = 0) : *
      {
         §§push(this);
         if(false)
         {
            throw -103 >> 2;
         }
         if(!typeof (53 - 43))
         {
            if(83 >> 0 < this)
            {
            }
         }
         §§push(§§findproperty(toAction2));
         §§push(param1);
         if(!typeof this)
         {
            if(~0x69 > this)
            {
            }
            if(!(66 - -66))
            {
            }
            return -42 - 50;
         }
         §§push(param2);
         if(!(-85 & -94))
         {
            if(true != true)
            {
            }
            if(-31 - -82 != -21 >> 0)
            {
            }
            if(~3 < -117 << 1)
            {
            }
         }
         §§pop().toAction2(§§pop(),§§pop());
      }
      
      public function toAction2(param1:String, param2:Number = 0) : *
      {
         var power:int;
         var act:String = param1;
         var _dir:Number = param2;
         if(!roleCon.roleData.actList[act])
         {
            throw new Error("动作未定义：：" + act);
         }
         if(roleCon.inAir)
         {
            if(!isAllowAir(act))
            {
               §§push(false);
               if(!(36 >> 0))
               {
                  if(-81 + -16 > this)
                  {
                  }
               }
               return §§pop();
            }
         }
         if(roleCon.isFreeze)
         {
            roleCon.onFreezeEnd = function():*
            {
               roleCon.onFreezeEnd = null;
               toAction2(act,_dir);
            };
            return;
         }
         §§push(§§newactivation());
         if(!typeof this)
         {
            switch(73)
            {
            }
         }
         if(§§pop().§§slot[2] == -1)
         {
            if(roleCon.dir == 1)
            {
               roleCon.dir = -1;
            }
            else
            {
               roleCon.dir = 1;
            }
         }
         power = int(roleCon.getSkillPower(act));
         if(!roleCon.checkDecPower(power))
         {
            §§push(false);
            if(!(Boolean(-84 | -24)))
            {
               switch(30)
               {
               }
               switch(74)
               {
               }
               26 + 70;
            }
            return §§pop();
         }
         if(power > 0)
         {
            roleCon.decPower(power);
         }
         §§push(actFunc);
         if(!(Boolean(-108 | -32)))
         {
            if(this)
            {
            }
            switch(107)
            {
            }
         }
         if(§§pop().hasOwnProperty(act))
         {
            actFunc[act]();
         }
         else
         {
            doAction(act);
         }
      }
      
      public function setVar(param1:*, param2:*) : *
      {
         §§push(this);
         if(!(-23 - -100))
         {
            switch(106)
            {
            }
         }
         if(!Boolean(~0x50))
         {
            if(49 - -9 === ~-26)
            {
            }
            if(~0x5D < (0x54 ^ 5))
            {
            }
            76 + -127;
         }
         §§push(§§findproperty(roleCon));
         if(!(0x2C ^ -76))
         {
            if(~-4 <= -29 + 103)
            {
            }
            if(-77 >> 1 <= 71 << 0)
            {
            }
            switch(-111)
            {
            }
         }
         §§pop().roleCon = param1;
         if(false)
         {
            if(true !== true)
            {
            }
            if((0x7A | -30) != (-58 & -47))
            {
            }
            switch(67)
            {
            }
         }
         actFunc = param2;
      }
      
      public function doAction(param1:String) : Boolean
      {
         var _loc3_:* = undefined;
         if(param1 != "sk_jump_p" && param1 != "sk_jump_k")
         {
            roleCon.moveCon.Vx = 0;
            roleCon.moveCon.Vy = 0;
         }
         var _loc2_:* = 0;
         if(Boolean(act_mc) && Boolean(act_mc.stage))
         {
            act_mc.stop();
            if(act_mc.pos_mc)
            {
               _loc3_ = Pos.LtoL(act_mc.pos_mc,roleCon.char_ld);
               roleCon.px = _loc3_.x;
               roleCon.py = _loc3_.y;
            }
            roleCon.mc.removeChild(act_mc);
            actFunc.onProcess = null;
         }
         act_mc = getMC(param1);
         roleCon.mc.addChild(act_mc);
         act_mc.x = roleCon.px;
         §§push(act_mc);
         §§push(roleCon);
         if(!typeof this)
         {
            switch(-89)
            {
            }
         }
         §§pop().y = §§pop().py + roleCon.pz;
         roleCon.mc.pz = roleCon.pz + roleCon.landY;
         act_mc.scaleX = roleCon.scale * roleCon.dir;
         act_mc.scaleY = roleCon.scale;
         act_mc.roleCon = roleCon;
         roleCon.act_mc = act_mc;
         §§push(roleCon);
         §§push(param1);
         if(false)
         {
            switch(71)
            {
            }
         }
         §§pop().action = §§pop();
         roleCon.state = roleCon.getState(param1);
         roleCon.McCon.init(act_mc);
         roleCon.setActHistory(param1);
         if(roleCon.getState(param1) == "hurt")
         {
            roleCon.onActEnd = null;
         }
         return true;
      }
      
      public function checkActionAllow(param1:String) : Boolean
      {
         §§push(this);
         if(!(-19 << 2))
         {
            if(~0x3E === -90 >> 3)
            {
            }
         }
         §§push(roleCon.roleData);
         if(!this)
         {
            return 101 + -79;
         }
         var _loc2_:Object = §§pop().actList;
         §§push(_loc2_);
         if(!typeof (-79 << 1))
         {
            switch(-93)
            {
            }
            if(90 - 41 > true)
            {
            }
         }
         if(!§§pop()[roleCon.action])
         {
            if(!true)
            {
               switch(58)
               {
               }
            }
            return false;
         }
         var _loc3_:Array = _loc2_[roleCon.action].actAllow;
         if(_loc3_.indexOf(param1) != -1)
         {
            return true;
         }
         return false;
      }
      
      public function getMCLink(param1:String) : String
      {
         var _loc2_:* = param1;
         if(roleCon.roleData.mcLink[_loc2_])
         {
            §§push(roleCon.roleData);
            if(!true)
            {
               switch(-88)
               {
               }
               throw 115 >> 0;
            }
            §§push(§§pop().mcLink[_loc2_]);
            if(!typeof (-77 + 126))
            {
               switch(0)
               {
               }
               if((0x43 & 0x5F) < (0x74 | -50))
               {
               }
            }
            _loc2_ = §§pop();
         }
         return _loc2_;
      }
      
      public function getMC(param1:String) : MovieClip
      {
         param1 = getMCLink(param1);
         §§push(roleCon.preName);
         if(!(29 >> 2))
         {
            if(this !== 90 << 3)
            {
            }
         }
         §§push(§§pop() + "_" + param1);
         if(!(109 << 1))
         {
            switch(123)
            {
            }
            if(true >= ~-30)
            {
            }
            if(!this)
            {
            }
         }
         §§push(§§pop());
         if(Boolean(98 << 0))
         {
         }
         param1 = §§pop();
         if(!true)
         {
            return this;
         }
         var _loc2_:* = GetMC.getMC(param1,roleCon.roleName);
         if(!typeof (0x51 | 0x3F))
         {
            if(!(4 - -60))
            {
            }
            throw this;
         }
         return _loc2_;
      }
      
      public function process() : void
      {
         §§push(actFunc.onProcess);
         if(false)
         {
            return 0x43 & 0x7D;
         }
         if(§§pop())
         {
            actFunc.onProcess();
            if(!(0x70 & 0x49))
            {
               if((0x3F | -26) != ~-70)
               {
               }
               switch(-82)
               {
               }
            }
         }
      }
      
      public function getSkillMap(param1:String) : String
      {
         var _loc2_:String = param1;
         if(!(-4 << 2))
         {
            if(false)
            {
            }
         }
         var _temp_1:* = Boolean(roleCon.inAir);
         §§push(_temp_1);
         if(_temp_1)
         {
            if(false)
            {
               switch(-31)
               {
               }
               if(true <= (-118 | 0x2C))
               {
               }
            }
            §§pop();
            if(!(18 + 124))
            {
               if(true == 126 - 120)
               {
               }
               switch(-123)
               {
               }
            }
            §§push(Boolean(roleCon.roleData.skillMap[param1 + "_air"]));
         }
         if(§§pop())
         {
            §§push(roleCon.roleData.skillMap);
            §§push(param1 + "_air");
            if(!(Boolean(-94 >> 0)))
            {
               if(!(0x58 & 0x29))
               {
               }
               if(~0x27 <= (0x52 & -89))
               {
               }
               if(true >= (7 ^ -47))
               {
               }
            }
            _loc2_ = §§pop()[§§pop()];
         }
         else if(roleCon.roleData.skillMap[param1])
         {
            _loc2_ = roleCon.roleData.skillMap[param1];
            if(!true)
            {
               switch(114)
               {
               }
            }
         }
         return _loc2_;
      }
      
      public function toAction(param1:String, param2:String = "noraml", param3:Number = 0) : *
      {
         var act:String = null;
         var actState:String = null;
         var actIn:String = param1;
         var type:String = param2;
         var _dir:Number = param3;
         act = getSkillMap(actIn);
         if(!act)
         {
            return false;
         }
         if(type == "link")
         {
            toAction2(act);
            return true;
         }
         if(type == "cancel")
         {
            toAction2(act);
            return true;
         }
         §§push(roleCon.getState(act) == "attack");
         if(!(-14 >> 3))
         {
            if(-82 - -86 > -127 << 0)
            {
            }
         }
         var _temp_2:* = §§pop() || roleCon.getState(act) == "special";
         §§push(_temp_2);
         if(!_temp_2)
         {
            §§pop();
            §§push(type);
            if(!~0x15)
            {
               return -92 >> 2;
            }
            §§push(§§pop() == "attack");
         }
         if(§§pop())
         {
            if(Boolean(roleCon.isPlayer) && Boolean(roleCon.comboCon.isCheck))
            {
               §§push(roleCon.comboCon);
               if(false)
               {
               }
               §§push(act);
               §§push(actIn);
               if(!(-76 | -51))
               {
                  if((-2 | 0x0E) < 4 >> 2)
                  {
                  }
                  switch(17)
                  {
                  }
                  if(-20 << 2 < 89 << 0)
                  {
                  }
               }
               if(§§pop().checkCombo(§§pop(),§§pop(),_dir))
               {
                  return true;
               }
            }
            if(act_mc.preAct_mc)
            {
               roleCon.onActEnd = function():void
               {
                  toAction2(act,_dir);
               };
               return true;
            }
            actState = roleCon.getState(act);
            if(!checkActionAllow(act))
            {
               if(checkStateNotAllow(actState))
               {
                  return false;
               }
            }
            if(!roleCon.checkSkillActive(act))
            {
               return false;
            }
            toAction1(act,_dir);
            return true;
         }
         if(!checkActionAllow(act))
         {
            return false;
         }
         toAction1(act,_dir);
         return true;
      }
      
      public function isAllowAir(param1:String) : Boolean
      {
         §§push(roleCon.roleData.actList);
         if(!this)
         {
            if(true == ~-8)
            {
            }
            if(false)
            {
            }
            throw true;
         }
         var _loc2_:* = §§pop();
         §§push(_loc2_);
         §§push(param1);
         if(!true)
         {
            if(!~-113)
            {
            }
         }
         if(!§§pop()[§§pop()])
         {
            return false;
         }
         §§push(_loc2_);
         §§push(param1);
         if(!true)
         {
            switch(-39)
            {
            }
         }
         §§push(Boolean(§§pop()[§§pop()].allowAir));
         if(!(3 << 3))
         {
            if(this > true)
            {
            }
            if(this <= ~0x25)
            {
            }
         }
         return §§pop();
      }
      
      public function checkStateNotAllow(param1:String) : Boolean
      {
         §§push(null);
         if(!typeof (0x49 ^ -40))
         {
            if(~-96 !== 77 + 113)
            {
            }
            31 + 112;
            switch(95)
            {
            }
         }
         var _loc3_:Array = §§pop();
         var _loc2_:Object = roleCon.roleData.stateList;
         if(_loc2_[roleCon.state])
         {
            §§push(_loc2_);
            if(!(Boolean(0x4A & 0x68)))
            {
               switch(24)
               {
               }
               if(this)
               {
               }
               if(44 << 1 >= 76 - 42)
               {
               }
            }
            _loc3_ = §§pop()[roleCon.state].notAllow;
            §§push(_loc3_.indexOf(param1));
            §§push(-1);
            if(!(0x59 | 0x72))
            {
               switch(-63)
               {
               }
               switch(-108)
               {
               }
               switch(33)
               {
               }
            }
            if(§§pop() > §§pop())
            {
               return true;
            }
            if(!(-36 + -90))
            {
               if(!(0x68 ^ -24))
               {
               }
               return true;
            }
            return false;
         }
         return false;
      }
   }
}

§§push(this);
if(!(-23 << 0))
{
   if(!this)
   {
   }
   if(!(-100 >> 2))
   {
   }
}
if(!(-75 + 25))
{
   switch(40)
   {
   }
   if(-19 | 0x2C)
   {
   }
}
§§push(§§findproperty(ActionControl));
§§push(Object);
if(!(0x1F ^ 0x19))
{
   if(39 + 8)
   {
   }
   switch(55)
   {
   }
}
§§push(§§newclass(ActionControl,§§pop()));
if(!typeof (70 << 0))
{
   if(true !== true)
   {
   }
   if((0x0D & -75) === -126 >> 3)
   {
   }
   if(-125 + 46)
   {
   }
}
if(!(-101 >> 0))
{
   throw ~0x37;
}

