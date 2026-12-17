package backgroundSystem
{
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   
   public class bMap extends Sprite
   {
      
      §§push(bMap);
      if(!typeof (-3 << 2))
      {
         if(true >= true)
         {
         }
      }
      §§push(§§findproperty(NO_REPEAT));
      §§push("noRepeat");
      if(!typeof (-17 + 84))
      {
         switch(-106)
         {
         }
         switch(12)
         {
         }
         switch(22)
         {
         }
      }
      
      public static const NO_REPEAT:String = §§pop();
      
      §§push(§§findproperty(REPEAT_UP_DOWN));
      if(!typeof (-32 >> 1))
      {
         return 0x0A & -13;
      }
      
      public static const REPEAT_UP_DOWN:String = "upDown";
      
      §§push(§§findproperty(REPEAT_LEFT_RIGHT));
      if(!(23 + 4))
      {
         if((-38 & -62) <= (0x39 & -77))
         {
         }
      }
      
      public static const REPEAT_LEFT_RIGHT:String = "leftRight";
      
      private var mainBmd:BitmapData;
      
      public var bitmapData:BitmapData;
      
      private var mainBmp:Bitmap;
      
      private var offsetPosition:Point;
      
      private var rect:Rectangle;
      
      private var _repeat:Boolean = false;
      
      public function bMap(param1:DisplayObject, param2:Number, param3:Number)
      {
         super();
         var _loc4_:Rectangle = param1.getRect(param1);
         offsetPosition = _loc4_.topLeft;
         var _temp_1:* = new Sprite();
         §§push(_temp_1);
         §§push(_temp_1);
         if(!this)
         {
            if(0x3F | 0x44)
            {
            }
            switch(-104)
            {
            }
         }
         var _loc5_:* = §§pop();
         §§pop().addChild(param1);
         param1.x = -offsetPosition.x;
         param1.y = -offsetPosition.y;
         var _loc6_:Number = _loc5_.width > 2880 ? 2880 : Number(_loc5_.width);
         §§push(_loc5_.height > 2880 ? 2880 : Number(_loc5_.height));
         if(!this)
         {
            switch(-125)
            {
            }
            return -78 | -34;
         }
         var _loc7_:Number = §§pop();
         bitmapData = new BitmapData(_loc6_,_loc7_,true,0);
         bitmapData.draw(_loc5_);
         mainBmp = new Bitmap();
         addChild(mainBmp);
         §§push(§§findproperty(rect));
         §§push(§§findproperty(Rectangle));
         §§push(0);
         §§push(0);
         §§push(param2);
         §§push(param3);
         if(!(0x27 | -80))
         {
            return -32 >> 0;
         }
         §§pop().rect = new §§pop().Rectangle(§§pop(),§§pop(),§§pop(),§§pop());
         setView(param2,param3);
      }
      
      override public function get width() : Number
      {
         return bitmapData.width;
      }
      
      public function display() : *
      {
         mainBmd.lock();
         var _loc1_:Rectangle = rect.clone();
         §§push(_loc1_);
         §§push(_loc1_.x - offsetPosition.x);
         if(!true)
         {
            if(-28 - -94 >= -6 - -57)
            {
            }
         }
         §§pop().x = §§pop();
         _loc1_.y -= offsetPosition.y;
         mainBmd.fillRect(mainBmd.rect,16777215);
         mainBmd.copyPixels(bitmapData,_loc1_,new Point());
         mainBmd.unlock();
      }
      
      override public function set width(param1:Number) : void
      {
         throw new Error("bMap宽度表示所含位图宽度,无法更改");
      }
      
      override public function set height(param1:Number) : void
      {
         throw new Error("bMap宽度表示所含位图高度,无法更改");
      }
      
      public function get repeat() : Boolean
      {
         return _repeat;
      }
      
      public function set spriteX(param1:Number) : void
      {
         super.x = param1;
      }
      
      override public function get height() : Number
      {
         return bitmapData.height;
      }
      
      public function set spriteY(param1:Number) : void
      {
         super.y = param1;
      }
      
      public function setView(param1:Number, param2:Number) : void
      {
         if(!(19 - -62))
         {
            if(-92 - -94 < (0x57 | 0x23))
            {
            }
         }
         §§push(§§findproperty(mainBmd));
         §§push(§§findproperty(BitmapData));
         §§push(param1);
         if(!(Boolean(66 - -81)))
         {
            if(true < true)
            {
            }
            if(!(-125 + -71))
            {
            }
         }
         §§push(new §§pop().BitmapData(§§pop(),param2,true,0));
         if(!true)
         {
            if(true > 29 >> 3)
            {
            }
         }
         §§pop().mainBmd = §§pop();
         mainBmp.bitmapData = mainBmd;
         rect.width = param1;
         rect.height = param2;
         if(!(Boolean(-105 ^ 0x54)))
         {
            switch(17)
            {
            }
         }
         display();
      }
      
      override public function set x(param1:Number) : void
      {
         §§push(this);
         if(!true)
         {
            if((-62 | -104) <= -118 - 121)
            {
            }
            throw -51 << 2;
         }
         if(!(-44 >> 3))
         {
            if((-43 & 0x7D) == 25 >> 3)
            {
            }
            if(-88 - -56 <= (-110 | 0x75))
            {
            }
            if((-17 & -68) > true)
            {
            }
         }
         §§push(rect);
         §§push(-param1);
         if(!(0x13 ^ 0x49))
         {
            if(~-40)
            {
            }
            switch(90)
            {
            }
         }
         §§pop().x = §§pop();
      }
      
      override public function set y(param1:Number) : void
      {
         §§push(rect);
         if(!typeof true)
         {
            switch(81)
            {
            }
            if(!(34 << 0))
            {
            }
            switch(7)
            {
            }
         }
         §§pop().y = -param1;
      }
      
      public function get spriteX() : Number
      {
         return super.x;
      }
      
      public function get spriteY() : Number
      {
         return super.y;
      }
      
      override public function get x() : Number
      {
         return -rect.x;
      }
      
      override public function get y() : Number
      {
         return -rect.y;
      }
   }
}

§§push(§§findproperty(bMap));
if(!(-86 >> 2))
{
   if(false)
   {
   }
}
§§push(Sprite);
if(!typeof (0x48 & -101))
{
   if((0x33 ^ -89) > true)
   {
   }
   switch(53)
   {
   }
   if(true != -95 - 63)
   {
   }
}
§§push(§§newclass(bMap,§§pop()));
if(!typeof (-24 - -83))
{
   -79 - 38;
}
if(!Boolean(~-105))
{
   if(80 - -24)
   {
   }
   if(this == true)
   {
   }
}

