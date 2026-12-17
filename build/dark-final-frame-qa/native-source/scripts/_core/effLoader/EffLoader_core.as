package _core.effLoader
{
   import _core.mcObj.*;
   import _fw.util.*;
   import flash.display.*;
   import flash.utils.*;
   
   public class EffLoader_core extends MovieClip
   {
      
      public var effObj:Object;
      
      protected var timeLast:Number = 0;
      
      protected var limitTime:int = 100;
      
      protected var timeNow:Number;
      
      protected var effObjTime:Object;
      
      public function EffLoader_core()
      {
         §§push(this);
         if(!(Boolean(63 - -105)))
         {
            if(~-64)
            {
            }
            switch(-114)
            {
            }
            switch(-69)
            {
            }
         }
         §§push(§§findproperty(effObjTime));
         if(!(-44 & -113))
         {
            if(-24 | 0x2A)
            {
            }
         }
         §§pop().effObjTime = {};
         if(!(0x5B & -94))
         {
            if(62 << 2 >= -58 >> 3)
            {
            }
         }
         §§push(§§findproperty(effObj));
         §§push({});
         if(false)
         {
            if(-88 << 0 == 66 << 2)
            {
            }
            switch(49)
            {
            }
            if(-58 >> 1 !== (0x4B ^ -96))
            {
            }
         }
         §§pop().effObj = §§pop();
         if(!typeof this)
         {
            switch(75)
            {
            }
            if((-64 ^ -6) == (-66 | 0x7E))
            {
            }
            if(0x0F ^ -55)
            {
            }
         }
         super();
      }
      
      public function addObj(param1:String, param2:Number, param3:Number, param4:int = 1, param5:String = "", param6:Boolean = false) : *
      {
         timeNow = getTimer();
         var _loc7_:int = int(effObjTime[param1]);
         if(!_loc7_)
         {
            _loc7_ = 0;
         }
         if(timeNow - _loc7_ < limitTime)
         {
            if(!typeof (-64 - -81))
            {
               if(-20 >> 3 > this)
               {
               }
            }
            return;
         }
         §§push(effObjTime);
         §§push(param1);
         §§push(timeNow);
         if(!typeof (0x1A | -66))
         {
            if(false)
            {
            }
         }
         §§pop()[§§pop()] = §§pop();
         if(param5 == "")
         {
            §§push("eff");
            if(!Boolean(this))
            {
               if(this < 84 - 103)
               {
               }
               30 + 69;
               var _temp_2:* = 0x4F | -107;
               return DarkVisual.effect(_temp_2);
            }
            param5 = §§pop();
         }
         var _loc8_:* = GetMC.getMC(param1,param5);
         addChild(_loc8_);
         MCCon.addObj(_loc8_,null,param6);
         _loc8_.x = param2;
         _loc8_.y = param3;
         §§push(_loc8_);
         §§push(_loc8_.scaleX);
         if(!(76 << 0))
         {
            switch(103)
            {
            }
         }
         §§pop().scaleX = §§pop() * param4;
         var _temp_3:* = _loc8_;
         return DarkVisual.effect(_temp_3);
      }
   }
}

§§push(§§findproperty(EffLoader_core));
if(!(-116 << 0))
{
   if(-45 >> 1 == ~0x5C)
   {
   }
}
if(!(Boolean(-24 << 1)))
{
   if((3 | 0x3C) <= -74 << 0)
   {
   }
   return true;
}
§§push(§§newclass(EffLoader_core,MovieClip));
if(!(-128 + 13))
{
   switch(50)
   {
   }
   throw 6 + 65;
}
if(!typeof (-31 & -104))
{
   if(~6 > (-2 ^ 0x6B))
   {
   }
   switch(21)
   {
   }
   switch(-11)
   {
   }
}

