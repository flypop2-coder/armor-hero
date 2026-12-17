package
{
   import _core._func.CheckTouch;
   import flash.utils.Dictionary;
   
   public class ArmorCollision
   {
      
      private static var previous:Dictionary = new Dictionary(true);
      
      private static var traveling:Dictionary = new Dictionary(true);
      
      public function ArmorCollision()
      {
         super();
      }
      
      public static function travel(r:*, value:Boolean) : void
      {
         if(value)
         {
            traveling[r] = true;
         }
         else
         {
            delete traveling[r];
         }
      }
      
      public static function isTraveling(r:*) : Boolean
      {
         return traveling[r] == true;
      }
      
      public static function radius(r:*) : Number
      {
         return (r.roleName == "shadow" ? 48 : (r.bodyWid_half >= 75 ? r.bodyWid_half * 0.7 : 22)) * r.scale;
      }
      
      private static function blocks(a:*, b:*) : Boolean
      {
         if(!a || !b || a === b || !a.stage || !b.stage || a.isDie || b.isDie || traveling[a] || traveling[b])
         {
            return false;
         }
         if(a.isHero && b.isHero && !Cfg.isCheckTouch_role)
         {
            return false;
         }
         return Math.abs(a.pz - b.pz) <= Cfg.offsetZ_block && Math.abs(a.py - b.py) < 40;
      }
      
      public static function limit(r:*, amount:Number) : Number
      {
         if(traveling[r] || r.isDie)
         {
            return amount;
         }
         var start:Number = Number(r.px);
         var target:Number = start + amount;
         for each(var other in GameMain.roleArr)
         {
            if(blocks(r,other))
            {
               var gap:Number = radius(r) + radius(other);
               var dx:Number = other.px - start;
               if(amount > 0 && dx >= 0)
               {
                  target = Math.min(target,Math.max(start,other.px - gap));
               }
               if(amount < 0 && dx <= 0)
               {
                  target = Math.max(target,Math.min(start,other.px + gap));
               }
            }
         }
         return target - start;
      }
      
      public static function callAll(roles:Array) : void
      {
         var ordinary:Array = [];
         var emperors:Array = [];
         for each(var r in roles)
         {
            if(r && r.stage)
            {
               if(r.roleName == "EM" && !r.isDie)
               {
                  emperors.push(r);
               }
               else
               {
                  ordinary.push(r);
               }
            }
         }
         CheckTouch.callAll(ordinary);
         for each(var emperor in emperors)
         {
            for each(r in roles)
            {
               if(blocks(emperor,r))
               {
                  var dx:Number = r.px - emperor.px;
                  var side:int = dx >= 0 ? 1 : -1;
                  var old:Object = previous[r];
                  var crossed:Boolean = false;
                  if(old && old.stage === r.stage)
                  {
                     var before:Number = old.x - emperor.px;
                     crossed = before * dx < 0 && Math.abs(r.px - old.x) < 180;
                     if(crossed)
                     {
                        side = before >= 0 ? 1 : -1;
                     }
                  }
                  var gap:Number = radius(emperor) + radius(r);
                  if(Math.abs(dx) < gap || crossed)
                  {
                     var x:Number = emperor.px + side * gap;
                     r.px = x;
                     r.setPos(x,r.py);
                  }
               }
            }
         }
         for each(r in roles)
         {
            if(r && r.stage)
            {
               previous[r] = {
                  "x":r.px,
                  "stage":r.stage
               };
            }
         }
      }
   }
}

