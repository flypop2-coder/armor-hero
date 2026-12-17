package {
 import backgroundSystem.bMap;
 import flash.display.*;
 import flash.events.Event;
 import flash.geom.*;
 import flash.utils.getQualifiedClassName;
 /** Reuse the map texture. Camera movement changes tile transforms, not pixels. */
 public class ArmorBackdrop extends bMap {
  private var sourceOffset:Point;
  private var sourceName:String;
  private var normal:Bitmap;
  private var surface:Sprite;
  private var tiles:Array=[];
  private var lastPaint:String="";
  private var paintCount:int=0;
  private var opaqueTop:int=-1;
  private var opaqueHeight:int=0;
  private var surfaceWidth:int=0;
  private var surfaceHeight:int=0;
  private var extended:Boolean=false;
  private static function padding():Number {return ArmorRoot.mobilePadding;}
  public function ArmorBackdrop(art:DisplayObject,w:Number,h:Number) {
   var bounds:Rectangle=art.getRect(art);var name:String=getQualifiedClassName(art);
   super(art,w,h);
   sourceOffset=bounds.topLeft;sourceName=name;normal=getChildAt(0) as Bitmap;
   // bMap allocated a scrolling copy in its constructor. The shared source
   // texture is sufficient for all subsequent frames, including normal view.
   if(normal&&normal.bitmapData){normal.bitmapData.dispose();normal.bitmapData=null;normal.visible=false;}
   surface=new Sprite();surface.mouseEnabled=false;surface.mouseChildren=false;addChild(surface);
   addEventListener(Event.REMOVED_FROM_STAGE,removed,false,0,true);
  }
  public static function refresh(view:DisplayObjectContainer):void {
   for(var i:int=0;i<view.numChildren;i++)if(view.getChildAt(i) is ArmorBackdrop)ArmorBackdrop(view.getChildAt(i)).display();
  }
  override public function display():* {
   // bMap invokes this virtual method before our constructor has completed.
   if(!surface){super.display();return;}
   if(!parent)return;
   extended=parent.scaleX<.999||padding()>0;
   var zoom:Number=parent.scaleX;
   var left:int=extended?Math.floor((-parent.x-padding())/zoom-spriteX):0;
   var top:int=extended?Math.floor(-parent.y/zoom-spriteY):0;
   var w:int=extended?Math.ceil((Cfg.wid+2*padding())/zoom)+2:Cfg.wid;
   var h:int=extended?Math.ceil(Cfg.hei/zoom)+2:Cfg.hei;
   var key:String=left+":"+top+":"+w+":"+h+":"+x+":"+y;
   if(key==lastPaint)return;lastPaint=key;paintCount++;
   surfaceWidth=w;surfaceHeight=h;surface.x=left;surface.y=top;
   if(!surface.scrollRect||surface.scrollRect.width!=w||surface.scrollRect.height!=h)surface.scrollRect=new Rectangle(0,0,w,h);
   var sw:int=bitmapData.width;var sh:int=bitmapData.height;
   var ox:Number=x-left;var oy:Number=y+sourceOffset.y-top;
   var bottom:Boolean=extended;
   for(var i:int=0;i<parent.getChildIndex(this);i++)if(parent.getChildAt(i) is ArmorBackdrop){bottom=false;break;}
   if(bottom&&opaqueTop<0)measureBackdrop();
   var fit:Number=bottom?Math.max(1,h/opaqueHeight):1;
   if(bottom)oy=Math.min(-opaqueTop*fit,Math.max(h-(opaqueTop+opaqueHeight)*fit,oy));
   var span:Number=(sourceOffset.x+sw)*fit;
   var first:int=extended?Math.floor(-ox/span):0;
   var last:int=extended?Math.floor((w-ox)/span):0;
   var count:int=0;
   for(var ix:int=first;ix<=last;ix++){
    if(count==tiles.length){var holder:Sprite=new Sprite();var image:Bitmap=new Bitmap(bitmapData,"never",false);holder.addChild(image);surface.addChild(holder);tiles.push({holder:holder,image:image});}
    var tile:Object=tiles[count++];var flip:Boolean=extended&&Math.abs(ix)%2==1;
    tile.holder.visible=true;tile.holder.x=extended?ox+ix*span:0;tile.holder.y=0;
    tile.holder.scrollRect=extended?new Rectangle(0,0,span,h):null;
    tile.image.scaleX=flip?-fit:fit;tile.image.scaleY=fit;
    tile.image.x=extended?(flip?span-sourceOffset.x*fit:sourceOffset.x*fit):ox+sourceOffset.x;
    tile.image.y=oy;
   }
   for(i=count;i<tiles.length;i++)tiles[i].holder.visible=false;
  }
  private function measureBackdrop():void {
   var start:int=-1;var bestStart:int=0;var bestHeight:int=0;var sh:int=bitmapData.height;
   for(var row:int=0;row<=sh+1;row+=2){
    var opaque:int=0;
    if(row<sh)for(var column:int=0;column<20;column++)if(bitmapData.getPixel32(int((column+.5)*bitmapData.width/20),row)>>>24>250)opaque++;
    if(opaque>=18){if(start<0)start=row;}
    else if(start>=0){var run:int=Math.min(row,sh)-start;if(run>bestHeight){bestStart=start;bestHeight=run;}start=-1;}
   }
   opaqueTop=bestHeight>0?bestStart:0;opaqueHeight=bestHeight>0?bestHeight:sh;
  }
  private function removed(e:Event):void {lastPaint="";}
  public function snapshot():Object {return {name:sourceName,x:x,y:y,offsetX:sourceOffset.x,offsetY:sourceOffset.y,width:bitmapData.width,height:bitmapData.height,visible:visible,expanded:extended,surfaceWidth:extended?surfaceWidth:0,surfaceHeight:extended?surfaceHeight:0,paintCount:paintCount,opaqueTop:opaqueTop,opaqueHeight:opaqueHeight,sharedTexture:true,tiles:tiles.length};}
  public static function audit():Object {
   var view:* =GameMain.sceneView_mc;if(!view)return null;
   var maps:Array=[];for(var i:int=0;i<view.numChildren;i++)if(view.getChildAt(i) is ArmorBackdrop)maps.push(ArmorBackdrop(view.getChildAt(i)).snapshot());
   var rect:Rectangle=view.camera.rect;var limit:Rectangle=view.cameraLimitRect;
   return {scale:view.scale,x:view.x,y:view.y,camera:{x:rect.x,y:rect.y,width:rect.width,height:rect.height},limit:{x:limit.x,y:limit.y,width:limit.width,height:limit.height},maps:maps};
  }
 }
}
