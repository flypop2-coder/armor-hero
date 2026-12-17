package _core.keyControl
{
   import flash.display.MovieClip;
   import flash.utils.*;
   
   public class Key_core extends MovieClip
   {
      
      protected var timeInterval_dir:Number;
      
      protected var timeLimit1:Number = 20;
      
      protected var time1:Number = 0;
      
      protected var inputArr_dir:Array = [];
      
      protected var timeDelay1_dir:Number = 200;
      
      protected var timeLimit2:Number = 200;
      
      protected var timeLimit3:Number = 50;
      
      protected var timeInterval_keyUp:Number;
      
      protected var keyType_dir:String = "";
      
      protected var timeInterval_att:Number;
      
      protected var inputArr_att:Array = [];
      
      protected var isKeyComboEnable:Boolean = false;
      
      protected var timeDelay1_att:Number = 50;
      
      protected var keyMapArr:Array = [];
      
      protected var timeArr_dir:Array = [];
      
      public var roleCon:*;
      
      protected var action:String;
      
      protected var timeDelay1:Number = 35;
      
      protected var timeDelay2:Number = 50;
      
      protected var keyMapObj:Object = {};
      
      protected var keyStore:Object;
      
      internal var time_actDelay:* = 0;
      
      internal var key_att:Number = 0;
      
      protected var skill:String;
      
      protected var timeLimit1_att:Number = 20;
      
      protected var time1_att:Number = 0;
      
      protected var timeLimit2_att:Number = 100;
      
      public var keys:Object = {};
      
      public var key_mc:*;
      
      public function Key_core()
      {
         §§push(§§findproperty(keyStore));
         §§push({});
         if(!typeof true)
         {
            0x18 & -42;
         }
         §§pop().keyStore = §§pop();
         super();
         if(!(-80 ^ -11))
         {
            switch(-82)
            {
            }
            switch(-32)
            {
            }
         }
         §§push(§§findproperty(key_mc));
         if(!~0x3C)
         {
            switch(-41)
            {
            }
         }
         §§pop().key_mc = new KeyMC();
         this.addChild(key_mc);
      }
      
      public function get key_b() : Number
      {
         §§push(roleCon);
         if(!~0x69)
         {
            if(this !== (0x7D | -118))
            {
            }
            if(84 << 3 > true)
            {
            }
         }
         if(§§pop().dir == -1)
         {
            if(!~0x64)
            {
               switch(-123)
               {
               }
            }
            §§push(keys.f);
            if(~-76)
            {
            }
            return §§pop();
         }
         if(!(Boolean(-47 << 0)))
         {
            switch(75)
            {
            }
         }
         return keys.b;
      }
      
      public function init(param1:Object, param2:Array, param3:Object) : void
      {
         var _keyMapObj:Object;
         var _keyMapArr:Array;
         var _keys:Object = param1;
         §§push(§§newactivation());
         if(!(Boolean(62 << 2)))
         {
            if(0x33 ^ 0x44)
            {
            }
            switch(-52)
            {
            }
         }
         §§push(param2);
         if(!(-103 + -96))
         {
            if(this === -66 - 95)
            {
            }
         }
         §§pop().§§slot[2] = §§pop();
         §§push(§§newactivation());
         §§push(param3);
         if(!typeof (57 + 70))
         {
            switch(-55)
            {
            }
         }
         §§pop().§§slot[3] = §§pop();
         keys = _keys;
         key_mc.onKeyDown_once = function(param1:*):*
         {
         };
         key_mc.onKeyDown_con = function():*
         {
         };
         §§push(key_mc);
         if(!this)
         {
            true;
            switch(-121)
            {
            }
         }
         §§pop().onKeyUp = §§pop();
      }
      
      public function get key_f() : Number
      {
         if(!this)
         {
            return -8 + 34;
         }
         §§push(roleCon.dir);
         if(!(Boolean(-111 >> 1)))
         {
            if((0x40 | 0x75) < true)
            {
            }
            if(~-113 < -11 << 3)
            {
            }
         }
         if(§§pop() == 1)
         {
            §§push(keys.f);
            if(!true)
            {
               if(!this)
               {
               }
               if((0x6A ^ -73) < -69 >> 3)
               {
               }
            }
            return §§pop();
         }
         if(!(-78 & -2))
         {
            switch(-30)
            {
            }
            -38 ^ -105;
         }
         return keys.b;
      }
      
      public function checkPress(param1:String) : Boolean
      {
         if(!Boolean(this))
         {
            return this;
         }
         var _loc2_:* = keys[param1];
         §§push(ClassLink["GameMain"]);
         if(!(0x73 | -92))
         {
            if(~0x78 < true)
            {
            }
            if((-26 | -60) === (-84 | 0x57))
            {
            }
            if(this)
            {
            }
         }
         if(§§pop().isCheckSide)
         {
            if(param1 == "f")
            {
               _loc2_ = key_f;
            }
            else if(param1 == "b")
            {
               _loc2_ = key_b;
            }
         }
         else if(param1 == "f" && roleCon.dir == 1)
         {
            _loc2_ = keys.f;
         }
         else if(param1 == "f" && roleCon.dir == -1)
         {
            _loc2_ = keys.b;
         }
         else
         {
            var _temp_3:* = param1 == "b";
            §§push(_temp_3);
            if(_temp_3)
            {
               §§pop();
               §§push(roleCon.dir == 1);
               if(!(Boolean(64 << 2)))
               {
                  switch(-104)
                  {
                  }
                  0x65 & 0x25;
               }
            }
            if(§§pop())
            {
               §§push(keys.b);
               if(!typeof ~-29)
               {
                  return ~-70;
               }
               _loc2_ = §§pop();
            }
            else if(param1 == "b" && roleCon.dir == -1)
            {
               _loc2_ = keys.f;
            }
         }
         if(key_mc.isDown(_loc2_))
         {
            return true;
         }
         return false;
      }
      
      protected function checkKey_last(param1:Number) : *
      {
         var _loc2_:* = undefined;
         §§push(roleCon.dir);
         if(!(20 + -113))
         {
            switch(81)
            {
            }
            switch(32)
            {
            }
            -119 >> 1;
         }
         if(§§pop() == -1)
         {
            if(param1 == keys.f)
            {
               §§push(keys.b);
               if(!typeof (-36 | -6))
               {
                  if(true !== (6 & 0x57))
                  {
                  }
               }
               param1 = §§pop();
            }
            else if(param1 == keys.b)
            {
               param1 = Number(keys.f);
            }
         }
         if(keyStore[param1])
         {
            if(getTimer() - keyStore[param1] > 500)
            {
               _loc2_ = inputArr_dir.lastIndexOf(param1);
               §§push(inputArr_dir);
               §§push(_loc2_ + 1);
               §§push(0);
               if(false)
               {
               }
               §§pop().splice(§§pop(),§§pop(),1);
            }
            §§push(keyStore);
            §§push(param1);
            if(0x0F & 0x6A)
            {
            }
            delete §§pop()[§§pop()];
         }
      }
      
      protected function checkKey_att(param1:Number) : *
      {
         if(isKeyComboEnable)
         {
            if(!(-124 >> 3))
            {
               switch(119)
               {
               }
               switch(33)
               {
               }
            }
            §§push(§§findproperty(key_att));
            §§push(key_att + param1);
            if(!true)
            {
               if((-9 | 0x75) > true)
               {
               }
            }
            §§pop().key_att = §§pop();
            clearTimeout(timeInterval_att);
            timeInterval_att = setTimeout(checkKey_att_end,timeDelay1_att);
         }
         else
         {
            §§push(§§findproperty(key_att));
            if(!typeof (-51 << 0))
            {
               if(124 - -84 === this)
               {
               }
               if(-49 >> 0 != (-76 | 0x0A))
               {
               }
            }
            §§push(param1);
            if(!typeof this)
            {
               switch(-25)
               {
               }
            }
            §§pop().key_att = §§pop();
            checkKey_att_end();
         }
      }
      
      protected function checkKey_dir_end(param1:Array) : *
      {
         var _loc2_:String = null;
         var _loc3_:* = undefined;
         var _loc4_:* = undefined;
         clearTimeout(timeInterval_dir);
         §§push(keyType_dir);
         if(!(109 - -104))
         {
            throw -105 << 1;
         }
         if(§§pop() == "combo")
         {
            _loc3_ = 0;
            for(_loc4_ in param1)
            {
               _loc3_ += param1[_loc4_];
            }
            param1 = [_loc3_];
         }
         else if(Key_func.skillCheck(param1,[keys.f,keys.f]))
         {
            _loc2_ = "dash_f";
            §§push(§§findproperty(inputArr_dir));
            if(!typeof (0x6B | -93))
            {
               if(!(-89 ^ -128))
               {
               }
               if(!(121 + 96))
               {
               }
               switch(-56)
               {
               }
            }
            §§pop().inputArr_dir = [];
         }
         else if(Key_func.skillCheck(param1,[keys.b,keys.f]))
         {
            _loc2_ = "dash_f";
            inputArr_dir = [];
         }
         if(_loc2_)
         {
            roleCon.toAction(_loc2_);
         }
         ClassLink["GameMain"].self.key_txt.text = param1.toString();
      }
      
      protected function checkKey_dir(param1:Number) : *
      {
         var _loc2_:* = getTimer();
         var _loc3_:* = _loc2_ - time1;
         var _loc4_:Number = timeDelay1;
         if(roleCon.dir == -1)
         {
            if(param1 == keys.f)
            {
               param1 = Number(keys.b);
            }
            else if(param1 == keys.b)
            {
               param1 = Number(keys.f);
            }
         }
         §§push(timeLimit1);
         §§push(_loc3_);
         if(!(Boolean(0x31 | -39)))
         {
            return 0x47 ^ 0x43;
         }
         if(§§pop() < §§pop() && _loc3_ < timeLimit2)
         {
            inputArr_dir.push(param1);
            timeArr_dir.push(_loc2_);
            keyType_dir = "chain";
            ClassLink["GameMain"].self.type_txt.text = "连续键";
            if(!typeof ~0x5F)
            {
               switch(-44)
               {
               }
               switch(-102)
               {
               }
            }
            ClassLink["GameMain"].self.key_txt.text = inputArr_dir.toString();
         }
         else if(_loc3_ > timeLimit2)
         {
            §§push(inputArr_dir);
            if(!(107 - 31))
            {
               throw -44 & -116;
            }
            §§pop().push(0);
            inputArr_dir.push(param1);
            timeArr_dir.push(_loc2_);
            keyType_dir = "single";
            ClassLink["GameMain"].self.type_txt.text = "单键";
            ClassLink["GameMain"].self.key_txt.text = inputArr_dir.toString();
         }
         else
         {
            trace("例外");
         }
         time1 = getTimer();
         ClassLink["GameMain"].self.time_txt.text = _loc3_ + "   ";
         clearTimeout(timeInterval_dir);
         timeInterval_dir = setTimeout(checkKey_dir_end,_loc4_,inputArr_dir);
         while(inputArr_dir.length > 10)
         {
            inputArr_dir.shift();
         }
      }
      
      protected function checkKey_dir_continue() : *
      {
      }
      
      public function checkPressAction() : Object
      {
         return {};
      }
      
      protected function checkKey_att_end() : *
      {
         var _loc1_:* = undefined;
         clearTimeout(timeInterval_att);
         if(false)
         {
            if((0x43 ^ 0x7A) == this)
            {
            }
            if(~0x3A <= -20 << 1)
            {
            }
            switch(5)
            {
            }
         }
         var _loc2_:* = getTimer();
         if(_loc2_ - time1 < timeLimit2)
         {
            _loc1_ = att_skill(key_att);
         }
         if(!~-24)
         {
            if(114 >> 3 < (-38 | -4))
            {
            }
         }
         if(!_loc1_)
         {
            _loc1_ = att_normal(key_att);
         }
         key_att = 0;
         if(!_loc1_)
         {
            return;
         }
         if(false)
         {
            switch(-17)
            {
            }
            if(~-76)
            {
            }
         }
         roleCon.toAction(_loc1_);
      }
      
      protected function checkKey_chain(param1:Number) : *
      {
         if(!(0x2B & -39))
         {
            switch(-21)
            {
            }
         }
         §§push(inputArr_dir);
         if(!(Boolean(0x4A | -16)))
         {
            15 + -109;
         }
         §§pop().push(param1);
         §§push(ClassLink);
         if(!typeof (0x6F & 0x73))
         {
            if(~-21 >= this)
            {
            }
            if(true == (0x58 & -85))
            {
            }
         }
         §§pop()["GameMain"].self.key_txt.text = inputArr_dir.toString();
      }
      
      protected function att_normal(param1:*) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:* = roleCon.roleData.keyMapObj;
         _loc2_ = _loc3_["k" + param1];
         if(param1 == keys.p)
         {
            if(roleCon.state == "jump")
            {
               _loc2_ = "sk_jump_p";
               if(!(0x6D ^ 0x22))
               {
                  if(-59 >> 2)
                  {
                  }
                  if(!(0x6A ^ -33))
                  {
                  }
               }
            }
         }
         else if(param1 == keys.k)
         {
            §§push(roleCon.state);
            if(!(9 >> 2))
            {
               -124 << 3;
               if((0x23 & 0x5E) >= true)
               {
               }
               switch(41)
               {
               }
            }
            if(§§pop() == "jump")
            {
               _loc2_ = "sk_jump_k";
            }
         }
         else
         {
            §§push(param1);
            §§push(keys);
            if(!(74 >> 0))
            {
               switch(36)
               {
               }
               switch(112)
               {
               }
               switch(63)
               {
               }
            }
            if(§§pop() == §§pop().pw)
            {
               if(roleCon.state == "jump")
               {
                  _loc2_ = "sk_jump_p";
               }
            }
            else if(param1 == keys.kw)
            {
               if(roleCon.state == "jump")
               {
                  _loc2_ = "sk_jump_k";
               }
            }
         }
         return _loc2_;
      }
      
      protected function att_skill(param1:*) : *
      {
         var _loc2_:* = undefined;
         var _loc4_:* = undefined;
         var _loc5_:* = undefined;
         var _loc3_:* = inputArr_dir.concat(param1);
         var _loc6_:* = 0;
         var _loc7_:* = keyMapArr;
         for(_loc6_ in _loc7_)
         {
            §§push(_loc6_);
            if(!typeof (0x71 & 0x24))
            {
               if(!(3 << 3))
               {
               }
               switch(5)
               {
               }
               if(-120 + -33)
               {
               }
            }
            _loc4_ = §§pop();
            _loc5_ = keyMapArr[_loc4_][0];
            if(Key_func.skillCheck(_loc3_,_loc5_))
            {
               _loc2_ = keyMapArr[_loc4_][1];
               inputArr_dir = [];
               timeArr_dir = [];
               break;
            }
         }
         return _loc2_;
      }
      
      protected function storeCode(param1:String) : *
      {
         if(!(0x5D | 0x59))
         {
            if(-128 + -93 <= -80 - -32)
            {
            }
         }
         §§push(roleCon.dir);
         if(!(0x53 ^ 0x27))
         {
            if(true <= (0x42 ^ 0x32))
            {
            }
         }
         if(§§pop() == -1)
         {
            §§push(param1);
            if(!(Boolean(-71 >> 0)))
            {
               switch(106)
               {
               }
               if((-94 ^ 0x51) !== (0x7C & -83))
               {
               }
            }
            §§push(keys);
            if(-35 & 8)
            {
            }
            if(§§pop() == §§pop().f)
            {
               param1 = keys.b;
            }
            else if(param1 == keys.b)
            {
               param1 = keys.f;
            }
         }
         §§push(keyStore);
         if(!typeof ~-128)
         {
            true;
            if(true >= 51 - -36)
            {
            }
         }
         §§pop()[param1] = getTimer();
      }
   }
}

§§push(§§findproperty(Key_core));
if(!(-118 + 122))
{
   if(true <= this)
   {
   }
   switch(104)
   {
   }
}
§§push(MovieClip);
if(!(64 >> 1))
{
   switch(65)
   {
   }
   -112 - -8;
   if(38 - 12 <= 92 - 103)
   {
   }
}
§§push(§§newclass(Key_core,MovieClip));
if(!Boolean(this))
{
   switch(0)
   {
   }
}
if(!(-26 << 0))
{
   switch(30)
   {
   }
   if(this < (0x1F | -23))
   {
   }
}

