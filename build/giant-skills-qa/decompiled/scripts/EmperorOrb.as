package
{
   import flash.display.BlendMode;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.utils.getDefinitionByName;
   
   public class EmperorOrb extends Sprite
   {
      
      public var radius:Number;
      
      public var phase:int = 0;
      
      private var left:MovieClip;
      
      private var right:MovieClip;
      
      private var top:MovieClip;
      
      private var bottom:MovieClip;
      
      private var gather:MovieClip;
      
      private var leftHalf:Sprite;
      
      private var rightHalf:Sprite;
      
      private var topHalf:Sprite;
      
      private var bottomHalf:Sprite;
      
      public function EmperorOrb(size:Number, giant:Boolean = false)
      {
         super();
         radius = 14 * size * (giant ? 1.55 : 1);
         mouseEnabled = false;
         mouseChildren = false;
         left = asset("stream");
         right = asset("stream");
         gather = asset("release");
         top = asset("stream");
         bottom = asset("stream");
         leftHalf = half(left);
         rightHalf = half(right);
         topHalf = half(top);
         bottomHalf = half(bottom);
         topHalf.rotation = 90;
         bottomHalf.rotation = -90;
         leftHalf.alpha = rightHalf.alpha = topHalf.alpha = bottomHalf.alpha = 0.72;
         addChild(leftHalf);
         addChild(rightHalf);
         addChild(topHalf);
         addChild(bottomHalf);
         addChild(gather);
      }
      
      public static function asset(kind:String) : MovieClip
      {
         var cls:Class = getDefinitionByName("EM_effect_orb_" + kind) as Class;
         var clip:MovieClip = new cls();
         frame(clip,1);
         clip.mouseEnabled = false;
         clip.mouseChildren = false;
         clip.blendMode = BlendMode.SCREEN;
         return clip;
      }
      
      public static function frame(clip:MovieClip, index:int) : void
      {
         clip.gotoAndStop(Math.min(index,clip.totalFrames));
         var i:int = 0;
         while(i < clip.numChildren)
         {
            var child:MovieClip = clip.getChildAt(i) as MovieClip;
            if(child)
            {
               frame(child,index);
            }
            i++;
         }
      }
      
      private function half(clip:MovieClip) : Sprite
      {
         var holder:Sprite = new Sprite();
         var edge:Sprite = new Sprite();
         holder.blendMode = BlendMode.SCREEN;
         clip.blendMode = BlendMode.NORMAL;
         clip.x = 12;
         clip.y = 3;
         holder.addChild(clip);
         holder.addChild(edge);
         edge.graphics.beginFill(16777215);
         var y:int = -34;
         while(y < 34)
         {
            var width:int = int(Math.sqrt(34 * 34 - (y + 1) * (y + 1)) / 2) * 2;
            edge.graphics.drawRect(-width,y,width * 2,2);
            y += 2;
         }
         edge.graphics.endFill();
         clip.mask = edge;
         return holder;
      }
      
      public function draw(tick:int, charging:Boolean = false) : void
      {
         phase = tick;
         var scale:Number = radius / 34;
         frame(left,1 + tick % 8);
         frame(right,1 + (tick + 3) % 8);
         frame(top,1 + (tick + 2) % 8);
         frame(bottom,1 + (tick + 6) % 8);
         leftHalf.scaleX = scale;
         rightHalf.scaleX = -scale;
         leftHalf.scaleY = rightHalf.scaleY = scale;
         topHalf.scaleX = topHalf.scaleY = bottomHalf.scaleX = bottomHalf.scaleY = scale;
         gather.visible = charging;
         if(charging)
         {
            frame(gather,10 - int(tick % 16 / 2));
            gather.scaleX = gather.scaleY = scale * 0.48;
            gather.alpha = 0.55;
         }
      }
   }
}

