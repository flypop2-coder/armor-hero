package
{
   import backgroundSystem.bMap;
   import flash.display.*;
   import flash.events.Event;
   import flash.geom.*;
   import flash.utils.getQualifiedClassName;
   
   public class ArmorBackdrop extends bMap
   {
      
      private var sourceOffset:Point;
      
      private var sourceName:String;
      
      private var normal:Bitmap;
      
      private var expanded:Bitmap;
      
      private var pixels:BitmapData;
      
      private var lastPaint:String = "";
      
      private var paintCount:int = 0;
      
      private var opaqueTop:int = -1;
      
      private var opaqueHeight:int = 0;
      
      public function ArmorBackdrop(art:DisplayObject, w:Number, h:Number)
      {
         var bounds:Rectangle = art.getRect(art);
         var name:String = getQualifiedClassName(art);
         super(art,w,h);
         sourceOffset = bounds.topLeft;
         sourceName = name;
         normal = getChildAt(0) as Bitmap;
         expanded = new Bitmap();
         expanded.smoothing = false;
         expanded.visible = false;
         addChild(expanded);
         addEventListener(Event.REMOVED_FROM_STAGE,removed,false,0,true);
      }
      
      public static function refresh(view:DisplayObjectContainer) : void
      {
         var i:int = 0;
         while(i < view.numChildren)
         {
            if(view.getChildAt(i) is ArmorBackdrop)
            {
               ArmorBackdrop(view.getChildAt(i)).display();
            }
            i++;
         }
      }
      
      public static function audit() : Object
      {
         var view:* = GameMain.sceneView_mc;
         if(!view)
         {
            return null;
         }
         var maps:Array = [];
         var i:int = 0;
         while(i < view.numChildren)
         {
            var child:DisplayObject = view.getChildAt(i);
            if(child is ArmorBackdrop)
            {
               maps.push(ArmorBackdrop(child).snapshot());
            }
            i++;
         }
         var rect:Rectangle = view.camera.rect;
         var limit:Rectangle = view.cameraLimitRect;
         return {
            "scale":view.scale,
            "x":view.x,
            "y":view.y,
            "camera":{
               "x":rect.x,
               "y":rect.y,
               "width":rect.width,
               "height":rect.height
            },
            "limit":{
               "x":limit.x,
               "y":limit.y,
               "width":limit.width,
               "height":limit.height
            },
            "maps":maps
         };
      }
      
      override public function display() : *
      {
         if(!expanded || !parent || parent.scaleX >= 0.999)
         {
            if(expanded)
            {
               expanded.visible = false;
               normal.visible = true;
               releaseSurface();
            }
            super.display();
            return;
         }
         var zoom:Number = parent.scaleX;
         var left:int = Math.floor(-parent.x / zoom - spriteX);
         var top:int = Math.floor(-parent.y / zoom - spriteY);
         var w:int = Math.ceil(Cfg.wid / zoom) + 2;
         var h:int = Math.ceil(Cfg.hei / zoom) + 2;
         var key:String = left + ":" + top + ":" + w + ":" + h + ":" + x + ":" + y;
         normal.visible = false;
         expanded.visible = true;
         expanded.x = left;
         expanded.y = top;
         if(key == lastPaint && pixels)
         {
            return;
         }
         if(!pixels || pixels.width != w || pixels.height != h)
         {
            releaseSurface();
            pixels = new BitmapData(w,h,true,0);
            expanded.bitmapData = pixels;
         }
         lastPaint = key;
         ++paintCount;
         var sw:int = bitmapData.width;
         var sh:int = bitmapData.height;
         var ox:Number = x - left;
         var oy:Number = y + sourceOffset.y - top;
         var bottom:Boolean = true;
         var child:int = 0;
         while(child < parent.getChildIndex(this))
         {
            if(parent.getChildAt(child) is ArmorBackdrop)
            {
               bottom = false;
               break;
            }
            child++;
         }
         pixels.lock();
         pixels.fillRect(pixels.rect,0);
         if(bottom && opaqueTop < 0)
         {
            measureBackdrop();
         }
         var fit:Number = bottom ? Math.max(1,h / opaqueHeight) : 1;
         if(bottom)
         {
            oy = Math.min(-opaqueTop * fit,Math.max(h - (opaqueTop + opaqueHeight) * fit,oy));
         }
         var span:Number = (sourceOffset.x + sw) * fit;
         var firstX:int = Math.floor(-ox / span);
         var lastX:int = Math.floor((w - ox) / span);
         var ix:int = firstX;
         while(ix <= lastX)
         {
            var flipX:Boolean = Math.abs(ix) % 2 == 1;
            var matrix:Matrix = new Matrix(flipX ? -fit : fit,0,0,fit,ox + (ix + (flipX ? 1 : 0)) * span + (flipX ? -sourceOffset.x : sourceOffset.x) * fit,oy);
            pixels.draw(bitmapData,matrix,null,null,new Rectangle(ox + ix * span,0,span,h),false);
            ix++;
         }
         pixels.unlock();
      }
      
      private function measureBackdrop() : void
      {
         var start:int = -1;
         var bestStart:int = 0;
         var bestHeight:int = 0;
         var sh:int = bitmapData.height;
         var row:int = 0;
         while(row <= sh + 1)
         {
            var opaque:int = 0;
            if(row < sh)
            {
               var column:int = 0;
               while(column < 20)
               {
                  if(bitmapData.getPixel32(int((column + 0.5) * bitmapData.width / 20),row) >>> 24 > 250)
                  {
                     opaque++;
                  }
                  column++;
               }
            }
            if(opaque >= 18)
            {
               if(start < 0)
               {
                  start = row;
               }
            }
            else if(start >= 0)
            {
               var run:int = Math.min(row,sh) - start;
               if(run > bestHeight)
               {
                  bestStart = start;
                  bestHeight = run;
               }
               start = -1;
            }
            row += 2;
         }
         opaqueTop = bestHeight > 0 ? bestStart : 0;
         opaqueHeight = bestHeight > 0 ? bestHeight : sh;
      }
      
      private function releaseSurface() : void
      {
         if(pixels)
         {
            expanded.bitmapData = null;
            pixels.dispose();
            pixels = null;
         }
         lastPaint = "";
      }
      
      private function removed(e:Event) : void
      {
         releaseSurface();
      }
      
      public function snapshot() : Object
      {
         return {
            "name":sourceName,
            "x":x,
            "y":y,
            "offsetX":sourceOffset.x,
            "offsetY":sourceOffset.y,
            "width":bitmapData.width,
            "height":bitmapData.height,
            "visible":visible,
            "expanded":expanded && expanded.visible,
            "surfaceWidth":(pixels ? pixels.width : 0),
            "surfaceHeight":(pixels ? pixels.height : 0),
            "paintCount":paintCount,
            "opaqueTop":opaqueTop,
            "opaqueHeight":opaqueHeight
         };
      }
   }
}

