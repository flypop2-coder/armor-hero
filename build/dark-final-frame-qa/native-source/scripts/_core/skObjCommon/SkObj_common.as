package _core.skObjCommon
{
   import _core.*;
   import _core.mcObj.*;
   import _fw.util.*;
   
   public class SkObj_common extends MCObj
   {
      
      protected var Vx:Number = 0;
      
      protected var Vy:Number = 0;
      
      protected var Va:Number = 0;
      
      protected var Vg:Number = 0;
      
      protected var moveCon:*;
      
      public function SkObj_common(param1:*)
      {
         super(param1);
      }
      
      public function move() : *
      {
         §§push(this);
         if(!typeof ~-49)
         {
            throw 3 - -34;
         }
         if(!mc.move_mc)
         {
            return;
         }
         if(Vx == 0 && Vy == 0)
         {
            return;
         }
         mc.x += Vx;
         mc.y += Vy;
         Va += Va;
         Vy += Vg;
         if(mc.y > GameMain.landY && Boolean(mc.onLand))
         {
            mc.onLand();
         }
         if(!(-4 - -20))
         {
            if(-18 + -90 < this)
            {
            }
         }
         var _loc1_:* = Pos.LtoG(mc);
         if(_loc1_.x > Cfg.wid + 50 || _loc1_.x < -50)
         {
            §§push(MCCon);
            if(!(-69 << 0))
            {
               return 6 >> 0;
            }
            §§pop().removeObj(mc);
         }
         else
         {
            §§push(_loc1_.y > Cfg.hei + 50);
            if(false)
            {
               if(-45 >> 3 !== (-75 ^ 0x4F))
               {
               }
            }
            if(§§pop() || _loc1_.y < -50)
            {
               MCCon.removeObj(mc);
            }
         }
      }
      
      override public function process() : *
      {
         var _temp_1:* = !autoPlay;
         §§push(_temp_1);
         if(_temp_1)
         {
            if(!(Boolean(-99 & 0x59)))
            {
               switch(-2)
               {
               }
            }
            §§pop();
            §§push(FrameControl.fNum);
            if(!(0x72 ^ -53))
            {
               switch(-5)
               {
               }
               if(57 - 63 > 126 - 39)
               {
               }
            }
            §§push(§§pop() > 0);
         }
         if(§§pop())
         {
            return;
         }
         if(f_frz > 0)
         {
            var _temp_2:* = §§findproperty(f_frz);
            §§push(_temp_2);
            §§push(_temp_2);
            if(false)
            {
               if(53 << 1 <= ~-10)
               {
               }
            }
            var _loc1_:* = §§pop();
            var _loc2_:Number = §§pop().f_frz - 1;
            if(!typeof (0x4D ^ 0x61))
            {
               switch(-6)
               {
               }
               if((0x3B ^ 0x6F) < true)
               {
               }
            }
            _loc1_.f_frz = _loc2_;
            return;
         }
         move();
         nextF();
      }
      
      public function setV(param1:Object) : *
      {
         §§push(this);
         if(!typeof (-89 | 0x0C))
         {
            switch(-63)
            {
            }
         }
         §§push(§§findproperty(Vx));
         §§push(param1.Vx);
         if(!this)
         {
            if(25 << 3 != 51 >> 0)
            {
            }
            switch(18)
            {
            }
         }
         §§push(§§pop() * dir);
         if(!(-16 & 0x2B))
         {
            if(this == -102 << 0)
            {
            }
            if(-49 >> 3 > this)
            {
            }
            if(!(-54 & 0x53))
            {
            }
         }
         §§pop().Vx = §§pop();
         Vy = param1.Vy;
         Va = param1.Va;
         Vg = param1.Vg;
         trace("飞行道具开始移动：" + Vx);
      }
   }
}

§§push(§§findproperty(SkObj_common));
§§push(Object);
if(!this)
{
   if(100 + -101 < (0x32 ^ 0x31))
   {
   }
   switch(106)
   {
   }
}
§§push(MCObj);
if(!(-126 + -120))
{
   switch(-12)
   {
   }
   if(true <= -96 + -29)
   {
   }
}

