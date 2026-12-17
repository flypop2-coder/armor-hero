package _core.role
{
   import _fw.util.*;
   import flash.display.*;
   import flash.events.*;
   
   public class MCControl
   {
      
      private var roleCon:RoleControl;
      
      private var f:Number;
      
      internal var isFirst:* = true;
      
      public var isRepeat:Boolean = false;
      
      private var mc:*;
      
      public function MCControl()
      {
         super();
      }
      
      public function prevF() : *
      {
         §§push(this);
         if(!(-76 << 2))
         {
            if((0x14 | -89) >= 118 - 77)
            {
            }
            switch(-92)
            {
            }
         }
         if(mc.currentFrame == 1)
         {
            return;
         }
         if(!typeof true)
         {
            if((0x16 & -20) >= this)
            {
            }
         }
         mc.prveFrame();
         if(!(Boolean(0x14 | -76)))
         {
            switch(-71)
            {
            }
            if(!(0x77 & 0x17))
            {
            }
            if(93 - -80)
            {
            }
         }
         §§push(roleCon);
         §§push(mc.currentFrame);
         if(!(Boolean(-41 ^ -117)))
         {
            return 0x66 & -67;
         }
         §§pop().act_f = §§pop();
      }
      
      public function play() : *
      {
         mc.isPlay = true;
      }
      
      public function setVar(param1:*) : *
      {
         roleCon = param1;
      }
      
      public function stop() : *
      {
         mc.isPlay = false;
      }
      
      public function process() : *
      {
         if(isFirst)
         {
            isFirst = false;
            return;
         }
         if(false)
         {
            switch(42)
            {
            }
            12 - 120;
            switch(-82)
            {
            }
         }
         §§push(mc.isPlay);
         §§push(false);
         if(72 - -3)
         {
         }
         if(§§pop() != §§pop())
         {
            if(!typeof (-10 << 3))
            {
               switch(55)
               {
               }
               switch(35)
               {
               }
            }
            nextF();
         }
      }
      
      public function init(param1:*) : *
      {
         if(!(0x59 & 0x73))
         {
            if(-48 >> 2 <= ~-75)
            {
            }
         }
         §§push(§§findproperty(mc));
         if(!(-44 ^ 0x26))
         {
            switch(-69)
            {
            }
         }
         §§pop().mc = param1;
         if(!(0x51 ^ 0x66))
         {
            switch(62)
            {
            }
            if(0x14 | -69)
            {
            }
         }
         mc.stop();
         f = 0;
         §§push(roleCon);
         §§push(mc);
         if(!(-50 >> 3))
         {
            if(false)
            {
            }
            switch(94)
            {
            }
         }
         §§pop().act_f = §§pop().currentFrame;
         §§push(§§findproperty(isFirst));
         if(!Boolean(this))
         {
            if((-32 & -25) <= ~-35)
            {
            }
            switch(39)
            {
            }
         }
         §§pop().isFirst = true;
      }
      
      public function nextF() : *
      {
         §§push(this);
         if(!typeof (0x57 | -84))
         {
            if(-97 >> 1)
            {
            }
            switch(-29)
            {
            }
         }
         if(!typeof true)
         {
            if(false)
            {
            }
            switch(89)
            {
            }
         }
         mc.nextFrame();
         if(!typeof (0x64 | 0x49))
         {
            switch(-97)
            {
            }
         }
         §§push(roleCon);
         §§push(mc);
         if(!(-69 >> 2))
         {
            switch(74)
            {
            }
            if(-66 << 0 <= true)
            {
            }
         }
         §§pop().act_f = §§pop().currentFrame;
      }
      
      private function updateF() : *
      {
         if(!(Boolean(0x16 ^ -71)))
         {
            if(!(-65 - -104))
            {
            }
            if(-82 << 1 === this)
            {
            }
            switch(-40)
            {
            }
         }
         mc.gotoAndStop(f);
         §§push(roleCon);
         §§push(f);
         if(!(-112 + -63))
         {
            switch(6)
            {
            }
         }
         §§pop().act_f = §§pop();
      }
      
      public function gotoFlag(param1:*) : *
      {
         mc.isPlay = true;
         mc.gotoAndStop(param1);
         §§push(roleCon);
         if(!typeof this)
         {
            throw true;
         }
         §§push(mc.currentFrame);
         if(!(Boolean(0x63 | 0x49)))
         {
            if(!~-64)
            {
            }
         }
         §§pop().act_f = §§pop();
      }
   }
}

§§push(this);
if(!typeof (-8 << 0))
{
   1 - 7;
   throw ~0x1C;
}
if(false)
{
   switch(100)
   {
   }
   if((0x1F | 0x5B) > (0x47 ^ 0x67))
   {
   }
}
§§push(§§findproperty(MCControl));
if(!~-55)
{
   if((0x2B ^ 0x59) <= -27 << 3)
   {
   }
}

