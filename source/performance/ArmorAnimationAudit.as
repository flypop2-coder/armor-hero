package
{
   import _core.mcObj.MCCon;
   import flash.display.*;
   import flash.utils.*;
   
   public class ArmorAnimationAudit extends MCCon
   {
      
      public function ArmorAnimationAudit()
      {
         super();
      }
      
      private static var retired:Dictionary = new Dictionary(true);
      private static var pruned:int = 0;
      private static var probeClips:Array = [];
      private static function collect(node:DisplayObject, live:Dictionary):void {
         if("mcCon" in node && node["mcCon"])live[node["mcCon"]]=true;
         var container:DisplayObjectContainer=node as DisplayObjectContainer;
         if(container)for(var i:int=0;i<container.numChildren;i++)collect(container.getChildAt(i),live);
      }
      public static function prune(root:DisplayObjectContainer):void {
         var live:Dictionary=new Dictionary(true);collect(root,live);
         var next:Dictionary=new Dictionary(true);
         for each(var queue:Array in [mcArr,mcArrTemp])for(var i:int=queue.length-1;i>=0;i--){
            var control:* =queue[i];
            if(!live[control]){
               // Require absence on two sweeps, allowing delayed attachment.
               // A pooled clip can have a newer controller. Only retire the
               // obsolete queue entry; never remove that clip's display node.
               if(retired[control]){queue.splice(i,1);pruned++;}
               else next[control]=true;
            }
         }
         retired=next;
      }
      public static function testQueue(root:DisplayObjectContainer,mode:String):Object {
         if(mode=="seed"){
            testQueue(root,"clear");
            for(var i:int=0;i<3;i++){var clip:MovieClip=new MovieClip();root.addChild(clip);MCCon.addObj(clip);clip.isPlay=false;if(i>0)root.removeChild(clip);probeClips.push(clip);}
         }
         if(mode=="clear"){for each(var old:MovieClip in probeClips){MCCon.removeObj(old);if(old.parent)old.parent.removeChild(old);}probeClips=[];}
         var active:int=0;var off:int=0;
         for each(var item:MovieClip in probeClips)if(mcArr.indexOf(item.mcCon)>=0){if(item.stage)active++;else off++;}
         return {active:active,offstage:off,pruned:pruned};
      }

      public static function snapshot(root:DisplayObjectContainer) : Object
      {
         var controllers:Dictionary = new Dictionary(true);
         var counts:Object = {
            "nodes":0,
            "movieClips":0,
            "playingClips":0,
            "filters":0,
            "effectTypes":{}
         };
         scan(root,controllers,counts);
         var offstage:int = 0;
         var types:Object = {};
         for each(var control in mcArr)
         {
            if(!controllers[control])
            {
               offstage++;
            }
            var name:String = getQualifiedClassName(control);
            types[name] = int(types[name]) + 1;
         }
         counts.retiredPruned = pruned;
         counts.activeQueue = mcArr.length;
         counts.parkedQueue = mcArrTemp.length;
         counts.offstageQueue = offstage;
         counts.queueTypes = types;
         return counts;
      }
      
      private static function scan(node:DisplayObject, controllers:Dictionary, counts:Object) : void
      {
         var _loc7_:Object = counts;
         var _loc8_:Number = Number(_loc7_.nodes) + 1;
         _loc7_.nodes = _loc8_;
         if(node.filters.length)
         {
            _loc7_ = counts;
            _loc8_ = Number(_loc7_.filters) + 1;
            _loc7_.filters = _loc8_;
         }
         var name:String = getQualifiedClassName(node);
         if(name.indexOf("shadow_fx_") == 0 || name.indexOf("_effect_") >= 0 || name == "eff_super1" || name == "eff_super1_armor")
         {
            counts.effectTypes[name] = int(counts.effectTypes[name]) + 1;
         }
         if(node is MovieClip)
         {
            _loc7_ = counts;
            _loc8_ = Number(_loc7_.movieClips) + 1;
            _loc7_.movieClips = _loc8_;
            if(node.hasOwnProperty("isPlay") && node["isPlay"] === true)
            {
               _loc7_ = counts;
               _loc8_ = Number(_loc7_.playingClips) + 1;
               _loc7_.playingClips = _loc8_;
            }
            if(node.hasOwnProperty("mcCon") && node["mcCon"])
            {
               controllers[node["mcCon"]] = true;
            }
         }
         var container:DisplayObjectContainer = node as DisplayObjectContainer;
         if(container)
         {
            var i:int = 0;
            while(i < container.numChildren)
            {
               scan(container.getChildAt(i),controllers,counts);
               i++;
            }
         }
      }
   }
}

