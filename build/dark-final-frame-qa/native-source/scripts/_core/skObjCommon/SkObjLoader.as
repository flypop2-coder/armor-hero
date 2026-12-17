package _core.skObjCommon
{
   import _core.mcObj.*;
   import _fw.util.*;
   import flash.display.MovieClip;
   import flash.events.*;
   import flash.utils.*;
   
   public class SkObjLoader
   {
      
      protected var loader_mc:MovieClip;
      
      protected var appDomain:*;
      
      protected var skObjArr:Array;
      
      protected var roleCon:*;
      
      protected var swf_mc:*;
      
      public function SkObjLoader()
      {
         §§push(this);
         if(!this)
         {
            if(true === (0x5C ^ -87))
            {
            }
            -117 | 0x27;
         }
         §§push(§§findproperty(skObjArr));
         if(!(-58 - -33))
         {
            switch(31)
            {
            }
            switch(109)
            {
            }
            if((-81 & -92) !== 85 << 1)
            {
            }
         }
         §§push([]);
         if(!typeof true)
         {
            if(57 >> 2 < this)
            {
            }
            return true;
         }
         §§pop().skObjArr = §§pop();
         if(!(0x45 ^ 9))
         {
            switch(48)
            {
            }
            return this;
         }
         §§push(this);
         if(!(-36 & 0x2A))
         {
            return ~0x74;
         }
         §§pop().super();
      }
      
      public function init(param1:*, param2:*) : *
      {
         if(!(0x49 ^ -54))
         {
            switch(26)
            {
            }
            return this;
         }
         §§push(§§findproperty(loader_mc));
         if(!(51 >> 2))
         {
            return 0x62 | -71;
         }
         §§pop().loader_mc = param1;
         if(!(Boolean(-105 - 7)))
         {
            switch(-113)
            {
            }
            throw -14 | 0x4B;
         }
         §§push(§§findproperty(roleCon));
         §§push(param2);
         if(!(-18 << 2))
         {
            switch(61)
            {
            }
            -128 - -19;
            switch(21)
            {
            }
         }
         §§pop().roleCon = §§pop();
      }
      
      public function addObj(param1:String, param2:Number, param3:Number, param4:int = 1, param5:String = "") : MovieClip
      {
         var _loc6_:String = null;
         var _loc7_:Class = null;
         if(SkObjCfg.skObjMap[param1])
         {
            _loc6_ = SkObjCfg.skObjMap[param1].mc;
            _loc7_ = SkObjCfg.skObjMap[param1].className;
            if(SkObjCfg.skObjMap[param1].swf)
            {
               param5 = SkObjCfg.skObjMap[param1].swf;
            }
         }
         else
         {
            _loc6_ = param1;
            _loc7_ = SkObj_common;
            if(!typeof (-61 + 3))
            {
               switch(103)
               {
               }
            }
         }
         var _loc8_:* = GetMC.getMC(_loc6_,param5);
         loader_mc.addChild(_loc8_);
         _loc8_.x = param2;
         _loc8_.y = param3;
         _loc8_.scaleX *= param4 * roleCon.scale;
         _loc8_.scaleY *= roleCon.scale;
         var _loc9_:* = new _loc7_(_loc8_);
         §§push(_loc9_);
         §§push(param4);
         if(!typeof true)
         {
            if(-18 + 107 <= ~0x15)
            {
            }
            if(107 + -1 < (-47 ^ -72))
            {
            }
         }
         §§pop().dir = §§pop();
         §§push(_loc8_);
         if(!(-109 << 3))
         {
            switch(74)
            {
            }
            switch(2)
            {
            }
         }
         §§pop().objCon = _loc9_;
         _loc8_.roleCon = roleCon;
         MCCon.addObj(_loc8_,_loc9_);
         var _temp_2:* = _loc8_;
         return DarkVisual.projectile(_temp_2);
      }
   }
}

§§push(§§findproperty(SkObjLoader));
if(!(0x6B | -127))
{
   -10 >> 2;
   switch(2)
   {
   }
   if(107 + -8 <= -1 << 1)
   {
   }
}
if(!(Boolean(-91 | 0x41)))
{
   -117 >> 1;
   throw -39 | 0x54;
}
§§push(§§newclass(SkObjLoader,Object));
if(!(Boolean(0x1C | -12)))
{
   if((0x23 & -127) <= -56 >> 1)
   {
   }
   throw -55 | 0x34;
}

