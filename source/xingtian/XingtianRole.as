package {
 /** Shared native input/combo/movement contract for the four Ares armors. */
 public class XingtianRole extends NativeArmorRole {
  public function XingtianRole(){super();}
  override public function skillSuperArmor():Boolean {
   return !isDie && action.indexOf("canon_")==0;
  }
 }
}
