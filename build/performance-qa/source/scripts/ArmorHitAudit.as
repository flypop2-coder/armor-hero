package
{
   import _core._hitCheck.HitCheckControl;
   
   public class ArmorHitAudit extends HitCheckControl
   {
      
      public function ArmorHitAudit()
      {
         super();
      }
      
      public static function snapshot() : Object
      {
         var offstage:int = 0;
         for each(var area in areaArr)
         {
            if(!area || !area.stage)
            {
               offstage++;
            }
         }
         return {
            "checks":checkArr.length,
            "areas":areaArr.length,
            "offstage":offstage
         };
      }
   }
}

