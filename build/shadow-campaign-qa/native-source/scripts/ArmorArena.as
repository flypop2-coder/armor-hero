package
{
   import _core._func.CheckEdge;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   
   public class ArmorArena
   {
      
      private static var owner:*;
      
      private static var stageName:String = "";
      
      public static var expanded:Boolean = false;
      
      public function ArmorArena()
      {
         super();
      }
      
      public static function reset() : void
      {
         owner = null;
         stageName = "";
         expanded = false;
      }
      
      public static function update(view:*, hasBoss:Boolean) : void
      {
         if(owner !== view || stageName != GameManager.stageName)
         {
            owner = view;
            stageName = GameManager.stageName;
            expanded = false;
         }
         if(hasBoss)
         {
            expanded = true;
         }
      }
      
      public static function restore() : void
      {
         expanded = false;
      }
      
      private static function bounds(r:*) : Object
      {
         var view:* = GameMain.sceneView_mc;
         var zoom:Number = Number(view.scale);
         var map:Rectangle = view.cameraLimitRect;
         var screenLeft:Point = r.char_ld.globalToLocal(new Point(0,0));
         var screenRight:Point = r.char_ld.globalToLocal(new Point(Cfg.wid,0));
         var growLeft:Number = Math.max(0,view.x / zoom);
         var growRight:Number = Math.max(0,(Cfg.wid - view.x) / zoom - Cfg.wid);
         return {
            "left":Math.max(map.left - growLeft,screenLeft.x),
            "right":Math.min(map.right + growRight,screenRight.x)
         };
      }
      
      public static function check(r:*, amount:Number) : Number
      {
         if(!expanded || owner !== GameMain.sceneView_mc || !r || !r.char_ld || GameMain.sceneView_mc.scale >= 0.999)
         {
            return CheckEdge.check(r,amount);
         }
         if(amount == 0)
         {
            return 0;
         }
         var limit:Object = bounds(r);
         var pos:* = r.getPos_local();
         var radius:Number = Number(r.bodyWid_half);
         if(amount > 0)
         {
            return Math.max(0,Math.min(amount,Number(limit.right) - radius - pos.x));
         }
         return Math.min(0,Math.max(amount,Number(limit.left) + radius - pos.x));
      }
      
      public static function snapshot(r:*) : Object
      {
         if(!r || !r.stage || !GameMain.sceneView_mc)
         {
            return {"expanded":expanded};
         }
         var limit:Object = expanded ? bounds(r) : {
            "left":GameMain.sceneView_mc.cameraLimitRect.left,
            "right":GameMain.sceneView_mc.cameraLimitRect.right
         };
         var p:Point = r.char_ld.localToGlobal(new Point(r.px,r.py));
         return {
            "expanded":expanded,
            "left":limit.left,
            "right":limit.right,
            "bodyRadius":r.bodyWid_half,
            "screenX":p.x,
            "screenY":p.y,
            "canLeft":check(r,-10000),
            "canRight":check(r,10000)
         };
      }
   }
}

