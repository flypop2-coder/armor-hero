package {
 import roleExt.Role;
 import _core.FrameControl;
 import flash.display.*;
 import flash.text.*;
 import flash.filters.ColorMatrixFilter;
 import flash.filters.GlowFilter;
 import flash.utils.getDefinitionByName;
 /** Native hero animation/hitboxes, assigned to the enemy team with an independent brain. */
 public class DarkArmor extends Role {
  public var armor:String;
  public var guardian:Boolean=false;
  public var attacks:int=0;
  public var skillCasts:int=0;
  public var autonomous:Boolean=true;
  public var waiting:Boolean=false;
  private var age:int=0;
  private var rest:int=32;
  private var skillWait:int=100;
  private var deathAge:int=0;
  private var sequence:int=0;
  private var plateLane:int=0;
  private var plate:Sprite;
  private var caption:TextField;
  private var lastHealth:int=-1;
  public static function monochrome():ColorMatrixFilter {
   return new ColorMatrixFilter([.2126,.7152,.0722,0,0,.2126,.7152,.0722,0,0,.2126,.7152,.0722,0,0,0,0,0,1,0]);
  }
  public function DarkArmor(kind:String="YL") {
   super();armor=kind;isHero=false;scale=1.2;vRate_x=1.1;vRate_y=1.2;preName=kind;
   class_RoleData=getDefinitionByName("roleData.Data_"+kind) as Class;
   class_ActionFunc=getDefinitionByName("roleExt."+kind+".ActionFunc") as Class;
  }
  override public function setVar(layer:MovieClip,x:Number,y:Number,id:String,direction:int):void {super.setVar(layer,x,y,armor,direction);}
  override public function setAI():void {AICon=null;}
  override public function init():void {
   super.init();mc.filters=[monochrome()];
   var meter:MovieClip=new MovieClip();meter.power=900;meter.maxPower=900;meter.powerPoint=9;stateBar=meter;setPower(900,900,meter);
   plate=new Sprite();plate.mouseEnabled=false;plate.mouseChildren=false;char_ld.addChild(plate);
   caption=new TextField();caption.defaultTextFormat=new TextFormat("Arial",10,0xFFFFFF,true,null,null,null,null,"center");caption.width=160;caption.height=19;caption.x=-80;caption.y=-22;caption.selectable=false;caption.filters=[new GlowFilter(0,1,3,3,6)];plate.addChild(caption);
  }
  public function tune(number:int,isGuardian:Boolean,seed:int):void {
   guardian=isGuardian;sequence=seed;plateLane=seed%4;rest=25+seed*9;skillWait=100+seed*18;
   showName=(armor=="YL"?"黑暗炎龙":"黑暗风鹰")+(guardian?" · 守关者":"");caption.text=showName;
   var life:Number=(guardian?1350:750)+Math.min(2200,number*(guardian?125:65));
   if(GameManager.playerNum==2)life*=1.45;
   life=Math.ceil(life);lifeCon.lifeMax=life;lifeCon.life=life;
   var strength:Number=1.15+Math.min(.7,number*.035);
   for(var key:String in roleData.actList){var move:Object=roleData.actList[key];move.damageRate=(move.damageRate?Number(move.damageRate):1)*strength;}
  }
  public function setWaiting(value:Boolean):void {
   waiting=value;autonomous=!value;moveCon.clearVar();actArr=[];actLinkArr=[];
   if(value)actCon.doAction("stand");
   caption.text=value?(armor=="YL"?"黑暗炎龙 · 待命":"黑暗风鹰 · 待命"):showName;
   DarkVisual.role(this);
  }
  public function detach():void {
   if(plate&&plate.parent)plate.parent.removeChild(plate);plate=null;
   if(mc&&mc.parent)mc.parent.removeChild(mc);if(parent)parent.removeChild(this);
  }
  private function nearest():* {
   var best:*;var dist:Number=1e9;
   for each(var r:* in oppArr)if(r&&r.stage&&!r.isDie&&r.lifeCon&&r.lifeCon.life>0){var d:Number=Math.abs(r.px-px)+Math.abs(r.py-py)*2;if(d<dist){dist=d;best=r;}}
   return best;
  }
  private function act(name:String):Boolean {
   if(!roleData.actList[name])return false;
   try{if(!(getDefinitionByName(armor+"_"+name) is Class))return false;}catch(e:Error){return false;}
   moveCon.clearVar();actArr=[];actLinkArr=[];DarkVisual.enter(this);
   try{actCon.doAction(name);}finally{DarkVisual.role(this);DarkVisual.leave();}return true;
  }
  override public function process(event:*):* {
   var held:Boolean=PageCfg.paused||FrameControl.inPause||FrameControl.fNum>0||f_frz>0;
   DarkVisual.enter(this);var result:*;
   try{result=super.process(event);}finally{DarkVisual.role(this);DarkVisual.leave();}
   if(!stage)return result;
   if(plate){plate.x=px;plate.y=py+pz-175-plateLane*23;var health:int=lifeCon?Math.ceil(lifeCon.life):-1;if(health!=lastHealth){lastHealth=health;var ratio:Number=lifeCon?Math.max(0,lifeCon.life/lifeCon.lifeMax):1;plate.graphics.clear();plate.graphics.lineStyle(1,0xBBBBBB);plate.graphics.beginFill(0x101014);plate.graphics.drawRect(-36,0,72,5);plate.graphics.endFill();plate.graphics.lineStyle();plate.graphics.beginFill(0xEEEEEE);plate.graphics.drawRect(-35,1,70*ratio,3);plate.graphics.endFill();}}
   if(held)return result;
   if(isDie){deathAge++;if(deathAge==1){AICon=null;moveCon.clearVar();actArr=[];actLinkArr=[];actCon.doAction("die");}if(deathAge>=65)remove();return result;}
   age++;if(rest>0)rest--;if(skillWait>0)skillWait--;
   if(!autonomous||inAir||state=="hurt"||state=="attack"||f_frz>0)return result;
   var target:* =nearest();if(!target)return result;
   var distance:Number=Math.abs(target.px-px);dir=target.px>=px?1:-1;
   if(rest>0){if(action=="walk_f")act("stand");return result;}
   if(distance<330&&distance>135&&skillWait==0){
    powerCon.power=900;
    if(act(armor=="YL"?"sk_biao":"sk_quan1")){attacks++;skillCasts++;skillWait=160;rest=35;return result;}
   }
   if(distance>100){if(action!="walk_f")actCon.doAction("walk_f");moveCon.doMoveX(dir*(armor=="FY"?3.8:3.1));return result;}
   var moves:Array=["sk_p1","sk_k1","sk_p3","sk_k4"];
   var chosen:String=moves[sequence++%moves.length];
   if(skillWait==0){chosen="sk_s1";powerCon.power=900;skillWait=192;skillCasts++;}
   if(act(chosen)){attacks++;rest=20+sequence%3*7;}
   return result;
  }
  override public function remove():* {
   if(plate&&plate.parent)plate.parent.removeChild(plate);plate=null;
   if(!parent||!mc||!mc.parent)return null;
   return super.remove();
  }
  public function snapshot():Object {return {name:name,armor:armor,dark:true,guardian:guardian,waiting:waiting,inEnemyRoster:GameMain.enemyArr.indexOf(this)>=0,hp:lifeCon?lifeCon.life:0,maxHp:lifeCon?lifeCon.lifeMax:0,dead:isDie,onStage:stage!=null,action:action,frame:act_mc?act_mc.currentFrame:0,x:px,y:py,attacks:attacks,skills:skillCasts,monochrome:mc&&mc.filters.length>0,actionMonochrome:act_mc&&act_mc.filters.length>0,isHero:isHero};}
 }
}
