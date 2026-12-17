package _core.role
{
   import _fw.util.*;
   import flash.display.*;
   import flash.events.*;
   import flash.geom.*;
   import flash.utils.*;
   
   public class HitControl
   {
      
      private var hitArea:*;
      
      private var FRM:*;
      
      private var hitObj:*;
      
      public var isHit:Boolean = false;
      
      private var roleCon:*;
      
      public var show_mc:*;
      
      private var oppArea:*;
      
      public var isCheck:Boolean = false;
      
      public function HitControl()
      {
         super();
      }
      
      public function setVar(param1:*) : *
      {
         roleCon = param1;
      }
      
      public function startCheck(param1:Object) : *
      {
         §§push(this);
         if(!typeof this)
         {
            switch(-127)
            {
            }
         }
         if(!(Boolean(32 + 48)))
         {
            if(94 << 0)
            {
            }
         }
         hitObj = param1;
         if(!typeof true)
         {
            if(!(0x69 & 0x61))
            {
            }
         }
         isCheck = true;
         isHit = false;
         hitArea = hitObj.area;
         §§push(hitArea);
         §§push(Event);
         if(!typeof (10 + 109))
         {
            switch(94)
            {
            }
         }
         §§pop().addEventListener(§§pop().REMOVED_FROM_STAGE,e_remove);
      }
      
      public function doHit(param1:*) : *
      {
         if(!(-89 ^ 0x43))
         {
            if(true >= this)
            {
            }
            switch(27)
            {
            }
         }
         §§push(roleCon.char_ld);
         if(!(Boolean(-63 & -53)))
         {
            return 44 >> 1;
         }
         §§pop().addChild(roleCon.act_mc);
         roleCon.doHit(hitObj);
         param1.doHurt(hitObj,roleCon.dir);
         §§push(hitObj.isSkObj);
         if(!(-59 + -36))
         {
            if(!~2)
            {
            }
            switch(-28)
            {
            }
            return ~7;
         }
         if(§§pop())
         {
            §§push(param1);
            §§push(hitObj);
            if(false)
            {
               if((0x41 & 0x72) > true)
               {
               }
               return this;
            }
            §§pop().setFreeze(§§pop().stopTime);
         }
         else
         {
            §§push(roleCon);
            if(!(Boolean(-27 << 3)))
            {
               switch(-68)
               {
               }
            }
            §§pop().setFreeze(hitObj.stopTime);
            param1.setFreeze(hitObj.stopTime);
         }
      }
      
      public function e_remove(param1:*) : *
      {
         §§push(this);
         if(!typeof (-24 + -49))
         {
            if(!(-42 | -29))
            {
            }
         }
         §§push(§§findproperty(trace));
         if(!typeof (0x4E ^ 0x38))
         {
            if(~-56 > (0x0F | -106))
            {
            }
         }
         §§push("e_remove:");
         if(!this)
         {
            switch(-117)
            {
            }
            switch(119)
            {
            }
         }
         §§pop().trace(§§pop());
         §§push(§§findproperty(isCheck));
         if(false)
         {
            throw 73 << 1;
         }
         §§push(false);
         if(!(-82 + 111))
         {
            if((-93 ^ -81) >= -29 + -22)
            {
            }
            if(true < (0x19 ^ 0x7D))
            {
            }
         }
         §§pop().isCheck = §§pop();
      }
      
      public function check() : *
      {
         if(isCheck)
         {
            if(isHit)
            {
               return false;
            }
            if(!typeof this)
            {
               if(-95 << 1)
               {
               }
               throw -32 >> 3;
            }
            §§push(doCheck());
            if(!(-58 >> 1))
            {
               switch(-63)
               {
               }
               switch(56)
               {
               }
            }
            if(§§pop())
            {
               isHit = true;
               return true;
            }
         }
      }
      
      public function doCheck() : Boolean
      {
         var _loc4_:* = undefined;
         var _loc5_:* = undefined;
         §§push(hitObj.area);
         if(!(Boolean(0x7B ^ -63)))
         {
            throw 52 - 115;
         }
         var _loc1_:* = §§pop();
         §§push(roleCon.oppArr);
         if(!true)
         {
            throw -115 + 116;
         }
         var _loc2_:* = §§pop();
         var _loc3_:* = false;
         var _loc6_:int = 0;
         var _loc7_:* = _loc2_;
         if(!true)
         {
            switch(57)
            {
            }
            switch(120)
            {
            }
            return 21 >> 3;
         }
         for each(_loc4_ in _loc7_)
         {
            §§push(_loc4_);
            if(false)
            {
               if(!~0x69)
               {
               }
               return 58 - 69;
            }
            if(§§pop() != roleCon)
            {
               §§push(_loc4_.act_mc);
               if(!typeof ~0x1F)
               {
                  switch(-26)
                  {
                  }
               }
               _loc5_ = §§pop().body_mc;
               if(_loc1_.hitTestObject(_loc5_))
               {
                  doHit(_loc4_);
                  _loc3_ = true;
               }
            }
         }
         return _loc3_;
      }
   }
}

§§push(this);
if(!(97 >> 3))
{
   if((0x35 ^ -93) == true)
   {
   }
   if(-53 - 85 !== 27 << 3)
   {
   }
}
if(!Boolean(~7))
{
   true;
   this;
}
§§push(§§findproperty(HitControl));
§§push(Object);
if(!(32 >> 1))
{
   switch(99)
   {
   }
}
§§push(§§newclass(HitControl,§§pop()));
if(!(Boolean(44 - -9)))
{
   if(true >= true)
   {
   }
   switch(66)
   {
   }
   if(~-72)
   {
   }
}

