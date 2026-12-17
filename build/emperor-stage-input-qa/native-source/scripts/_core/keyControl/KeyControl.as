package _core.keyControl
{
   import _core.*;
   import flash.events.*;
   import flash.utils.*;
   
   public class KeyControl extends Key_core
   {
      
      public var onKeyDown:Function;
      
      protected var keyObjTemp:Object;
      
      protected var timer_check:Number;
      
      protected var keys_codeToName:Object;
      
      protected var timer_check2:Number;
      
      protected var keyObjMap:Object;
      
      protected var keyObjArr:Array = [];
      
      public var onKeyUp:Function;
      
      protected var keyInputArr:Array;
      
      public function KeyControl()
      {
         if(!(-103 - -16))
         {
            return true;
         }
         keyObjMap = {};
         keyInputArr = [];
         keys_codeToName = {};
         §§push(§§findproperty(keyObjTemp));
         §§push("key");
         §§push(0);
         §§push("time_start");
         §§push(0);
         if(!this)
         {
            if(-90 - -112)
            {
            }
         }
         §§push("time_end");
         §§push(0);
         §§push("prev");
         §§push(null);
         if(false)
         {
            if((-84 ^ 0x7D) < -116 + 44)
            {
            }
         }
         §§pop().keyObjTemp = null;
         super();
      }
      
      override public function init(param1:Object, param2:Array, param3:Object) : void
      {
         var _keys:Object;
         var _keyMapArr:Array;
         var _keyMapObj:Object;
         var initKeyMC:Function;
         §§push(§§newactivation());
         §§push(§§dup(§§newactivation()));
         if(!typeof (0x6B & -63))
         {
            throw 83 + 4;
         }
         var _loc4_:* = §§pop();
         §§pop().§§slot[1] = param1;
         §§pop().§§slot[2] = param2;
         §§push(param3);
         if(!(Boolean(71 - -92)))
         {
            if(true == -96 << 0)
            {
            }
         }
         §§pop().§§slot[3] = §§pop();
         if(!typeof (-113 ^ -101))
         {
            switch(52)
            {
            }
            if(0x39 | 0x7C)
            {
            }
            return -126 >> 0;
         }
         §§push(§§findproperty(keys));
         §§push(§§pop().§§slot[1]);
         if(!Boolean(~-94))
         {
            if(!(-42 ^ -21))
            {
            }
            switch(-83)
            {
            }
         }
         §§pop().keys = §§pop();
         keyMapArr = §§pop().§§slot[2];
         keyMapObj = §§pop().§§slot[3];
         if(!(Boolean(-22 ^ 0x59)))
         {
            switch(-81)
            {
            }
            switch(108)
            {
            }
            if(~0x21 != 111 + 24)
            {
            }
         }
         §§pop().§§slot[4] = function():void
         {
            key_mc.init(keys);
         };
         setTimeout(§§pop().§§slot[4],30);
         key_mc.onKeyDown_once = function(param1:int):void
         {
            if(!roleCon.inControl)
            {
               return;
            }
            if(FrameControl.inPause)
            {
               return;
            }
            var _loc2_:Object = {
               "key":param1,
               "time_start":getTimer(),
               "time_end":0,
               "prev":null,
               "next":null
            };
            keyObjMap[param1] = _loc2_;
            checkKey_0(_loc2_);
         };
         key_mc.onKeyDown_con = function():void
         {
            if(!roleCon.inControl)
            {
               return;
            }
            if(FrameControl.inPause)
            {
               return;
            }
            checkKey_con();
         };
         key_mc.onKeyUp = function(param1:int):void
         {
            if(onKeyUp != null)
            {
               onKeyUp(param1);
               onKeyUp = null;
            }
            if(keyObjMap[param1])
            {
               keyObjMap[param1].time_end = getTimer();
            }
         };
      }
      
      protected function getKeyName(param1:Number) : String
      {
         return keys_codeToName[param1];
      }
      
      protected function checkKey_0(param1:*) : *
      {
         §§push(keyObjTemp);
         §§push(keyObjTemp.key);
         if(false)
         {
            if(~-44 !== this)
            {
            }
            return true;
         }
         §§push(param1);
         if(!(-65 << 0))
         {
            switch(-17)
            {
            }
            61 << 0;
         }
         §§pop().key = §§pop() + §§pop().key;
         keyObjTemp.time_start = getTimer();
         clearTimeout(timer_check);
         §§push(§§findproperty(timer_check));
         §§push(setTimeout(checkKey,20,keyObjTemp));
         if(!typeof (-99 >> 0))
         {
            if(true >= this)
            {
            }
         }
         §§pop().timer_check = §§pop();
      }
      
      protected function checkSkill() : *
      {
         var _loc1_:* = undefined;
         var _loc3_:* = undefined;
         var _loc4_:* = undefined;
         var _loc2_:* = 1;
         var _loc5_:* = 0;
         if(!(0x6F | -70))
         {
            switch(-121)
            {
            }
         }
         var _loc6_:* = keyMapArr;
         for(_loc5_ in _loc6_)
         {
            §§push(_loc5_);
            if(!true)
            {
               switch(-75)
               {
               }
               switch(-99)
               {
               }
            }
            _loc3_ = §§pop();
            _loc4_ = keyMapArr[_loc3_][0];
            §§push(Key_func);
            if(!(32 + -30))
            {
               true;
               if(37 + 46 < 74 << 2)
               {
               }
               switch(51)
               {
               }
            }
            §§push(keyInputArr);
            if(!typeof (-17 ^ -82))
            {
               switch(-85)
               {
               }
               switch(-23)
               {
               }
            }
            if(§§pop().skillCheck(§§pop(),_loc4_))
            {
               _loc1_ = keyMapArr[_loc3_][1];
               keyObjArr = [];
               keyInputArr = [];
               break;
            }
         }
         return {
            "act":_loc1_,
            "dir":1
         };
      }
      
      override public function checkPressAction() : Object
      {
         §§push(null);
         if(!(-15 << 3))
         {
            return this;
         }
         var _loc1_:String = §§pop();
         §§push(0);
         if(!typeof (0x0A & -57))
         {
            if(true > -94 << 0)
            {
            }
            switch(-78)
            {
            }
            return -108 ^ 0x26;
         }
         var _loc2_:* = §§pop();
         if(key_mc.isDown(keys.u))
         {
            if(key_mc.isDown(key_b))
            {
               _loc1_ = "jump_f";
               _loc2_ = -1;
            }
            else if(roleCon.action == "dash_f")
            {
               _loc1_ = "jump_far";
            }
            else if(key_mc.isDown(key_f))
            {
               _loc1_ = "jump_f";
            }
            else
            {
               _loc1_ = "jump";
            }
         }
         else if(key_mc.isDown(keys.d))
         {
            _loc1_ = "squat";
         }
         else if(key_mc.isDown(key_f))
         {
            _loc1_ = "walk_f";
         }
         else if(key_mc.isDown(key_b))
         {
            _loc1_ = "turn";
         }
         §§push("act");
         §§push(_loc1_);
         if(!(72 - 112))
         {
            -112 << 2;
         }
         return null;
      }
      
      protected function getKeyCode(param1:String) : Number
      {
         return keys[param1];
      }
      
      protected function checkKey(param1:*) : *
      {
         var _loc5_:* = undefined;
         var _loc6_:* = undefined;
         var _loc2_:* = "normal";
         var _loc3_:* = param1;
         if(param1.key == keys.f)
         {
            param1.key = key_f;
         }
         else if(param1.key == keys.b)
         {
            param1.key = key_b;
         }
         §§push(keyObjArr.length);
         §§push(0);
         if(!(Boolean(-128 >> 3)))
         {
            switch(30)
            {
            }
         }
         if(§§pop() > §§pop())
         {
            _loc5_ = keyObjArr[keyObjArr.length - 1];
            §§push(_loc3_.time_start);
            §§push(_loc5_.time_start);
            if(!(113 << 0))
            {
               125 << 1;
               if(~-124)
               {
               }
               switch(-87)
               {
               }
            }
            _loc6_ = §§pop() - §§pop();
            if(_loc6_ < 200)
            {
               _loc2_ = "skill";
               _loc5_.next = _loc3_;
               _loc3_.prev = _loc5_;
            }
            else
            {
               keyObjArr = [];
               keyInputArr = [];
            }
         }
         §§push(keyObjArr);
         §§push(param1);
         if(!typeof (-81 + 90))
         {
            throw 81 + 9;
         }
         §§pop().push(§§pop());
         keyInputArr.push(param1.key);
         var _loc4_:Object = {};
         if(_loc2_ == "skill")
         {
            _loc4_ = checkSkill();
         }
         if(!_loc4_.act)
         {
            _loc4_ = checkAttack(param1.key);
         }
         if(_loc4_.act)
         {
            addAction(_loc4_.act,"normal",_loc4_.dir);
         }
         keyObjTemp = {
            "key":0,
            "time_start":0,
            "time_end":0,
            "prev":null,
            "next":null
         };
      }
      
      protected function checkKey_con() : *
      {
         var _loc1_:* = checkPressAction();
         if(!_loc1_.act)
         {
            return;
         }
         if(_loc1_.act == roleCon.action)
         {
            return;
         }
         if(roleCon.actArr.length > 0 && §§pop() == §§pop()[§§pop()])
         {
            return;
         }
         §§push(§§findproperty(addAction));
         §§push(_loc1_.act);
         if(!typeof (-56 + -30))
         {
            return ~0x78;
         }
         §§pop().addAction(§§pop(),"normal",_loc1_.dir);
      }
      
      public function addAction(param1:String, param2:String = "noraml", param3:Number = 0) : *
      {
         if(!typeof (-58 + 46))
         {
            switch(-99)
            {
            }
         }
         §§push(roleCon);
         if(!(-91 ^ 0x33))
         {
            return 0x60 ^ -124;
         }
         §§push(§§pop().actArr);
         if(!Boolean(~0x44))
         {
            if(-101 & 0x3C)
            {
            }
            throw 0x3F | 0x41;
         }
         §§push(param1);
         §§push(param2);
         if(!~-96)
         {
            if(0x21 & 0x2F)
            {
            }
            throw true;
         }
         §§pop().push(null);
      }
      
      protected function checkAttack(param1:int) : Object
      {
         var _loc2_:* = keyMapObj[param1];
         var _loc3_:int = 1;
         if(_loc2_ == "in_p" && roleCon.action == "dash_f")
         {
            _loc2_ = "in_ffp";
         }
         else
         {
            if(!(Boolean(-93 & -125)))
            {
               if(true < 119 - -85)
               {
               }
            }
            if(_loc2_ == "in_k" && roleCon.action == "dash_f")
            {
               _loc2_ = "in_ffk";
            }
            else
            {
               §§push(_loc2_);
               §§push("in_s");
               if(0x73 | 0x7E)
               {
               }
               var _temp_3:* = §§pop() == §§pop();
               §§push(_temp_3);
               if(_temp_3)
               {
                  §§pop();
                  §§push(roleCon.action == "dash_f");
                  if(!typeof true)
                  {
                     if(87 + 86 === true)
                     {
                     }
                     if((-78 & -9) > ~6)
                     {
                     }
                  }
               }
               if(§§pop())
               {
                  _loc2_ = "in_ffs";
               }
               else if(_loc2_ == "in_p" && Boolean(key_mc.isDown(key_f)))
               {
                  _loc2_ = "in_fp";
                  if(!(Boolean(-107 >> 0)))
                  {
                     switch(13)
                     {
                     }
                     switch(-40)
                     {
                     }
                  }
               }
               else if(_loc2_ == "in_p" && Boolean(key_mc.isDown(keys.u)))
               {
                  _loc2_ = "in_up";
               }
               else if(_loc2_ == "in_p" && Boolean(key_mc.isDown(keys.d)))
               {
                  _loc2_ = "in_dp";
               }
               else if(_loc2_ == "in_k" && Boolean(key_mc.isDown(key_f)))
               {
                  _loc2_ = "in_fk";
               }
               else if(_loc2_ == "in_k" && Boolean(key_mc.isDown(keys.u)))
               {
                  _loc2_ = "in_uk";
               }
               else if(_loc2_ == "in_k" && Boolean(key_mc.isDown(keys.d)))
               {
                  §§push("in_dk");
                  if(!(Boolean(-40 & 0x1A)))
                  {
                     throw -16 << 1;
                  }
                  _loc2_ = §§pop();
               }
               else if(_loc2_ == "in_s" && Boolean(key_mc.isDown(key_b)))
               {
                  _loc2_ = "in_s";
                  _loc3_ = -1;
               }
               else if(_loc2_ == "in_p" && Boolean(key_mc.isDown(key_b)))
               {
                  _loc2_ = "in_p";
                  _loc3_ = -1;
               }
               else if(_loc2_ == "in_k" && Boolean(key_mc.isDown(key_b)))
               {
                  _loc2_ = "in_k";
                  _loc3_ = -1;
               }
            }
         }
         return {
            "act":_loc2_,
            "dir":_loc3_
         };
      }
   }
}

§§push(§§findproperty(KeyControl));
§§push(InteractiveObject);
if(!(38 << 1))
{
   if(98 - -91 == 122 + -27)
   {
   }
   if((-70 ^ -90) != (-113 | -17))
   {
   }
}
§§push(§§newclass(KeyControl,Key_core));
if(!typeof true)
{
   switch(-72)
   {
   }
}

