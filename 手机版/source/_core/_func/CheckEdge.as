package _core._func {
 import flash.geom.Point;
 public class CheckEdge {
  public static var sceneView_mc:*;
  protected static var egdeRight:int=Cfg.wid+20;
  protected static var egdeLeft:int=-20;
  private static function position(r:*):Point {
   return Main.mainMc.globalToLocal(r.getPos_global());
  }
  protected static function checkEgde_view(r:*,amount:Number):Number {
   var p:Point=position(r);
   var right:Number=p.x+amount+r.bodyWid_half;
   var left:Number=p.x+amount-r.bodyWid_half;
   if(amount>0&&right>egdeRight)return Math.max(0,amount-(right-egdeRight));
   if(amount<0&&left<egdeLeft)return Math.min(0,amount-(left-egdeLeft));
   return amount;
  }
  public static function check(r:*,amount:Number):Number {
   var local:* =r.getPos_local();
   if(r.isHero){var limited:Number=checkEgde_view(r,amount);if(limited!=amount)return limited;}
   else {var p:Point=position(r);if(amount>0&&p.x+amount+r.bodyWid_half>egdeRight||amount<0&&p.x+amount-r.bodyWid_half<egdeLeft)return 0;}
   return Number(sceneView_mc.checkPoint(local.x,amount,r.bodyWid_half));
  }
 }
}
