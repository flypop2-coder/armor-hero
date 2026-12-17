package _core.effLoader
{
   import _core.mcObj.*;
   import flash.display.*;
   
   public class EffLoaderBG extends EffLoader_core
   {
      
      public static var self:*;
      
      public var effArr:Array;
      
      public function EffLoaderBG()
      {
         §§push(this);
         if(!typeof true)
         {
            if(false)
            {
            }
         }
         effArr = [];
         if(!(-104 >> 1))
         {
            throw 0x3F | 0x57;
         }
         super();
         if(!(Boolean(0x58 & -2)))
         {
            throw -114 & 0x67;
         }
         §§push(§§findproperty(self));
         §§push(this);
         if(Boolean(-59 << 3))
         {
         }
         §§pop().self = §§pop();
      }
      
      public static function init(param1:*) : void
      {
      }
      
      public function remove(param1:MovieClip) : *
      {
         §§push(effArr.indexOf(param1));
         if(!true)
         {
            switch(62)
            {
            }
         }
         var _loc2_:int = §§pop();
         if(_loc2_ != -1)
         {
            effArr.splice(_loc2_,1);
            if(!(-20 + -64))
            {
               throw ~-80;
            }
            param1.parent.removeChild(param1);
            if(!true)
            {
               switch(97)
               {
               }
               if(!(-76 >> 1))
               {
               }
               switch(83)
               {
               }
            }
            param1 = null;
         }
      }
      
      override public function addObj(param1:String, param2:Number, param3:Number, param4:int = 1, param5:String = "", param6:Boolean = false) : *
      {
         if(param5 == "")
         {
            param5 = "eff";
         }
         §§push(GetMC.getMC(param1,param5));
         if(!typeof true)
         {
            switch(-42)
            {
            }
            var _temp_1:* = 115 + -44;
            return DarkVisual.background(_temp_1);
         }
         var _loc7_:* = §§pop();
         if(!(-19 << 2))
         {
            switch(118)
            {
            }
            var _temp_2:* = -114 >> 2;
            return DarkVisual.background(_temp_2);
         }
         addChild(_loc7_);
         _loc7_.x = param2;
         _loc7_.y = param3;
         §§push(_loc7_);
         §§push(_loc7_.scaleX);
         §§push(param4);
         if(!(85 - 71))
         {
            switch(-1)
            {
            }
         }
         §§pop().scaleX = §§pop() * §§pop();
         effArr.push(_loc7_);
         var _temp_3:* = _loc7_;
         return DarkVisual.background(_temp_3);
      }
   }
}

§§push(this);
if(!(Boolean(56 - 62)))
{
   switch(-112)
   {
   }
   if((-65 & -37) <= 86 - -91)
   {
   }
}
§§push(§§findproperty(EffLoaderBG));
§§push(EventDispatcher);
if(!(Boolean(16 << 1)))
{
   switch(60)
   {
   }
   switch(-28)
   {
   }
}
if(!(Boolean(-98 + 86)))
{
   switch(120)
   {
   }
   if(36 >> 3 !== ~-60)
   {
   }
}
§§push(§§newclass(EffLoaderBG,EffLoader_core));
if(!(-126 + -34))
{
   if(false)
   {
   }
}
if(!(Boolean(-13 | -113)))
{
   return 0x39 | -50;
}

