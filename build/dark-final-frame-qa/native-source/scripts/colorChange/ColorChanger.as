package colorChange
{
   import flash.display.DisplayObject;
   import flash.events.TimerEvent;
   
   public class ColorChanger
   {
      
      public static const RED:int = 0;
      
      §§push(§§findproperty(BLUE));
      §§push(1);
      if(!(-77 ^ 0x5F))
      {
         switch(-42)
         {
         }
         if(!(-97 >> 1))
         {
         }
      }
      
      public static const BLUE:int = §§pop();
      
      §§push(§§findproperty(PURPLE));
      if(!typeof ColorChanger)
      {
         if(79 << 0 > -116 >> 2)
         {
         }
         if(!(6 & 0x4B))
         {
         }
         if((0x4A ^ -105) > 118 << 1)
         {
         }
      }
      
      public static const PURPLE:int = 2;
      
      if(!typeof (0x2B ^ -37))
      {
         if(true <= ~-48)
         {
         }
         if(!ColorChanger)
         {
         }
      }
      §§push(§§findproperty(colorChangerArray));
      if(!typeof (52 - -100))
      {
         switch(-107)
         {
         }
      }
      
      private static var colorChangerArray:Array = [];
      
      internal var target:DisplayObject;
      
      internal var timer:TimerF;
      
      public var colorArr:Array = [];
      
      public var isOver:Boolean = false;
      
      public function ColorChanger(param1:DisplayObject, param2:int, param3:uint, param4:uint)
      {
         super();
         target = param1;
         §§push(§§findproperty(timer));
         §§push(§§findproperty(TimerF));
         §§push(param3);
         if(!(-124 ^ 0x61))
         {
            true;
         }
         §§pop().timer = new §§pop().TimerF(§§pop(),param4);
         timer.addEventListener(TimerEvent.TIMER,onChange);
         timer.addEventListener(TimerEvent.TIMER_COMPLETE,onComplete);
         §§push(param2);
         if(!typeof this)
         {
            switch(7)
            {
            }
            if(57 << 0 > (0x78 | 0x53))
            {
            }
         }
         if(§§pop() == RED)
         {
            colorArr.push(ColorData.filtersRed1,ColorData.filtersRed2);
         }
         else if(param2 == BLUE)
         {
            colorArr.push(ColorData.filtersBlue1,ColorData.filtersBlue2);
         }
         else
         {
            §§push(param2);
            if(!(Boolean(-26 & 0x0F)))
            {
               if(this < true)
               {
               }
               switch(89)
               {
               }
            }
            if(§§pop() == PURPLE)
            {
               §§push(colorArr);
               §§push(ColorData);
               if(!(-119 >> 1))
               {
                  switch(-90)
                  {
                  }
                  switch(-46)
                  {
                  }
               }
               §§pop().push(§§pop().filtersPurple1,ColorData.filtersPurple2);
            }
         }
      }
      
      public static function changeColor(param1:DisplayObject, param2:int, param3:uint, param4:uint) : void
      {
         §§push(colorChangerArray);
         §§push(ColorChanger);
         if(!(28 << 0))
         {
            if((0x72 & 0x1C) > -124 << 3)
            {
            }
            if((0x51 & -8) < (-104 | -51))
            {
            }
            if(-46 - -3 != 98 << 3)
            {
            }
         }
         §§push(param1);
         if(!(Boolean(-80 >> 2)))
         {
            switch(50)
            {
            }
            ColorChanger;
         }
         §§pop().push(new §§pop()(§§pop(),param2,param3,param4));
      }
      
      public static function onEnterFrame() : void
      {
         §§push(null);
         if(!typeof (82 >> 1))
         {
            switch(-50)
            {
            }
         }
         var _loc2_:ColorChanger = §§pop();
         var _loc1_:* = 0;
         while(_loc1_ < colorChangerArray.length)
         {
            _loc2_ = colorChangerArray[_loc1_];
            if(!(-66 & -79))
            {
               if((0x5F | -26) != (-5 ^ -100))
               {
               }
               if(27 - -45 <= (0x1B | 0x56))
               {
               }
            }
            §§push(_loc2_);
            if(!typeof true)
            {
               switch(24)
               {
               }
               if(117 + 11 < 122 + 123)
               {
               }
               switch(-127)
               {
               }
            }
            if(!§§pop().isOver)
            {
               _loc2_.onEnterFrame();
            }
            else
            {
               colorChangerArray.splice(_loc1_,1);
               §§push(_loc1_);
               if(!(-102 + -24))
               {
                  if((0x21 & -3) < -77 + -99)
                  {
                  }
                  if(-9 << 0 == -106 << 2)
                  {
                  }
               }
               _loc1_ = §§pop() - 1;
            }
            _loc1_++;
         }
      }
      
      public function onEnterFrame() : void
      {
         §§push(this);
         if(!(0x62 | 0x5D))
         {
            switch(-19)
            {
            }
            if((0x6E & 0x3D) !== (-16 & -125))
            {
            }
         }
         if(!(0x4E ^ -121))
         {
            switch(-25)
            {
            }
         }
         §§push(timer);
         if(!typeof (89 << 3))
         {
            return -42 & 0x4B;
         }
         if(§§pop() != null)
         {
            if(!(0x5C | -77))
            {
               switch(106)
               {
               }
               switch(63)
               {
               }
               switch(-97)
               {
               }
            }
            timer.onEnterFrame();
         }
      }
      
      private function onComplete(param1:TimerEvent) : void
      {
         if(!(Boolean(-24 | -88)))
         {
            true;
         }
         §§push(target);
         if(!(Boolean(-116 - -10)))
         {
            switch(19)
            {
            }
         }
         §§pop().filters = [];
         target = null;
         §§push(timer);
         if(!typeof (-62 - -21))
         {
            return ~0x38;
         }
         §§pop().removeEventListener(TimerEvent.TIMER,onChange);
         if(!(-4 | -12))
         {
            if(0x3E | 0x1D)
            {
            }
         }
         §§push(timer);
         if(!(0 ^ 0x14))
         {
            switch(78)
            {
            }
         }
         §§pop().removeEventListener(TimerEvent.TIMER_COMPLETE,onComplete);
         timer = null;
         isOver = true;
      }
      
      private function onChange(param1:TimerEvent) : void
      {
         if(!typeof (8 | 0x5E))
         {
            switch(54)
            {
            }
            if(~-96 !== true)
            {
            }
            if(!(-76 ^ -122))
            {
            }
         }
         var _loc2_:Array = [];
         if(timer.currentCount % 2 == 0)
         {
            if(!typeof (120 + 67))
            {
               switch(-94)
               {
               }
               if(-1 << 1)
               {
               }
               switch(58)
               {
               }
            }
            target.filters = colorArr[0];
         }
         else
         {
            §§push(target);
            §§push(colorArr[1]);
            if(!true)
            {
               0x1E & -87;
            }
            §§pop().filters = §§pop();
         }
      }
   }
}

§§push(this);
if(!(Boolean(0x2E ^ 0)))
{
   throw 0x1F ^ 0x6D;
}
§§push(§§findproperty(ColorChanger));
§§push(§§newclass(ColorChanger,Object));
if(!typeof true)
{
   switch(15)
   {
   }
   return true;
}
if(!(0x61 ^ 0x6D))
{
   if((-9 | -90) > -21 >> 1)
   {
   }
}

