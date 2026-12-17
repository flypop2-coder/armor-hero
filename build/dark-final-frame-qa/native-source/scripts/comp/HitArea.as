package comp
{
   import flash.events.*;
   
   public class HitArea extends Core
   {
      
      public var freezeTime:Number = 0;
      
      public var hitShine:Number = 0;
      
      public var hitFrame:Number = 1;
      
      public var hitProp:String = "";
      
      public var roleNotStop:Boolean = false;
      
      public var oppEnd:String = "";
      
      public var hitLevel:Number = 1;
      
      public var hitState2:String = "a1";
      
      public var hitState3:String = "b1";
      
      public var hitState4:String = "";
      
      public var type:String;
      
      public var hitPos:Number = 1;
      
      public var hitState1:String = "b1";
      
      public var hitName:String;
      
      public var Va:Number = -999;
      
      public var Vg:Number = -999;
      
      public var hitEff:String = "";
      
      public var Vy:Number = 0;
      
      public var Vx:Number = 0;
      
      public var stopTime:Number = 3;
      
      public var hitFire:String = "1";
      
      public var skakeNum:Number = 0;
      
      public var hitNum:Number = 1;
      
      public var damage:Number = 1;
      
      public var hitInterval:Number = 1;
      
      public var hasCF:Boolean = true;
      
      public function HitArea()
      {
         §§push(this);
         if(!(-115 >> 2))
         {
            switch(104)
            {
            }
         }
         super();
         §§push(_parent);
         §§push(this);
         if(!Boolean(~0x63))
         {
            if(-119 << 0 >= (0x62 & -88))
            {
            }
            switch(-50)
            {
            }
            if(true < this)
            {
            }
         }
         §§pop().hitArea_mc = §§pop();
         §§push(this);
         if(!(117 + -109))
         {
            if(30 + -67 < this)
            {
            }
            if(-89 & 0x26)
            {
            }
            switch(108)
            {
            }
         }
         §§pop().addEventListener(Event.REMOVED_FROM_STAGE,e_remove);
      }
      
      internal function e_remove(param1:Event) : *
      {
         _parent.hitArea_mc = null;
      }
      
      public function startCheck() : *
      {
         §§push("hitName");
         §§push(hitName);
         §§push("area");
         §§push(this);
         §§push("damage");
         §§push(damage);
         §§push("hitState1");
         §§push(hitState1);
         §§push("hitState2");
         §§push(hitState2);
         §§push("hitState3");
         §§push(hitState3);
         if(!typeof this)
         {
            if(!~0x4C)
            {
            }
            switch(75)
            {
            }
         }
         §§push("hitState4");
         §§push(hitState4);
         if(false)
         {
            -123 >> 0;
            switch(-100)
            {
            }
         }
         §§push("Vx");
         §§push(Vx);
         §§push("Vy");
         §§push(Vy);
         §§push("stopTime");
         §§push(stopTime);
         §§push("hitFire");
         §§push(hitFire);
         §§push("Va");
         §§push(Va);
         §§push("Vg");
         if(!typeof this)
         {
            if(0x0D | 0x7E)
            {
            }
            ~0x4D;
            if(true != ~0x43)
            {
            }
         }
         §§push(Vg);
         §§push("hitFrame");
         §§push(hitFrame);
         if(!typeof (-64 ^ 3))
         {
            switch(92)
            {
            }
            if(~4 !== true)
            {
            }
         }
         var _loc1_:* = null;
         if(_parent.roleCon)
         {
            _parent.roleCon.checkHit(_loc1_);
         }
      }
   }
}

§§push(§§findproperty(HitArea));
§§push(DisplayObject);
if(!(0x6D & 0x38))
{
   return this;
}
§§push(MovieClip);
if(!typeof (53 + 68))
{
   switch(-90)
   {
   }
   if(!~0x28)
   {
   }
}
if(!(-114 ^ -103))
{
   if((-27 | 7) != 28 << 3)
   {
   }
   switch(22)
   {
   }
}

