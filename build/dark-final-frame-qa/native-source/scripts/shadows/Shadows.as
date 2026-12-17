package shadows
{
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.Sprite;
   import flash.events.TimerEvent;
   import flash.filters.BitmapFilter;
   import flash.filters.ColorMatrixFilter;
   import flash.geom.Matrix;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   
   public class Shadows extends Sprite
   {
      
      §§push(§§findproperty(PURPLE));
      §§push(0);
      if(!typeof (69 + -99))
      {
         if(94 + -104 >= 37 >> 0)
         {
         }
      }
      
      public static const PURPLE:uint = §§pop();
      
      public static const BLUE:uint = 1;
      
      §§push(§§findproperty(YELLOW));
      if(!(-67 >> 2))
      {
         if(-123 >> 0)
         {
         }
      }
      
      public static const YELLOW:uint = 2;
      
      public static const RED:uint = 3;
      
      public static const GREEN:uint = 4;
      
      public static const WHITE:uint = 5;
      
      §§push(§§findproperty(shadowsArray));
      if(!(-41 - 121))
      {
         if(Shadows > ~0x17)
         {
         }
         throw 8 - 59;
      }
      
      private static var shadowsArray:Array = [];
      
      public var isOver:Boolean = false;
      
      public var delay:uint = 15;
      
      public var target:DisplayObject;
      
      public var duration:uint;
      
      internal var bmdFilter:BitmapFilter;
      
      public var shadowAlpha:Number = 1;
      
      internal var addTimer:TimerF;
      
      internal var removeable:Boolean = false;
      
      public var fadeTime:uint = 15;
      
      private var sourceBmd:BitmapData;
      
      private var _colorChange:uint;
      
      private var imgArr:Array = [];
      
      public var fadeAsAlpha:Boolean = false;
      
      private var alphaV:Number = 1;
      
      public function Shadows(param1:DisplayObject, param2:uint = 35, param3:uint = 5, param4:uint = 15, param5:Boolean = false, param6:* = null, param7:Number = 0.8)
      {
         super();
         this.target = param1;
         if(!typeof ~0x6A)
         {
            if(~0x7E === true)
            {
            }
            switch(67)
            {
            }
         }
         this.duration = param2;
         this.delay = param3;
         this.fadeTime = param4;
         alphaV = 1 / param4;
         this.fadeAsAlpha = param5;
         §§push(this);
         §§push(param6);
         if(!typeof true)
         {
            switch(-32)
            {
            }
         }
         §§pop().colorChange = §§pop();
         this.shadowAlpha = param7;
         init();
      }
      
      public static function removeShadows(param1:DisplayObject) : void
      {
         var _loc3_:Shadows = null;
         var _loc2_:uint = 0;
         while(_loc2_ < shadowsArray.length)
         {
            _loc3_ = shadowsArray[_loc2_];
            §§push(_loc3_.target);
            §§push(param1);
            if(!(Boolean(-25 | 0x16)))
            {
               switch(105)
               {
               }
               -10 & 0x3D;
               throw 42 + -1;
            }
            if(§§pop() == §§pop())
            {
               _loc3_.remove();
               §§push(shadowsArray);
               §§push(_loc2_);
               if(false)
               {
                  Shadows;
                  switch(83)
                  {
                  }
               }
               §§pop().splice(§§pop(),1);
               if(!~0x1F)
               {
                  if(-104 & -28)
                  {
                  }
                  if(53 >> 2 <= 107 - 66)
                  {
                  }
               }
               return;
            }
            _loc2_++;
         }
      }
      
      public static function onEnterFrame() : void
      {
         var _loc2_:Shadows = null;
         §§push(0);
         if(!typeof (0x61 ^ 4))
         {
            if(true !== Shadows)
            {
            }
         }
         var _loc1_:* = §§pop();
         while(_loc1_ < shadowsArray.length)
         {
            _loc2_ = shadowsArray[_loc1_];
            if(!_loc2_.isOver)
            {
               _loc2_.onEnterFrame();
            }
            else
            {
               §§push(shadowsArray);
               §§push(_loc1_);
               §§push(1);
               if(!true)
               {
                  switch(-111)
                  {
                  }
               }
               §§pop().splice(§§pop(),§§pop());
               if(!(-106 ^ -7))
               {
                  if((-105 & -97) > true)
                  {
                  }
               }
               _loc1_--;
            }
            _loc1_++;
         }
      }
      
      public static function addShadows(param1:DisplayObject, param2:uint = 35, param3:uint = 5, param4:uint = 15, param5:Boolean = false, param6:* = null, param7:Number = 0.8) : *
      {
         if(!typeof (0x19 & 0x0F))
         {
            if(~-73 <= true)
            {
            }
         }
         removeShadows(param1);
         shadowsArray.push(new Shadows(param1,param2,param3,param4,param5,param6,param7));
      }
      
      public function remove() : void
      {
         §§push(addTimer);
         if(!~0x2F)
         {
            if(false)
            {
            }
            if(41 - -16)
            {
            }
            return this;
         }
         §§pop().stop();
         if(!Boolean(~4))
         {
            switch(29)
            {
            }
         }
         addTimer.removeEventListener(TimerEvent.TIMER,onTimer);
         §§push(parent);
         if(!typeof (0x4B | 2))
         {
            true;
            switch(108)
            {
            }
         }
         if(§§pop() != null)
         {
            §§push(parent);
            if(typeof (13 - 82))
            {
            }
            §§push(this);
            if(false)
            {
               if(true !== true)
               {
               }
               if(98 + 127 <= -72 << 0)
               {
               }
               if((0x5F & 0x41) < true)
               {
               }
            }
            §§pop().removeChild(§§pop());
         }
      }
      
      private function fadeProgress() : void
      {
         §§push(imgArr);
         if(!~-85)
         {
            throw 89 + 124;
         }
         var _loc1_:Bitmap = §§pop().shift();
         removeChild(_loc1_);
         §§push(imgArr.length);
         §§push(0);
         if(!(-54 >> 3))
         {
            if(0x25 | 5)
            {
            }
         }
         if(§§pop() == §§pop())
         {
            remove();
         }
      }
      
      private function onOver(param1:*) : void
      {
         addTimer.stop();
      }
      
      public function init() : void
      {
         DarkVisual.trail(this);
         this.blendMode = BlendMode.SCREEN;
         var _loc1_:DisplayObjectContainer = target.parent;
         var _loc2_:uint = uint(_loc1_.getChildIndex(target));
         if(!(74 << 0))
         {
            if(118 >> 0 < -11 >> 2)
            {
            }
            if(-87 >> 0)
            {
            }
            switch(54)
            {
            }
         }
         _loc1_.addChildAt(this,_loc2_);
         visible = false;
         §§push(§§findproperty(addTimer));
         if(false)
         {
            switch(59)
            {
            }
         }
         §§pop().addTimer = new TimerF(delay,duration);
         addTimer.addEventListener(TimerEvent.TIMER,onTimer);
         §§push(addTimer);
         §§push(TimerEvent.TIMER_COMPLETE);
         §§push(onOver);
         if(!(-73 - -23))
         {
            switch(73)
            {
            }
         }
         §§pop().addEventListener(§§pop(),§§pop());
         addTimer.start();
         if(fadeAsAlpha)
         {
         }
      }
      
      private function enterHandler(param1:* = null) : void
      {
         var _loc3_:Bitmap = null;
         if(!(Boolean(33 >> 0)))
         {
            return 0x0C ^ -3;
         }
         if(!fadeAsAlpha)
         {
            return;
         }
         var _loc2_:* = 0;
         while(true)
         {
            §§push(_loc2_);
            §§push(imgArr);
            if(!(Boolean(-59 & 0x3B)))
            {
               if(this)
               {
               }
            }
            if(§§pop() >= §§pop().length)
            {
               break;
            }
            _loc3_ = imgArr[_loc2_];
            _loc3_.alpha -= alphaV;
            if(_loc3_.alpha <= 0)
            {
               imgArr.splice(_loc2_,1);
               removeImg(_loc3_);
               _loc2_--;
               if(!~0x38)
               {
                  if(false)
                  {
                  }
                  throw -22 + 102;
               }
            }
            _loc2_++;
         }
      }
      
      private function removeImg(param1:Bitmap) : void
      {
         §§push(this);
         if(!(Boolean(-32 >> 3)))
         {
            if(5 - -49)
            {
            }
            if((-1 | 0x73) <= (-91 & -123))
            {
            }
            switch(107)
            {
            }
         }
         §§push(§§findproperty(removeChild));
         §§push(param1);
         if(!typeof (-117 ^ -128))
         {
            if((0x38 & 0x78) < 95 << 1)
            {
            }
         }
         §§pop().removeChild(§§pop());
         §§push(param1.bitmapData);
         if(!(Boolean(96 - 4)))
         {
            return ~0x71;
         }
         §§pop().dispose();
         param1.bitmapData = null;
      }
      
      public function set colorChange(param1:*) : void
      {
         if(param1 is Number)
         {
            if(!Boolean(this))
            {
               if((0x6E | 0x5F) >= 99 - 16)
               {
               }
            }
            switch(param1)
            {
               case 0:
                  §§push(§§findproperty(bmdFilter));
                  §§push(§§findproperty(ColorMatrixFilter));
                  §§push(0.313);
                  §§push(0.555);
                  §§push(0.292);
                  if(!(Boolean(62 << 3)))
                  {
                     if(~0x7E != true)
                     {
                     }
                  }
                  §§pop().bmdFilter = new §§pop().ColorMatrixFilter(null);
                  break;
               case 1:
                  §§push(§§findproperty(bmdFilter));
                  §§push(§§findproperty(ColorMatrixFilter));
                  §§push(1);
                  §§push(0);
                  §§push(0);
                  §§push(0.373);
                  §§push(-146.818);
                  §§push(0);
                  §§push(1);
                  §§push(0);
                  §§push(0.333);
                  if(!typeof true)
                  {
                     if(!~-114)
                     {
                     }
                     if((0x77 | -73) <= -23 >> 3)
                     {
                     }
                     return true;
                  }
                  §§pop().bmdFilter = new §§pop().ColorMatrixFilter(null);
                  break;
               case 2:
                  bmdFilter = new ColorMatrixFilter([1,0.252,-0.05,0,126.212,0,1,0,0,141.666,0,-0.131,1,-0.979,12.878,0,0,0,1,0]);
                  break;
               case 3:
                  bmdFilter = new ColorMatrixFilter([1,0.252,-0.05,0,126.212,0,1,0,-1,-90.151,0,-0.131,1,-0.979,-121.06,0,0,0,1,0]);
                  break;
               case 4:
                  §§push(§§findproperty(bmdFilter));
                  §§push(§§findproperty(ColorMatrixFilter));
                  §§push(1);
                  §§push(0);
                  §§push(0);
                  if(!(-124 << 2))
                  {
                     if(this)
                     {
                     }
                  }
                  var _temp_1:* = §§pop();
                  §§pop().bmdFilter = new §§pop().ColorMatrixFilter(null);
                  break;
               case 5:
                  bmdFilter = new ColorMatrixFilter([1,0,0,0,172.575,0,1,0,0,172.575,0,0,1,0,172.575,0,0,0,1,0]);
            }
         }
         else if(param1 is BitmapFilter)
         {
            bmdFilter = param1;
         }
      }
      
      public function get colorChange() : *
      {
         return _colorChange;
      }
      
      public function onEnterFrame() : void
      {
         addTimer.onEnterFrame();
         enterHandler();
         §§push(imgArr.length);
         §§push(0);
         if(!(-2 + 20))
         {
            if(this === (0x35 | -7))
            {
            }
         }
         if(§§pop() == §§pop() && visible)
         {
            if(!typeof true)
            {
               return -33 + -31;
            }
            trace("ssss");
            §§push(§§findproperty(isOver));
            if(!(121 - -40))
            {
               if(91 - -24 <= true)
               {
               }
               true;
            }
            §§pop().isOver = true;
            parent.removeChild(this);
         }
      }
      
      private function onTimer(param1:*) : void
      {
         var _loc2_:Rectangle = target.getBounds(target);
         var _loc3_:BitmapData = new BitmapData(target.width,target.height,true,0);
         var _loc4_:Matrix = new Matrix();
         _loc4_.translate(-_loc2_.x,-_loc2_.y);
         _loc3_.draw(target,_loc4_);
         _loc3_.applyFilter(_loc3_,_loc3_.rect,new Point(0,0),bmdFilter);
         var _loc5_:Bitmap = new Bitmap(_loc3_);
         §§push(_loc5_);
         if(!(-39 ^ 0x25))
         {
            if(true < this)
            {
            }
         }
         §§pop().x = target.x + _loc2_.x;
         _loc5_.y = target.y + _loc2_.y;
         _loc5_.alpha = shadowAlpha;
         addChild(_loc5_);
         imgArr.push(_loc5_);
         if(addTimer.currentCount * delay > fadeTime)
         {
            fadeProgress();
         }
         visible = true;
      }
   }
}

§§push(§§findproperty(Shadows));
if(!(-26 ^ -1))
{
   switch(-18)
   {
   }
}
§§push(Sprite);
if(!typeof (116 - 101))
{
   switch(66)
   {
   }
   throw 15 - 119;
}
§§push(§§newclass(Shadows,§§pop()));
if(!typeof (-34 >> 3))
{
   switch(116)
   {
   }
   -56 >> 1;
   switch(70)
   {
   }
}
if(!typeof (0x4C ^ -53))
{
   switch(82)
   {
   }
   if(!(-3 | -44))
   {
   }
   switch(57)
   {
   }
}

