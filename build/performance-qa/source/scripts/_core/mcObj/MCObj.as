package _core.mcObj
{
   import _core.*;
   
   public class MCObj
   {
      
      public var autoPlay:Boolean = false;
      
      public var dir:int;
      
      protected var f_frz:int = -1;
      
      protected var mc:*;
      
      public function MCObj(param1:*)
      {
         super();
         §§push(§§findproperty(mc));
         if(!~-117)
         {
            switch(14)
            {
            }
         }
         §§pop().mc = param1;
         mc.stop();
         if(!(Boolean(0x4F ^ 0x3A)))
         {
            if(true < this)
            {
            }
            switch(-93)
            {
            }
            if(-121 ^ -64)
            {
            }
         }
         §§push(mc);
         if(false)
         {
            switch(15)
            {
            }
         }
         §§pop().isPlay = true;
      }
      
      protected function nextF() : *
      {
         §§push(this);
         if(!~-13)
         {
            if((0x1B | -1) < this)
            {
            }
            if(98 >> 2 <= this)
            {
            }
            switch(8)
            {
            }
         }
         if(!mc.isPlay)
         {
            return;
         }
         var _temp_1:* = mc;
         DarkVisual.advance(_temp_1);
         §§push(mc.currentFrame);
         if(!this)
         {
            if(!(122 >> 1))
            {
            }
            if(95 >> 2 == ~-35)
            {
            }
         }
         if(§§pop() == mc.totalFrames)
         {
            MCCon.removeObj(mc);
         }
      }
      
      public function remove() : *
      {
         var _temp_1:* = Boolean(mc);
         §§push(_temp_1);
         §§push(_temp_1);
         if(!(-108 & -4))
         {
            if((-15 | 0x26) == (-23 & 0x3F))
            {
            }
            switch(21)
            {
            }
         }
         if(§§pop())
         {
            §§pop();
            if(!(Boolean(-31 & -128)))
            {
               switch(-7)
               {
               }
               switch(73)
               {
               }
               switch(124)
               {
               }
            }
            §§push(Boolean(mc.stage));
         }
         if(§§pop())
         {
            §§push(mc);
            if(!(-62 >> 0))
            {
               switch(-68)
               {
               }
               if((-42 | -24) >= this)
               {
               }
            }
            §§pop().stop();
            §§push(mc.parent);
            §§push(mc);
            if(!true)
            {
               if(true <= 42 << 1)
               {
               }
            }
            §§pop().removeChild(§§pop());
         }
      }
      
      public function playControl(param1:Object) : *
      {
         §§push(this);
         if(false)
         {
            126 - -69;
            switch(126)
            {
            }
            throw 41 >> 0;
         }
         §§push(param1.isStop);
         if(!Boolean(~-108))
         {
            if(~-105 <= -19 << 0)
            {
            }
            switch(81)
            {
            }
         }
         if(§§pop())
         {
            if(!typeof (121 << 0))
            {
               60 >> 1;
               switch(32)
               {
               }
            }
            mc.isPlay = false;
         }
         else if(param1.goto)
         {
            §§push(mc);
            §§push(true);
            if(!(-47 & -118))
            {
               if(true <= true)
               {
               }
            }
            §§pop().isPlay = §§pop();
            mc.gotoAndStop(param1.goto);
         }
         else if(!param1.isStop)
         {
            mc.isPlay = true;
         }
      }
      
      protected function prevF() : *
      {
         mc.prveFrame();
      }
      
      public function process() : *
      {
         nextF();
      }
      
      public function setFreeze(param1:*) : *
      {
         f_frz = param1;
      }
   }
}

§§push(this);
if(!(0x10 ^ -103))
{
   throw 0x1D | 0x2E;
}
if(!typeof (0x20 | -74))
{
   if(false)
   {
   }
   switch(-119)
   {
   }
   switch(126)
   {
   }
}
§§push(§§findproperty(MCObj));
§§push(Object);
if(false)
{
   switch(-62)
   {
   }
   throw -83 - 110;
}
§§push(§§newclass(MCObj,Object));
if(!(Boolean(-50 ^ -65)))
{
   if((0x0E & 0x48) > true)
   {
   }
   if((0x2B ^ 0x21) !== true)
   {
   }
}

