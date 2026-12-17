package _core.effLoader
{
   import _core.mcObj.*;
   import flash.display.*;
   import flash.utils.*;
   
   public class EffLoader extends EffLoader_core
   {
      
      public static var self:*;
      
      public function EffLoader()
      {
         if(!(Boolean(0x34 ^ -103)))
         {
            if(0x6A | -50)
            {
            }
         }
         §§push(this);
         if(!(Boolean(-42 - 81)))
         {
            switch(23)
            {
            }
            if(-73 << 2 === (-23 & -120))
            {
            }
         }
         §§pop().super();
         §§push(§§findproperty(self));
         if(false)
         {
            switch(3)
            {
            }
            if(62 >> 3 < -10 - -118)
            {
            }
            if(~0x30 > true)
            {
            }
         }
         §§pop().self = this;
      }
      
      public static function init(param1:*) : void
      {
      }
      
      override public function addObj(param1:String, param2:Number, param3:Number, param4:int = 1, param5:String = "", param6:Boolean = false) : *
      {
         timeNow = getTimer();
         var _loc7_:int = int(effObjTime[param1]);
         §§push(_loc7_);
         if(!(Boolean(70 - 86)))
         {
            var _temp_2:* = 95 << 1;
            return DarkVisual.effect(_temp_2);
         }
         if(!§§pop())
         {
            _loc7_ = 0;
         }
         if(timeNow - _loc7_ < limitTime)
         {
            return;
         }
         effObjTime[param1] = timeNow;
         if(effObj[param1])
         {
            MCCon.removeObj(effObj[param1]);
            effObj[param1] = null;
         }
         if(param5 == "")
         {
            param5 = "eff";
         }
         §§push(GetMC);
         if(!~-96)
         {
            switch(64)
            {
            }
            if(~0x40 > 4 << 3)
            {
            }
            if(-64 >> 0 <= (-39 ^ -30))
            {
            }
         }
         var _loc8_:* = §§pop().getMC(param1,param5);
         addChild(_loc8_);
         _loc8_.x = param2;
         _loc8_.y = param3;
         if(!(43 + 19))
         {
            98 + 64;
            if(-15 + 45 !== (0x6D | -4))
            {
            }
         }
         _loc8_.scaleX = param4 * Cfg.scale_eff;
         _loc8_.scaleY = Cfg.scale_eff;
         MCCon.addObj(_loc8_,null,param6);
         effObj[param1] = _loc8_;
         var _temp_3:* = _loc8_;
         return DarkVisual.effect(_temp_3);
      }
   }
}

§§push(§§findproperty(EffLoader));
if(!typeof (-30 + -41))
{
   if((-32 & -38) == -40 >> 3)
   {
   }
}
if(!(-61 ^ -57))
{
   if(true <= -92 >> 3)
   {
   }
}
§§push(EventDispatcher);
if(!Boolean(this))
{
   if(45 - 80)
   {
   }
   switch(-5)
   {
   }
   throw -94 ^ 0x1E;
}
§§push(§§newclass(EffLoader,EffLoader_core));
if(!(-22 << 1))
{
   switch(-72)
   {
   }
}

