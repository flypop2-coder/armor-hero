package
{
   import flash.display.*;
   
   public class ArmorDisplay
   {
      
      public function ArmorDisplay()
      {
         super();
      }
      
      public static function release(node:DisplayObject) : void
      {
         if(!node)
         {
            return;
         }
         if(node is MovieClip)
         {
            MovieClip(node).stop();
         }
         var container:DisplayObjectContainer = node as DisplayObjectContainer;
         if(container)
         {
            while(container.numChildren)
            {
               release(container.getChildAt(container.numChildren - 1));
            }
         }
         node.mask = null;
         if(node.filters.length)
         {
            node.filters = [];
         }
         if(node is Sprite)
         {
            Sprite(node).graphics.clear();
         }
         if(node is Bitmap)
         {
            Bitmap(node).bitmapData = null;
         }
         if(node.parent)
         {
            node.parent.removeChild(node);
         }
      }
   }
}

