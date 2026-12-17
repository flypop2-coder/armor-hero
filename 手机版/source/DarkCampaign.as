package {
 import flash.utils.Dictionary;
 import flash.geom.Point;
 import flash.geom.Rectangle;
 import comp.AddEnemy;
 /** Campaign bosses join later stages; the final stage contains only ShadowBoss. */
 public class DarkCampaign {
  public static const MAX_LEVEL:int=24;
  public static const FINAL_SHADOW_COUNT:int=9;
  public static const FINAL_SHADOW_BATCH:int=2;
  private static var routes:Array=["blade1","blade2","blade3","blade4","blade5","blade6","blade7","blade8","blade9","blade10","blade11","blade12","blade13","blade21","blade22","blade14","blade15","blade16","campaign19","campaign20","campaign21","campaign22","campaign23","campaign24"];
  private static var routesReady:Boolean=false;
  private static var requestedStart:int=0;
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
  private static var arenaTotal:int=0;
  private static var arenaSpawned:int=0;
  private static var arenaNextSpawn:int=0;
  private static var queued:int=0;
  private static var waveCount:int=0;
  private static var added:int=0;
  private static var spawnAt:int=0;
  private static var history:Array=[];
  private static var births:Array=[];
  private static var placement:Object;
  private static var blockedSpawns:int=0;
  private static var watchman:DarkArmor;
  private static var guardianAnchor:Object;
  private static var spawnScene:*;
  private static var enemyBirths:Array=[];
  private static var shadows:Array=[];
  private static var shadowBirths:Array=[];
  private static var shadowTotal:int=0;
  private static var shadowSpawned:int=0;
  private static var shadowNextSpawn:int=0;
  public static function configure():void {
   configureRoutes();
   if(enabled&&requestedStart>0){
    GameManager.stageName=String(routes[requestedStart-1]);GameManager.stagePass=requestedStart-1;
    PageCfg.nextStage=GameManager.stageName;requestedStart=0;
   }
   DarkVisual.configure();
   GameMain.roleClassMap.darkYL=DarkYL;GameMain.roleClassMap.darkFY=DarkFY;
   Cfg.enemyData.darkYL={mc:"darkYL",life:1500,showName:"黑暗炎龙",startAction:"stand",inStage:true};
   Cfg.enemyData.darkFY={mc:"darkFY",life:1500,showName:"黑暗风鹰",startAction:"stand",inStage:true};
  }
  private static function configureRoutes():void {
   if(routesReady)return;
   var maps:Array=["blade10","blade12","blade13","blade21","blade22","blade16"];
   for(var i:int=18;i<MAX_LEVEL;i++){
    var original:Object=StageData.stageData[maps[i-18]]||Cfg.stageData[maps[i-18]];var copy:Object={};
    for(var key:String in original)copy[key]=original[key] is Array?original[key].concat():original[key];
    copy.showName="第 "+(i+1)+" 关";Cfg.stageData[routes[i]]=copy;
   }
   for(i=0;i<MAX_LEVEL;i++){
    var data:Object=StageData.stageData[routes[i]]||Cfg.stageData[routes[i]];data.toArea=i+1<MAX_LEVEL?routes[i+1]:"win";
    // A compact native arena has no ordinary waves or locked map sections.
    if(isArenaLevel(i+1)||i+1==MAX_LEVEL){data.stageClass="pkScene";data.startX=120;data.startAction="stand";data.showName="第 "+(i+1)+" 关 · "+(i+1==MAX_LEVEL?"黑魔兽终关":"黑暗对决");}
   }
   routesReady=true;
  }
  public static function isArenaLevel(level:int):Boolean {return level>0&&level<=MAX_LEVEL&&level%5==0;}
  public static function shadowCount(level:int=0):int {var n:int=level>0?level:number;return n==MAX_LEVEL?FINAL_SHADOW_COUNT:isArenaLevel(n)?0:n>10?2:n>5?1:0;}
  public static function finalShadowStage():Boolean {return enabled&&PageCfg.gameMode!="pk"&&routes.indexOf(GameManager.stageName)+1==MAX_LEVEL;}
  private static function arenaCount(level:int=0):int {return 3+int((level>0?level:number)/5)+(GameManager.playerNum==2?2:0);}
  private static function arenaCap():int {return GameManager.playerNum==2?5:4;}
  private static function arenaReserve():int {return Math.max(0,arenaTotal-arenaSpawned);}
  private static function liveDarkFighters():int {var count:int=0;for each(var d:DarkArmor in fighters)if(d.stage&&!d.isDie)count++;return count;}
  private static function arenaRemaining():int {return liveDarkFighters()+arenaReserve();}
  public static function elitePerWave(level:int=0):int {var n:int=level>0?level:number;return isArenaLevel(n)||n==MAX_LEVEL?0:2+int((n-1)/3)+(GameManager.playerNum==2?1:0);}
  public static function enemyLimit(level:int=0):int {var n:int=level>0?level:number;return n==MAX_LEVEL?FINAL_SHADOW_BATCH:isArenaLevel(n)?arenaCap()+shadowCount(n):12+int((n-1)/6);}
  private static function eliteKinds():Array {
   if(isArenaLevel(number)||number==MAX_LEVEL)return [];
   if(number>=19)return ["bull3","bull3","bull2","bull3","goblin7"];
   if(number>=13)return ["bull2","bull3","bull3","goblin7"];
   if(number>=3)return ["bull2","bull3","goblin7","cat"];
   return ["goblin7","bull2","cat"];
  }
  public static function levelInfo():Object {
   configureRoutes();var list:Array=[];
   for(var n:int=1;n<=MAX_LEVEL;n++)list.push({level:n,stage:routes[n-1],elites:elitePerWave(n),enemyLimit:enemyLimit(n),arena:isArenaLevel(n),arenaEnemies:isArenaLevel(n)?arenaCount(n):0,arenaOnField:isArenaLevel(n)?arenaCap():0,shadowEnemies:shadowCount(n),shadowOnly:n==MAX_LEVEL,shadowBatch:n==MAX_LEVEL?FINAL_SHADOW_BATCH:shadowCount(n)});
   return {current:enabled?number:0,total:MAX_LEVEL,available:PageCfg.gameMode!="pk",levels:list};
  }
  public static function reset(owner:*,active:Boolean=false,startLevel:int=1):void {
   configureRoutes();
   startLevel=Math.max(1,Math.min(MAX_LEVEL,startLevel));requestedStart=active?startLevel:0;
   discardWatchman();DarkVisual.reset();spawnScene=null;enemyBirths=[];guardianAnchor=null;
   arenaTotal=0;arenaSpawned=0;arenaNextSpawn=0;
   shadows=[];shadowBirths=[];shadowTotal=0;shadowSpawned=0;shadowNextSpawn=0;
   host=owner;enabled=active;scene=null;phase="idle";release=false;completed=startLevel-1;number=startLevel;pending=null;fighters=[];seen=new Dictionary(true);own=new Dictionary(true);projectiles=new Dictionary(true);queued=0;age=0;history=[];births=[];placement=null;blockedSpawns=0;
  }
  private static function notice(text:String):void {if(host)host.campaignNotice(text);history.push({level:number,phase:phase,text:text});if(history.length>80)history.shift();}
  public static function gate(next:String="",swf:String="",winning:Boolean=false):Boolean {
   if(release||!enabled||PageCfg.gameMode=="pk"||!GameMain.self||!GameMain.self.stage||!leader())return false;
   if(scene!==GameMain.self)enterScene();
   if(!pending)pending={next:next,swf:swf,winning:winning};
   if(phase=="normal")phase="finale-wait";
   return true;
  }
  private static function enterScene():void {
   discardWatchman();
   scene=GameMain.self;if(spawnScene!==scene){spawnScene=scene;enemyBirths=[];}
   number=routes.indexOf(GameManager.stageName)+1;if(number<1)number=Math.min(MAX_LEVEL,completed+1);completed=number-1;GameManager.stagePass=number-1;
   phase="normal";pending=null;fighters=[];seen=new Dictionary(true);own=new Dictionary(true);projectiles=new Dictionary(true);queued=0;age=0;waveCount=0;added=0;spawnAt=0;births=[];placement=null;guardianAnchor=null;blockedSpawns=0;
   arenaTotal=0;arenaSpawned=0;arenaNextSpawn=0;
   shadows=[];shadowBirths=[];shadowTotal=shadowCount();shadowSpawned=0;shadowNextSpawn=0;
   // The native transition constructs this label before incrementing stagePass.
   for(var i:int=0;i<scene.numChildren;i++){var child:* =scene.getChildAt(i);if(child is UILevelName)child.levelName="第 "+number+" 关"+(number==MAX_LEVEL?" · 黑魔兽终关":isArenaLevel(number)?" · 黑暗对决":"");}
   if(number==MAX_LEVEL){
    phase="shadow-final";pending={next:"win",swf:"",winning:true};clearOrdinary();deployShadows(FINAL_SHADOW_BATCH);
    notice("黑魔兽终关 · 每批 "+FINAL_SHADOW_BATCH+" 只");
   }else if(isArenaLevel(number)){
    phase="arena";pending={next:number<MAX_LEVEL?routes[number]:"win",swf:"",winning:number==MAX_LEVEL};
    arenaTotal=arenaCount();var initial:int=Math.min(arenaTotal,arenaCap());
    clearOrdinary();prepareFormation(initial);
    for(i=0;i<initial;i++)if(dark(i,false))arenaSpawned++;
    arenaNextSpawn=age+48;
    deployShadows(shadowTotal);
    for each(var r:* in GameMain.playerArr)if(r&&r.stage&&!r.isDie){r.lifeCon.life=Math.min(r.lifeCon.lifeMax,r.lifeCon.life+r.lifeCon.lifeMax*.3);if(r.powerCon)r.powerCon.power=Math.min(900,r.powerCon.power+200);}
    notice(shadowTotal>0?"黑暗对决 · 黑魔兽 "+shadowTotal+" 只":"第 "+number+" 关 · 黑暗对决");
   }else{createWatchman();deployShadows(shadowTotal);notice(shadowTotal>0?"第 "+number+" 关 · 黑魔兽 "+shadowTotal+" 只来袭":"第 "+number+" 关 · 精英怪兽来袭");}
  }
  private static function liveShadows():int {var count:int=0;for each(var b:ShadowBoss in shadows)if(b.stage&&!b.isDie)count++;return count;}
  private static function presentShadows():int {var count:int=0;for each(var b:ShadowBoss in shadows)if(b.stage)count++;return count;}
  private static function shadowReserve():int {return Math.max(0,shadowTotal-shadowSpawned);}
  private static function shadowRemaining():int {return liveShadows()+shadowReserve();}
  private static function deployShadows(count:int):void {
   var r:* =leader();if(!r)return;
   var playersRight:Number=r.px;for each(var hero:* in GameMain.playerArr)if(hero&&hero.stage&&!hero.isDie)playersRight=Math.max(playersRight,hero.px);
   for(var i:int=0;i<count&&shadowSpawned<shadowTotal;i++){
    var boss:ShadowBoss=GameMain.self.addEnemy("shadow",playersRight+355+i*225,r.py,-1) as ShadowBoss;
    if(!boss)break;
    // Separate the two giant silhouettes instead of letting both AIs stop
    // at the same distance. Standalone bosses keep their original range.
    boss.engageDistance=count>1?420+i*220:475;
    shadows.push(boss);seen[boss]=true;own[boss]=true;
    shadowBirths.push({name:boss.name,x:boss.px,y:boss.py,playersRight:playersRight,at:age,batch:int(shadowSpawned/FINAL_SHADOW_BATCH)+1});shadowSpawned++;
   }
   shadowNextSpawn=age+32;syncOpponents();
  }
  private static function living():int {var count:int=0;for each(var e:* in GameMain.enemyArr)if(e!==watchman&&e&&e.stage&&!e.isDie)count++;return count;}
  private static function waveEmpty():Boolean {
   var enemies:Array=GameMain.enemyArr;
   return enemies.length==0||enemies.length==1&&enemies[0]===watchman;
  }
  public static function waveClearedBy(removed:*):Boolean {
   // Keep the posted guardian in the real combat roster while the native map
   // advances its ordinary waves. Killing it early must not advance a wave twice.
   if(watchman&&(phase=="normal"||phase=="finale-wait"))return removed!==watchman&&waveEmpty();
   return GameMain.enemyArr.length==0;
  }
  private static function leader():* {for each(var r:* in GameMain.playerArr)if(r&&r.stage&&!r.isDie)return r;return null;}
  private static function presentFighters():int {var count:int=0;for each(var d:DarkArmor in fighters)if(d.stage)count++;return count;}
  private static function forget(array:Array,object:*):void {var index:int=array.indexOf(object);if(index>=0)array.splice(index,1);}
  private static function syncOpponents():void {
   for each(var r:* in GameMain.roleArr){
    if(!r.isHero)r.updateOppList(GameMain.playerArr);
    else if(!Cfg.isPKmode)r.updateOppList(GameMain.enemyArr);
    else {var foes:Array=[];for each(var other:* in GameMain.roleArr)if(other!==r)foes.push(other);r.updateOppList(foes);}
   }
  }
  private static function discardWatchman():void {
   if(!watchman)return;forget(GameMain.enemyArr,watchman);forget(GameMain.roleArr,watchman);watchman.detach();watchman=null;syncOpponents();
  }
  private static function locateExit():Object {
   var r:* =leader();var x:Number=GameMain.sceneView_mc.cameraLimitRect.right;var y:Number=r?r.py:370;var source:String="map-end";
   var door:* =GameMain.self.door;
   if(door&&door.stage&&r){var point:Point=r.char_ld.globalToLocal(door.localToGlobal(new Point(0,0)));return {x:point.x,y:point.y,source:"live-door"};}
   if(GameMain.bg_mc&&"dataArray" in GameMain.bg_mc)for each(var item:* in GameMain.bg_mc.dataArray){
    if(item&&item.type=="door"&&item.position){x=Number(item.position.x);y=Number(item.position.y);source="door-data";}
   }
   return {x:x,y:y,source:source};
  }
  public static function autoRoute():Object {
   var active:Boolean=enabled&&PageCfg.gameMode!="pk";
   var ready:Boolean=active&&scene===GameMain.self&&GameMain.sceneView_mc!=null&&leader()!=null;
   var level:int=routes.indexOf(GameManager.stageName)+1;
   var exit:Object=ready?locateExit():{x:0,y:370,source:"loading"};
   return {enabled:active,ready:ready,level:level>0?level:number,phase:ready?phase:"loading",x:exit.x,y:exit.y,door:exit.source=="live-door",arena:isArenaLevel(number),finalStage:number==MAX_LEVEL,queued:queued};
  }
  private static function autoExit():Object {
   var exit:Object=locateExit();
   // Arena maps have no door. Show the same native exit only after every
   // enemy and reserve is cleared, when automatic campaign play requests it.
   if(exit.source!="live-door"){
    var x:Number=Math.min(Number(exit.x),GameMain.sceneView_mc.cameraLimitRect.right-60);
    // Dark arenas occupy the current shared screen even when the reused
    // background is much wider. Keep their exit inside that actual arena.
    if(isArenaLevel(number))x=Math.min(x,leader().char_ld.globalToLocal(Main.mainMc.localToGlobal(new Point(Cfg.wid-75,0))).x);
    GameMain.self.addDoor(x,Number(exit.y));GameMain.self.door.active();exit=locateExit();
   }
   return exit;
  }
  private static function createWatchman():void {
   var r:* =leader();if(!r)return;guardianAnchor=locateExit();
   var x:Number=Number(guardianAnchor.x)-80;
   watchman=GameMain.self.addEnemy(number%2==0?"darkYL":"darkFY",x,Number(guardianAnchor.y),-1) as DarkArmor;
   watchman.tune(number,true,0);
   // addEnemy already registered this fighter for melee, projectiles and both
   // players. Only its off-screen patrol is idle; native combat runs immediately.
   watchman.autonomous=false;
   fighters=[watchman];births=[{name:watchman.name,armor:watchman.armor,x:x,y:watchman.py,guardian:true,preplaced:true,at:age}];
  }
  private static function updateWatchman():void {
   if(phase=="normal"&&queued==0&&shadowRemaining()==0&&waveEmpty()&&
      (scene.door&&scene.door.stage&&scene.door.inActive||scene.levelMgr&&scene.levelMgr.isEnd()))gate();
   if(!watchman||!watchman.stage||watchman.isDie||watchman.autonomous)return;
   var screen:Point=watchman.char_ld.localToGlobal(new Point(watchman.px,watchman.py));
   if(watchman.lifeCon.life<watchman.lifeCon.lifeMax||screen.x>=0&&screen.x<=watchman.stage.stageWidth){
    watchman.autonomous=true;
    return;
   }
   if(guardianAnchor.source!="live-door"&&scene.door&&scene.door.stage){
    var exit:Object=locateExit();
    guardianAnchor=exit;watchman.px=Number(exit.x)-80;watchman.py=Number(exit.y);watchman.setPos(watchman.px,watchman.py);
    if(births.length){births[0].x=watchman.px;births[0].y=watchman.py;}
   }
  }
  private static function activateWatchman():void {
   phase="guardian";clearOrdinary();
   if(!watchman||!watchman.stage||watchman.isDie)return;
   watchman.autonomous=true;
   var map:Rectangle=GameMain.sceneView_mc.cameraLimitRect;
   placement={exitX:guardianAnchor.x,hasDoor:guardianAnchor.source!="map-end",far:watchman.px,left:map.left+42,right:map.right-42,direction:1,count:1};
   notice("关末守卫 · 黑暗"+(number%2==0?"炎龙":"风鹰"));
  }
  public static function enemySpawnX(id:String,requested:Number):Number {
   if(id=="darkYL"||id=="darkFY"||onlyDark()||!GameMain.sceneView_mc)return requested;
   var rightmost:Number=-1e9;var r:*;
   for each(var hero:* in GameMain.playerArr)if(hero&&!hero.isDie){rightmost=Math.max(rightmost,Number(hero.px));r=hero;}
   if(!r)return requested;
   if(spawnScene!==GameMain.self){spawnScene=GameMain.self;enemyBirths=[];}
   var resolved:String=id=="cat3"?"cat":id;
   if(!Cfg.enemyData[resolved]&&StageData.stageData[GameManager.stageName]&&StageData.stageData[GameManager.stageName].enemy)resolved=StageData.stageData[GameManager.stageName].enemy[int(id)-1];
   // Native addEnemy otherwise sends any actor in the left screen half back
   // off the LEFT edge, even after its requested coordinate has been fixed.
   if(Cfg.enemyData[resolved])Cfg.enemyData[resolved].inStage=true;
   var edge:Number=r.char_ld.globalToLocal(Main.mainMc.localToGlobal(new Point(Cfg.wid+55,0))).x;
   var x:Number=Math.max(requested,rightmost+170,edge)+enemyBirths.length%3*42;
   var end:Number=GameMain.sceneView_mc.cameraLimitRect.right-48;
   if(id=="shadow"&&enabled)x=Math.max(requested,rightmost+170);
   if(end>rightmost+150)x=Math.max(rightmost+150,Math.min(x,end));
   enemyBirths.push({id:resolved,x:x,playersRight:rightmost,requested:requested,stage:GameManager.stageName});if(enemyBirths.length>100)enemyBirths.shift();
   return x;
  }
  public static function enemySpawnDirection(id:String,direction:int):int {return id=="darkYL"||id=="darkFY"?direction:-1;}
  public static function onlyDark():Boolean {
   if(!enabled||PageCfg.gameMode=="pk")return false;
   // Reject monsters during native scene construction, before enterScene runs.
   if(finalShadowStage()||isArenaLevel(routes.indexOf(GameManager.stageName)+1))return true;
   return scene===GameMain.self&&(phase=="guardian"||phase=="arena"||phase=="clear");
  }
  public static function allowsEnemy(id:String):Boolean {
   if(!enabled||PageCfg.gameMode=="pk")return true;
   if(finalShadowStage())return id=="shadow";
   if(!onlyDark())return true;
   if(id=="darkYL"||id=="darkFY")return true;
   return false;
  }
  public static function blockEnemy(id:String):Boolean {
   if(allowsEnemy(id))return false;
   blockedSpawns++;return true;
  }
  private static function clearOrdinary():void {
   for each(var e:* in GameMain.enemyArr.concat())if(e&&e.stage&&!allowsEnemy(e is DarkArmor?(e.armor=="YL"?"darkYL":"darkFY"):e.roleName))e.remove();
   // A cleared monster's projectile must not survive into the armor-only duel.
   if(GameMain.skObj_ld)for(var i:int=GameMain.skObj_ld.numChildren-1;i>=0;i--){
    var shot:* =GameMain.skObj_ld.getChildAt(i);
    if("roleCon" in shot&&shot.roleCon&&!shot.roleCon.isHero&&!allowsEnemy(shot.roleCon is DarkArmor?(shot.roleCon.armor=="YL"?"darkYL":"darkFY"):shot.roleCon.roleName)){
     if("remove" in shot&&shot.remove is Function)shot.remove();else if(shot.parent)shot.parent.removeChild(shot);
    }
   }
  }
  private static function clamp(value:Number,low:Number,high:Number):Number {return Math.max(low,Math.min(high,value));}
  private static function prepareFormation(total:int):void {
   var r:* =leader();if(!r)return;
   var map:Rectangle=GameMain.sceneView_mc.cameraLimitRect;
   var mapLeft:Number=map.left+42;var mapRight:Number=map.right-42;
   var left:Number=Math.max(map.left+42,r.char_ld.globalToLocal(Main.mainMc.localToGlobal(new Point(0,0))).x+42);
   var right:Number=Math.min(map.right-42,r.char_ld.globalToLocal(Main.mainMc.localToGlobal(new Point(Cfg.wid,0))).x-42);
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
   return GameMain.self.addEnemy(id,r.px+210+seed%3*70,r.py,-1);
  }
  private static function dark(seed:int,guardian:Boolean,reinforcement:Boolean=false):Boolean {
   var r:* =leader();if(!r||!placement)return false;
   var x:Number=Number(placement.far)-int(placement.direction)*seed*Number(placement.spacing);
   var playersRight:Number=r.px;
   for each(var hero:* in GameMain.playerArr)if(hero&&hero.stage&&!hero.isDie)playersRight=Math.max(playersRight,hero.px);
   // Later arrivals enter from the right edge, leaving existing actors in place.
   if(reinforcement)x=Math.max(Number(placement.far),playersRight+170,r.char_ld.globalToLocal(Main.mainMc.localToGlobal(new Point(Cfg.wid+55,0))).x);
   var d:DarkArmor=GameMain.self.addEnemy((seed+number)%2==0?"darkYL":"darkFY",x,r.py,-int(placement.direction)) as DarkArmor;
   if(!d)return false;d.tune(number,guardian,seed);fighters.push(d);own[d]=true;seen[d]=true;
   births.push({name:d.name,armor:d.armor,x:x,y:r.py,guardian:guardian,reinforcement:reinforcement,playersRight:playersRight,at:age});return true;
  }
  private static function buff(e:*):void {
   var scale:Number=1.45+Math.min(1.1,number*.055);
   var ratio:Number=e.lifeCon.life/Math.max(1,e.lifeCon.lifeMax);e.lifeCon.lifeMax=Math.ceil(e.lifeCon.lifeMax*scale);e.lifeCon.life=e.lifeCon.lifeMax*ratio;
   var damage:Number=1.18+Math.min(.5,number*.025);
   for(var key:String in e.roleData.actList){var m:Object=e.roleData.actList[key];m.damageRate=(m.damageRate?Number(m.damageRate):1)*damage;}
  }
  private static function advance():void {
   var route:Object=pending;if(!route)return;
   phase="transition";completed=number;pending=null;release=true;
   try {if(number>=MAX_LEVEL)GameManager.gameWin2();else GameManager.changeStage(String(routes[number]),route.swf);} finally {release=false;}
  }
  public static function update(playing:Boolean,paused:Boolean,training:Boolean):void {
   if(!enabled||PageCfg.gameMode=="pk")return;
   if(!playing)return;
   if(scene!==GameMain.self)enterScene();
   if(onlyDark())clearOrdinary();
   if(paused){DarkVisual.update();return;}age++;
   updateWatchman();
   if(phase=="arena"&&arenaReserve()>0&&age>=arenaNextSpawn&&liveDarkFighters()<arenaCap()){
    if(dark(arenaSpawned,false,true)){arenaSpawned++;arenaNextSpawn=age+32;}
   }
   if(phase=="shadow-final"&&shadowReserve()>0&&presentShadows()==0&&age>=shadowNextSpawn)deployShadows(FINAL_SHADOW_BATCH);
   else if(phase!="shadow-final"&&shadowReserve()>0&&age>=shadowNextSpawn)deployShadows(shadowReserve());
   if(phase=="normal"&&!training){
    var fresh:int=0;
    for each(var e:* in GameMain.enemyArr.concat())if(e&&e.stage&&!e.isDie&&!seen[e]){seen[e]=true;if(!(e is DarkArmor)&&!(e is ShadowBoss)&&!own[e]&&e.lifeCon){buff(e);fresh++;}}
    if(fresh){if(age>=spawnAt){waveCount++;queued+=elitePerWave();spawnAt=age+48;}}
   }
   // All scheduled reinforcements still count, even if the guardian was defeated early.
   if((phase=="normal"&&!training||phase=="finale-wait")&&queued>0&&age%8==0&&living()<enemyLimit()){
     var kinds:Array=eliteKinds();
     var elite:* =spawn(kinds[(added+number)%kinds.length],added);
     if(elite){own[elite]=true;seen[elite]=true;buff(elite);added++;}queued--;
   }
   if(phase=="finale-wait"&&waveEmpty()&&queued==0&&shadowRemaining()==0)activateWatchman();
   else if(phase=="guardian"&&presentFighters()==0){phase="clear";wait=32;notice("守关者已击败 · 前往下一关");}
   else if(phase=="arena"&&arenaReserve()==0&&presentFighters()==0&&shadowRemaining()==0&&presentShadows()==0&&living()==0){phase="clear";wait=48;notice("第 "+number+" 关黑暗对决胜利 · 前往下一关");}
   else if(phase=="shadow-final"&&shadowRemaining()==0&&presentShadows()==0&&living()==0){phase="clear";wait=48;notice("黑魔兽全灭 · 挑战完成");}
   else if(phase=="clear"&&--wait<=0){
    if(number<MAX_LEVEL&&host&&host.autoCampaignActive()){
     var exit:Object=autoExit();if(host.autoCampaignAtExit(Number(exit.x)))advance();
    }else advance();
   }
   if(onlyDark())clearOrdinary();
   DarkVisual.update();
  }
  public static function status():String {
   if(!enabled||phase=="idle")return "";
   if(number==MAX_LEVEL)return "第 24 / 24 关 · 黑魔兽终关 · 剩余 "+shadowRemaining()+" / "+shadowTotal+(shadowReserve()>0?" · 待登场 "+shadowReserve():"");
   if(isArenaLevel(number))return "第 "+number+" / "+MAX_LEVEL+" 关 · 黑暗铠甲 "+arenaRemaining()+" / "+arenaTotal+(shadowTotal>0?" · 黑魔兽 "+shadowRemaining()+" / "+shadowTotal:arenaReserve()>0?" · 待登场 "+arenaReserve():"");
   if(phase=="guardian"||phase=="finale-wait")return "第 "+number+" 关 · 黑暗铠甲守关";
   return "第 "+number+" / "+MAX_LEVEL+" 关 · 精英增援 "+added+(shadowTotal>0?" · 黑魔兽 "+shadowRemaining()+" / "+shadowTotal:"")+(watchman&&watchman.isDie?" · 守卫已击败":" · 出口守卫");
  }
  public static function snapshot():Object {
   var list:Array=[];for each(var d:DarkArmor in fighters)list.push(d.snapshot());
   var bosses:Array=[];for each(var b:ShadowBoss in shadows){var row:Object=b.snapshot();row.instanceName=b.name;row.onStage=b.stage!=null;bosses.push(row);}
   return {navigation:autoRoute(),enabled:enabled,mode:PageCfg.gameMode,nativePK:Cfg.isPKmode,scenePresent:GameMain.self&&GameMain.self.stage!=null,level:number,arenaLevel:isArenaLevel(number),arenaTotal:arenaTotal,arenaSpawned:arenaSpawned,arenaReserve:arenaReserve(),arenaRemaining:isArenaLevel(number)?arenaRemaining():0,arenaCap:arenaCap(),shadowOnly:number==MAX_LEVEL,shadowTotal:shadowTotal,shadowSpawned:shadowSpawned,shadowReserve:shadowReserve(),shadowRemaining:shadowRemaining(),shadowOnField:liveShadows(),shadowBatch:FINAL_SHADOW_BATCH,shadowBirths:shadowBirths.concat(),shadows:bosses,maxLevel:MAX_LEVEL,elitePerWave:elitePerWave(),enemyLimit:enemyLimit(),eliteKinds:eliteKinds(),completed:completed,phase:phase,onlyDark:onlyDark(),blockedSpawns:blockedSpawns,placement:placement,guardianAnchor:guardianAnchor,enemyBirths:enemyBirths.concat(),births:births.concat(),elitesAdded:added,queued:queued,waves:waveCount,pending:pending,fighters:list,visuals:DarkVisual.snapshot(),history:history.concat()};
  }
  // QA hooks are registered only with armorTest=1. They preserve the actual gate/death path.
  public static function testEnd():Object {for each(var e:* in GameMain.enemyArr.concat())if(e&&e.stage&&e!==watchman)e.remove();queued=0;gate();return snapshot();}
  public static function testKillWave(preserveShadows:Boolean=false):Object {for each(var e:* in GameMain.enemyArr.concat())if(e&&e.stage&&!e.isDie&&!(e is DarkArmor)&&(!preserveShadows||!(e is ShadowBoss))){e.f_frz=-1;e.lifeCon.setLife(-Math.ceil(e.lifeCon.life));}return snapshot();}
  public static function testDefeatShadows(limit:int=0):Object {var count:int=0;for each(var b:ShadowBoss in shadows)if(b.stage&&!b.isDie&&(limit<=0||count<limit)){b.f_frz=-1;b.lifeCon.setLife(-Math.ceil(b.lifeCon.life));count++;}return snapshot();}
  public static function testDefeat():Object {for each(var d:DarkArmor in fighters)if(d.stage&&!d.isDie){d.f_frz=-1;d.lifeCon.setLife(-Math.ceil(d.lifeCon.life));}return snapshot();}
  public static function testLevel(value:int):Object {completed=Math.max(0,Math.min(MAX_LEVEL,value)-1);number=completed+1;if(watchman&&watchman.stage&&!watchman.isDie&&!watchman.autonomous){discardWatchman();createWatchman();}return snapshot();}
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
  public static function testDarkAction(action:String):Object {
   var d:DarkArmor=fighters.length?fighters[0]:null;if(!d)return snapshot();
   d.autonomous=false;d.moveCon.clearVar();d.actArr=[];d.actLinkArr=[];d.f_frz=-1;d.powerCon.power=900;DarkVisual.enter(d);
   try{d.actCon.doAction(action);}finally{DarkVisual.role(d);DarkVisual.leave();}return snapshot();
  }
  public static function testTrail(dark:Boolean=true):Object {
   var r:* =dark?(fighters.length?fighters[0]:null):GameMain.role1;
   if(r&&r.mc)shadows.Shadows.addShadows(r.mc,18,2,12,true,3,1);return snapshot();
  }
  public static function testRoutes():Array {var rows:Array=[];var key:String="blade1";var visited:Object={};while(!visited[key]&&rows.length<100){visited[key]=true;var d:Object=StageData.stageData[key]||Cfg.stageData[key];if(!d)break;rows.push({name:key,next:d.toArea,stage:d.stageClass});key=d.toArea;}return rows;}
 }
}
