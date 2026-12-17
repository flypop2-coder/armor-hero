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

