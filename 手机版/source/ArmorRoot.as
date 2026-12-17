package {
 import flash.display.*;
 import _fw.ui.menu.PageControl;
 import flash.net.SharedObject;
 import _core._func.CheckEdge;
 import flash.events.*;
 import flash.external.ExternalInterface;
 import flash.text.*;
 import flash.utils.*;
 import flash.geom.ColorTransform;
 import flash.geom.Rectangle;
 import flash.filters.GlowFilter;
 import flash.filters.ColorMatrixFilter;
 import _item.ItemControl;
 import _core.FrameControl;
 import common.MessageBox;
 import roleExt.DT.Role_DT;
 import roleExt.HX.Role_HX;
 import roleExt.XA.Role_XA;
 import roleExt.EM.Role_EM;
 /** Additive extension: retains original level, enemy and combat bytecode. */
 public class ArmorRoot extends Main {
  public static var ids:Array=["YL","FY","DT","HX","XA","EM","XT","FYA","JG","XL"];
  public static var names:Array=["炎龙侠","风鹰侠","地虎侠","黑犀侠","雪獒侠","帝皇侠","刑天铠甲","飞影铠甲","金刚铠甲","修罗铠甲"];
  public static var skills:Array=[["原版技能 1","原版技能 2","原版技能 3"],["原版技能 1","原版技能 2","原版技能 3"],["裂地刀","裂地劈","裂地掌","裂地气刃"],["流星枪","狂瀑扎","狂瀑顶","狂瀑水弹"],["震雷斧","震雷削","震雷拳","震雷光刃"],["极光剑","禅定印","五门必杀","极光剑气","法天象地","五圣必杀"]];
  public static var available:Array=[true,true,true,true,true,true,true,true,true,true];
  public static var hp:Array=[1000,1300,680,860,760,2400,1000,820,1400,2000];
  public static var descriptions:Array=["火之铠甲 · 原版动作与连续技","木之铠甲 · 原版动作与连续技","土之铠甲 · 攻守均衡，灵活进击","水之铠甲 · 重甲减伤 10%，稳守突刺","金之铠甲 · 重击更强，震雷斧破敌","光之铠甲 · 禅定印时停与五门必杀"];
  private var records:Dictionary=new Dictionary(true);
  private var frozen:Dictionary=new Dictionary(true);
  private var effects:Array=[];
  private var xingtianEffects:Array=[];
  private var xingtianLog:Array=[];
  private var selectorCards:Array=[];
  private var pulses:Array=[];
  private var smallShots:Array=[];
  private var smallLog:Array=[];
  private var pulseHits:Dictionary=new Dictionary(true);
  private var pulseLog:Array=[];
  private var sequenceLog:Array=[];
  private var held:Object={};
  private var humanHeld:Object={};
  private var inputActors:Dictionary=new Dictionary(true);
  private var autoDispatch:Boolean=false;
  private var autoCombat:ArmorAutoCombat;
  private var pauseDialog:MessageBox;
  private var pauseButton:*;
  private var pauseSource:String="";
  private var pauseRevision:int=0;
  private var observedPause:Boolean=false;
  private var pauseButtonValue:Boolean=false;
  private var pauseHotkeys:Object={};
  private var pausePointerDown:Boolean=false;
  private var pausePointerReleased:int=-1000;
  private var pausePointerTrace:Array=[];
  private var pauseHit:Sprite=new Sprite();
  private var pauseHitSize:String="";
  private var selectOverlay:Sprite;
  private var selectPage:*;
  private var preview:Sprite;
  private var titleField:TextField;
  private var selectPhase:int=1;
  private var firstChoice:int=-1;
  private var hud:Sprite=new Sprite();
  private var skillBars:Array=[];
  private var nativeHints:Array=[];
  public var cooldownsDisabled:Boolean=false;
  private var skillButtons:Array=[];
  private var skillLabels:Array=[];
  private var skillRender:Array=[[],[]];
  private var hudTextWrites:int=0;
  private var hudPaints:int=0;
  private var wasInBattle:Boolean=false;
  private var endingMatch:Boolean=false;
  private var defeatPage:GameOverPage;
  private var teamDownFrames:int=0;
  private var reviveButton:Sprite;
  private var rewardSerial:int=0;
  private var rewardRequest:Object;
  private var bossBarKey:String="";
  private var energyLabels:Array=[];
  private var hpLabels:Array=[];
  private var health:Dictionary=new Dictionary(true);
  private var damageTexts:Array=[];
  private var damageEvents:Array=[];
  private var defeatTransitions:Array=[];
  private static var skillCosts:Array=[100,200,300,100,400,900];
  private static var skillCooldowns:Array=[30,96,180,64,768,1440];
  private var vitals:Array=[];
  private var vitalNames:Array=[];
  private var tick:int=0;
  private var popup:TextField;
  private var popupTime:int=0;
  private var lastStage:String="";
  private var updating:Boolean=false;
  private var nextUpdateAt:Number=0;
  private var nextQueueSweep:int=0;
  private var bossChoosing:Boolean=false;
  private var bossChallenge:Boolean=false;
  private var bossSpawned:Boolean=false;
  private var shadow:ShadowBoss;
  private var cameraReturnStart:int=-1;
  private var bossPanel:Sprite=new Sprite();
  private var bossText:TextField;
  private var testPanel:ArmorTestPanel;
  private var trainingEnemies:Dictionary=new Dictionary(true);
  private var trainingEncounter:Boolean=false;
  private var campaignText:TextField;
  private var resumeAfterPanel:Boolean=false;
  private static var trainingKinds:Array=["goblin","goblin2","cat","bull","bull2","bull3","goblin7","shadow"];
  public function ArmorRoot(){super();setTimeout(install,100);}
  public static function configureRoles():void {
   // Apply shared starting/max HP after the native mode setup, before actors
   // are created. Stage carry-over still uses GameManager.roleData health.
   for(var hero:int=0;hero<2;hero++){Cfg.roleData[ids[hero]].life=hp[hero];Cfg.roleData[ids[hero]].lifeMax=hp[hero];}
   GameMain.roleClassMap.DT=Role_DT;GameMain.roleClassMap.HX=Role_HX;
   GameMain.roleClassMap.XA=Role_XA;GameMain.roleClassMap.EM=Role_EM;
   for(var xi:int=6;xi<ids.length;xi++)GameMain.roleClassMap[ids[xi]]=getDefinitionByName("roleExt."+ids[xi]+".Role_"+ids[xi]) as Class;
   GameMain.roleClassMap.shadow=ShadowBoss;
   DarkCampaign.configure();
   var maximum:Number=0;for(var enemyName:String in Cfg.enemyData)if(enemyName!="shadow"){var life:Number=Number(Cfg.enemyData[enemyName].life);if(!isNaN(life))maximum=Math.max(maximum,life);}
   Cfg.enemyData.shadow={mc:"shadow",life:Math.max(12000,maximum*6),showName:"暗影黑魔兽",startAction:"arrival",inStage:true};
  }
  private function install():void {
   try {cooldownsDisabled=SharedObject.getLocal("armorTrainingSettings","/").data.unlimited===true;} catch(storageError:Error) {}

   GameData.activatedRoleIndex=[0,1,2,3,4,5,6,7,8,9];
   for(var xi:int=6;xi<ids.length;xi++){var row:Array=[];for(var si:int=0;si<5;si++)row.push(XingtianData.skill(ids[xi],si).label);skills[xi]=row;ArmorArt.colors[xi]=XingtianData.color(ids[xi]);}
   descriptions.push("天 · 李昊天 · 掌法与剑枪兼备","地 · 徐霆飞 · 迅捷腿法与刀枪","人 · 吴刚 · 重拳强攻与坚实防御","法 · 炎帝／路法／李昊天 · 炼狱刀与魔匕合戟");
   for each(var soundName:String in XingtianData.sounds)ArmorAudioData.clips[soundName]=true;
   for(var i:int=0;i<ids.length;i++){
    GameData.ROLE_NAME_LIST[i]=ids[i];
    if(i>1)Cfg.roleData[ids[i]]={life:hp[i],lifeMax:hp[i],power:300,powerMax:900,powerNum:9,showName:names[i]};
   }
   addChild(hud);hud.mouseEnabled=false;hud.mouseChildren=true;
   for(i=0;i<2;i++)createSkillBar(i);
   for(i=0;i<2;i++){
    var panel:Sprite=new Sprite();panel.x=i*335;panel.y=0;hud.addChild(panel);vitals.push(panel);
    panel.mouseEnabled=false;panel.mouseChildren=false;
    vitalNames.push(label(panel,"",50,29,94,22,13,0xEEF5F5));
    hpLabels.push(label(panel,"",96,18,201,18,10,0xFFFFFF));
    hpLabels[i].filters=[new GlowFilter(0x07121C,1,3,3,5)];
    energyLabels.push(label(panel,"",136,45,189,18,10,0xD5E9FF));
    energyLabels[i].filters=[new GlowFilter(0x07121C,1,3,3,4)];
    var hint:TextField=label(panel,"",52,64,277,98,10,0xF5E4BB);hint.filters=[new GlowFilter(0x07121C,1,3,3,5)];nativeHints.push(hint);
   }
   popup=label(hud,"",160,150,340,36,21,0xFFE69A);popup.defaultTextFormat=new TextFormat("Arial",21,0xFFE69A,true,null,null,null,null,"center");
   hud.addChild(bossPanel);bossPanel.x=123;bossPanel.y=401;bossPanel.mouseEnabled=false;bossPanel.mouseChildren=false;
   bossText=label(bossPanel,"",8,2,414,42,11,0xFFCAE4);bossPanel.visible=false;
   autoCombat=new ArmorAutoCombat(this);
   DarkCampaign.reset(this,false);
   campaignText=label(hud,"",170,435,385,21,11,0xE7E7EF);campaignText.filters=[new GlowFilter(0,1,3,3,5)];
   testPanel=new ArmorTestPanel(this);hud.addChild(testPanel);
   pauseHit.name="armor_pause_control";pauseHit.buttonMode=true;pauseHit.mouseChildren=false;pauseHit.visible=false;hud.addChild(pauseHit);
   stage.addEventListener(KeyboardEvent.KEY_DOWN,keyDown,false,1000);
   stage.addEventListener(KeyboardEvent.KEY_UP,keyUp,false,1000);
   stage.addEventListener(MouseEvent.CLICK,pauseClick,true,1500);
   stage.addEventListener(MouseEvent.MOUSE_DOWN,pausePointer,true,1500);
   stage.addEventListener(MouseEvent.MOUSE_UP,pausePointer,true,1500);
   stage.addEventListener(MouseEvent.MOUSE_DOWN,pauseStagePointer,false,1500);
   stage.addEventListener(MouseEvent.MOUSE_UP,pauseStagePointer,false,1500);
   stage.addEventListener(MouseEvent.CLICK,pauseStageClick,false,1500);
   stage.addEventListener(Event.DEACTIVATE,clearKeys);
   addEventListener(Event.EXIT_FRAME,update);
   if(ExternalInterface.available){
    ExternalInterface.addCallback("armorAudioState",ArmorAudio.snapshot);
    ExternalInterface.addCallback("armorAudioFocus",ArmorAudio.focus);
    ExternalInterface.addCallback("armorMusicControl",ArmorAudio.musicSettings);
    ExternalInterface.addCallback("armorMusicState",ArmorAudio.musicInfo);
    ExternalInterface.addCallback("armorCampaignState",DarkCampaign.snapshot);
    ExternalInterface.addCallback("armorLobbyState",lobbyState);
    ExternalInterface.addCallback("armorActivity",activityState);
    ExternalInterface.addCallback("armorState",getState);ExternalInterface.addCallback("armorSelect",startMatch);
    ExternalInterface.addCallback("armorMenu",openSelect);ExternalInterface.addCallback("armorBack",backToMenu);
    ExternalInterface.addCallback("armorSkill",testSkill);
    ExternalInterface.addCallback("armorPause",togglePause);
    ExternalInterface.addCallback("armorSetPaused",setPaused);
    ExternalInterface.addCallback("armorPauseState",pauseState);
    ExternalInterface.addCallback("armorTrainingCooldown",trainingCooldown);
    ExternalInterface.addCallback("armorAutoCombat",trainingAuto);
    ExternalInterface.addCallback("armorAutoState",autoState);
    ExternalInterface.addCallback("armorTrainingOpen",trainingOpen);ExternalInterface.addCallback("armorTrainingInfo",trainingInfo);
    ExternalInterface.addCallback("armorRewardPending",rewardPending);
    ExternalInterface.addCallback("armorRewardDecision",rewardDecision);
    ExternalInterface.addCallback("armorTrainingStages",trainingStages);ExternalInterface.addCallback("armorTrainingStage",trainingStage);
    ExternalInterface.addCallback("armorTrainingMonster",trainingMonster);ExternalInterface.addCallback("armorTrainingClear",trainingClear);
    ExternalInterface.addCallback("armorTrainingCast",trainingCast);ExternalInterface.addCallback("armorTrainingRestore",trainingRestore);
    ExternalInterface.addCallback("armorBossMenu",openBossSelect);ExternalInterface.addCallback("armorBoss",startBossMatch);
    if(loaderInfo.parameters.armorTest=="1"){
     ExternalInterface.addCallback("armorPerformanceQueueProbe",function(mode:String):Object{return ArmorAnimationAudit.testQueue(stage,mode);});
     ExternalInterface.addCallback("armorCampaignTestEnd",DarkCampaign.testEnd);
     ExternalInterface.addCallback("armorCampaignTestKillWave",DarkCampaign.testKillWave);
     ExternalInterface.addCallback("armorCampaignTestDefeat",DarkCampaign.testDefeat);
     ExternalInterface.addCallback("armorCampaignTestDefeatShadows",DarkCampaign.testDefeatShadows);
     ExternalInterface.addCallback("armorCampaignTestLevel",DarkCampaign.testLevel);
     ExternalInterface.addCallback("armorCampaignTestSpawn",DarkCampaign.testSpawn);
     ExternalInterface.addCallback("armorCampaignTestExit",DarkCampaign.testExit);
     ExternalInterface.addCallback("armorCampaignTestDarkAction",DarkCampaign.testDarkAction);
     ExternalInterface.addCallback("armorCampaignTestTrail",DarkCampaign.testTrail);
     ExternalInterface.addCallback("armorCampaignTestRoutes",DarkCampaign.testRoutes);
     ExternalInterface.addCallback("armorTestInput",autoInput);
     ExternalInterface.addCallback("armorRuntimeAudit",runtimeAudit);
     ExternalInterface.addCallback("armorTestNextStage",GameManager.changeStage);
     ExternalInterface.addCallback("armorInputAudit",function(side:int=1):Object {
      var r:* =side==2?GameMain.role2:GameMain.role1;var key:* =r&&r.keyCon?r.keyCon.key_mc:null;
      return {held:held,human:humanHeld,seeded:key&&inputActors[r]===key,control:r?r.inControl:false,keys:r&&r.keyCon?r.keyCon.keys:null,left:key?key.isDown(side==2?37:65):false,right:key?key.isDown(side==2?39:68):false,ownTick:key?key.hasEventListener(Event.ENTER_FRAME):false,ancestorTick:key?key.willTrigger(Event.ENTER_FRAME):false,callback:key?key._onKeyDown_con!=null:false,keyStage:key?key.stage!=null:false,ready:key&&"armorInputReady" in key&&key.armorInputReady===true,queued:r?r.actArr:null};
     });
     ExternalInterface.addCallback("armorSceneAudit",ArmorBackdrop.audit);
     ExternalInterface.addCallback("armorCombatAudit",combatAudit);
     ExternalInterface.addCallback("armorTestEnemyAction",testEnemyAction);
     ExternalInterface.addCallback("armorTestDrop",testDrop);
     ExternalInterface.addCallback("armorTestTargets",testTargets);
     ExternalInterface.addCallback("armorTestBoss",testBoss);ExternalInterface.addCallback("armorTestEnemyPosition",testEnemyPosition);
     ExternalInterface.addCallback("armorTestShadow",testShadow);ExternalInterface.addCallback("armorTestShadowAttack",testShadowAttack);
     ExternalInterface.addCallback("armorTestShadowDamage",testShadowDamage);
     ExternalInterface.addCallback("armorTestAction",testAction);
     ExternalInterface.addCallback("armorAudioInterruptMusic",ArmorAudio.testInterruptMusic);ExternalInterface.addCallback("armorAudioPressure",ArmorAudio.testPressure);ExternalInterface.addCallback("armorTestPosition",testPosition);ExternalInterface.addCallback("armorTestHit",testHit);ExternalInterface.addCallback("armorTestSetup",testSetup);ExternalInterface.addCallback("armorTestGameOver",GameManager.gameOver);ExternalInterface.addCallback("armorTestDamage",testDamage);ExternalInterface.addCallback("armorTestEnergy",testEnergy);
    }
   }
   installMobile();
   trace("ARMOR: YL/FY original and DT/HX/XA/EM native raster roles ready");
  }
  private function label(parent:Sprite,text:String,x:Number,y:Number,w:Number,h:Number,size:int=16,color:uint=0xEDF3F4):TextField {
   var t:TextField=new TextField();t.defaultTextFormat=new TextFormat("Arial",size,color,true);
   t.text=text;t.x=x;t.y=y;t.width=w;t.height=h;t.selectable=false;t.mouseEnabled=false;t.wordWrap=true;parent.addChild(t);return t;
  }
  private function setLabel(field:TextField,value:String,color:Number=-1):void {
   if(field.text!=value){field.text=value;hudTextWrites++;}
   if(color>=0&&field.textColor!=uint(color))field.textColor=uint(color);
  }
  private function openSelect(mode:String="story"):void {leaveRewardScene();if(testPanel&&testPanel.opened)trainingOpen(false);PageCfg.gameMode=mode;PageCfg.gotoSelectRole();}
  private function backToMenu():void {
   leaveRewardScene();
   if(autoCombat)autoCombat.stopAll();
   if(testPanel&&testPanel.opened)trainingOpen(false);
   setPaused(false,"scene");clearKeys(null);clearEffects();
   DarkCampaign.reset(this,false);ArmorArena.reset();
   cameraReturnStart=-1;bossChoosing=false;bossChallenge=false;shadow=null;
   endingMatch=true;
   try {
    if(PageCfg.currentPage===GameManager.container&&GameMain.sceneView_mc&&GameMain.sceneView_mc.stage)GameManager.clearGame();
    PageCfg.gotoMainMenu();
   }finally {endingMatch=false;}
  }
  public static function beginEmperorDefeat(r:*):void {
   var root:ArmorRoot=Main.mainMc as ArmorRoot;
   root.interruptEmperorSkill(r);
   if(root.frozen[r])root.thaw(r,root.frozen[r]);
   r.resetGuardCooldown();r.clearLocomotionBuffer();
   r.actArr=[];r.actLinkArr=[];r.onFreezeEnd=null;r.onActEnd=null;r.f_frz=-1;
   r.moveCon.clearVar();
   if(r.inAir){r.inAir=false;r.pz=0;r.py=r.landY;r.setPos(r.px,r.py);}
   r.actCon.doAction("die");
  }
  public static function finishDefeat():Boolean {
   var root:ArmorRoot=Main.mainMc as ArmorRoot;
   if(root.endingMatch||!GameMain.self||!GameMain.self.stage||PageCfg.currentPage!==GameManager.container)return false;
   if(PageCfg.gameMode=="double"){
    for each(var ally:* in GameMain.playerArr)if(ally&&ally.stage&&!ally.isDie&&ally.lifeCon.life>0)return false;
   }
   root.autoCombat.stopAll();
   if(PageCfg.gameMode!="pk"){
    root.holdDefeat();
    return true;
   }
   // A simultaneous knockout can deliver a second removal callback during teardown.
   root.endingMatch=true;
   try {
    GameManager.gameOverToFrameWork=root.showDefeatPage;
    GameManager.gameOver();
   }finally {root.endingMatch=false;}
   return true;
  }
  private function showDefeatPage():void {
   Main.focusTest=false;PageCfg.gameMenuMc.visible=false;PageCfg.backBtn.visible=false;
   var page:GameOverPage=new GameOverPage();
   if(PageCfg.gameMode=="pk"){
    page.continueBtn.label="重新选角";page.continueBtn.onClick=function():void {openSelect("pk");};
   }else page.continueBtn.onClick=PageCfg.continueGame;
   page.submitBtn.label="退出对局";page.submitBtn.visible=true;page.submitBtn.onClick=backToMenu;
   PageControl.addPage(page,-2);PageCfg.currentPage=page;
  }
  private function holdDefeat():void {
   if(defeatPage)return;
   rewardRequest=null;
   if(testPanel.opened)trainingShow(false);
   setPaused(true,"defeat");
   var page:GameOverPage=new GameOverPage();
   defeatPage=page;
   PageCfg.gameMenuMc.visible=false;PageCfg.backBtn.visible=false;Main.focusTest=false;
   // Keep the native scene and enemy roster alive until the player chooses.
   addChild(page);PageCfg.currentPage=page;
   page.continueBtn.label="重新挑战";page.continueBtn.onClick=retryDefeat;
   page.submitBtn.label="退出对局";page.submitBtn.visible=true;page.submitBtn.onClick=backToMenu;
   reviveButton=new Sprite();reviveButton.buttonMode=true;reviveButton.mouseChildren=false;
   reviveButton.graphics.lineStyle(2,0xDCB66D);reviveButton.graphics.beginFill(0x253949);
   reviveButton.graphics.drawRoundRect(0,0,164,36,8,8);reviveButton.graphics.endFill();
   var title:TextField=label(reviveButton,"看广告复活",0,5,164,28,18,0xFFDF97);
   var format:TextFormat=title.defaultTextFormat;format.align=TextFormatAlign.CENTER;title.setTextFormat(format);
   var left:Rectangle=page.continueBtn.getBounds(page);var right:Rectangle=page.submitBtn.getBounds(page);
   reviveButton.x=(Cfg.wid-164)/2;reviveButton.y=Math.max(8,Math.min(left.top,right.top)-47);
   page.addChild(reviveButton);reviveButton.addEventListener(MouseEvent.CLICK,requestRevival);
   stage.focus=stage;
  }
  private function requestRevival(e:MouseEvent):void {e.stopImmediatePropagation();requestReward("revive");}
  private function leaveRewardScene():void {
   teamDownFrames=0;
   rewardRequest=null;
   if(!defeatPage)return;
   reviveButton.removeEventListener(MouseEvent.CLICK,requestRevival);reviveButton=null;
   if(defeatPage.parent)defeatPage.parent.removeChild(defeatPage);
   if(PageCfg.currentPage===defeatPage)PageCfg.currentPage=GameManager.container;
   defeatPage=null;setPaused(false,"scene");
  }
  private function retryDefeat():void {
   if(!defeatPage||rewardRequest)return;
   leaveRewardScene();GameManager.gameOverToFrameWork=PageCfg.continueGame;GameManager.gameOver();
  }
  private function reviveTeam():void {
   leaveRewardScene();
   for each(var hero:* in [GameMain.role1,GameManager.playerNum==2?GameMain.role2:null]){
    if(!hero||!hero.stage)continue;
    if(GameMain.playerArr.indexOf(hero)<0)GameMain.playerArr.push(hero);
    if(GameMain.roleArr.indexOf(hero)<0)GameMain.roleArr.push(hero);
    // Native removal disposes the key listeners. Rebuild them using the same
    // per-player controls as GameMain.init2, including for co-op player two.
    if(!hero.keyCon||!hero.keyCon.parent){
     if(hero===GameMain.role1)hero.setPlayer(Cfg.keyCode1,1);else hero.setPlayer(Cfg.keyCode2,2);
    }
    if(frozen[hero])thaw(hero,frozen[hero]);
    hero.isDie=false;hero.inControl=true;hero.lifeCon.life=hero.lifeCon.lifeMax;
    hero.actArr=[];hero.actLinkArr=[];hero.onFreezeEnd=null;hero.onActEnd=null;hero.f_frz=-1;
    hero.moveCon.clearVar();hero.clearAction();hero.pz=0;hero.py=hero.landY;hero.setPos(hero.px,hero.py);
    hero.actCon.doAction("stand");health[hero]={hp:hero.lifeCon.life};
   }
   for each(var actor:* in GameMain.roleArr)actor.updateOppList(actor.isHero?GameMain.enemyArr:GameMain.playerArr);
   clearKeys(null);stage.focus=stage;PageCfg.gameMenuMc.visible=true;
  }
  private function openBossSelect():void {bossChoosing=true;openSelect("story");}
  private function startBossMatch(index:int=5,second:int=-1):void {startMatch(index,second>=0?"double":"story",second>=0?second:1);DarkCampaign.reset(this,false);bossChallenge=true;bossSpawned=false;shadow=null;}
  private function startMatch(index:int,mode:String="story",second:int=1,level:int=1):void {
   if(index<0||index>=ids.length||second<0||second>=ids.length||!available[index]||(mode!="story"&&!available[second]))return;
   leaveRewardScene();
   if(autoCombat)autoCombat.stopAll();
   if(testPanel&&testPanel.opened)trainingOpen(false);
   setPaused(false,"scene");
   DarkCampaign.reset(this,mode!="pk",level);
   ArmorArena.reset();cameraReturnStart=-1;trainingEncounter=false;trainingEnemies=new Dictionary(true);
   bossChallenge=false;bossChoosing=false;bossSpawned=false;shadow=null;
   ArmorAudio.clear();clearEffects();clearDamageTexts();health=new Dictionary(true);damageEvents=[];defeatTransitions=[];pulseLog=[];smallLog=[];sequenceLog=[];records=new Dictionary(true);clearKeys(null);TempData.currentRole1=index;TempData.currentRole2=second;PageCfg.gameMode=mode;
   if(mode=="pk")PageCfg.playPkMode();else if(mode=="double")PageCfg.playDoubleMode();else PageCfg.playStoryMode();
  }
  private var adPlaceholder:Sprite;
  private var introPage:MovieClip;
  private var introStarted:int=-1;
  private var introDuration:int=0;
  private var lobbyIndex:int=0;
  public function showQuickSelector():void {
   if(!testPanel){setTimeout(showQuickSelector,25);return;}
   if(testPanel.opened)trainingOpen(false);
   setPaused(false,"scene");PageCfg.removeMyAdFrame();Main.focusTest=false;
   PageCfg.gameMenuMc.visible=false;PageCfg.backBtn.visible=false;
   if(selectOverlay&&selectOverlay.parent)selectOverlay.parent.removeChild(selectOverlay);
   selectOverlay=null;selectPage=null;
   var page:FastArmorSelectPage=new FastArmorSelectPage();
   page.roleNumber=PageCfg.gameMode=="double"||PageCfg.gameMode=="pk"?2:1;
   PageControl.addPage(page,-2);PageCfg.currentPage=page;
   showSelector(page);stage.focus=stage;
  }
  private function showSelector(page:*):void {
   clearEarlyPortraits();selectPage=page;selectPhase=1;firstChoice=-1;selectorCards=[];

   selectOverlay=new Sprite();selectOverlay.mouseEnabled=false;addChild(selectOverlay);page.mouseChildren=false;page.mouseEnabled=false;
   selectOverlay.graphics.beginFill(0x081D2D,.98);selectOverlay.graphics.drawRect(0,0,670,460);selectOverlay.graphics.endFill();
   titleField=label(selectOverlay,"",24,12,620,30,18,0xF3E3B2);
   preview=new Sprite();preview.mouseEnabled=false;preview.mouseChildren=false;selectOverlay.addChild(preview);
   for(var i:int=0;i<ids.length;i++){
    var card:Sprite=new Sprite();card.name=String(i);card.x=18+(i%5)*128;card.y=328+int(i/5)*60;card.buttonMode=true;card.mouseChildren=false;
    decoratePortrait(card,i,122,55);card.addEventListener(MouseEvent.MOUSE_OVER,cardHover);card.addEventListener(MouseEvent.CLICK,cardClick);
    selectOverlay.addChild(card);selectorCards.push(card);
   }
   var back:Sprite=new Sprite();back.x=560;back.y=294;back.graphics.beginFill(0x193D52);back.graphics.drawRoundRect(0,0,90,27,5);back.graphics.endFill();label(back,"返回主菜单",7,3,82,23,12);back.buttonMode=true;back.mouseChildren=false;back.addEventListener(MouseEvent.CLICK,selectorBack);selectOverlay.addChild(back);
   drawPreview(6);
  }
  private var earlyPortraits:Sprite;
  private function decoratePortrait(card:Sprite,i:int,w:Number,h:Number):void {
   card.graphics.lineStyle(1,uint(ArmorArt.colors[i]),.65);card.graphics.beginFill(0x123144);card.graphics.drawRoundRect(0,0,w,h,5);card.graphics.endFill();
   var figure:Sprite=previewFigure(i,.49);figure.x=28;figure.y=h+12;card.addChild(figure);
   var crop:Sprite=new Sprite();crop.graphics.beginFill(0);crop.graphics.drawRect(1,1,58,h-2);crop.graphics.endFill();card.addChild(crop);figure.mask=crop;
   label(card,names[i],58,9,w-60,25,11,0xF3E3B2);label(card,i>=6?"刑天系列":"光影系列",58,32,w-60,18,9,0x9DBCCD);
  }
  private function lobbyAdded(e:Event):void {
   if(String(e.target)=="[object SelectRole]")showEarlyPortraits();
   var target:DisplayObject=e.target as DisplayObject;
   if(target&&String(target.parent)=="[object SelectRole]"&&["btn1_mc","btn2_mc","btn3_mc","btn4_mc","btn5_mc","btn6_mc"].indexOf(target.name)>=0)target.visible=false;
  }
  private function showEarlyPortraits():void {}
  private function clearEarlyPortraits():void {if(earlyPortraits){if(earlyPortraits.parent)earlyPortraits.parent.removeChild(earlyPortraits);earlyPortraits=null;}}
  private function lobbyButton(i:int):MovieClip {return selectPage["btn"+(i==0?2:i==1?1:i+1)+"_mc"] as MovieClip;}
  private function selectorBack(e:MouseEvent):void {e.stopImmediatePropagation();backToMenu();}
  private function cardHover(e:MouseEvent):void {e.stopImmediatePropagation();drawPreview(int(e.currentTarget.name));}
  private function cardClick(e:MouseEvent):void {
   e.stopImmediatePropagation();var i:int=int(e.currentTarget.name);
   if(bossChoosing){startBossMatch(i);return;}
   if(selectPhase==2&&i==firstChoice){titleField.text="2P · 请选择另一位铠甲勇士";return;}
   if(selectPhase==1&&selectPage.roleNumber>1){firstChoice=i;selectPhase=2;drawPreview(i);return;}
   startMatch(selectPhase==2?firstChoice:i,PageCfg.gameMode,selectPhase==2?i:1);
  }
  private function drawPreview(i:int):void {
   lobbyIndex=i;while(preview.numChildren)preview.removeChildAt(0);preview.graphics.clear();
   titleField.text=bossChoosing?"暗影终战 · 选择出战铠甲":selectPhase==2?"2P 选择铠甲 · 1P 已选 "+names[firstChoice]:"铠甲召唤 · 1P 选择出战铠甲";
   for(var c:int=0;c<selectorCards.length;c++){selectorCards[c].alpha=c==i?1:.65;selectorCards[c].filters=c==i?[new GlowFilter(uint(ArmorArt.colors[i]),.8,5,5,2)]:[];}
   preview.graphics.lineStyle(1,0x2D5269);preview.graphics.beginFill(0x0B2637);preview.graphics.drawRoundRect(18,48,190,244,9);preview.graphics.endFill();
   label(preview,names[i],31,57,175,34,22,0xFFFFFF);
   var figure:Sprite=previewFigure(i,1.35);figure.x=104;figure.y=283;preview.addChild(figure);
   label(preview,descriptions[i],224,51,420,32,12,0xC4D9E4);
   label(preview,"生命 "+lobbyVitals(i).maxHp+"   意能 900   ·   "+(selectPhase==1?"1P":"2P"),224,79,418,24,12,0xF4D18C);
   var keys:Array=selectPhase==1?["U","I","O","Q","R","H"]:["4","5","6","7","8","0"];
   var count:int=i<2?3:i==5?6:skillCount(i);
   var legacy:Array=i==0?["烈焰刀","烈焰镖","封魔斩"]:["风鹰剑","风鹰弩","穿风刺"];
   for(var n:int=0;n<count;n++){
    var name:String=i<2?legacy[n]:i>=6?XingtianData.skill(ids[i],n).name:skills[i][n];
    var detail:String=i<2?"":i>=6&&n==3?(i==8?"减伤防御":"位移闪避"):String(skillDamage(i,n))+" 伤害";
    label(preview,keys[n]+"  "+name,225,109+n*28,330,24,12,0xEDF7FF);
    label(preview,i<2?"原版":(skillCost(i,n)/100)+" 格 · "+detail,503,110+n*28,149,24,10,0xA3C5D8);
   }
   var basic:String=selectPhase==1?"A/D 移动   J 拳/掌   K 腿   W 跳   S 蹲   L 闪避":"←/→ 移动   1 拳/掌   2 腿   ↑ 跳   ↓ 蹲   3 闪避";
   if(i==5)basic+=selectPhase==1?" · L 举盾 / K 蓄能":" · 3 举盾 / 2 蓄能";
   label(preview,basic,20,299,535,26,10,0xBFD3E0);
   if(i>=6)label(preview,i==9?"炼狱刀与魔匕组合 · 神魔灭绝劈":"R 封印必杀 · 体术 → 武器 → 射击",225,262,410,27,11,0xF4D18C);
  }
  private function lobbyVitals(i:int):Object {
   // ERP and the pre-spawn configuration share the same native hero limits.
   var life:Number=i<2?hp[i]:Number(Cfg.roleData[ids[i]].lifeMax);
   return {mode:PageCfg.gameMode,maxHp:life,maxEnergy:900};
  }
  private var combatCache:Object={};
  private function combatParameters(i:int):Object {
   if(combatCache[i])return combatCache[i];
   // Native hit components use damage * Cfg.damage (20); each entry is a
   // complete combo step, including the original multi-hit fourth/fifth step.
   var punches:Array=[];var kick:Number=Cfg.damage;
   if(i<2){for each(var units:Number in (i==0?[.5,.5,1,1.5,1]:[.5,.5,1,1.5,3]))punches.push(units*Cfg.damage);}
   else {
    // Read the same compiled profiles used by combat instead of duplicating
    // balance numbers in the lobby. These off-stage clips never register hits.
    for(var n:int=1;n<=5;n++){var cls:Class=getDefinitionByName(ids[i]+"_sk_p"+n) as Class;var clip:ArmorMeleeClip=new cls() as ArmorMeleeClip;clip.stop();punches.push(Number(clip.profile.damage));}
    cls=getDefinitionByName(ids[i]+"_sk_k1") as Class;clip=new cls() as ArmorMeleeClip;clip.stop();kick=Number(clip.profile.damage);
   }
   var data:Object={punch:punches[0],heavy:punches[4],punches:punches,kick:kick,receivedPercent:i==5?15:i==8?72:i==9?50:i==7?108:i==3?90:100,randomCritical:false};
   if(i<2){
    data.skillCosts=i==0?[1,1,2]:[1,1,1];
    data.skillDamageText=i==0?["20 × 10击 · 上限200伤害","160 伤害 · 远程气刃","20/60/100 分段 · 上限500"]:["20 × 8击 · 上限160伤害","30 × 8发 · 上限240伤害","20 × 8击 · 上限160伤害"];
   }
   combatCache[i]=data;return data;
  }
  public function lobbyState():Object {
   if(PageCfg.currentPage is GameOverPage){
    var result:GameOverPage=PageCfg.currentPage as GameOverPage;
    var choices:Array=[];
    for each(var button:* in [result.continueBtn,result.submitBtn]){
     var bounds:Rectangle=button.getBounds(this);
     choices.push({label:button.label,x:bounds.x,y:bounds.y,width:bounds.width,height:bounds.height});
    }
    if(reviveButton&&result===defeatPage){var rb:Rectangle=reviveButton.getBounds(this);choices.push({label:"看广告复活",x:rb.x,y:rb.y,width:rb.width,height:rb.height});}
    return {active:false,ready:true,buttons:choices};
   }
   var list:Array=[];if(selectPage&&selectOverlay&&selectOverlay.stage)for(var i:int=0;i<selectorCards.length;i++){
    var box:Rectangle=selectorCards[i].getBounds(this);list.push({id:ids[i],x:box.x,y:box.y,width:box.width,height:box.height,enabled:available[i]});
   }
   return {active:selectOverlay&&selectOverlay.stage!=null,legacyERP:false,ready:true,phase:selectPhase,selected:lobbyIndex,firstChoice:firstChoice,buttons:list,combatParameters:combatParameters(lobbyIndex),vitals:lobbyVitals(lobbyIndex)};
  }
  private function update(e:Event):void {
   if(updating)return;
   // Nested timeline creation can emit extra EXIT_FRAME events. Pace the
   // whole extension at 32 Hz, carrying the deadline across timer jitter.
   // A long host stall starts a fresh window instead of a catch-up spiral.
   var now:Number=getTimer();
   if(now<nextUpdateAt)return;
   if(nextUpdateAt==0||now-nextUpdateAt>125)nextUpdateAt=now;
   nextUpdateAt+=31.25;
   updating=true;
   try {updateFrame(e);} finally {updating=false;}
  }
  private function previewFigure(index:int,size:Number):Sprite {
   var holder:Sprite=new Sprite();
   if(!available[index]){label(holder,"动作图片包\n待补齐",-42,-80,88,58,14,0x8BA0AF);return holder;}
   var cls:Class=getDefinitionByName(ids[index]+"_stand") as Class;
   var original:MovieClip=new cls();original.stop();holder.addChild(original);holder.scaleX=holder.scaleY=size;return holder;
  }
  private function updateAdPlaceholder():void {
   var ad:* =PageCfg.myAdMc;
   if(ad&&ad.parent){
    ad.visible=false;ad.mouseEnabled=false;ad.mouseChildren=false;
    if(!adPlaceholder){
     adPlaceholder=new Sprite();adPlaceholder.mouseEnabled=false;adPlaceholder.mouseChildren=false;
     adPlaceholder.x=135;adPlaceholder.y=350;
     adPlaceholder.graphics.lineStyle(1,0x59798D);adPlaceholder.graphics.beginFill(0x102A3B,.97);adPlaceholder.graphics.drawRoundRect(0,0,390,58,8,8);adPlaceholder.graphics.endFill();
     var text:TextField=label(adPlaceholder,"广告位招商",0,13,390,32,21,0xD8E9F2);
     var format:TextFormat=text.defaultTextFormat;format.align=TextFormatAlign.CENTER;text.setTextFormat(format);
     addChild(adPlaceholder);
    }
   }else if(adPlaceholder){if(adPlaceholder.parent)adPlaceholder.parent.removeChild(adPlaceholder);adPlaceholder=null;}
  }
  private function updateFrame(e:Event):void {
   if(getTimer()>=nextQueueSweep){nextQueueSweep=getTimer()+2000;ArmorAnimationAudit.prune(stage);}
   updateAdPlaceholder();
   var page:* =PageCfg.currentPage;
   if(!(page is FastArmorSelectPage)&&selectOverlay){
    if(selectOverlay.parent)selectOverlay.parent.removeChild(selectOverlay);
    selectOverlay=null;selectPage=null;
   }
   var playing:Boolean=GameMain.role1!=null&&GameMain.role1.stage!=null&&CheckEdge.sceneView_mc!=null&&selectOverlay==null&&String(page)=="[object Sprite]";hud.visible=playing;
   syncPauseView(playing);mobileRefresh();
   if(defeatPage&&page===defeatPage){testPanel.update(false);return;}
   // The music belongs to the match scene, not a temporarily detached actor.
   var audioBattle:Boolean=GameMain.self&&GameMain.self.stage&&CheckEdge.sceneView_mc!=null&&String(page)=="[object Sprite]";
   ArmorAudio.update(audioBattle,audioBattle&&PageCfg.paused,testPanel&&testPanel.opened&&testPanel.tab=="music");
   if(testPanel)testPanel.update(playing);
   if(!playing){
    if(autoCombat)autoCombat.update(tick,false,false);
    if(wasInBattle){ArmorArena.reset();cameraReturnStart=-1;clearEffects();clearDamageTexts();records=new Dictionary(true);health=new Dictionary(true);wasInBattle=false;}
    return;
   }
   wasInBattle=true;
   // Some knockback timelines stop on their landing frame without calling removeChar.
   // Give the native knockout animation time to finish before offering the same result.
   if(!PageCfg.paused&&PageCfg.gameMode!="pk"){
    var firstDown:Boolean=GameMain.role1.lifeCon&&GameMain.role1.lifeCon.life<=0;
    var allDown:Boolean=firstDown&&(GameManager.playerNum==1||(GameMain.role2&&GameMain.role2.lifeCon&&GameMain.role2.lifeCon.life<=0));
    teamDownFrames=allDown?teamDownFrames+1:0;
    if(teamDownFrames>=48){finishDefeat();return;}
   }
   resumeStageMovement(GameMain.role1,0);
   if(GameManager.playerNum==2)resumeStageMovement(GameMain.role2,1);
   if(lastStage!=GameManager.stageName){clearEffects();lastStage=GameManager.stageName;}
   if(!PageCfg.paused)tick++;updateRole(GameMain.role1,0);
   if(GameManager.playerNum==2)updateRole(GameMain.role2,1);else {skillBars[1].visible=false;vitals[1].visible=false;}
   if(!PageCfg.paused){updateXingtian();updateDefeatedEnemies();updateEffects();updatePulses();updateStasis();updateHealthFeedback();updateShadow();}updateBossCamera();
   if(autoCombat)autoCombat.update(tick,true,PageCfg.paused);
   DarkCampaign.update(true,PageCfg.paused,trainingEncounter);setLabel(campaignText,DarkCampaign.status());
   mobileRefresh();drawBossBar();if(popupTime>0&&!PageCfg.paused)popupTime--;popup.visible=popupTime>0;if(getChildIndex(hud)!=numChildren-1)setChildIndex(hud,numChildren-1);
  }
  private function resumeStageMovement(r:*,side:int):void {
   if(!r||!r.stage||!r.keyCon||!r.keyCon.key_mc||!r.keyCon.key_mc.stage||PageCfg.paused)return;
   var key:* =r.keyCon.key_mc;
   // Native init runs on a delayed callback. Being on stage alone does not
   // mean its key map is ready; an early seed would be dropped/reset by init.
   if(!("armorInputReady" in key)||key.armorInputReady!==true||key._onKeyDown_con==null)return;
   // Check the controller itself. An ancestor's ENTER_FRAME listener cannot
   // poll this player's keys. Rebind if a stage detach removed that listener.
   if(!key.hasEventListener(Event.ENTER_FRAME))key.onKeyDown_con=key._onKeyDown_con;
   inputActors[r]=key;
   // Reconcile only directional holds. This also releases a key whose key-up
   // arrived during stage construction; attacks and jumps are never replayed.
   var directions:Array=side==0?[65,68,83]:[37,39,40];
   for each(var code:int in directions){
    var down:Boolean=humanHeld[code]===true||held[code]===true;
    if(down&&!key.isDown(code))key.keyPressed(new KeyboardEvent(KeyboardEvent.KEY_DOWN,false,false,0,code));
    else if(!down&&key.isDown(code))key.keyReleased(new KeyboardEvent(KeyboardEvent.KEY_UP,false,false,0,code));
   }
  }
  public function campaignNotice(text:String):void {popup.text=text;popupTime=100;}
  private function updateDefeatedEnemies():void {
   for each(var enemy:* in GameMain.enemyArr.concat()){
    if(!enemy||!enemy.stage||enemy.isHero||!enemy.isDie||!enemy.lifeCon||enemy.lifeCon.life!=0)continue;
    // Native airborne defeats already enter die/die2 when they land. Ground
    // follow-ups and hits into armor can reach zero HP without that callback.
    if(enemy.inAir||enemy.state=="hurt"||enemy.action=="die"||enemy.action=="die2")continue;
    defeatTransitions.push({name:enemy.name,id:enemy.roleName,from:enemy.action,tick:tick});if(defeatTransitions.length>64)defeatTransitions.shift();
    enemy.actArr=[];enemy.actLinkArr=[];enemy.onFreezeEnd=null;enemy.f_frz=-1;enemy.moveCon.clearVar();
    // Run the original death clip: its removal callback owns drops, enemy
    // counters and the next wave. Do not delete an enemy or change its HP here.
    enemy.actCon.doAction("die");
   }
  }
  private function updateShadow():void {
   if(!bossChallenge){
    shadow=null;var nearest:Number=1e9;
    for each(var candidate:ShadowBoss in activeShadows()){
     var distance:Number=GameMain.role1?Math.abs(candidate.px-GameMain.role1.px):0;
     if(distance<nearest){nearest=distance;shadow=candidate;}
    }
    return;
   }
   if(!bossSpawned){
    bossSpawned=true;var r:* =GameMain.role1;
    shadow=GameMain.self.addEnemy("shadow",r.px+355,r.py,-1) as ShadowBoss;
    r.stateBar.power=900;
   }
   if(!trainingEncounter)for each(var enemy:* in GameMain.enemyArr.concat())if(enemy&&enemy.stage&&enemy.roleName!="shadow")enemy.remove();
   if(GameMain.self.hpBarEnemy_mc)GameMain.self.hpBarEnemy_mc.visible=false;
  }
  private function activeShadows():Array {
   var list:Array=[];for each(var enemy:* in GameMain.enemyArr)if(enemy is ShadowBoss&&enemy.stage&&!enemy.isDie)list.push(enemy);
   return list;
  }
  private function shadowSnapshots():Array {
   var result:Array=[];for each(var boss:ShadowBoss in activeShadows()){var row:Object=boss.snapshot();row.instanceName=boss.name;result.push(row);}return result;
  }
  private function updateBossCamera():void {
   var view:* =GameMain.sceneView_mc;if(!view)return;
   var giantBoss:Boolean=false;
   for each(var enemy:* in GameMain.enemyArr)if(enemy is ShadowBoss&&enemy.stage&&!enemy.isDie){giantBoss=true;break;}
   ArmorArena.update(view,giantBoss);
   var zoom:Number=1;var targetX:Number=0;var targetY:Number=0;
   if(giantBoss){cameraReturnStart=-1;zoom=.64;targetX=119;targetY=163;}
   else if(ArmorArena.expanded){
    if(cameraReturnStart<0)cameraReturnStart=tick;
    var progress:Number=Math.min(1,(tick-cameraReturnStart)/16);
    var ease:Number=progress*progress*(3-2*progress);
    var limit:Rectangle=view.cameraLimitRect;
    for each(var hero:* in [GameMain.role1,GameMain.role2])if(hero&&hero.stage&&!hero.isDie){
     var inside:Number=Math.max(limit.left+hero.bodyWid_half,Math.min(limit.right-hero.bodyWid_half,hero.px));
     if(inside!=hero.px){hero.px=progress>=1?inside:hero.px+(inside-hero.px)*.27;hero.setPos(hero.px,hero.py);}
    }
    zoom=.64+.36*ease;targetX=119*(1-ease);targetY=163*(1-ease);
    if(progress>=1){ArmorArena.restore();cameraReturnStart=-1;}
   }
   // Use the native scene's camera container, never reparent active timelines.
   if(view.scale!=zoom||view.x!=targetX||view.y!=targetY){
    view.scale=zoom;view.x=targetX;view.y=targetY;ArmorBackdrop.refresh(view);
   }
  }
  private function drawBossBar():void {
   bossPanel.visible=shadow!=null&&(bossChallenge||shadow.stage!=null);if(!bossPanel.visible)return;
   bossPanel.y=bossChallenge?401:382;
   var group:Array=activeShadows();if(group.length==0)group=[shadow];
   var life:Number=0;var maximum:Number=0;var rage:Boolean=false;
   for each(var boss:ShadowBoss in group){life+=boss.lifeCon.life;maximum+=boss.lifeCon.lifeMax;if(boss.enraged)rage=true;}
   var key:String=group.length+":"+life+":"+maximum+":"+rage;
   if(bossBarKey!=key){
    bossBarKey=key;hudPaints++;var g:Graphics=bossPanel.graphics;g.clear();g.lineStyle(1,rage?0xFF4E69:0xC065CF);g.beginFill(0x180F26,.94);g.drawRoundRect(0,0,414,49,6);g.endFill();g.lineStyle();
    g.beginFill(0x30233D);g.drawRect(9,38,396,5);g.endFill();g.beginFill(rage?0xFF4C61:0xC666EF);g.drawRect(9,38,396*Math.max(0,life/Math.max(1,maximum)),5);g.endFill();
   }
   var attack:String=shadow.attack;var fire:int=attack=="storm"?48:attack=="chest"?34:attack=="arrival"?42:24;
   var phase:String=shadow.age<fire?"蓄力":shadow.age<fire+(attack=="storm"?25:attack=="palms"?20:12)?"发射":"收招";
   var labels:Object={arrival:"暗影五护法合一",palms:"双掌连炮",mouth:"口部紫光炮",chest:"胸口毁灭光束",storm:"终极暗影霹雳"};
   var detail:String=shadow.isDie?"暗影终战完成 · 可重新挑战":attack?(labels[attack]||"")+" · "+phase:"准备下一轮炮击 · 可近身反击";
   if(group.length>1){var cues:Array=[];for(var i:int=0;i<group.length;i++){boss=group[i];var fireAt:int=boss.attack=="storm"?48:boss.attack=="chest"?34:boss.attack=="arrival"?42:24;var cuePhase:String=boss.attack==""?"":boss.age<fireAt?"蓄力":boss.age<fireAt+(boss.attack=="storm"?25:boss.attack=="palms"?20:12)?"发射":"收招";cues.push((i+1)+"号 · "+(labels[boss.attack]||"准备")+" "+cuePhase);}detail=cues.join("   ");}
   setLabel(bossText,(shadow.isDie?"黑魔兽已击败":"暗影黑魔兽"+(group.length>1?" × "+group.length:shadow.enraged?" · 狂暴":" · 五合一"))+"     生命 "+Math.ceil(life)+" / "+Math.ceil(maximum)+"\n"+detail);
  }
  private function attach(r:*,index:int):Object {
   var rec:Object={id:index,cool:[0,0,0,0,0,0],giantEndAt:0,giantStarted:0,avatar:null,cast:-1,castUntil:0,shieldUntil:0,lastHp:r.lifeCon.life,armorFlash:0,downAt:-2000,forwardAt:-2000};
   // Published YL alternate clips contain only metadata, without figure art.
   // Route those inputs to complete native poses; retain the published resources.
   if(index==0){r.roleData.mcLink.land2="land";r.roleData.mcLink.land3="land";r.roleData.mcLink.die2="die";r.roleData.mcLink.die3="die";}
   if(index==1){r.roleData.mcLink.down1="recover_down1";r.roleData.mcLink.hurt_down1="recover_down1";r.roleData.mcLink.hurt_down2="recover_down1";}
   if(index>1){
    r.showName=names[index];
    if(r.stateBar.headMc){var h:DisplayObject=r.stateBar.headMc;h.scaleX=h.scaleY=1;var hs:Number=43/Math.max(1,h.height);h.scaleX=h.scaleY=hs;h.x=2;h.y=3;}
   }records[r]=rec;return rec;
  }
  private function updateRole(r:*,side:int):void {
   if(!r||!r.stage||!r.lifeCon||!r.act_mc)return;var index:int=ids.indexOf(r.roleName);if(index<0)return;
   var rec:Object=records[r];if(!rec)rec=attach(r,index);
   if(cooldownsDisabled&&!r.isDie&&r.stateBar){if(r.stateBar.power!=900)r.stateBar.power=900;clearRoleCooldown(r,rec);}
   observeHealth(r);if(r.oppArr)for each(var enemy:* in r.oppArr)observeHealth(enemy);
   r.stateBar.visible=true;var panel:Sprite=vitals[side];panel.visible=true;
   setLabel(hpLabels[side],"生命 "+Math.ceil(r.lifeCon.life)+" / "+Math.ceil(r.lifeCon.lifeMax));
   setLabel(energyLabels[side],"能量 "+Math.floor(r.stateBar.power)+" / 900 · "+Math.floor(r.stateBar.power/100)+" 格"+(index==5?(r.guardState().active?" · 极光盾":" · 霸体"):""));
   setLabel(vitalNames[side],index>1?names[index]:"",index==5?0xFFDB71:0xF3F6FF);
   nativeHints[side].visible=index<2;
   if(index<2){setLabel(nativeHints[side],nativeKeys(index,side));skillBars[side].visible=false;return;}
   if(!PageCfg.paused){
    for(var k:int=0;k<6;k++)if(rec.cool[k]>0)rec.cool[k]--;
    if(!r.isDie&&r.stateBar&&r.stateBar.power<900)r.stateBar.power=Math.min(900,r.stateBar.power+.65);
   }
   updateGiant(r,rec);r.act_mc.visible=true;updateSkillBar(r,rec,side);
  }
  private function skillCount(index:int):int {return index==5?6:index>=6?5:4;}
  private function skillCost(index:int,slot:int):Number {if(index>=6)return XingtianData.skill(ids[index],slot).cost;return index<5&&slot==3?50:skillCosts[slot];}
  private function skillCooldown(index:int,slot:int):int {if(cooldownsDisabled)return 0;if(index>=6)return int(XingtianData.skill(ids[index],slot).cool);return index<5&&slot==3?26:skillCooldowns[slot];}
  private function skillDamage(index:int,slot:int,r:* =null):Number {
   if(index>=6)return XingtianData.skill(ids[index],slot).damage;
   if(index==5)return [248,0,675,360,600,3500][slot]*(slot!=4&&r&&giantActive(r)?2:1);
   var balanced:Array=index==2?[40,170,240,24]:index==3?[38,160,230,22]:[46,195,275,28];
   return balanced[slot];
  }
  public function observeHealth(r:*):void {if(r&&r.lifeCon&&!health[r]){health[r]={hp:r.lifeCon.life};if(!(r.hurtCon is ArmorHurtControl)){r.hurtCon=new ArmorHurtControl();r.hurtCon.setVar(r);}}if(r&&r.hurtCon is ArmorHurtControl)ArmorHurtControl(r.hurtCon).step(tick);}
  private function updateHealthFeedback():void {
   for(var r:* in health){
    var before:Number=health[r].hp;var now:Number=r.lifeCon.life;
    if(now<before){
     var amount:int=Math.ceil(before-now);var t:TextField=new TextField();t.defaultTextFormat=new TextFormat("Arial",18,r.isHero?0xFF8790:0xFFE382,true);t.text="-"+amount;t.width=110;t.height=29;t.mouseEnabled=false;t.selectable=false;t.filters=[new GlowFilter(0x100E18,1,3,3,5)];
     if(r.char_ld&&r.char_ld.stage){r.char_ld.addChild(t);t.x=r.px-15;t.y=r.py+r.pz-158;damageTexts.push({text:t,life:30});}
     damageEvents.push({target:r.roleName,name:r.name,amount:amount,remaining:now,tick:tick});if(damageEvents.length>50)damageEvents.shift();
    }
    health[r].hp=now;if(!r.stage)delete health[r];
   }
   for(var i:int=damageTexts.length-1;i>=0;i--){var entry:Object=damageTexts[i];entry.life--;entry.text.y-=1;entry.text.alpha=Math.min(1,entry.life/10);if(entry.life<=0||!entry.text.stage){ArmorDisplay.release(entry.text);damageTexts.splice(i,1);}}
  }
  private function clearDamageTexts():void {for each(var entry:Object in damageTexts)ArmorDisplay.release(entry.text);damageTexts=[];}
  private function createSkillBar(side:int):void {
   var bar:Sprite=new Sprite();bar.x=68+side*335;bar.y=60;bar.mouseEnabled=false;hud.addChild(bar);skillBars.push(bar);
   var buttons:Array=[];var labels:Array=[];
   for(var slot:int=0;slot<6;slot++){
    var button:Sprite=new Sprite();button.name=side+":"+slot;button.x=slot*58;button.mouseChildren=false;
    button.addEventListener(MouseEvent.CLICK,skillClick);bar.addChild(button);buttons.push(button);
    labels.push(label(button,"",3,3,49,46,10,0xECF3F7));
   }
   skillButtons.push(buttons);skillLabels.push(labels);bar.visible=false;
  }
  private function skillClick(e:MouseEvent):void {
   var parts:Array=e.currentTarget.name.split(":");cast(int(parts[0])==0?GameMain.role1:GameMain.role2,int(parts[1]));
  }
  private function skillStatus(r:*,rec:Object,slot:int):String {
   if(r.isDie)return "已倒下";if(PageCfg.paused)return "已暂停";
   if(slot==4&&giantActive(r))return rec.giantEndAt>0?"还原中":"按 "+(r===GameMain.role2?"8":"R")+" 还原";
   if(r.act_mc is EmperorGuardClip)return "举盾中";
   if(frozen[r])return "时停中";if(cinemaHeld(r))return "封印中";if(r.inAir)return "空中";
   if(rec.cool[slot]>0)return "冷却 "+(rec.cool[slot]/32).toFixed(1)+"s";
   if(r.stateBar.power<skillCost(rec.id,slot))return "能量不足";
   if(tick<rec.castUntil||rec.id<5&&slot==3&&r.state=="attack"&&!(r.act_mc is ArmorMeleeClip))return "出招中";if(r.isHurt)return "受击中";return "可释放";
  }
  private function updateSkillBar(r:*,rec:Object,side:int):void {
   var bar:Sprite=skillBars[side];bar.visible=true;var keys:Array=side==0?["U","I","O","Q","R","H"]:["4","5","6","7","8","0"];
   var compact:Boolean=rec.id==5&&GameManager.playerNum==2;bar.x=(compact?32:68)+side*335;
   for(var slot:int=0;slot<6;slot++){
    var button:Sprite=skillButtons[side][slot];button.visible=slot<skillCount(rec.id);if(!button.visible)continue;
    var state:String=skillStatus(r,rec,slot);var ready:Boolean=state=="可释放"||state.indexOf("还原")>=0&&state!="还原中";
    var size:int=rec.id>=5?46:52;var cost:Number=rec.id==5&&slot==4&&giantActive(r)?0:skillCost(rec.id,slot);
    var cache:Object=skillRender[side][slot];
    var t:TextField=skillLabels[side][slot];
    if(!cache||cache.id!=rec.id||cache.compact!=compact){
     cache={id:rec.id,compact:compact,paint:""};skillRender[side][slot]=cache;
     button.x=slot*(size+(compact?3:6));t.x=2;t.y=2;t.width=size-2;t.height=size-8;
     var format:TextFormat=new TextFormat("Arial",rec.id>=5?9:10,0xECF3F7,true);t.defaultTextFormat=format;t.setTextFormat(format);
    }
    button.buttonMode=ready;
    // Cache stable outlines and text. Redraw cooldown shading only when its
    // displayed pixel height changes, not on every game tick.
    var cover:int=rec.cool[slot]>0&&!(rec.id==5&&slot==4&&giantActive(r))?int(Math.ceil((size-4)*Math.min(1,rec.cool[slot]/skillCooldown(rec.id,slot)))):0;
    var paint:String=ready+":"+cover+":"+cost;
    if(cache.paint!=paint){
     cache.paint=paint;hudPaints++;var g:Graphics=button.graphics;g.clear();g.lineStyle(2,ready?uint(ArmorArt.colors[rec.id]):0x637180,.95);
     g.beginFill(ready?0x143346:0x111D2A,.93);g.drawRect(0,0,size,size);g.endFill();
     g.lineStyle(1,0xE9F4FF,.28);g.drawRect(3,3,size-6,size-6);g.lineStyle();
     if(cover>0){g.beginFill(0x030A13,.7);g.drawRect(2,2,size-4,cover);g.endFill();}
     var cellPitch:Number=rec.id>=5?Math.min(9,(size-10)/Math.ceil(cost/100)):9;
     for(var cell:int=0;cell<Math.ceil(cost/100);cell++){g.beginFill(ready?0x67D9FF:0x4F6D82);g.drawRect(5+cell*cellPitch,size-7,Math.min(6,cellPitch-1)*Math.min(1,cost/100-cell),3);g.endFill();}
    }
    var status:String=rec.id==5&&slot==4&&giantActive(r)?state:rec.cool[slot]>0?(rec.cool[slot]/32).toFixed(1)+"s":state=="可释放"?(cost/100)+" 格":state=="能量不足"?"缺能量":state;
    var text:String=keys[slot]+"  "+status+"\n"+skills[rec.id][slot]+"\n"+(rec.id==5&&slot==1?"时停 3s":rec.id==5&&slot==4?(giantActive(r)?"再次按 "+keys[slot]+" 缩小":"持续至再次按 "+keys[slot]):"伤害 "+skillDamage(rec.id,slot,r));
    if(rec.id>=6){var shortNames:Array=[["火刑剑","火刑快枪","收魔掌","移形换影","天地无极"],["疾影刀","疾影枪","切风腿","疾如风","风林火山"],["爆雷钻","爆雷炮","山海拳","金刚防御","山海巨力"],["炼狱刀","修罗魔匕","百破击","移形换景","神魔灭绝"]];text=keys[slot]+" "+status+"\n"+shortNames[rec.id-6][slot]+"\n"+(slot==3?(rec.id==8?"减伤防御":rec.id==7?"快速闪避":"空间位移"):String(skillDamage(rec.id,slot,r))+" 伤");}
    setLabel(t,text,ready?0xFFF1C6:0xB2C4CE);
   }
  }
  public function emperorGuardHeld(r:*):Boolean {return held[r===GameMain.role2?99:76]===true;}
  private function clearKeys(e:Event):void {if(e)pauseHotkeys={};if(autoCombat)autoCombat.suspend();humanHeld={};for(var charging:* in records)if(charging.act_mc is ArmorMeleeClip&&ArmorMeleeClip(charging.act_mc).isCharging)charging.exitMelee();held={};for(var r:* in records){r.actArr=[];r.actLinkArr=[];if(r is NativeArmorRole)r.clearLocomotionBuffer();}}
  private function originalNormal(r:*):Boolean {
   return r&&!(r is NativeArmorRole)&&["sk_p1","sk_p2","sk_p3","sk_p4","sk_p4_2","sk_p5","sk_k1","sk_k2","sk_k3","sk_k4","sk_k5","sk_fp","sk_fk","sk_turn_p","sk_turn_k","sk_p_dash","sk_jump_p","sk_jump_k"].indexOf(String(r.action))>=0;
  }
  private function cancelOriginalInto(r:*,name:String):void {
   if(r.isDie||r.isHurt||r.inAir||PageCfg.paused||frozen[r]||cinemaHeld(r))return;
   r.actArr=[];r.actLinkArr=[];
   r.onFreezeEnd=null;r.f_frz=-1;r.onActEnd=null;
   if(!r.checkDecPower(r.getSkillPower(name))){r.actCon.doAction("stand");return;}
   // Keep the original action function and energy contract for YL/FY.
   r.actCon.toAction2(name,0);
  }
  private function keyUp(e:KeyboardEvent):void {
   if(e.keyCode==27||e.keyCode==19)delete pauseHotkeys[e.keyCode];
   if(e.keyCode>=49&&e.keyCode<=56&&GameManager.playerNum==2&&hud.visible){e.stopImmediatePropagation();stage.dispatchEvent(new KeyboardEvent(KeyboardEvent.KEY_UP,false,false,0,e.keyCode+48));return;}
   if(!autoDispatch)delete humanHeld[e.keyCode];
   delete held[e.keyCode];
  }
  private function keyDown(e:KeyboardEvent):void {
   if(rewardRequest){e.stopImmediatePropagation();return;}
   if(testPanel&&testPanel.opened){if(e.keyCode==27)trainingOpen(false);e.stopImmediatePropagation();return;}
   var code:int=e.keyCode;if((code==27||code==19)&&hud.visible){if(!pauseHotkeys[code]){pauseHotkeys[code]=true;togglePause();}e.stopImmediatePropagation();return;}
   if(hud.visible&&FrameControl.inPause){e.stopImmediatePropagation();return;}
   if(code>=49&&code<=56&&GameManager.playerNum==2&&hud.visible){e.stopImmediatePropagation();stage.dispatchEvent(new KeyboardEvent(KeyboardEvent.KEY_DOWN,false,false,0,code+48));return;}
   if(!autoDispatch&&hud.visible){humanHeld[code]=true;var manualSide:int=autoKeySide(code);if(manualSide&&autoCombat)autoCombat.manual(manualSide);}
   var wasHeld:Boolean=held[code]==true;held[code]=true;var r:*;var skill:int=-1;
   if(code==85||code==73||code==79||code==81||code==82){r=GameMain.role1;skill=[85,73,79,81,82].indexOf(code);}
   if(code>=100&&code<=104){r=GameMain.role2;skill=code-100;}
   if(code==72&&GameMain.role1&&GameMain.role1.roleName=="EM"){r=GameMain.role1;skill=5;}
   if((code==48||code==96)&&GameManager.playerNum==2&&GameMain.role2&&GameMain.role2.roleName=="EM"){r=GameMain.role2;skill=5;}
   if(r&&r.stage&&ids.indexOf(r.roleName)>1&&skill>=0&&hud.visible){e.stopImmediatePropagation();if(!wasHeld)cast(r,skill);return;}
   if(r&&r.stage&&hud.visible&&skill>=0&&skill<3&&originalNormal(r)){e.stopImmediatePropagation();if(!wasHeld)cancelOriginalInto(r,"sk_s"+(skill+1));return;}
   if(wasHeld&&hud.visible&&([74,75,87,76].indexOf(code)>=0&&GameMain.role1 is NativeArmorRole||[97,98,38,99].indexOf(code)>=0&&GameMain.role2 is NativeArmorRole)){e.stopImmediatePropagation();return;}
   if(!hud.visible||wasHeld)return;
   // Original down -> forward -> punch command, plus Q/7 for direct access.
   for(var side:int=0;side<2;side++){
    r=side==0?GameMain.role1:GameMain.role2;if(!r||!r.stage||!(r is NativeArmorRole))continue;
    var rec:Object=records[r];if(!rec)rec=attach(r,ids.indexOf(r.roleName));var now:int=getTimer();
    var down:int=side==0?83:40;var forward:int=side==0?(r.dir==1?68:65):(r.dir==1?39:37);var punch:int=side==0?74:97;
    if(code==down){rec.downAt=now;rec.forwardAt=-2000;}
    if(code==forward&&now-rec.downAt<650)rec.forwardAt=now;
    if(code==punch&&now-rec.forwardAt<650&&now-rec.downAt<1100){rec.downAt=rec.forwardAt=-2000;if(cast(r,3)){e.stopImmediatePropagation();return;}}
   }
   for(side=0;side<2;side++){
    r=side==0?GameMain.role1:GameMain.role2;
    if(r&&r.stage&&(originalNormal(r)||autoDispatch&&autoNormal(r)&&!(r is NativeArmorRole))&&(code==(side==0?76:99)||code==(side==0?87:38))){
     var escapeAction:String=code==(side==0?76:99)?"dodge_f":"jump";
     if(autoDispatch){
      var escapeDir:int=held[side==0?65:37]?-1:held[side==0?68:39]?1:0;
      // Automated evasion may cancel an advancing normal. Preserve its held
      // retreat direction; a neutral jump would land back in the locked beam.
      if(escapeDir)escapeAction=(code==(side==0?76:99)?"dodge_":"jump_")+(escapeDir==r.dir?"f":"b");
     }
     e.stopImmediatePropagation();cancelOriginalInto(r,escapeAction);return;
    }
    if(!r||!r.stage||!(r is NativeArmorRole))continue;
    if([side==0?65:37,side==0?68:39,side==0?83:40].indexOf(code)>=0&&!PageCfg.paused&&!cinemaHeld(r)&&!frozen[r])r.preferMeleeMovement(code==(side==0?65:37)?-1:code==(side==0?68:39)?1:0);
    var jumpKey:int=side==0?87:38;var dodgeKey:int=side==0?76:99;
    if(code==jumpKey||code==dodgeKey){
     // The inherited input polls held keys once per frame. A short W/Up tap
     // could disappear between polls, especially during crouch or walking.
     e.stopImmediatePropagation();
     if(!cinemaHeld(r)&&!frozen[r]){
      if(!PageCfg.paused&&!r.isDie&&!r.isHurt)r.exitMelee();
      var leftHeld:Boolean=held[side==0?65:37]==true;var rightHeld:Boolean=held[side==0?68:39]==true;
      r.requestLocomotion(code==jumpKey?"jump":"dodge_f",leftHeld!=rightHeld?(rightHeld?1:-1):0);
     }return;
    }
    var pKey:int=side==0?74:97;var kKey:int=side==0?75:98;
    if(code==pKey||code==kKey){e.stopImmediatePropagation();if(!cinemaHeld(r)&&!frozen[r]){
     var low:Boolean=held[side==0?83:40]==true;var forwardHeld:Boolean=held[side==0?(r.dir==1?68:65):(r.dir==1?39:37)]==true&&held[side==0?(r.dir==1?65:68):(r.dir==1?37:39)]!=true;
     if(code==pKey&&!r.inAir&&low)r.requestMartial("sk_crouch_p");else r.requestMelee(code==pKey?"p":"k",forwardHeld&&!low);
    }return;}
   }
  }
  private function togglePause():Boolean {
   if(!GameMain.role1||!GameMain.role1.stage||!hud.visible)return false;
   return Boolean(setPaused(!FrameControl.inPause,"user").paused);
  }
  private function pauseClick(e:MouseEvent):void {
   if(!hud.visible||!pauseButton||!pauseButton.stage||!pauseButton.visible||!PageCfg.gameMenuMc.visible||!pauseButton.isEnabled||testPanel&&testPanel.opened)return;
   var bounds:Rectangle=pauseButton.getBounds(stage);
   if(bounds.contains(e.stageX,e.stageY)){e.stopImmediatePropagation();if(getTimer()-pausePointerReleased>120)togglePause();}
  }
  private function pausePointer(e:MouseEvent):void {
   var inside:Boolean=hud.visible&&pauseButton&&pauseButton.stage&&pauseButton.visible&&PageCfg.gameMenuMc.visible&&pauseButton.isEnabled&&!(testPanel&&testPanel.opened)&&pauseButton.getBounds(stage).contains(e.stageX,e.stageY);
   if(loaderInfo.parameters.armorTest=="1"){pausePointerTrace.push({type:e.type,x:e.stageX,y:e.stageY,inside:inside,enabled:pauseButton?pauseButton.isEnabled:false,target:getQualifiedClassName(e.target)});if(pausePointerTrace.length>12)pausePointerTrace.shift();}
   if(e.type==MouseEvent.MOUSE_DOWN){pausePointerDown=inside;return;}
   // Ruffle can coalesce rapid repeated native button clicks. A complete
   // press/release is still one intent; suppress its later CLICK duplicate.
   if(pausePointerDown&&inside){pausePointerReleased=getTimer();togglePause();}
   pausePointerDown=false;
  }
  private function pauseStagePointer(e:MouseEvent):void {if(e.target===stage)pausePointer(e);}
  private function pauseStageClick(e:MouseEvent):void {if(e.target===stage)pauseClick(e);}
  private function releasePauseKeys():void {
   for each(var code:int in [65,68,87,83,74,75,76,85,73,79,81,82,72,37,39,38,40,97,98,99,100,101,102,103,104,96])stage.dispatchEvent(new KeyboardEvent(KeyboardEvent.KEY_UP,false,false,0,code));
   clearKeys(null);
  }
  public function setPaused(value:Boolean,source:String="user",expectedRevision:int=-1):Object {
   if((rewardRequest||defeatPage)&&source!="scene"&&source!="reward")return pauseState();
   if(source=="focus"&&!value&&(pauseSource!="focus"||expectedRevision!=pauseRevision))return pauseState();
   if(testPanel&&testPanel.opened&&!value&&source!="panel"&&source!="scene")return pauseState();
   if(source!="scene"&&(!GameMain.role1||!GameMain.role1.stage))return pauseState();
   var changed:Boolean=FrameControl.inPause!=value;
   // Use the original engine transition, but request a state instead of
   // blindly toggling from a stale modal callback.
   if(changed&&PageCfg.gameMenuMc)PageCfg.pause();else FrameControl.inPause=value;
   PageCfg.paused=FrameControl.inPause;observedPause=FrameControl.inPause;
   pauseSource=value?source:"";pauseRevision++;
   if(changed&&value)releasePauseKeys();
   syncPauseView(hud.visible);
   return pauseState();
  }
  private function continuePausedGame():void {setPaused(false,"user");stage.focus=stage;}
  private function removePauseDialog():void {
   if(!pauseDialog)return;pauseDialog.onClose=null;pauseDialog.onOk=null;
   if(pauseDialog.parent)pauseDialog.parent.removeChild(pauseDialog);pauseDialog=null;
  }
  private function syncPauseView(playing:Boolean):void {
   var actual:Boolean=FrameControl.inPause;
   if(observedPause!=actual){observedPause=actual;pauseRevision++;pauseSource=actual?"native":"";if(actual)releasePauseKeys();}
   PageCfg.paused=actual;
   var button:* =PageCfg.gameMenuMc?PageCfg.gameMenuMc.pauseBtn:null;
   pauseHit.visible=Boolean(playing&&button&&PageCfg.gameMenuMc.visible&&button.isEnabled&&!(testPanel&&testPanel.opened));
   if(button){
    var newButton:Boolean=pauseButton!==button;
    if(newButton){pauseButton=button;button.onClick=togglePause;}
    // Native hover/down timeline frames recreate the selection mark.
    if(button.selected!=actual)button.selected=actual;
    if(newButton||pauseButtonValue!=actual){button.tooltip=actual?"继续游戏":"暂停游戏";pauseButtonValue=actual;}
    // Preserve the original icon, but keep a stable input surface above its
    // frame-swapped native children so a stationary pointer cannot target a
    // removed child after a pause/resume transition.
    button.mouseEnabled=false;button.mouseChildren=false;
    if(pauseHit.visible){var hitBounds:Rectangle=button.getBounds(this);pauseHit.x=hitBounds.x;pauseHit.y=hitBounds.y;
     var size:String=hitBounds.width+":"+hitBounds.height;if(pauseHitSize!=size){pauseHitSize=size;pauseHit.graphics.clear();pauseHit.graphics.beginFill(0,0.001);pauseHit.graphics.drawRect(0,0,hitBounds.width,hitBounds.height);pauseHit.graphics.endFill();}
    }
   }
   // The original pauseAd() never assigned the name that pause() uses for
   // removal. Retire any orphaned boxes without calling their toggle callback.
   for(var i:int=numChildren-1;i>=0;i--){var child:DisplayObject=getChildAt(i);if(child is MessageBox&&child!==pauseDialog&&MessageBox(child).message=="游戏暂停中"){
    MessageBox(child).onClose=null;MessageBox(child).onOk=null;removeChild(child);
   }}
   var show:Boolean=playing&&actual&&pauseSource!="panel"&&pauseSource!="reward"&&pauseSource!="defeat"&&!(testPanel&&testPanel.opened);
   if(!show){removePauseDialog();return;}
   if(!pauseDialog||!pauseDialog.parent){
    removePauseDialog();pauseDialog=new MessageBox("游戏暂停中",null,continuePausedGame,false);pauseDialog.name="pauseAdMc";
    pauseDialog.okBtn["label"]="继续游戏";addChild(pauseDialog);
   }
   pauseDialog.x=(Cfg.wid-pauseDialog.width)/2;pauseDialog.y=(Cfg.hei-pauseDialog.height)/2;
  }
  private function pauseBounds(object:DisplayObject):Object {
   if(!object||!object.stage)return null;var b:Rectangle=object.getBounds(this);return {x:b.x,y:b.y,width:b.width,height:b.height};
  }
  public function pauseState():Object {
   var button:* =PageCfg.gameMenuMc?PageCfg.gameMenuMc.pauseBtn:null;var count:int=0;
   for(var i:int=0;i<numChildren;i++){var child:DisplayObject=getChildAt(i);if(child is MessageBox&&MessageBox(child).message=="游戏暂停中")count++;}
   return {paused:FrameControl.inPause,pagePaused:PageCfg.paused,buttonSelected:button?button.selected:false,buttonEnabled:button?button.isEnabled:false,button:pauseBounds(button),dialogVisible:Boolean(pauseDialog&&pauseDialog.stage),dialogCount:count,continueButton:pauseDialog?pauseBounds(pauseDialog.okBtn):null,closeButton:pauseDialog?pauseBounds(pauseDialog.closeBtn):null,source:pauseSource,revision:pauseRevision,pointerTrace:pausePointerTrace};
  }
  private function say(text:String):void {popup.text=text;popupTime=42;}
  private function cast(r:*,slot:int):Boolean {
   // The second R press ends the form without spending energy, waiting for
   // the activation cooldown or interrupting the current combat action.
   if(r&&r.stage&&r.roleName=="EM"&&slot==4&&giantActive(r)&&!PageCfg.paused){
    var grown:Object=records[r];if(grown.giantEndAt>0)return false;
    grown.giantEndAt=tick+10;return true;
   }
   // The newest skill intent owns the input immediately. A failed cast
   // still leaves the normal, but never bypasses cost/cooldown/air rules.
   if(r is XingtianRole)return castXingtian(r,slot);
   if(r is NativeArmorRole&&r.stage&&!PageCfg.paused&&!r.isDie&&!r.isHurt&&!frozen[r]&&!cinemaHeld(r)&&slot>=0&&slot<(r.roleName=="EM"?6:4))r.exitMelee();
   if(!r||!r.stage||r.isDie||PageCfg.paused||r.isHurt||r.inAir||frozen[r]||cinemaHeld(r)||r.act_mc is EmperorGuardClip||slot<0||slot>5)return false;
   var index:int=ids.indexOf(r.roleName);if(index<2||slot>=(index==5?6:skillCount(index))||!available[index])return false;var rec:Object=records[r];if(!rec)rec=attach(r,index);
   if(rec.cool[slot]>0||tick<rec.castUntil){if(slot==5&&rec.cool[slot]>0)say("五圣必杀 · 冷却 "+(rec.cool[slot]/32).toFixed(1)+" 秒");return false;}
   var cost:Number=skillCost(index,slot);var energy:Number=r.stateBar.power;if(energy<cost){say("能量不足 · 需要 "+(cost/100)+" 格");return false;}
   if(index<5&&slot==3){
    if((r.state=="attack"||r.f_frz>0)&&!(r.act_mc is ArmorMeleeClip))return false;
    r.cancelMelee();
    r.stateBar.power=cooldownsDisabled?900:energy-cost;rec.cool[slot]=skillCooldown(index,slot);rec.cast=slot;rec.castUntil=tick+18;
    r.actArr=[];r.actLinkArr=[];r.actCon.doAction("canon_3");ArmorAudio.cast(r,slot);popupTime=0;return true;
   }
   var castLife:int=index==5&&slot==5?EmperorFinisher.SAINT_FRAMES:index==5&&slot==2?EmperorFinisher.GATE_FRAMES:[24,64,40,28,48][slot];
   var life:int=index==5&&slot==5?EmperorFinisher.SAINT_LIFE:index==5&&slot==2?EmperorFinisher.GATE_LIFE:[30,96,48,88,58][slot];
   var hitAt:int=index==5&&slot==5?EmperorFinisher.SAINT_SWORD_HIT:index==5&&slot==1?12:index==5&&slot==2?EmperorFinisher.GATE_CHARGE:[10,32,18,8,24][slot];
   r.cancelMelee();
   r.stateBar.power=cooldownsDisabled?900:energy-cost;rec.cool[slot]=skillCooldown(index,slot);rec.cast=slot;rec.castUntil=tick+castLife;
   r.actArr=[];r.actLinkArr=[];r.actCon.doAction("canon_"+slot);
   if(r.act_mc is ArmorActionClip)ArmorActionClip(r.act_mc).configureDefense(index==5,slot);
   ArmorAudio.cast(r,slot);
   var effect:Sprite=new Sprite();r.char_ld.addChild(effect);effect.mouseEnabled=false;
   var effectClass:Class=getDefinitionByName(ids[index]+"_effect_"+slot) as Class;var picture:MovieClip=new effectClass();picture.stop();effect.addChild(picture);
   var seal:MovieClip=null;if((slot==1||slot==2)&&(index==2||index==4)){var sealClass:Class=getDefinitionByName(ids[index]+(slot==1?"_effect_seal":"_effect_finisher_seal")) as Class;seal=new sealClass();seal.stop();seal.blendMode=BlendMode.ADD;effect.addChild(seal);}
   picture.blendMode=BlendMode.ADD;
   if(index==3)picture.filters=[new ColorMatrixFilter([.18,0,0,0,0,.65,.65,.2,0,0,.18,.25,.18,0,0,0,0,0,1,0])];
   if(index==4)picture.filters=[new ColorMatrixFilter([.7,.3,0,0,0,.75,.3,0,0,0,.8,.3,.1,0,0,0,0,0,1,0])];
   if(index==5)picture.filters=[new ColorMatrixFilter([1,0,0,0,0,.72,.3,0,0,0,.12,0,.12,0,0,0,0,0,1,0])];
   var cinema:ArmorCinematic=new ArmorCinematic(r,index,slot,life,hitAt);
   var sequence:EmperorFinisher=index==5&&(slot==2||slot==5)?new EmperorFinisher(r,slot==5,cinema,giantActive(r)?2:1):null;
   effects.push({sequence:sequence,cinema:cinema,sprite:effect,picture:picture,seal:seal,role:r,id:index,slot:slot,x:r.px,y:r.py+r.pz,dir:r.dir,start:tick,hitAt:hitAt,life:life,castLife:castLife,launch:-1,hitbox:null,contacts:0,ranged:(slot==1&&index!=5)||slot==3,stasis:false});
   popupTime=0;return true;
  }
  private function castXingtian(r:*,slot:int):Boolean {
   if(slot<0||slot>=5||!r||!r.stage||r.isDie||PageCfg.paused||r.isHurt||r.inAir||frozen[r]||cinemaHeld(r))return false;
   var index:int=ids.indexOf(r.roleName);var rec:Object=records[r];if(!rec)rec=attach(r,index);
   var data:Object=XingtianData.skill(r.roleName,slot);
   if(rec.cool[slot]>0||tick<rec.castUntil)return false;
   if(r.stateBar.power<data.cost){say("意能不足 · 需要 "+(data.cost/100)+" 格");return false;}
   if(r.state=="attack"&&!(r.act_mc is ArmorMeleeClip))return false;
   r.exitMelee();r.cancelMelee();r.moveCon.clearVar();r.actArr=[];r.actLinkArr=[];
   r.stateBar.power=cooldownsDisabled?900:r.stateBar.power-data.cost;rec.cool[slot]=skillCooldown(index,slot);rec.cast=slot;rec.castUntil=tick+int(data.frames);
   if(r.roleName=="JG"&&slot==3)rec.shieldUntil=tick+64;
   r.actCon.doAction("canon_"+slot);xingtianEffects.push(new XingtianSkill(r,slot));popupTime=0;return true;
  }
  private function updateXingtian():void {
   for(var i:int=xingtianEffects.length-1;i>=0;i--){var xe:XingtianSkill=xingtianEffects[i];xe.step();if(xe.done){xingtianLog.push(xe.snapshot());if(xingtianLog.length>24)xingtianLog.shift();xingtianEffects.splice(i,1);}}
  }
  private function xingtianSnapshots():Array {var a:Array=[];for each(var xe:XingtianSkill in xingtianEffects)a.push(xe.snapshot());return a;}
  private function disposeEffect(ef:Object):void {if(ef.sequence){sequenceLog.push(ef.sequence.snapshot());if(sequenceLog.length>12)sequenceLog.shift();ef.sequence.dispose();}if(ef.hitbox)ef.hitbox.dispose();ArmorDisplay.release(ef.sprite);ef.cinema.dispose();}
  public function interruptEmperorSkill(r:*):void {
   for each(var xe:XingtianSkill in xingtianEffects)if(xe.role===r)xe.dispose();
   for(var i:int=effects.length-1;i>=0;i--)if(effects[i].role===r){disposeEffect(effects[i]);effects.splice(i,1);}
   if(effects.length==0&&GameMain.sceneView_mc)GameMain.sceneView_mc.showAllLayers();
   var rec:Object=records[r];if(rec){rec.cast=-1;rec.castUntil=tick;}
  }
  private function updateEffects():void {
   var hadEffects:Boolean=effects.length>0;
   if(hadEffects&&GameMain.sceneView_mc)GameMain.sceneView_mc.hideLayersExcept(GameMain.view_ld);
   for(var n:int=effects.length-1;n>=0;n--){
    var ef:Object=effects[n];var r:* =ef.role;var age:int=tick-ef.start;var s:Sprite=ef.sprite;
    var interrupted:Boolean=String(r.action).indexOf("hurt_")==0||String(r.action).indexOf("down")==0;
    if(age>ef.life||!s.stage||r.isDie||(interrupted&&(ef.launch<0||!ef.ranged))){disposeEffect(ef);effects.splice(n,1);continue;}
    if(frozen[r]||cinemaHeld(r)){ef.start++;if(ef.launch>=0)ef.launch++;continue;}
    if(ef.sequence){ef.picture.visible=false;ef.sequence.update(age);ef.cinema.update(age);ef.cinema.phase=ef.sequence.phase;ef.contacts=ef.sequence.contacts+(ef.sequence.hitbox?ef.sequence.hitbox.contacts:0);continue;}
    var pose:int=r.action=="canon_"+ef.slot?r.act_mc.currentFrame:age;
    // Drive the sword approach once per game tick. Solid bodies and level
    // bounds still resolve through the normal movement controller.
    if(ef.id==5&&(ef.slot==0||ef.slot==3)&&!interrupted&&r.action=="canon_"+ef.slot){
     var stepKey:int=age-3;var drive:Array=ef.slot==0?[8,14,22,28,26,18]:[2,3,5,6,4];
     if(stepKey>=0&&stepKey<drive.length)r.moveCon.doMoveX(ArmorCollision.limit(r,ef.dir*Number(drive[stepKey])));
    }
    if(ef.launch<0&&(pose>=ef.hitAt||age>=ef.hitAt)){
     ef.launch=tick;ef.x=r.px;ef.y=r.py+r.pz;
     ArmorAudio.release(r,ef.slot);
     if(ef.id==5&&ef.slot==4)activateGiant(r);
     if(!(ef.id==5&&ef.slot==1))ef.hitbox=new ArmorHitbox(r,skillDamage(ef.id,ef.slot,r),ef.slot>=2);
    }
    if(ef.slot==2&&ef.id!=5&&age>6&&age<=24&&!interrupted){r.moveCon.doMoveX(ef.dir*(ef.id==3?6:3));}
    if(!ef.ranged){ef.x=r.px;ef.y=r.py+r.pz;}
    s.x=ef.x;s.y=ef.y;var sizeBoost:Number=emperorEffectScale(r);s.scaleX=ef.dir*1.2*sizeBoost;s.scaleY=1.2*sizeBoost;
    var travel:int=ef.launch<0?-1:tick-ef.launch;var picture:MovieClip=ef.picture;
    picture.visible=travel>=0&&!(ef.id==5&&ef.slot==1);
    picture.gotoAndStop(1+Math.max(0,travel)%picture.totalFrames);
    picture.x=ef.ranged?((ef.id==3&&ef.slot==1?138:ef.id==5&&ef.slot==3?110:70)+Math.max(0,travel)*(ef.slot==3?15:12))/1.2:75;
    picture.y=ef.ranged?(ef.id==5&&ef.slot==3?-94:-55):ef.slot==2?(ef.id==2?-110:-72):-65;
    if(ef.id==5&&(ef.slot==2||ef.slot==4)){picture.scaleX=2.4;picture.scaleY=1.8;}
    if(ef.id==5&&ef.slot==4){picture.x=0;picture.y=-8;picture.scaleX=7.5;picture.scaleY=.65;}
    if(ef.seal){ef.seal.visible=ef.launch<0;ef.seal.x=70;ef.seal.y=-75;ef.seal.alpha=Math.min(1,age/5);ef.seal.gotoAndStop(Math.min(ef.seal.totalFrames,age+1));}
    ef.cinema.update(ef.launch<0?Math.min(age,ef.hitAt-1):ef.hitAt+travel);
    if(ef.hitbox){
     if(ef.ranged){var box:Rectangle=picture.getBounds(r.char_ld);box.inflate(10,18);ef.hitbox.place(box.x,box.y,0,0,Math.max(60,box.width),Math.max(95,box.height));}
     else {var reach:Number=(ef.id==5&&ef.slot==4?330:ef.id==5&&ef.slot==2?390:ef.slot==0?185:ef.id==3?140:210)*sizeBoost;var both:Boolean=ef.id==5&&(ef.slot==2||ef.slot==4);ef.hitbox.place(r.px,r.py+r.pz,both?-reach:ef.dir==1?-24*sizeBoost:-reach,-155*sizeBoost,both?reach*2:reach+24*sizeBoost,175*sizeBoost);}
     ef.contacts=ef.hitbox.contacts;
    }
    if(ef.id==5&&ef.slot==1&&ef.launch>=0&&!ef.stasis){
     ef.stasis=true;for each(var enemy:* in r.oppArr)if(enemy&&!enemy.isDie&&Math.abs(enemy.px-r.px)<=420&&Math.abs(enemy.pz-r.pz)<=Cfg.offsetZ_attack){freezeEnemy(enemy);ef.contacts++;}
     if(ef.contacts==0)say("禅定印 · 范围内暂无目标");
    }
   }
   if(hadEffects&&effects.length==0&&GameMain.sceneView_mc)GameMain.sceneView_mc.showAllLayers();
  }
  private function cinemaHeld(r:*):Boolean {for each(var xe:XingtianSkill in xingtianEffects)if(xe.role===r&&!xe.done&&xe.slot==4)return true;for each(var ef:Object in effects)if(ef.sequence&&ef.sequence.holds(r))return true;return false;}
  public function emperorPulseHeld(r:*):Boolean {return held[r===GameMain.role2?98:75]==true;}
  public function emperorPulse(r:*,hit:Object):void {
   if(!r||r.isDie||!hit.area||(pulseHits[hit.area]!=null&&tick-int(pulseHits[hit.area])<6)||PageCfg.paused)return;
   pulseHits[hit.area]=tick;
   var rate:Number=r.roleData.actList[r.action].damageRate;
   // Profile damage is an integer HP amount. Round after converting native
   // damage units so 115 cannot become 114.999... and lose a point in LifeControl.
   var amount:Number=Math.max(55,Math.round(Number(hit.damage)*Cfg.damage*rate));
   var charged:Number=hit.charge?Math.min(1,Number(hit.charge)/64):0;amount=Math.round(amount*(1+charged));
   var pulse:EmperorPulse=new EmperorPulse(r,amount,hit.hand,1+charged*1.6,int(hit.visualPhase));pulses.push(pulse);
   pulseLog.push({charge:charged,size:1+charged*1.6,action:r.action,frame:r.act_mc.currentFrame,x:pulse.originX,y:pulse.originY,actorX:r.px,actorY:r.py+r.pz,scale:r.scale,dir:r.dir,damage:amount,tick:tick});if(pulseLog.length>24)pulseLog.shift();
  }
  private function updatePulses():void {
   for(var i:int=pulses.length-1;i>=0;i--){var pulse:EmperorPulse=pulses[i];if(frozen[pulse.role]||cinemaHeld(pulse.role))continue;if(!pulse.update()){pulse.dispose();pulses.splice(i,1);}}
   for(i=smallShots.length-1;i>=0;i--){var shot:ArmorProjectile=smallShots[i];if(frozen[shot.role]||cinemaHeld(shot.role))continue;if(!shot.update()){smallLog.push(shot.snapshot());if(smallLog.length>24)smallLog.shift();shot.dispose();smallShots.splice(i,1);}}
  }
  public function smallProjectile(r:*):void {
   var index:int=ids.indexOf(r.roleName);if(index<2||index>4||r.isDie||!r.stage)return;
   ArmorAudio.release(r,3);
   smallShots.push(new ArmorProjectile(r,index,skillDamage(index,3,r)));
  }
  private function freezeEnemy(enemy:*):void {
   var entry:Object=frozen[enemy];
   if(!entry)entry={until:tick+96,clip:enemy.act_mc,frame:enemy.act_mc.currentFrame,x:enemy.px,y:enemy.py,color:enemy.act_mc.transform.colorTransform};
   entry.until=tick+96;frozen[enemy]=entry;enemy.f_frz=Math.max(enemy.f_frz,2);enemy.act_mc.stop();
  }
  private function thaw(enemy:*,entry:Object):void {
   if(entry.clip)entry.clip.transform.colorTransform=entry.color;
   if(enemy&&enemy.stage&&!enemy.isDie){if(enemy.f_frz<=2)enemy.f_frz=-1;enemy.act_mc.play();}
   delete frozen[enemy];
  }
  private function updateStasis():void {
   for(var enemy:* in frozen){
    var entry:Object=frozen[enemy];
    if(!enemy.stage||enemy.isDie||tick>=entry.until){thaw(enemy,entry);continue;}
    if(enemy.act_mc!==entry.clip){entry.clip.transform.colorTransform=entry.color;entry.clip=enemy.act_mc;entry.frame=enemy.act_mc.currentFrame;entry.color=enemy.act_mc.transform.colorTransform;}
    enemy.f_frz=Math.max(enemy.f_frz,2);enemy.px=entry.x;enemy.py=entry.y;enemy.setPos(enemy.px,enemy.py);enemy.act_mc.gotoAndStop(entry.frame);
    enemy.act_mc.transform.colorTransform=new ColorTransform(.7,.85,1,1,30,30,40,0);
   }
  }
  private function clearEffects(preserveGiant:Boolean=false):void {for each(var xe:XingtianSkill in xingtianEffects)xe.dispose();xingtianEffects=[];for each(var shot:ArmorProjectile in smallShots)shot.dispose();smallShots=[];for each(var pulse:EmperorPulse in pulses)pulse.dispose();pulses=[];pulseHits=new Dictionary(true);if(!preserveGiant)for(var owner:* in records)endGiant(owner,records[owner]);if(effects.length&&GameMain.sceneView_mc)GameMain.sceneView_mc.showAllLayers();for each(var ef:Object in effects)disposeEffect(ef);effects=[];for(var enemy:* in frozen)thaw(enemy,frozen[enemy]);}
  private function giantActive(r:*):Boolean {var rec:Object=records[r];return rec&&r.roleName=="EM"&&!r.isDie&&rec.avatar!=null;}
  // Follow the live body through both growth and reversion, not a Boolean jump.
  public static function emperorEffectScale(r:*):Number {return r&&r.roleName=="EM"?r.scale/1.2:1;}
  private function activateGiant(r:*):void {
   var rec:Object=records[r];if(!rec||r.isDie)return;
   rec.giantStarted=tick;rec.giantEndAt=0;rec.avatar=new ArmorAvatar(r);
   r.scale=2.16;r.damageRate=9;
   for(var key:String in r.roleData.actList)if(key.indexOf("sk_")==0)r.roleData.actList[key].damageRate=9;
   updateGiant(r,rec);
  }
  private function updateGiant(r:*,rec:Object):void {
   if(!rec.avatar)return;
   if(!r.stage||r.isDie||rec.giantEndAt>0&&tick>=rec.giantEndAt){endGiant(r,rec);return;}
   var growth:Number=rec.giantEndAt>0?Math.max(0,(rec.giantEndAt-tick)/10):Math.min(1,(tick-rec.giantStarted+1)/8);
   r.scale=1.2+.96*growth;
   r.act_mc.scaleX=r.scale*r.dir;r.act_mc.scaleY=r.scale;
   rec.avatar.update(tick-rec.giantStarted,rec.giantEndAt>0?Math.ceil((rec.giantEndAt-tick)*1.6):1000000);
  }
  private function endGiant(r:*,rec:Object):void {
   if(!rec||!rec.avatar)return;rec.avatar.dispose();rec.avatar=null;rec.giantEndAt=0;
   r.scale=1.2;r.damageRate=4.5;
   for(var key:String in r.roleData.actList)if(key.indexOf("sk_")==0)r.roleData.actList[key].damageRate=4.5;
   if(r.act_mc){r.act_mc.scaleX=r.scale*r.dir;r.act_mc.scaleY=r.scale;}
  }
  public function trainingOpen(open:Boolean=true):Object {
   if(!testPanel||open&&(!GameMain.role1||!GameMain.role1.stage||!hud.visible))return {open:false};
   if(open==testPanel.opened)return testPanel.snapshot();
   if(!open)return trainingShow(false);
   requestReward("training");return testPanel.snapshot();
  }
  private function requestReward(kind:String):void {
   if(rewardRequest)return;
   var owns:Boolean=kind=="training"&&!FrameControl.inPause;
   if(owns)setPaused(true,"reward");
   var ticket:int=++rewardSerial;
   rewardRequest={ticket:ticket,kind:kind,scene:GameMain.self,page:PageCfg.currentPage,revision:pauseRevision,owns:owns};
   if(ExternalInterface.available)try {
    if(ExternalInterface.call("armorRequestReward",kind,ticket)===true)return;
   }catch(adError:Error){}
   rewardDecision(ticket,false);campaignNotice("当前环境暂不支持视频广告");
  }
  private function rewardPending(ticket:int):Boolean {
   var r:Object=rewardRequest;
   return Boolean(r&&r.ticket==ticket&&r.scene===GameMain.self&&r.page===PageCfg.currentPage&&
    r.revision==pauseRevision&&FrameControl.inPause&&(r.kind=="revive"?defeatPage!=null:hud.visible&&GameMain.role1&&GameMain.role1.stage));
  }
  private function rewardDecision(ticket:int,watched:Boolean):Boolean {
   if(!rewardRequest||ticket!=rewardRequest.ticket)return false;
   var valid:Boolean=rewardPending(ticket);var r:Object=rewardRequest;rewardRequest=null;
   if(!valid)return false;
   if(r.owns)setPaused(false,"reward");
   if(!watched){stage.focus=stage;return false;}
   if(r.kind=="revive")reviveTeam();else trainingShow(true);
   return true;
  }
  private function trainingShow(open:Boolean):Object {
   if(open){
    // Release native key state before taking focus. A held movement key cannot stick on close.
    releasePauseKeys();resumeAfterPanel=!FrameControl.inPause;if(resumeAfterPanel)setPaused(true,"panel");
   }
   testPanel.show(open);
   if(!open&&resumeAfterPanel&&FrameControl.inPause)setPaused(false,"panel");
   if(!open){resumeAfterPanel=false;stage.focus=stage;if(ExternalInterface.available)try{ExternalInterface.call("armorMusicClose");}catch(musicError:Error){}}
   syncPauseView(hud.visible);
   return testPanel.snapshot();
  }
  private function nativeKeys(index:int,side:int):String {
   var p:String=side==0?"J":"1";var k:String=side==0?"K":"2";var d:String=side==0?"S":"↓";
   var head:String=side==0?"J 拳  K 腿  L 闪避  W 跳跃  S 蹲下\nU 技能1  I 技能2  O 技能3":"1 拳  2 腿  3 闪避  ↑ 跳跃  ↓ 蹲下\n4 技能1  5 技能2  6 技能3";
   var special:String=index==1?d+"→前→"+p+" 风鹰环  "+d+"+"+p+" / "+k+" 环招":d+"+"+p+" 烈焰飞镖  "+d+"+"+k+" 回旋腿";
   return head+"\n"+special+"\n前+"+p+" / "+k+" 前攻  前前+"+p+" / "+k+" 冲击\n"+d+"→前/后→"+p+" / "+k+" 拳腿派生"+(index==1?"\n"+d+"→"+d+"→"+p+" / "+k+" 重击派生":"")+"\n前/后随朝向；空中按拳/腿；连按续招";
  }
  private function clearRoleCooldown(r:*,rec:Object):void {
   if(rec)for(var i:int=0;i<rec.cool.length;i++)rec.cool[i]=0;
   if(r.roleName=="EM")r.resetGuardCooldown();
   if(r.roleName=="XA")r.resetTeleportCooldown();
  }
  public function trainingCooldown(disabled:Boolean):Boolean {
   cooldownsDisabled=disabled;
   try {var settings:SharedObject=SharedObject.getLocal("armorTrainingSettings","/");settings.data.unlimited=disabled;settings.flush();}catch(storageError:Error){}
   if(disabled)for each(var r:* in [GameMain.role1,GameMain.role2])if(r&&r.stage){clearRoleCooldown(r,records[r]);if(r.stateBar)r.stateBar.power=900;}
   if(testPanel&&testPanel.opened)testPanel.draw();return cooldownsDisabled;
  }
  private function autoKeySide(code:int):int {
   if([65,68,87,83,74,75,76,85,73,79,81,82,72].indexOf(code)>=0)return 1;
   if([37,39,38,40,97,98,99,100,101,102,103,104,96,48].indexOf(code)>=0)return 2;
   return 0;
  }
  public function autoHumanHeld(side:int):Boolean {for(var code:String in humanHeld)if(humanHeld[code]&&autoKeySide(int(code))==side)return true;return false;}
  public function autoInput(code:int,down:Boolean):void {
   // An automatic key-up must never release a key the human is still holding.
   if(!down&&humanHeld[code])return;
   autoDispatch=true;
   try {stage.dispatchEvent(new KeyboardEvent(down?KeyboardEvent.KEY_DOWN:KeyboardEvent.KEY_UP,false,false,0,code));}finally {autoDispatch=false;}
  }
  public function autoState():Object {return autoCombat?autoCombat.snapshot():{players:[],pickups:[]};}
  public function autoWaveRoute():Object {
   return trainingEncounter||PageCfg.gameMode=="pk"?null:DarkCampaign.autoRoute();
  }
  public static function nextEnemyAction(controller:*,actor:*,next:String):String {
   if(controller)return controller.checkAct();
   // Dark armor drives its own AI. Let the native clip finish its recovery
   // before that AI chooses another attack.
   actor.toAction_link(next);
   return null;
  }
  public function trainingAuto(side:int=1,enabled:Boolean=true,mode:String="battle"):Object {
   if(autoCombat&&autoCombat.setEnabled(side,enabled,mode)&&mode=="campaign")trainingEncounter=false;
   if(testPanel&&testPanel.opened)testPanel.draw();return autoState();
  }
  public function autoCampaignActive():Boolean {return autoCombat&&autoCombat.campaignActive();}
  public function autoCampaignAtExit(x:Number):Boolean {return autoCombat&&autoCombat.campaignAtExit(x);}
  public function autoAvailable(r:*):Boolean {return r&&r.stage&&!r.isDie&&!r.isHurt&&!PageCfg.paused&&!frozen[r]&&!cinemaHeld(r)&&r.inControl;}
  public function autoNormal(r:*):Boolean {return r&&(r.act_mc is ArmorMeleeClip||originalNormal(r)||!(r is NativeArmorRole)&&["sk_dfk","sk_fdfk"].indexOf(String(r.action))>=0);}
  public function autoCanAct(r:*):Boolean {return autoAvailable(r)&&r.f_frz<=0&&!r.inAir&&!(r.act_mc is EmperorGuardClip)&&(r.state!="attack"||autoNormal(r));}
  public function autoDamageMultiplier(r:*):Number {return guardMultiplier(r);}
  public function autoSkillOptions(r:*,planning:Boolean=false):Array {
   var result:Array=[];if(!autoCanAct(r)||!planning&&r.state=="attack")return result;
   var id:int=ids.indexOf(r.roleName);var rec:Object=records[r];
   if(id<2){
    var nativeNames:Array=id==0?["烈焰刀","烈焰镖","封魔斩"]:["风鹰剑","风鹰弩","穿风刺"];
    for(var n:int=0;n<3;n++){var cost:int=r.getSkillPower("sk_s"+(n+1));result.push({slot:n,cost:cost,ready:r.stateBar.power>=cost,name:nativeNames[n]});}
   }else if(rec)for(n=0;n<(id==5?6:skillCount(id));n++)result.push({slot:n,cost:skillCost(id,n),ready:skillStatus(r,rec,n)=="可释放",name:skills[id][n]});
   return result;
  }
  private function testDrop(kind:String="power2",x:Number=420):void {
   if(!ItemControl.itemData[kind]||kind=="none"||!GameMain.role1||!GameMain.role1.stage)return;
   ItemControl.addItem(kind,{px:x,py:GameMain.landY});
  }
  private function trainingRole(side:int):* {return side==2&&GameManager.playerNum==2?GameMain.role2:GameMain.role1;}
  public function trainingInfo(side:int=1,rank:int=1):Object {
   var r:* =trainingRole(side);var counts:Object={};var total:int=0;
   for each(var e:* in GameMain.enemyArr)if(e&&e.stage&&!e.isDie){total++;var level:int=trainingEnemies[e]?trainingEnemies[e].rank:1;if(level==rank)counts[e.roleName]=int(counts[e.roleName])+1;}
   var monsters:Array=[];for each(var id:String in trainingKinds)monsters.push({id:id,name:Cfg.enemyData[id].showName,count:int(counts[id]),baseHp:Cfg.enemyData[id].life});
   var choices:Array=[];var index:int=r?ids.indexOf(r.roleName):-1;
   if(index>=2){
    for(var i:int=0;i<(index==5?6:skillCount(index));i++)choices.push({name:skills[index][i],key:"canon:"+i});
    choices.push({name:"拳招起手",key:"melee:p"},{name:index==5?"轰能拳":"腿招起手",key:"melee:k"},
     {name:r.roleData.actList.sk_crouch_p.intro,key:"martial:sk_crouch_p"},{name:r.roleData.actList.sk_step_p.intro,key:"martial:sk_step_p"},
     {name:r.roleData.actList.sk_step_k.intro,key:"martial:sk_step_k"});
    choices.push({name:"下蹲 · "+(side==2?"↓":"S"),key:"basic:squat"},{name:"跳跃 · "+(side==2?"↑":"W"),key:"basic:jump"},{name:(index==5?"极光盾 · ":index==4?"瞬移 · ":"闪避 · ")+(side==2?"3":"L"),key:"basic:dodge_f"});
   }else if(index>=0){
    choices=[{name:"U · 原版技能 1",key:"native:sk_s1"},{name:"I · 原版技能 2",key:"native:sk_s2"},{name:"O · 原版技能 3",key:"native:sk_s3"},
     {name:index==1?"风鹰环":"烈焰飞镖",key:index==1?"native:sk_quan1":"native:sk_biao"},{name:"拳招起手",key:"native:sk_p1"},{name:"腿招起手",key:"native:sk_k1"}];
   }
   return {role:index>=0?names[index]:"未进入对局",hasP2:GameManager.playerNum==2,monsters:monsters,total:total,skills:choices,panel:testPanel?testPanel.snapshot():null};
  }
  public function trainingStages():Object {return DarkCampaign.levelInfo();}
  public function trainingStage(level:int):Object {
   if(level<1||level>DarkCampaign.MAX_LEVEL)return {ok:false,message:"请选择第 1—24 关"};
   if(PageCfg.gameMode=="pk")return {ok:false,message:"请在单人闯关或双人合作中选择关卡"};
   var first:int=GameMain.role1?ids.indexOf(GameMain.role1.roleName):-1;
   var second:int=GameManager.playerNum==2&&GameMain.role2?ids.indexOf(GameMain.role2.roleName):1;
   if(first<0||second<0)return {ok:false,message:"请先进入对局"};
   var mode:String=GameManager.playerNum==2?"double":"story";
   startMatch(first,mode,second,level);return {ok:true,level:level};
  }
  public function trainingMonster(id:String,rank:int=1,delta:int=1):String {
   var r:* =GameMain.role1;if(!r||!r.stage||rank<1||rank>3||delta==0)return "请先进入对局";
   if(trainingKinds.indexOf(id)<0||!enemyAssetsReady(id))return "该怪兽的动作资源未提供，无法添加";
   if(delta>0&&!DarkCampaign.allowsEnemy(id))return DarkCampaign.finalShadowStage()?"第 24 关只能添加暗影黑魔兽":"本关不能添加这种怪兽";
   trainingEncounter=true;var e:*;var count:int=0;
   if(delta<0){
    for each(e in GameMain.enemyArr.concat())if(e&&e.stage&&!e.isDie&&e.roleName==id&&(trainingEnemies[e]?trainingEnemies[e].rank:1)==rank){
     if(e===shadow)shadow=null;e.remove();delete trainingEnemies[e];return "已移除 1 只"+Cfg.enemyData[id].showName;
    }
    return "该强度的怪兽数量已为 0";
   }
   for each(e in GameMain.enemyArr)if(e&&e.stage&&!e.isDie)count++;
   if(count>=20)return "场上已达 20 只，请先减少怪兽";
   var distance:Number=r.dir*(170+count%4*72);var legal:Number=Number(ArmorArena.check(r,distance));
   if(Math.abs(legal)<100)legal=Number(ArmorArena.check(r,-distance));
   e=GameMain.self.addEnemy(id,r.px+legal,r.py,-(legal>=0?1:-1));
   var hpScale:Number=[1,2,4][rank-1];var attackScale:Number=[1,1.35,1.8][rank-1];
   e.lifeCon.lifeMax=Number(Cfg.enemyData[id].life)*hpScale;e.lifeCon.life=e.lifeCon.lifeMax;
   for(var action:String in e.roleData.actList){var move:Object=e.roleData.actList[action];move.damageRate=(move.damageRate?Number(move.damageRate):1)*attackScale;}
   if(e is ShadowBoss){shadow=e as ShadowBoss;shadow.trainingPower=attackScale;}
   trainingEnemies[e]={rank:rank};observeHealth(e);return "已增加"+["原级","强化","狂暴"][rank-1]+" "+Cfg.enemyData[id].showName;
  }
  private function enemyAssetsReady(id:String):Boolean {
   var data:Object=Cfg.enemyData[id];if(!data||!GameMain.roleClassMap[data.mc]||!isFinite(Number(data.life))||Number(data.life)<=0)return false;
   // The native factory registers its actor before loading the first clip.
   // Reject incomplete resources before it can leave a half-created enemy.
   try {
    if(!(getDefinitionByName(data.mc+"_stand") is Class)||!(getDefinitionByName(data.mc+"_die") is Class))return false;
    if(data.startAction&&!(getDefinitionByName(data.mc+"_"+data.startAction) is Class))return false;
   }catch(error:Error){return false;}
   return true;
  }
  public function trainingClear():String {
   trainingEncounter=true;if(bossChallenge)bossSpawned=true;
   for each(var e:* in GameMain.enemyArr.concat())if(e&&e.stage)e.remove();
   shadow=null;trainingEnemies=new Dictionary(true);return "已清空场上怪兽";
  }
  public function trainingRestore(side:int=1):String {
   var r:* =trainingRole(side);if(!r||!r.stage)return "请先进入对局";if(r.isDie)return "铠甲已倒下，请重新开局";
   r.lifeCon.life=r.lifeCon.lifeMax;r.stateBar.power=900;var rec:Object=records[r];if(rec)rec.cool=[0,0,0,0,0,0];
   if(r.roleName=="EM")r.resetGuardCooldown();
   if(r.roleName=="XA")r.resetTeleportCooldown();
   return names[ids.indexOf(r.roleName)]+"已恢复生命、能量和冷却";
  }
  public function trainingCast(key:String,side:int=1):String {
   var r:* =trainingRole(side);if(!r||!r.stage||r.isDie)return "铠甲已倒下，请重新开局";
   var list:Array=trainingInfo(side).skills;var valid:Boolean=false;for each(var choice:Object in list)if(choice.key==key)valid=true;
   if(!valid)return "当前铠甲没有该技能";
   clearEffects(true);r.actArr=[];r.actLinkArr=[];r.moveCon.clearVar();r.f_frz=-1;r.onFreezeEnd=null;r.pz=0;r.inAir=false;r.setPos(r.px,r.py);r.actCon.doAction("stand");
   var index:int=ids.indexOf(r.roleName);var rec:Object=records[r];if(!rec)rec=attach(r,index);rec.castUntil=0;rec.cool=[0,0,0,0,0,0];r.stateBar.power=900;
   if(r.roleName=="EM")r.resetGuardCooldown();
   if(r.roleName=="XA")r.resetTeleportCooldown();
   trainingOpen(false);if(FrameControl.inPause)setPaused(false,"user");
   var parts:Array=key.split(":");var ok:Boolean=true;
   if(parts[0]=="canon"){
    var slot:int=int(parts[1]);
    ok=cast(r,slot);
   }else if(parts[0]=="melee")ok=r.requestMelee(parts[1]);
   else if(parts[0]=="martial")ok=r.requestMartial(parts[1]);
   else if(parts[0]=="basic"){
    var code:int=parts[1]=="squat"?(side==2?40:83):parts[1]=="jump"?(side==2?38:87):(side==2?99:76);
    stage.dispatchEvent(new KeyboardEvent(KeyboardEvent.KEY_DOWN,false,false,0,code));
    setTimeout(releaseTrainingKey,parts[1]=="squat"?700:100,code);
   }
   else r.actCon.doAction(parts[1]);
   if(!ok){trainingShow(true);return "当前状态暂时无法释放";}return "已释放";
  }
  private function releaseTrainingKey(code:int):void {stage.dispatchEvent(new KeyboardEvent(KeyboardEvent.KEY_UP,false,false,0,code));}
  private function testSkill(slot:int,side:int=1):Boolean {return cast(side==2?GameMain.role2:GameMain.role1,slot);}
  private function testAction(name:String,side:int=1):Object {
   var r:* =trainingRole(side);if(!r||!r.stage||!r.roleData.actList[name])return null;
   r.moveCon.clearVar();r.actArr=[];r.actLinkArr=[];r.f_frz=-1;r.actCon.doAction(name);return roleSnapshot(r);
  }
  public function guardMultiplier(r:*):Number {if(r&&r.roleName=="EM")return .15;var rec:Object=records[r];return (r&&r.roleName=="JG"? .72:r&&r.roleName=="XL"? .5:r&&r.roleName=="FYA"?1.08:r&&r.roleName=="HX"? .9:1)*(rec && tick<rec.shieldUntil ? 0.35 : 1);}
  public function armorImpact(r:*):void {var rec:Object=records[r];if(rec)rec.armorFlash=tick+8;}
  private function testPosition(x:Number,y:Number=370,side:int=1):void {var r:* =side==2?GameMain.role2:GameMain.role1;if(r&&r.stage){r.moveCon.clearVar();r.px=x;r.py=y;r.setPos(x,y);r.f_frz=-1;}}
  private function testHit(amount:Number,side:int=1):void {
   var r:* =side==2?GameMain.role2:GameMain.role1;if(!r||!r.stage)return;
   r.doHurt({damage:amount,damageRate:1,hitLevel:3,hitPos:4,hitState1:"far1",hitState2:"far1",hitState3:"far1",hitState4:"far1",stopTime:12,Vx:35,Vy:25,Va:-999,Vg:-999,hitFire:"",hitEff:"",area:r.act_mc.body_mc},-r.dir);r.setFreeze(12);
  }
  private function testDamage(amount:Number,side:int=1):void {var r:* =side==2?GameMain.role2:GameMain.role1;if(r&&r.stage)r.lifeCon.setLife(-amount);}
  private function testEnergy(amount:Number,side:int=1):void {var r:* =side==2?GameMain.role2:GameMain.role1;if(r&&r.stateBar)r.stateBar.power=Math.max(0,Math.min(900,amount));}
  private function testSetup():void {
   clearEffects();
   var r:* =GameMain.role1;if(!r||!r.stage)return;r.actArr=[];r.actLinkArr=[];r.actCon.doAction("stand");r.moveCon.clearVar();r.f_frz=-1;r.onFreezeEnd=null;r.stateBar.power=900;if(records[r]){records[r].cool=[0,0,0,0,0,0];records[r].castUntil=0;}
   testTargets();
  }
  private function testTargets():void {
   var r:* =GameMain.role1;if(!r||!r.stage)return;
   var count:int=0;for each(var enemy:* in r.oppArr){
    if(enemy.isDie)continue;if(!enemy.isHero){enemy.lifeCon.lifeMax=5000;enemy.lifeCon.life=5000;}enemy.moveCon.clearVar();enemy.actArr=[];enemy.actLinkArr=[];enemy.AICon=null;enemy.actCon.doAction("stand");enemy.px=r.px+100+count*50;enemy.py=r.py;enemy.setPos(enemy.px,enemy.py);enemy.f_frz=100;count++;
   }
   if(count==0){enemy=GameMain.self.addEnemy("bull2",r.px+100,r.py,-1);enemy.lifeCon.lifeMax=5000;enemy.lifeCon.life=5000;enemy.actArr=[];enemy.actLinkArr=[];enemy.AICon=null;enemy.actCon.doAction("stand");enemy.px=r.px+100;enemy.py=r.py;enemy.setPos(enemy.px,enemy.py);enemy.f_frz=100;}
  }
  private function testEnemyPosition(x:Number,y:Number=370,side:int=1):void {
   var r:* =side==2?GameMain.role2:GameMain.role1;if(!r||!r.oppArr)return;
   for each(var enemy:* in r.oppArr)if(!enemy.isDie){enemy.moveCon.clearVar();enemy.px=x;enemy.py=y;enemy.setPos(x,y);enemy.f_frz=9999;enemy.AICon=null;enemy.actCon.doAction("stand");}
  }
  private function testBoss(name:String="bull2",direction:int=-1,charging:Boolean=false):Object {
   var r:* =GameMain.role1;if(!r||!r.stage)return null;
   var enemy:* =GameMain.self.addEnemy(name,r.px-direction*(charging?100:20),r.py,direction);
   enemy.AICon=null;enemy.lifeCon.lifeMax=10000;enemy.lifeCon.life=10000;enemy.actArr=[];enemy.actLinkArr=[];enemy.moveCon.clearVar();enemy.f_frz=-1;enemy.dir=direction;enemy.actCon.doAction(charging?"att2":"stand");
   var before:Number=r.px;ArmorCollision.callAll([r,enemy]);
   return {name:enemy.name,before:before,after:r.px,action:enemy.action};
  }
  private function testShadow(x:Number=490,autonomous:Boolean=false):Object {
   var r:* =GameMain.role1;if(!r||!r.stage)return null;
   shadow=GameMain.self.addEnemy("shadow",x,r.py,-1) as ShadowBoss;shadow.autonomous=autonomous;shadow.attack="";shadow.actCon.doAction("stand");
   return shadow.snapshot();
  }
  private function testShadowAttack(name:String):Object {if(!shadow||shadow.isDie)return null;shadow.beginAttack(name);return shadow.snapshot();}
  private function testShadowDamage(amount:Number):Object {if(!shadow)return null;shadow.lifeCon.setLife(-amount);return shadow.snapshot();}
  private function roleSnapshot(r:*):Object {
   if(!r||!r.stage||!r.lifeCon)return null;var rec:Object=records[r];var foes:Array=[];var slots:Array=[];
   if(rec&&rec.id>1)for(var i:int=0;i<skillCount(rec.id);i++){
    var reverting:Boolean=rec.id==5&&i==4&&giantActive(r);
    var cost:Number=reverting?0:skillCost(rec.id,i);
    var status:String=skillStatus(r,rec,i);
    slots.push({name:skills[rec.id][i],cost:cost,cells:cost/100,damage:reverting?0:skillDamage(rec.id,i,r),cooldown:rec.cool[i],status:status,enabled:status=="可释放"||reverting&&rec.giantEndAt==0});
   }
   if(r.oppArr)for each(var enemy:* in r.oppArr)if(enemy&&enemy.lifeCon)foes.push({id:enemy.roleName,name:enemy.name,hp:enemy.lifeCon.life,maxHp:enemy.lifeCon.lifeMax,x:enemy.px,y:enemy.py,pz:enemy.pz,frame:enemy.act_mc?enemy.act_mc.currentFrame:0,stasis:frozen[enemy]?Math.max(0,frozen[enemy].until-tick):0,dead:enemy.isDie,action:enemy.action,freeze:enemy.f_frz});
   return {recovery:r.hurtCon is ArmorHurtControl?ArmorHurtControl(r.hurtCon).snapshot():null,skillKeys:rec&&rec.id<2?nativeKeys(rec.id,r===GameMain.role2?1:0):null,teleport:r.roleName=="XA"?r.teleportState():null,bodyHeight:r.bodyHei,hitable:r.act_mc&&r.act_mc.bodyInf_mc?Boolean(r.act_mc.bodyInf_mc.hitable):true,collisionMode:ArmorCollision.isTraveling(r)?"special-dash":"solid",melee:r.act_mc is ArmorMeleeClip?ArmorMeleeClip(r.act_mc).snapshot():null,id:r.roleName,name:r.showName,dir:r.dir,pz:r.pz,inAir:r.inAir,hpBarMax:r.stateBar?r.stateBar.maxHp:0,hpBarValue:r.stateBar?r.stateBar.hp:0,hpText:hpLabels[r===GameMain.role2?1:0].text,energyText:energyLabels[r===GameMain.role2?1:0].text,skillBar:slots,skillGrid:slots,hudStyle:"native-cells",nativeHud:r.stateBar?r.stateBar.visible:false,energyCells:r.stateBar?Math.floor(r.stateBar.power/100):0,energyCellMax:r.stateBar?r.stateBar.powerBar.maxNumber:0,renderStyle:rec&&rec.id>1?"pixel":"original",superArmor:r.roleName=="EM",cinematicHeld:cinemaHeld(r),giant:giantActive(r),giantFrames:rec&&rec.avatar?(rec.giantEndAt>0?Math.max(0,rec.giantEndAt-tick):-1):0,scale:r.scale,damageRate:r.damageRate,damageTakenMultiplier:guardMultiplier(r),hitStop:r.f_frz,canPass:r.act_mc&&r.act_mc.bodyInf_mc?Boolean(r.act_mc.bodyInf_mc.canPass):false,hiddenSkill:rec&&rec.id==5?{visible:true,name:"五圣必杀",key:r===GameMain.role2?"0":"H",cost:900,cooldown:rec.cool[5],status:skillStatus(r,rec,5)}:null,action:r.action,clip:r.act_mc?getQualifiedClassName(r.act_mc):null,frame:r.act_mc?r.act_mc.currentFrame:0,totalFrames:r.act_mc?r.act_mc.totalFrames:0,visible:r.act_mc?r.act_mc.visible:false,x:r.px,y:r.py,hp:r.lifeCon.life,maxHp:r.lifeCon.lifeMax,energy:r.stateBar?r.stateBar.power:0,cooldowns:rec?rec.cool:null,guard:r.roleName=="EM"?r.guardState():null,shield:r.roleName=="EM"?r.guardState().remaining:rec?Math.max(0,rec.shieldUntil-tick):0,enemies:foes};
  }
  private function testEnemyAction(name:String,action:String,life:Number=-1):Object {
   for each(var enemy:* in GameMain.enemyArr)if(enemy.name==name&&!enemy.isDie&&enemy.lifeCon){
    enemy.moveCon.clearVar();enemy.actArr=[];enemy.actLinkArr=[];enemy.f_frz=-1;enemy.onFreezeEnd=null;
    enemy.inAir=false;enemy.pz=0;enemy.py=enemy.landY;enemy.setPos(enemy.px,enemy.py);
    if(life>0)enemy.lifeCon.life=Math.min(life,enemy.lifeCon.lifeMax);
    enemy.actCon.doAction(action);return auditActor(enemy);
   }
   return null;
  }
  private function combatAudit():Object {
   var enemies:Array=[];var controllers:Array=[];var visuals:Array=[];var r:*;var i:int;
   if(GameMain.self)for(i=0;i<GameMain.self.numChildren;i++){
    var child:DisplayObject=GameMain.self.getChildAt(i);
    if("lifeCon" in child&&"roleName" in child)controllers.push(auditActor(child));
   }
   for each(r in GameMain.enemyArr)enemies.push(auditActor(r));
   if(GameMain.char_ld)for(i=0;i<GameMain.char_ld.numChildren;i++){
    child=GameMain.char_ld.getChildAt(i);var owner:String="";
    for each(r in GameMain.roleArr)if(r.mc===child||r.act_mc===child){owner=r.name;break;}
    visuals.push({name:child.name,kind:getQualifiedClassName(child),owner:owner,visible:child.visible,alpha:child.alpha,x:child.x,y:child.y});
   }
   return {tick:tick,stage:GameManager.stageName,paused:PageCfg.paused,training:trainingEncounter,enemies:enemies,controllers:controllers,visuals:visuals,defeatTransitions:defeatTransitions.concat()};
  }
  private function auditActor(r:*):Object {
   if(!r)return null;var clip:* =r.act_mc;var body:* =clip?clip.body_mc:null;var inf:* =clip?clip.bodyInf_mc:null;
   var box:Rectangle=body&&body.stage?body.getBounds(GameMain.char_ld):null;
   var artwork:Rectangle=clip?clip.getBounds(clip):null;
   return {name:r.name,id:r.roleName,hp:r.lifeCon?r.lifeCon.life:null,maxHp:r.lifeCon?r.lifeCon.lifeMax:null,dead:r.isDie,onStage:r.stage!=null,inRoster:GameMain.roleArr.indexOf(r)>=0,inEnemies:GameMain.enemyArr.indexOf(r)>=0,action:r.action,frame:clip?clip.currentFrame:0,totalFrames:clip?clip.totalFrames:0,playing:clip?clip.isPlaying:false,bodyOnStage:body&&body.stage!=null,hitable:inf?inf.hitable!==false:true,hardBody:inf?Boolean(inf.hardBody):false,nohurt:inf?Boolean(inf.nohurt):false,freeze:r.f_frz,inAir:r.inAir,x:r.px,y:r.py,pz:r.pz,mcX:r.mc?r.mc.x:0,mcY:r.mc?r.mc.y:0,scale:r.scale,body:box?{x:box.x,y:box.y,w:box.width,h:box.height}:null,artwork:artwork?{x:artwork.x,y:artwork.y,w:artwork.width,h:artwork.height,bottom:artwork.bottom}:null};
  }
  private function smallSnapshots():Array {var result:Array=[];for each(var shot:ArmorProjectile in smallShots)result.push(shot.snapshot());return result;}
  private function runtimeAudit():Object {
   var result:Object={hudTextWrites:hudTextWrites,hudPaints:hudPaints,roles:GameMain.roleArr.length,enemies:GameMain.enemyArr.length,charChildren:GameMain.char_ld?GameMain.char_ld.numChildren:0,effectChildren:GameMain.eff_ld?GameMain.eff_ld.numChildren:0,projectileChildren:GameMain.skObj_ld?GameMain.skObj_ld.numChildren:0,effects:effects.length,pulses:pulses.length,smallShots:smallShots.length,damageTexts:damageTexts.length};
   try {result.hit=ArmorHitAudit.snapshot();}catch(hitError:Error){result.hitError=String(hitError);}
   try {result.animation=ArmorAnimationAudit.snapshot(stage);}catch(animationError:Error){result.animationError=String(animationError);}
   return result;
  }
  private function activityState():Object {return {version:"mobile-0.1.8",playing:GameMain.role1!=null&&GameMain.role1.stage!=null&&selectOverlay==null&&String(PageCfg.currentPage)=="[object Sprite]",paused:PageCfg.paused};}
  private function getState():Object {var visual:Array=[];for each(var ef:Object in effects)visual.push({sequence:ef.sequence?ef.sequence.snapshot():null,role:ef.role.roleName,side:ef.role===GameMain.role2?2:1,effectScale:emperorEffectScale(ef.role),foregroundScale:ef.cinema.front.scaleY,spriteScale:ef.sprite.scaleY,slot:ef.slot,age:tick-ef.start,phase:ef.cinema.phase,bodyEchoes:ef.cinema.bodyEchoCount,background:ef.cinema.back.stage!=null&&ef.cinema.back.visible,frame:ef.picture.currentFrame,visible:ef.picture.visible,projectile:ef.ranged,hitbox:ef.hitbox?ef.hitbox.active:false,contacts:ef.contacts});var shots:Array=[];for each(var pulse:EmperorPulse in pulses)shots.push(pulse.snapshot());return {startup:{introSkipped:true,legacyERP:false,instantSelector:true},portraitAlpha:earlyPortraits?earlyPortraits.alpha:1,portraitOffset:earlyPortraits?earlyPortraits.y:0,earlyPortraits:earlyPortraits?earlyPortraits.numChildren:0,pageFrame:PageCfg.currentPage is MovieClip?MovieClip(PageCfg.currentPage).currentFrame:0,adPlaceholder:adPlaceholder!=null,adLinksDisabled:PageCfg.myAdMc?!PageCfg.myAdMc.visible&&!PageCfg.myAdMc.mouseEnabled:true,introDuration:introDuration,introElapsed:introStarted<0?0:getTimer()-introStarted,tick:tick,version:"mobile-0.1.8",arena:ArmorArena.snapshot(GameMain.role1),arena2:ArmorArena.snapshot(GameMain.role2),cameraScale:GameMain.sceneView_mc?GameMain.sceneView_mc.scale:1,cooldownsDisabled:cooldownsDisabled,testPanel:testPanel?testPanel.snapshot():null,pause:pauseState(),bossChallenge:bossChallenge,boss:shadow?shadow.snapshot():null,bosses:shadowSnapshots(),bossHud:{visible:bossPanel.visible,text:bossText.text},xingtianEffects:xingtianSnapshots(),xingtianLog:xingtianLog,effects:visual,pulses:shots,smallShots:smallSnapshots(),smallLog:smallLog,pulseLog:pulseLog,sequenceLog:sequenceLog,damageEvents:damageEvents,damageTextCount:damageTexts.length,ids:ids,names:names,available:available,page:String(PageCfg.currentPage),mode:PageCfg.gameMode,selected:TempData.currentRole1,stage:GameManager.stageName,paused:PageCfg.paused,p1:roleSnapshot(GameMain.role1),p2:GameManager.playerNum==2?roleSnapshot(GameMain.role2):null};}
  // Mobile controls live in the same canvas as the game, including on Douyin.
  public static var mobilePadding:Number=0;
  private var mobileLayer:Sprite=new Sprite();
  private var mobileButtons:Array=[];
  private var mobileWidth:Number=0;
  private var mobileHeight:Number=0;
  private var mobileSafe:Array=[0,0,0,0];
  private var mobileActor:String="";
  private var mobileKeys:Object={};
  private function installMobile():void {
   addChild(mobileLayer);mobileLayer.mouseEnabled=false;mobileLayer.mouseChildren=false;
   stage.scaleMode=StageScaleMode.NO_SCALE;stage.align=StageAlign.TOP_LEFT;
   if(PageControl.instance.mask)PageControl.instance.mask.visible=false;
   PageControl.instance.mask=null;
   if(ExternalInterface.available){
    ExternalInterface.addCallback("armorMobileViewport",mobileViewport);
    ExternalInterface.addCallback("armorMobileInput",mobileInput);
    ExternalInterface.addCallback("armorMobileRelease",mobileRelease);
    ExternalInterface.addCallback("armorMobileState",mobileState);
   }
  }
  private function mobileViewport(w:Number,h:Number,l:Number=0,t:Number=0,r:Number=0,b:Number=0):Object {
   mobileRelease();mobileWidth=Math.max(320,w);mobileHeight=Math.max(200,h);mobileSafe=[l,t,r,b];
   var fit:Number=Math.min(mobileHeight/460,mobileWidth/660);
   scaleX=scaleY=fit;x=(mobileWidth-660*fit)/2;y=(mobileHeight-460*fit)/2;
   mobilePadding=x/fit;mobileActor="";mobileRefresh();
   if(GameMain.sceneView_mc)ArmorBackdrop.refresh(GameMain.sceneView_mc);
   return mobileState();
  }
  private function mobileButton(key:int,text:String,xx:Number,yy:Number,w:Number,h:Number,skill:int=-1):void {
   var s:Sprite=new Sprite();s.x=xx;s.y=yy;mobileLayer.addChild(s);
   var tf:TextField=label(s,text,2,8,w-4,h-10,skill>=0?11:17,0xEAF3F9);
   tf.defaultTextFormat=new TextFormat("Arial",skill>=0?11:17,0xEAF3F9,true,null,null,null,null,"center");tf.text=text;tf.mouseEnabled=false;
   mobileButtons.push({key:key,mc:s,label:tf,text:text,w:w,h:h,slot:skill,paint:""});
  }
  private function mobileRefresh():void {
   // The bottom-right Flashwing image is the external more-games button.
   if(PageCfg.currentPage is MainMenuPage){
    var menu:MainMenuPage=PageCfg.currentPage as MainMenuPage;
    if(menu.logoMc){menu.logoMc.visible=false;menu.logoMc.mouseEnabled=false;menu.logoMc.mouseChildren=false;}
    if(menu.moreGamesBtn){menu.moreGamesBtn.visible=false;menu.moreGamesBtn.mouseEnabled=false;menu.moreGamesBtn.mouseChildren=false;}
   }
   if(mobileWidth<=0)return;
   var r:* =GameMain.role1;var actor:String=r&&r.stage?r.roleName:"";
   var playing:Boolean=hud.visible&&actor!="";
   mobileLayer.visible=playing&&!(testPanel&&testPanel.opened)&&!PageCfg.paused;
   if(playing){for each(var bar:Sprite in skillBars)bar.visible=false;for each(var hint:TextField in nativeHints)hint.visible=false;PageCfg.gameMenuMc.visible=false;}
   if(mobileActor!=actor){
    mobileActor=actor;mobileButtons=[];while(mobileLayer.numChildren)mobileLayer.removeChildAt(0);
    // Keep a physical thumb margin even when the stage is scaled down.
    // Portrait layouts retain room between the direction and action groups.
    var inset:Number=mobileWidth>mobileHeight?Math.max(28,Math.min(44,mobileWidth*.045)):22;
    var left:Number=-mobilePadding+(mobileSafe[0]+inset)/scaleX;
    var right:Number=660+mobilePadding-mobileSafe[2]/scaleX-14;
    var bottom:Number=(mobileHeight-y-mobileSafe[3])/scaleY-12;
    mobileButton(65,"◀",left,bottom-58,58,58);
    mobileButton(68,"▶",left+120,bottom-58,58,58);
    mobileButton(87,"跳",left+60,bottom-118,58,58);
    mobileButton(83,"蹲",left+60,bottom-58,58,58);
    mobileButton(74,"拳",right-190,bottom-58,60,58);
    mobileButton(75,actor=="EM"?"电球":"腿",right-126,bottom-58,60,58);
    mobileButton(76,actor=="EM"?"盾":"闪避",right-62,bottom-58,60,58);
    var index:int=ids.indexOf(actor);var count:int=index<2?3:index==5?6:skillCount(index);
    var codes:Array=[85,73,79,81,82,72];
    if(index>=0)for(var i:int=0;i<count;i++)mobileButton(codes[i],skills[index][i],right-190+(i%3)*64,bottom-180+int(i/3)*59,60,55,i);
    var top:Number=Math.max(75,mobileSafe[1]/scaleY+48);
    mobileButton(-2,"退出",right-190,top,60,40);
    mobileButton(27,"暂停",right-126,top,60,40);
    mobileButton(-1,"测试",right-62,top,60,40);
   }
   if(!mobileLayer.visible)return;
   var rec:Object=records[r];
   for each(var item:Object in mobileButtons){
    var cooldown:int=rec&&item.slot>=0?Math.ceil(rec.cool[item.slot]/32):0;
    var pressed:Boolean=mobileKeys[item.key]===true;
    var text:String=item.text+(cooldown>0?"\n"+cooldown+"秒":"");
    if(item.key==82&&actor=="EM"&&giantActive(r))text="恢复体型";
    var paint:String=text+":"+pressed;if(item.paint==paint)continue;item.paint=paint;item.label.text=text;
    var g:Graphics=item.mc.graphics;g.clear();g.lineStyle(2,pressed?0xFFE3A4:item.slot>=0?0xBD9857:0x89B6CC,.9);
    g.beginFill(pressed?0x7D5424:0x101F2D,pressed?0.94:0.76);g.drawRoundRect(0,0,item.w,item.h,12);g.endFill();
   }
   if(mobileLayer.parent&&getChildIndex(mobileLayer)!=numChildren-1)setChildIndex(mobileLayer,numChildren-1);
  }
  private function mobileInput(code:int,down:Boolean):Boolean {
   if(code==-2){if(down&&hud.visible){mobileRelease();backToMenu();}return true;}
   if(code==-1){if(down){mobileRelease();trainingOpen(true);}return true;}
   if([65,68,87,83,74,75,76,85,73,79,81,82,72,27].indexOf(code)<0)return false;
   if(down&&(!hud.visible||PageCfg.paused&&code!=27||testPanel.opened))return false;
   if(down&&mobileKeys[code])return true;
   if(down)mobileKeys[code]=true;else delete mobileKeys[code];
   stage.dispatchEvent(new KeyboardEvent(down?KeyboardEvent.KEY_DOWN:KeyboardEvent.KEY_UP,false,false,0,code));return true;
  }
  private function mobileRelease():void {for(var key:String in mobileKeys)stage.dispatchEvent(new KeyboardEvent(KeyboardEvent.KEY_UP,false,false,0,int(key)));mobileKeys={};}
  private function mobileState():Object {
   var controls:Array=[];
   if(mobileLayer.visible)for each(var item:Object in mobileButtons){var b:Rectangle=item.mc.getBounds(stage);controls.push({key:item.key,label:item.label.text,x:b.x,y:b.y,width:b.width,height:b.height,pressed:mobileKeys[item.key]===true});}
   return {version:"mobile-0.1.8",width:mobileWidth,height:mobileHeight,padding:mobilePadding,sceneWidth:660+2*mobilePadding,scale:scaleX,playing:hud.visible,paused:PageCfg.paused,controls:controls};
  }
 }
}
