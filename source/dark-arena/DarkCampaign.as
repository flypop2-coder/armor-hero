package {
 import flash.utils.Dictionary;
 import flash.geom.Point;
 import flash.geom.Rectangle;
 import comp.AddEnemy;
 /** Guards the existing transition until the finale and optional fifth-level battle finish. */
 public class DarkCampaign {
  private static var scene:*;
  private static var host:*;
  private static var enabled:Boolean=false;
  private static var release:Boolean=false;
  private static var phase:String="idle";
  private static var completed:int=0;
  private static var number:int=1;
  private static var age:int=0;
  private static var wait:int=0;
  private static var pending:Object;
  private static var seen:Dictionary=new Dictionary(true);
  private static var own:Dictionary=new Dictionary(true);
  private static var projectiles:Dictionary=new Dictionary(true);
  private static var fighters:Array=[];
  private static var queued:int=0;
  private static var waveCount:int=0;
  private static var added:int=0;
  private static var spawnAt:int=0;
  private static var history:Array=[];
  private static var births:Array=[];
  private static var placement:Object;
  private static var blockedSpawns:int=0;
  public static function configure():void {
   GameMain.roleClassMap.darkYL=DarkYL;GameMain.roleClassMap.darkFY=DarkFY;
   Cfg.enemyData.darkYL={mc:"darkYL",life:1500,showName:"黑暗炎龙",startAction:"stand",inStage:true};
   Cfg.enemyData.darkFY={mc:"darkFY",life:1500,showName:"黑暗风鹰",startAction:"stand",inStage:true};
  }
  public static function reset(owner:*,active:Boolean=false):void {
   host=owner;enabled=active;scene=null;phase="idle";release=false;completed=0;number=1;pending=null;fighters=[];seen=new Dictionary(true);own=new Dictionary(true);projectiles=new Dictionary(true);queued=0;age=0;history=[];births=[];placement=null;blockedSpawns=0;
  }
  private static function notice(text:String):void {if(host)host.campaignNotice(text);history.push({level:number,phase:phase,text:text});if(history.length>80)history.shift();}
  public static function gate(next:String="",swf:String="",winning:Boolean=false):Boolean {
   if(release||!enabled||PageCfg.gameMode=="pk"||!GameMain.self||!GameMain.self.stage||!leader())return false;
   if(scene!==GameMain.self)enterScene();
   if(!pending)pending={next:next,swf:swf,winning:winning};
   if(phase=="normal"){queued=0;phase="finale-wait";wait=20;}
   return true;
  }
  private static function enterScene():void {
   scene=GameMain.self;number=completed+1;phase="normal";pending=null;fighters=[];seen=new Dictionary(true);own=new Dictionary(true);projectiles=new Dictionary(true);queued=0;age=0;waveCount=0;added=0;spawnAt=0;births=[];placement=null;blockedSpawns=0;
   // The native transition constructs this label before incrementing stagePass.
   for(var i:int=0;i<scene.numChildren;i++){var child:* =scene.getChildAt(i);if(child is UILevelName)child.levelName="第 "+number+" 关";}
   notice("第 "+number+" 关 · 精英怪兽来袭");
  }
  private static function living():int {var count:int=0;for each(var e:* in GameMain.enemyArr)if(e&&e.stage&&!e.isDie)count++;return count;}
  private static function leader():* {for each(var r:* in GameMain.playerArr)if(r&&r.stage&&!r.isDie)return r;return null;}
  private static function presentFighters():int {var count:int=0;for each(var d:DarkArmor in fighters)if(d.stage)count++;return count;}
  public static function onlyDark():Boolean {
   return enabled&&PageCfg.gameMode!="pk"&&scene===GameMain.self&&(phase=="guardian"||phase=="arena-intro"||phase=="arena"||phase=="clear");
  }
  public static function blockEnemy(id:String):Boolean {
   if(!onlyDark()||id=="darkYL"||id=="darkFY")return false;
   blockedSpawns++;return true;
  }
  private static function clearOrdinary():void {
   for each(var e:* in GameMain.enemyArr.concat())if(e&&e.stage&&!(e is DarkArmor))e.remove();
   // A cleared monster's projectile must not survive into the armor-only duel.
   if(GameMain.skObj_ld)for(var i:int=GameMain.skObj_ld.numChildren-1;i>=0;i--){
    var shot:* =GameMain.skObj_ld.getChildAt(i);
    if("roleCon" in shot&&shot.roleCon&&!shot.roleCon.isHero&&!(shot.roleCon is DarkArmor)){
     if("remove" in shot&&shot.remove is Function)shot.remove();else if(shot.parent)shot.parent.removeChild(shot);
    }
   }
  }
  private static function clamp(value:Number,low:Number,high:Number):Number {return Math.max(low,Math.min(high,value));}
  private static function prepareFormation(total:int):void {
   var r:* =leader();if(!r)return;
   var map:Rectangle=GameMain.sceneView_mc.cameraLimitRect;
   var mapLeft:Number=map.left+42;var mapRight:Number=map.right-42;
   var left:Number=Math.max(map.left+42,r.char_ld.globalToLocal(new Point(0,0)).x+42);
   var right:Number=Math.min(map.right-42,r.char_ld.globalToLocal(new Point(Cfg.wid,0)).x-42);
   if(right<=left){left=map.left+42;right=map.right-42;}
   var door:* =GameMain.self.door;var hasDoor:Boolean=door&&door.stage;
   var exitX:Number=hasDoor?r.char_ld.globalToLocal(door.localToGlobal(new Point(0,0))).x:map.right;
   var direction:int=exitX<(left+right)*.5?-1:1;
   var spacing:Number=Math.min(82,Math.max(48,(right-left-180)/Math.max(1,total)));
   var rowLeft:Number=hasDoor?mapLeft:left;var rowRight:Number=hasDoor?mapRight:right;
   var far:Number=clamp(exitX-direction*80,rowLeft+(direction==1?(total-1)*spacing:0),rowRight-(direction==-1?(total-1)*spacing:0));
   var near:Number=far-direction*(total-1)*spacing;
   // If the player has already touched the door, leave an approach lane for
   // the new battle instead of placing the opponents on top of that player.
   var playerIndex:int=0;
   for each(var hero:* in GameMain.playerArr)if(hero&&hero.stage&&!hero.isDie){
    var start:Number=clamp(near-direction*(185+playerIndex*70),mapLeft,mapRight);
    if(direction*(hero.px-start)>0){hero.moveCon.clearVar();hero.px=start;hero.setPos(start,hero.py);hero.setDir(direction);}
    playerIndex++;
   }
   placement={left:left,right:right,mapLeft:mapLeft,mapRight:mapRight,exitX:exitX,hasDoor:hasDoor,direction:direction,far:far,spacing:spacing,count:total};births=[];
  }
  private static function spawn(id:String,seed:int):* {
   var r:* =leader();if(!r)return null;
   var direction:int=seed%2==0?1:-1;
   var distance:Number=direction*(170+seed%3*70);var legal:Number=ArmorArena.check(r,distance);
   if(Math.abs(legal)<110)legal=ArmorArena.check(r,-distance);
   return GameMain.self.addEnemy(id,r.px+legal,r.py,legal>=0?-1:1);
  }
  private static function dark(seed:int,guardian:Boolean):void {
   var r:* =leader();if(!r||!placement)return;
   var x:Number=Number(placement.far)-int(placement.direction)*seed*Number(placement.spacing);
   var d:DarkArmor=GameMain.self.addEnemy((seed+number)%2==0?"darkYL":"darkFY",x,r.py,-int(placement.direction)) as DarkArmor;
   if(!d)return;d.tune(number,guardian,seed);fighters.push(d);own[d]=true;seen[d]=true;
   births.push({name:d.name,armor:d.armor,x:x,y:r.py,guardian:guardian});
  }
  private static function buff(e:*):void {
   var scale:Number=1.45+Math.min(1.1,number*.055);
   var ratio:Number=e.lifeCon.life/Math.max(1,e.lifeCon.lifeMax);e.lifeCon.lifeMax=Math.ceil(e.lifeCon.lifeMax*scale);e.lifeCon.life=e.lifeCon.lifeMax*ratio;
   var damage:Number=1.18+Math.min(.5,number*.025);
   for(var key:String in e.roleData.actList){var m:Object=e.roleData.actList[key];m.damageRate=(m.damageRate?Number(m.damageRate):1)*damage;}
  }
  private static function advance():void {
   var route:Object=pending;if(!route)return;
   phase="transition";completed++;pending=null;release=true;
   try {if(route.winning)GameManager.gameWin2();else GameManager.changeStage(route.next,route.swf);} finally {release=false;}
  }
  public static function update(playing:Boolean,paused:Boolean,training:Boolean):void {
   if(!enabled||PageCfg.gameMode=="pk")return;
   if(!playing)return;
   if(scene!==GameMain.self)enterScene();
   if(onlyDark())clearOrdinary();
   if(paused)return;age++;
   if(phase=="normal"&&!training){
    var fresh:int=0;
    for each(var e:* in GameMain.enemyArr.concat())if(e&&e.stage&&!e.isDie&&!seen[e]){seen[e]=true;if(!(e is DarkArmor)&&!own[e]&&e.lifeCon){buff(e);fresh++;}}
    if(fresh){if(age>=spawnAt){waveCount++;queued=Math.min(5,queued+2+int(number/5)+(GameManager.playerNum==2?1:0));spawnAt=age+48;}}
    if(queued>0&&age%8==0&&living()<12){
     var kinds:Array=number>=3?["bull2","bull3","goblin7","cat"]:["goblin7","bull2","cat"];
     var elite:* =spawn(kinds[(added+number)%kinds.length],added);
     if(elite){own[elite]=true;seen[elite]=true;buff(elite);added++;}queued--;
    }
   }
   if(phase=="finale-wait"&&living()==0){if(--wait<=0){phase="guardian";clearOrdinary();prepareFormation(1);dark(0,true);notice("关末守卫 · 黑暗"+(number%2==0?"炎龙":"风鹰"));}}
   else if(phase=="guardian"&&presentFighters()==0){
    if(number%5==0){phase="arena-intro";wait=64;queued=0;clearOrdinary();prepareFormation(GameManager.playerNum==2?3:2);notice("第 "+number+" 关完成 · 黑暗对决！");for each(var r:* in GameMain.playerArr)if(r&&r.stage&&!r.isDie){r.lifeCon.life=Math.min(r.lifeCon.lifeMax,r.lifeCon.life+r.lifeCon.lifeMax*.3);if(r.powerCon)r.powerCon.power=Math.min(900,r.powerCon.power+200);}}
    else {phase="clear";wait=32;notice("守关者已击败 · 前往下一关");}
   } else if(phase=="arena-intro"&&--wait<=0){
    phase="arena";fighters=[];
    var total:int=GameManager.playerNum==2?3:2;clearOrdinary();prepareFormation(total);
    for(var i:int=0;i<total;i++)dark(i,false);
    notice("黑暗铠甲专场 · 击败全部对手");
   } else if(phase=="arena"&&presentFighters()==0){phase="clear";wait=48;notice("黑暗对决胜利 · 前往下一关");}
   else if(phase=="clear"&&--wait<=0)advance();
   if(onlyDark())clearOrdinary();
   if(GameMain.skObj_ld)for(i=0;i<GameMain.skObj_ld.numChildren;i++){
    var shot:* =GameMain.skObj_ld.getChildAt(i);if(!projectiles[shot]&&"roleCon" in shot&&shot.roleCon is DarkArmor){shot.filters=[DarkArmor.monochrome()];projectiles[shot]=true;}
   }
  }
  public static function status():String {
   if(!enabled||phase=="idle")return "";
   if(phase=="arena"||phase=="arena-intro")return "第 "+number+" 关后 · 黑暗对决 · 剩余 "+living()+" 名";
   if(phase=="guardian"||phase=="finale-wait")return "第 "+number+" 关 · 黑暗铠甲守关";
   return "第 "+number+" 关 · 精英增援 "+added+" · 每五关黑暗对决";
  }
  public static function snapshot():Object {
   var list:Array=[];for each(var d:DarkArmor in fighters)list.push(d.snapshot());
   return {enabled:enabled,mode:PageCfg.gameMode,nativePK:Cfg.isPKmode,scenePresent:GameMain.self&&GameMain.self.stage!=null,level:number,completed:completed,phase:phase,onlyDark:onlyDark(),blockedSpawns:blockedSpawns,placement:placement,births:births.concat(),elitesAdded:added,queued:queued,waves:waveCount,pending:pending,fighters:list,history:history.concat()};
  }
  // QA hooks are registered only with armorTest=1. They preserve the actual gate/death path.
  public static function testEnd():Object {for each(var e:* in GameMain.enemyArr.concat())if(e&&e.stage)e.remove();queued=0;gate();return snapshot();}
  public static function testDefeat():Object {for each(var d:DarkArmor in fighters)if(d.stage&&!d.isDie){d.f_frz=-1;d.lifeCon.setLife(-Math.ceil(d.lifeCon.life));}return snapshot();}
  public static function testLevel(value:int):Object {completed=Math.max(0,value-1);number=completed+1;return snapshot();}
  public static function testExit(x:Number=560):Object {
   var r:* =leader();if(!r)return snapshot();
   if(GameMain.self.door&&GameMain.self.door.parent)GameMain.self.door.parent.removeChild(GameMain.self.door);
   GameMain.self.addDoor(x,r.py);r.moveCon.clearVar();r.px=x;r.setPos(x,r.py);return snapshot();
  }
  public static function testSpawn(id:String="bull2",component:Boolean=false):Object {
   var r:* =leader();if(!r)return {created:false};var before:int=GameMain.enemyArr.length;var e:*;
   if(component){var maker:AddEnemy=new AddEnemy();maker.enemy=id;maker.life=2000;GameMain.char_ld.addChild(maker);e=maker.doAdd();if(maker.parent)maker.parent.removeChild(maker);}
   else e=GameMain.self.addEnemy(id,r.px+100,r.py,-1);
   return {created:e!=null,before:before,after:GameMain.enemyArr.length,blockedSpawns:blockedSpawns};
  }
  public static function testRoutes():Array {var rows:Array=[];var key:String="blade1";var visited:Object={};while(!visited[key]&&rows.length<100){visited[key]=true;var d:Object=StageData.stageData[key]||Cfg.stageData[key];if(!d)break;rows.push({name:key,next:d.toArea,stage:d.stageClass});key=d.toArea;}return rows;}
 }
}
