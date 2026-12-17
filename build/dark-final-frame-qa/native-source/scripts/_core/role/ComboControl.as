package _core.role
{
   import _fw.util.*;
   import flash.display.*;
   import flash.events.*;
   import flash.utils.*;
   import shadows.*;
   
   public class ComboControl extends MovieClip
   {
      
      public var doCombo:Function;
      
      protected var dir:int;
      
      protected var startSkill:String;
      
      protected var skill:String;
      
      protected var actIn:String;
      
      public var src_mc:MovieClip;
      
      protected var arr:Array;
      
      protected var comboIndex:int = 0;
      
      protected var isCheckSuccess:Boolean = false;
      
      protected var inComboChain:Boolean = false;
      
      public var roleCon:*;
      
      protected var comboNameLast:String;
      
      protected var f_cancel:Number;
      
      protected var obj:Object;
      
      protected var comboName:String;
      
      protected var type:String;
      
      public var isCheck:Boolean = false;
      
      public function ComboControl()
      {
         super();
      }
      
      public function clearComboChain() : void
      {
         §§push(this);
         if(!typeof this)
         {
            switch(-96)
            {
            }
            throw -71 & -1;
         }
         if(!(Boolean(15 << 2)))
         {
            if(this <= -26 + -45)
            {
            }
            switch(-9)
            {
            }
            0x18 | -95;
         }
         §§push(§§findproperty(inComboChain));
         §§push(false);
         if(!(Boolean(9 ^ -53)))
         {
            ~0x34;
            if(true < (-58 & -66))
            {
            }
         }
         §§pop().inComboChain = §§pop();
         comboIndex = 0;
      }
      
      protected function doCheck_chain_2(param1:String, param2:String, param3:String, param4:String) : Boolean
      {
         var _loc5_:String = null;
         var _loc6_:Array = null;
         var _loc7_:String = null;
         if(param1 == param2)
         {
            if(!roleCon.checkComboActive(obj.comboName,param1))
            {
               return false;
            }
            _loc5_ = roleCon.getAct_last();
            §§push(param3 != "");
            if(!(-68 + -37))
            {
               if(70 >> 1)
               {
               }
               switch(38)
               {
               }
               return -45 | -84;
            }
            if(§§pop() && param3 != _loc5_)
            {
               return false;
            }
            if(param4.indexOf("|") != -1)
            {
               _loc6_ = param4.split("|");
               param2 = _loc6_[0];
               _loc7_ = _loc6_[1];
               if(roleCon.checkNoPower(param2))
               {
                  return false;
               }
               §§push(§§findproperty(isCheckSuccess));
               §§push(true);
               if(!(-1 >> 1))
               {
                  if(71 << 0)
                  {
                  }
                  switch(-110)
                  {
                  }
               }
               §§pop().isCheckSuccess = §§pop();
               if(param2 != "")
               {
                  roleCon.actCon.toAction2(param2,dir);
               }
               if(_loc7_ != "")
               {
                  roleCon.gotoFlag(_loc7_);
               }
               return true;
            }
            if(param4.indexOf("frame") != -1)
            {
               isCheckSuccess = true;
               roleCon.gotoFlag(param4);
               return true;
            }
            isCheckSuccess = true;
            roleCon.actCon.toAction2(param4,dir);
            if(!(Boolean(87 + 41)))
            {
               if((5 ^ 0x22) >= true)
               {
               }
               return this;
            }
            return true;
         }
         return false;
      }
      
      public function setCombo1(param1:Object, param2:MovieClip) : void
      {
         var _loc3_:Object = null;
         isCheck = true;
         src_mc = param2;
         obj = param1;
         comboName = obj.comboName;
         if(comboName == "")
         {
            comboName = roleCon.action;
         }
         if(inComboChain)
         {
            isCheck = true;
            var _loc4_:* = §§findproperty(comboIndex);
            §§push(_loc4_.comboIndex + 1);
            if(!(-59 ^ 0x50))
            {
               return -10 + -103;
            }
            var _loc5_:* = §§pop();
            _loc4_.comboIndex = _loc5_;
            if(!(-28 - -11))
            {
               return this;
            }
         }
         else
         {
            §§push(§§findproperty(checkHasComboChain));
            if(!(Boolean(-20 & -82)))
            {
               throw -76 ^ 0x64;
            }
            if(§§pop().checkHasComboChain())
            {
               isCheck = true;
               inComboChain = true;
               comboIndex = 0;
               startSkill = comboName;
            }
            else
            {
               _loc3_ = roleCon.roleData.comboData[comboName];
               if(_loc3_)
               {
                  if(!(Boolean(124 - 97)))
                  {
                     if(true > (-11 & 0x19))
                     {
                     }
                     throw 64 + 21;
                  }
                  obj.actArr = _loc3_.actArr;
                  obj.preSkillArr = _loc3_.preSkillArr;
                  obj.skillArr = _loc3_.skillArr;
               }
            }
         }
         §§push(src_mc);
         §§push(Event);
         if(!~0x72)
         {
            switch(-121)
            {
            }
            if((0x0C ^ 0x15) > true)
            {
            }
         }
         §§pop().addEventListener(§§pop().REMOVED_FROM_STAGE,e_remove);
      }
      
      protected function doCheck_chain(param1:String) : Boolean
      {
         var _loc2_:int = 0;
         if(!typeof true)
         {
            return ~-32;
         }
         §§push(undefined);
         if(!true)
         {
            if((-5 | 0x1C) < (0x6F & 0x6E))
            {
            }
         }
         var _loc3_:* = §§pop();
         var _loc4_:String = null;
         var _loc5_:* = undefined;
         var _loc6_:String = null;
         if(inComboChain)
         {
            _loc2_ = 0;
            while(_loc2_ < arr.length)
            {
               _loc3_ = arr[_loc2_];
               _loc4_ = arr[_loc2_][0];
               if(startSkill == _loc4_)
               {
                  if(comboIndex <= arr[_loc2_].length - 2)
                  {
                     if(!(comboIndex > 0 && arr[_loc2_][comboIndex][0] != comboNameLast))
                     {
                        _loc5_ = arr[_loc2_][comboIndex + 1];
                        if(doCheck_chain_2(param1,_loc5_[0],"",_loc5_[1]))
                        {
                           comboNameLast = _loc5_[0];
                           return true;
                        }
                     }
                  }
               }
               _loc2_++;
            }
            return false;
         }
         if(obj.actArr)
         {
            _loc2_ = 0;
            while(_loc2_ < obj.actArr.length)
            {
               if(!typeof (0x76 & 0x36))
               {
                  switch(-67)
                  {
                  }
                  if(true == (-78 & -17))
                  {
                  }
               }
               _loc6_ = "";
               if(_loc2_ < obj.preSkillArr.length)
               {
                  _loc6_ = obj.preSkillArr[_loc2_];
               }
               if(doCheck_chain_2(param1,obj.actArr[_loc2_],_loc6_,obj.skillArr[_loc2_]))
               {
                  return true;
               }
               _loc2_++;
            }
         }
         return false;
      }
      
      protected function e_check(param1:Event) : void
      {
      }
      
      protected function checkHasComboChain() : *
      {
         var _loc2_:String = null;
         §§push(0);
         if(!(Boolean(-51 | 0x61)))
         {
            if(0x1D | 5)
            {
            }
            switch(70)
            {
            }
            if(8 << 3 < (-27 | 0x30))
            {
            }
         }
         var _loc1_:* = §§pop();
         while(_loc1_ < arr.length)
         {
            §§push(arr[_loc1_]);
            §§push(0);
            if(!(122 + -17))
            {
               if(true != -5 + 124)
               {
               }
               switch(87)
               {
               }
               switch(125)
               {
               }
            }
            _loc2_ = §§pop()[§§pop()];
            if(_loc2_ == comboName)
            {
               return true;
            }
            if(!(Boolean(0x69 ^ 0x5E)))
            {
               if((0x6C | -8) != -22 + 14)
               {
               }
            }
            _loc1_++;
         }
         return false;
      }
      
      public function checkCombo(param1:String, param2:String, param3:int) : Boolean
      {
         skill = param1;
         actIn = param2;
         dir = param3;
         if(!isCheck)
         {
            return false;
         }
         f_cancel = obj.f_start;
         §§push(roleCon.isHit);
         if(!~-80)
         {
            true;
            if(this <= -99 - 16)
            {
            }
         }
         if(!§§pop())
         {
            if(!(0x34 | -53))
            {
               switch(115)
               {
               }
            }
         }
         if(roleCon.act_mc.currentFrame >= f_cancel)
         {
            isCheck = false;
            §§push(§§findproperty(doCheck_chain));
            if(!(28 >> 3))
            {
               switch(-57)
               {
               }
               switch(-100)
               {
               }
            }
            if(§§pop().doCheck_chain(actIn))
            {
               return true;
            }
            if(doCheck_cancel(skill))
            {
               return true;
            }
         }
         else if(roleCon.act_mc.currentFrame < f_cancel)
         {
            waitCombo();
            return true;
         }
         return false;
      }
      
      protected function doCheck_cancel(param1:String) : Boolean
      {
         var skLevel_now:int;
         var shadowFunc:Function;
         var power:int;
         var power0:int;
         var skLevel_to:int;
         var skill:String;
         var color:int;
         if(!(-115 & -108))
         {
            if(-90 >> 3)
            {
            }
            if((0x3D ^ 0x24) < this)
            {
            }
            if(true < this)
            {
            }
         }
         color = 0;
         power0 = 0;
         skill = param1;
         skLevel_to = 0;
         skLevel_now = 0;
         if(roleCon.roleData.actList[skill])
         {
            skLevel_to = int(roleCon.roleData.actList[skill].level);
         }
         if(roleCon.roleData.actList[roleCon.action])
         {
            skLevel_now = int(roleCon.roleData.actList[roleCon.action].level);
         }
         if(!roleCon.checkSkillActive(skill))
         {
            return false;
         }
         if(skill == roleCon.action)
         {
            return false;
         }
         if(skLevel_to < skLevel_now)
         {
            return false;
         }
         if(!(Boolean(-24 | -21)))
         {
            if(true >= -87 - 88)
            {
            }
            switch(33)
            {
            }
            switch(-99)
            {
            }
         }
         if(skLevel_to <= 10)
         {
            return false;
         }
         color = 2;
         var _temp_1:* = skLevel_now >= 20;
         §§push(_temp_1);
         if(!_temp_1)
         {
            §§pop();
            §§push(skill == "dodge_f");
            if(false)
            {
               switch(-12)
               {
               }
               switch(-15)
               {
               }
            }
         }
         if(§§pop())
         {
            power0 = 10;
            if(!roleCon.checkDecPower(power0))
            {
               return false;
            }
            roleCon.decPower(power0);
            color = 0;
         }
         power = int(roleCon.getSkillPower(skill));
         if(!roleCon.checkDecPower(power))
         {
            return false;
         }
         roleCon.actCon.toAction2(skill,dir);
         shadowFunc = function():void
         {
            Shadows.addShadows(roleCon.mc,8,3,10,true,color,1);
         };
         setTimeout(shadowFunc,10);
         return true;
      }
      
      protected function waitCombo() : void
      {
         if(!(-44 | -126))
         {
            if(60 - 71)
            {
            }
         }
         §§push(src_mc);
         if(!(Boolean(29 + -15)))
         {
            switch(-10)
            {
            }
            if(this >= (-58 | 0x4B))
            {
            }
         }
         §§push(Event);
         if(!typeof (-127 << 1))
         {
            switch(-50)
            {
            }
         }
         §§push(§§pop().ENTER_FRAME);
         if(!~-128)
         {
            switch(-91)
            {
            }
         }
         §§pop().addEventListener(§§pop(),e_waitCombo);
      }
      
      protected function waitCombo_check() : void
      {
         §§push(src_mc);
         if(!typeof ~0x0A)
         {
            return 0x2F | 0x15;
         }
         §§push(Event);
         if(!Boolean(this))
         {
            switch(77)
            {
            }
         }
         §§push(§§pop().ENTER_FRAME);
         if(!(0x6E | -41))
         {
            if(true > ~-37)
            {
            }
            switch(-103)
            {
            }
            if(!(0x15 & 0x54))
            {
            }
         }
         §§pop().addEventListener(§§pop(),e_waitCombo);
      }
      
      protected function e_remove(param1:Event) : void
      {
         if(!isCheckSuccess)
         {
            if(!(0x29 ^ 0x6D))
            {
               if(57 << 3)
               {
               }
               if(-115 - 92)
               {
               }
               if(-50 << 2 >= -64 - -70)
               {
               }
            }
            clearComboChain();
            if(!this)
            {
               if(true < (0x43 & -32))
               {
               }
               if(false)
               {
               }
            }
         }
         isCheck = false;
         isCheckSuccess = false;
         param1.target.removeEventListener(Event.ENTER_FRAME,e_waitCombo);
      }
      
      public function setVar(param1:*) : void
      {
         §§push(§§findproperty(roleCon));
         if(!(55 + 78))
         {
            switch(106)
            {
            }
            switch(13)
            {
            }
         }
         §§pop().roleCon = param1;
         §§push(§§findproperty(arr));
         §§push(roleCon);
         if(!~-6)
         {
            switch(-122)
            {
            }
            if(-59 - -61 === (4 ^ 0x2A))
            {
            }
            switch(-113)
            {
            }
         }
         §§push(§§pop().roleData);
         if(!(0x0D ^ -127))
         {
            throw true;
         }
         §§pop().arr = §§pop().comboDataArray;
      }
      
      protected function e_waitCombo(param1:Event) : void
      {
         if(roleCon.act_mc.currentFrame >= f_cancel)
         {
            isCheck = false;
            §§push(§§findproperty(doCheck_chain));
            §§push(actIn);
            if(false)
            {
               if(122 - 4 === 70 - 15)
               {
               }
            }
            §§push(§§pop().doCheck_chain(§§pop()));
            if(!(-99 | -11))
            {
               return ~-86;
            }
            if(!§§pop())
            {
               §§push(doCheck_cancel(skill));
               if(!(74 >> 2))
               {
                  if(119 + -4 >= 45 >> 2)
                  {
                  }
               }
               if(!§§pop())
               {
               }
            }
            param1.target.removeEventListener(Event.ENTER_FRAME,e_waitCombo);
         }
         if(!param1.target.stage)
         {
            if(!Boolean(~0x35))
            {
               switch(-21)
               {
               }
               if(-73 << 3 > ~0x42)
               {
               }
               if((0x7E & 0x55) !== -61 - 76)
               {
               }
            }
            param1.target.removeEventListener(Event.ENTER_FRAME,e_waitCombo);
         }
      }
   }
}

§§push(§§findproperty(ComboControl));
if(!(Boolean(0x42 | -51)))
{
   if(-50 - 113 !== (-120 & -21))
   {
   }
   if(36 - -117 != this)
   {
   }
}
§§push(EventDispatcher);
if(!~-80)
{
   if(false)
   {
   }
   if((-117 ^ -66) <= (-73 & 0x54))
   {
   }
   switch(11)
   {
   }
}
§§push(Sprite);
if(false)
{
   return ~0x4A;
}
if(!(0x3B & -99))
{
   return -60 | 0x3B;
}
§§push(§§newclass(ComboControl,MovieClip));
if(false)
{
   if(~0x38 === this)
   {
   }
   if(97 + -87)
   {
   }
   if(113 - -12 >= true)
   {
   }
}

