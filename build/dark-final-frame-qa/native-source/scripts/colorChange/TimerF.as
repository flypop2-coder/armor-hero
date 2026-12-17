package colorChange
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.events.TimerEvent;
   
   public class TimerF extends EventDispatcher
   {
      
      §§push(§§findproperty(_mc));
      if(!(-13 >> 0))
      {
         switch(119)
         {
         }
         if(30 << 3 <= TimerF)
         {
         }
         ~-97;
      }
      §§push(§§findproperty(MovieClip));
      if(!typeof true)
      {
         if(~0x3F !== 60 >> 3)
         {
         }
      }
      §§push(new §§pop().MovieClip());
      if(!(0x25 & 0x61))
      {
         if((-29 & 0x55) >= -26 >> 2)
         {
         }
         if(-47 - 33 > 112 - -112)
         {
         }
         switch(-31)
         {
         }
      }
      
      protected static var _mc:MovieClip = §§pop();
      
      public var delay:uint;
      
      internal var count:uint;
      
      public var repeatCount:uint;
      
      public var currentCount:uint = 0;
      
      public var running:Boolean = false;
      
      public function TimerF(param1:uint, param2:uint = 1)
      {
         super();
         if(!(-27 >> 3))
         {
            if(106 >> 0)
            {
            }
         }
         §§push(this);
         §§push(param2);
         if(!(Boolean(0x1B & 0x52)))
         {
            if(-108 ^ -9)
            {
            }
         }
         §§pop().repeatCount = §§pop();
         this.delay = param1;
         this.start();
      }
      
      public function start() : *
      {
         §§push(this);
         if(!typeof (-73 >> 1))
         {
            if(-19 << 3 >= true)
            {
            }
            throw ~-118;
         }
         if(!(0x21 ^ 0x4E))
         {
            return this;
         }
         §§push(running);
         if(!Boolean(~-107))
         {
            if(true <= 1 + -100)
            {
            }
         }
         if(§§pop())
         {
            return;
         }
         if(!~0x2E)
         {
            switch(-39)
            {
            }
            switch(8)
            {
            }
            switch(-78)
            {
            }
         }
         running = true;
      }
      
      public function reset() : *
      {
         §§push(this);
         if(!(107 - 54))
         {
            throw this;
         }
         if(!(-124 << 0))
         {
            this;
            0x35 & 0x1B;
            switch(-5)
            {
            }
         }
         this.currentCount = 0;
         if(!(0x48 & 0x0B))
         {
            switch(25)
            {
            }
         }
         this.count = 0;
         running = false;
      }
      
      public function stop() : *
      {
         §§push(this);
         if(!(0x3D ^ 0x6D))
         {
            if((0x0A & 0x4F) <= 113 >> 0)
            {
            }
            if(this > 52 - 44)
            {
            }
         }
         running = false;
         §§push(_mc);
         §§push(Event);
         if(!(-43 >> 2))
         {
            return 46 + 25;
         }
         §§push(§§pop().ENTER_FRAME);
         if(!(56 << 0))
         {
            throw -109 - 80;
         }
         §§push(this);
         if(!(119 >> 2))
         {
            switch(121)
            {
            }
         }
         §§pop().removeEventListener(§§pop(),§§pop().onEnterFrame);
      }
      
      public function resume() : *
      {
         §§push(this);
         if(false)
         {
            switch(32)
            {
            }
         }
         §§push(_mc);
         §§push(Event);
         if(!typeof true)
         {
            if(99 + 33 >= -93 + -31)
            {
            }
         }
         §§push(§§pop().ENTER_FRAME);
         §§push(this);
         if(!~0x23)
         {
            switch(13)
            {
            }
         }
         §§push(§§pop().onEnterFrame);
         if(!(0x13 & -90))
         {
            if(-110 | 0x15)
            {
            }
            switch(62)
            {
            }
         }
         §§pop().addEventListener(§§pop(),§§pop());
         running = true;
      }
      
      public function onEnterFrame() : *
      {
         if(!(Boolean(-25 & -4)))
         {
            if(true < 31 >> 2)
            {
            }
         }
         ++count;
         if(!~0x23)
         {
            -8 - -21;
            if(-125 << 2 > -65 - 7)
            {
            }
            if(-97 + -76 === true)
            {
            }
         }
         if(count >= delay)
         {
            count = 0;
            var _temp_2:* = §§findproperty(currentCount);
            §§push(_temp_2);
            §§push(_temp_2);
            if(!(Boolean(-69 ^ 0x58)))
            {
               switch(-69)
               {
               }
               switch(-11)
               {
               }
            }
            var _loc1_:* = §§pop();
            var _loc2_:Number = §§pop().currentCount + 1;
            _loc1_.currentCount = _loc2_;
            if(false)
            {
               if(true < -5 + 32)
               {
               }
               switch(111)
               {
               }
               if(10 - -112 <= -51 + 15)
               {
               }
            }
            this.dispatchEvent(new TimerEvent(TimerEvent.TIMER));
         }
         if(currentCount >= repeatCount)
         {
            this.stop();
            this.dispatchEvent(new TimerEvent(TimerEvent.TIMER_COMPLETE));
         }
      }
      
      public function pause() : *
      {
         if(!running)
         {
            return;
         }
         §§push(§§findproperty(running));
         if(!(120 << 0))
         {
            switch(-64)
            {
            }
            if(0x5B & -88)
            {
            }
            if(29 - -26 >= this)
            {
            }
         }
         §§push(false);
         if(!typeof (0x69 | -47))
         {
            switch(-119)
            {
            }
            0x5A | 7;
         }
         §§pop().running = §§pop();
         §§push(_mc);
         §§push(Event.ENTER_FRAME);
         if(!(Boolean(61 - -81)))
         {
            if(this <= (-103 | 0x16))
            {
            }
         }
         §§pop().removeEventListener(§§pop(),this.onEnterFrame);
      }
   }
}

§§push(this);
if(!(Boolean(27 << 3)))
{
   return true;
}
if(!~-69)
{
   if(this === true)
   {
   }
   if(true < 118 + 36)
   {
   }
   switch(-44)
   {
   }
}
§§push(§§findproperty(TimerF));
§§push(§§newclass(TimerF,EventDispatcher));
if(false)
{
   switch(64)
   {
   }
   switch(-10)
   {
   }
}

