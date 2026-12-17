package
{
   import flash.display.*;
   import flash.filters.GlowFilter;
   import flash.geom.ColorTransform;
   import flash.geom.Matrix;
   
   public class ArmorAvatar
   {
      
      public var layer:Sprite = new Sprite();
      
      private var figure:Bitmap;
      
      private var pixels:BitmapData = new BitmapData(360,320,true,0);
      
      private var poseFrame:int = -1;
      
      private var action:String = "";
      
      private var role:*;
      
      public function ArmorAvatar(r:*)
      {
         super();
         role = r;
         layer.mouseEnabled = false;
         layer.mouseChildren = false;
         r.char_ld.addChildAt(layer,0);
      }
      
      public function update(age:int, remaining:int) : void
      {
         layer.x = role.px;
         layer.y = role.py + role.pz;
         layer.scaleX = role.dir;
         if(!figure)
         {
            figure = new Bitmap(pixels);
            figure.smoothing = false;
            figure.scaleX = figure.scaleY = 2.65;
            figure.x = -150 * 2.65 - 23;
            figure.y = -290 * 2.65 - 3;
            figure.transform.colorTransform = new ColorTransform(0.4,0.32,0.12,0.26,170,110,15,0);
            figure.filters = [new GlowFilter(16765528,0.6,8,8,1)];
            layer.addChild(figure);
         }
         if(action != role.action || poseFrame != role.act_mc.currentFrame)
         {
            action = role.action;
            poseFrame = role.act_mc.currentFrame;
            pixels.fillRect(pixels.rect,0);
            pixels.draw(role.act_mc,new Matrix(1,0,0,1,150,290));
         }
         layer.alpha = Math.min(1,(age + 1) / 8,remaining / 16);
         var g:Graphics = layer.graphics;
         g.clear();
         g.lineStyle(2,16769174,0.7);
         g.drawEllipse(-105,-14,210,28);
         g.lineStyle(1,16166711,0.4);
         g.drawEllipse(-120,-19,240,38);
         g.lineStyle();
         var i:int = 0;
         while(i < 18)
         {
            var x:Number = Math.sin(i * 2.4 + age * 0.05) * 96;
            var y:Number = -((age * 3 + i * 23) % 270);
            g.beginFill(i % 3 == 0 ? 16777215 : 16765801,0.6);
            g.drawRect(int(x),int(y),2,5);
            g.endFill();
            i++;
         }
      }
      
      public function dispose() : void
      {
         ArmorDisplay.release(layer);
         if(pixels)
         {
            pixels.dispose();
            pixels = null;
         }
      }
   }
}

