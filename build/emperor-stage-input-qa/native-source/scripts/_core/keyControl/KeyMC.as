package _core.keyControl
{
   import flash.display.*;
   import flash.events.*;
   
   public dynamic class KeyMC extends MovieClip
   {
      
      public static const KEY_W:Number = 87;
      
      public static const KEY_S:Number = 83;
      
      public static const KEY_A:Number = 65;
      
      public static const KEY_D:Number = 68;
      
      §§push(§§findproperty(KEY_J));
      if(!true)
      {
         switch(58)
         {
         }
         switch(-96)
         {
         }
      }
      
      public static const KEY_J:Number = 74;
      
      public static const KEY_K:Number = 75;
      
      public static const KEY_L:Number = 76;
      
      public static const KEY_U:Number = 85;
      
      public static const KEY_I:Number = 73;
      
      public static const KEY_O:Number = 79;
      
      public static const KEY_Q:Number = 81;
      
      public static const KEY_E:Number = 69;
      
      public static const KEY_UP:Number = 38;
      
      if(!typeof (-10 | 0x23))
      {
         if(KeyMC > 35 - 54)
         {
         }
         return -9 | 0x4C;
      }
      §§push(§§findproperty(KEY_DOWN));
      if(false)
      {
         if(true >= KeyMC)
         {
         }
         if(-58 << 1 < (0x5A ^ -6))
         {
         }
      }
      
      public static const KEY_DOWN:Number = 40;
      
      public static const KEY_LEFT:Number = 37;
      
      public static const KEY_RIGHT:Number = 39;
      
      public static const KEY_SPACE:Number = 32;
      
      public var _onKeyDown:Function;
      
      public var _onKeyDown_con:Function;
      
      private var keysDown:Object;
      
      public var _onKeyUp:Function;
      
      public var _onKeyDown_once:Function;
      
      public function KeyMC()
      {
         §§push(§§findproperty(keysDown));
         §§push(new Object());
         if(!(78 >> 0))
         {
            if(-101 & -67)
            {
            }
            if(69 << 1 >= (0x2A & -54))
            {
            }
         }
         §§pop().keysDown = §§pop();
         super();
         §§push(§§findproperty(_onKeyDown));
         if(!typeof this)
         {
            switch(-62)
            {
            }
            switch(24)
            {
            }
            if(-26 >> 1 < (0x60 | 0x34))
            {
            }
         }
         §§pop()._onKeyDown = §§pop();
         _onKeyUp = function(param1:Number):*
         {
         };
         _onKeyDown_once = function(param1:Number):*
         {
         };
      }
      
      public function remove_onKeyDown_con() : void
      {
         if(!(Boolean(-36 - 52)))
         {
            switch(-37)
            {
            }
            switch(-41)
            {
            }
            68 << 0;
         }
         §§push(this);
         if(!true)
         {
            switch(22)
            {
            }
            true;
         }
         §§push(Event);
         if(!Boolean(~0x68))
         {
            return -60 | -37;
         }
         §§push(§§pop().ENTER_FRAME);
         if(!typeof ~-29)
         {
            if(true > 106 - -47)
            {
            }
         }
         §§pop().removeEventListener(§§pop(),onKeyDown_con_e);
      }
      
      public function isDown(param1:uint) : Boolean
      {
         if(!(24 - 23))
         {
            if((0x60 & 0x67) < (0x4E & 7))
            {
            }
         }
         §§push(§§findproperty(Boolean));
         §§push(keysDown);
         if(!typeof (-49 >> 0))
         {
            switch(118)
            {
            }
            if((-50 ^ 0x61) >= 60 - -36)
            {
            }
            if(!(114 << 0))
            {
            }
         }
         §§push(param1);
         if(!typeof true)
         {
            switch(81)
            {
            }
         }
         return §§pop().Boolean(§§pop()[§§pop()]);
      }
      
      public function deconstruct() : void
      {
         §§push(this);
         if(!(-94 << 0))
         {
            if(-97 << 2)
            {
            }
            switch(-85)
            {
            }
         }
         §§push(stage);
         §§push(KeyboardEvent.KEY_DOWN);
         §§push(keyPressed);
         if(false)
         {
            true;
         }
         §§pop().removeEventListener(§§pop(),§§pop());
         stage.removeEventListener(KeyboardEvent.KEY_UP,keyReleased);
         remove_onKeyDown_con();
         §§push(§§findproperty(keysDown));
         if(!(0x38 | 0x38))
         {
            if((0x43 | -113) < true)
            {
            }
            if(-84 - 114 > this)
            {
            }
         }
         §§push(§§findproperty(Object));
         if(!typeof this)
         {
            if(-69 >> 0 != 118 - 84)
            {
            }
            if((-81 | 0x6E) >= true)
            {
            }
         }
         §§pop().keysDown = new §§pop().Object();
      }
      
      public function keyPressed(param1:KeyboardEvent) : void
      {
         if(!(-101 - -109))
         {
            if((0x51 | 0x54) < (-106 | -16))
            {
            }
         }
         if(Boolean(param1.keyCode in keysDown) == false)
         {
            return;
         }
         §§push(keysDown);
         §§push(param1);
         if(!(0x13 ^ 0x70))
         {
            switch(-46)
            {
            }
         }
         if(!§§pop()[§§pop().keyCode])
         {
            §§push(keysDown);
            §§push(param1.keyCode);
            §§push(true);
            if(!(68 - -71))
            {
               if((0x30 ^ 0x5D) < -93 >> 2)
               {
               }
               if(17 - -40 >= this)
               {
               }
            }
            §§pop()[§§pop()] = §§pop();
            §§push(§§findproperty(_onKeyDown_once));
            if(!(Boolean(59 << 0)))
            {
               switch(41)
               {
               }
            }
            §§pop()._onKeyDown_once(param1.keyCode);
         }
         _onKeyDown(param1.keyCode);
      }
      
      public function keyReleased(param1:KeyboardEvent) : void
      {
         §§push(this);
         if(!(Boolean(0x13 | -46)))
         {
            if((-127 & -118) >= (0x35 ^ 0x3C))
            {
            }
         }
         §§push(§§findproperty(Boolean));
         §§push(param1.keyCode);
         if(!(-94 & 0x1A))
         {
            throw -47 ^ 0x5E;
         }
         if(§§pop().Boolean(§§pop() in keysDown) == false)
         {
            return;
         }
         §§push(keysDown);
         §§push(param1.keyCode);
         if(!this)
         {
            if(-99 - 43 >= -75 - -20)
            {
            }
            if(~0x44 != this)
            {
            }
         }
         §§pop()[§§pop()] = false;
         §§push(§§findproperty(_onKeyUp));
         §§push(param1.keyCode);
         if(!typeof true)
         {
            if((-33 & -27) != 81 << 2)
            {
            }
            if((-2 ^ 0x4D) !== (0x72 ^ -119))
            {
            }
            switch(-120)
            {
            }
         }
         §§pop()._onKeyUp(§§pop());
      }
      
      public function set onKeyUp(param1:Function) : void
      {
         _onKeyUp = param1;
      }
      
      public function init(param1:*) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:* = undefined;
         keysDown = {};
         var _loc4_:int = 0;
         var _loc5_:* = param1;
         for(; §§hasnext(_loc5_,_loc4_); _loc3_ = param1[_loc2_],keysDown[_loc3_] = false)
         {
            if(!(100 >> 0))
            {
               if(!(46 - -63))
               {
               }
            }
            _loc2_ = §§nextname(_loc4_,_loc5_);
            continue;
            20 - -24;
            switch(65)
            {
            }
         }
         trace("stage==========:" + stage);
         stage.addEventListener(KeyboardEvent.KEY_DOWN,keyPressed);
         if(!true)
         {
            if(this < ~-56)
            {
            }
            if(-110 >> 0 >= -43 << 2)
            {
            }
         }
         §§push(stage);
         §§push(KeyboardEvent.KEY_UP);
         if(!(Boolean(-101 ^ 0x44)))
         {
            if(-42 + -19 != (-108 | -85))
            {
            }
            switch(-81)
            {
            }
            if(-40 >> 1 >= -58 - 71)
            {
            }
         }
         §§pop().addEventListener(§§pop(),keyReleased);
         §§push(this);
         if(!Boolean(this))
         {
            if((-115 ^ -11) != 18 >> 1)
            {
            }
            if(!(116 << 3))
            {
            }
         }
         §§pop().addEventListener(Event.REMOVED_FROM_STAGE,remove_e);
      }
      
      public function set onKeyDown(param1:Function) : void
      {
         _onKeyDown = param1;
      }
      
      private function onKeyDown_con_e(param1:Event) : *
      {
         _onKeyDown_con();
      }
      
      public function set onKeyDown_once(param1:Function) : void
      {
         _onKeyDown_once = param1;
      }
      
      private function remove_e(param1:Event) : *
      {
         §§push(this);
         if(!typeof (-68 ^ -72))
         {
            switch(-28)
            {
            }
            if((-99 | -57) > 81 >> 1)
            {
            }
         }
         §§push(§§findproperty(trace));
         if(!typeof ~0x29)
         {
            true;
            return -39 >> 1;
         }
         §§push("移除键盘监听111111111111111111");
         if(!(0x49 ^ -62))
         {
            if(true < 38 << 1)
            {
            }
            switch(-96)
            {
            }
         }
         §§pop().trace(§§pop());
         if(!typeof this)
         {
            this;
            switch(115)
            {
            }
         }
         deconstruct();
      }
      
      public function set onKeyDown_con(param1:Function) : void
      {
         §§push(this);
         if(typeof ~0x7C)
         {
         }
         §§push(§§findproperty(_onKeyDown_con));
         if(!(0x7E | -35))
         {
            if(11 << 0)
            {
            }
            switch(72)
            {
            }
         }
         §§pop()._onKeyDown_con = param1;
         if(!this.willTrigger(Event.ENTER_FRAME))
         {
            if(!(-101 | 0x6B))
            {
               if((0x6E | 0x42) <= this)
               {
               }
               if(~-57 <= ~0x75)
               {
               }
               if(true > -45 + -82)
               {
               }
            }
            §§push(this);
            §§push(Event);
            if(!(-10 >> 0))
            {
               if(127 >> 3 <= 60 >> 3)
               {
               }
               switch(-68)
               {
               }
            }
            §§push(§§pop().ENTER_FRAME);
            §§push(onKeyDown_con_e);
            §§push(false);
            §§push(0);
            §§push(true);
            if(false)
            {
               return 122 << 0;
            }
            §§pop().addEventListener(§§pop(),§§pop(),§§pop(),§§pop(),§§pop());
         }
      }
   }
}

if(!this)
{
   if(~0x64 <= (1 & -79))
   {
   }
}
§§push(§§findproperty(KeyMC));
§§push(Object);
if(!(22 - 66))
{
   if((-50 ^ -108) <= -102 << 1)
   {
   }
   if(50 >> 0 <= (-3 | 0x46))
   {
   }
}
§§push(§§newclass(KeyMC,MovieClip));
if(!(63 << 3))
{
   throw this;
}
if(!(Boolean(0x45 & -71)))
{
   switch(-127)
   {
   }
   return true;
}

