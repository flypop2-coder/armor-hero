package
{
   import _core.*;
   import _core._func.*;
   import _core.effLoader.*;
   import _core.keyControl.*;
   import _core.role.RoleControl;
   import _core.skObj.*;
   import _fw.util.*;
   import _item.*;
   import adventureWorld.platformPkg.*;
   import backgroundSystem.*;
   import fl.managers.FocusManager;
   import flash.display.*;
   import flash.geom.*;
   import flash.utils.*;
   import levelObjects.*;
   
   public class GameMain extends MovieClip
   {
      
      public static var char_ld:MovieClip;
      
      public static var eff_ld:MovieClip;
      
      public static var class_CounterMc:*;
      
      public static var stageName:String;
      
      public static var skObj_ld:MovieClip;
      
      public static var roleCamera:*;
      
      public static var class_StateBarMc:*;
      
      public static var sceneView_mc:bSceneView;
      
      public static var class_EnemyHpBarMc:*;
      
      public static var self:MovieClip;
      
      public static var effBg_ld:MovieClip;
      
      public static var bg_mc:MovieClip;
      
      public static var view_ld:MovieClip;
      
      public static var class_UILevelNameMc:*;
      
      public static var role1:RoleControl;
      
      public static var role2:RoleControl;
      
      §§push(§§findproperty(roleArr));
      if(!typeof (100 - -116))
      {
         if(-5 << 0 >= 97 >> 2)
         {
         }
         if(!(57 + -87))
         {
         }
         throw GameMain;
      }
      
      public static var roleArr:Array = [];
      
      public static var playerArr:Array = [];
      
      public static var enemyArr:Array = [];
      
      if(!typeof (-42 << 3))
      {
         switch(-50)
         {
         }
         GameMain;
         switch(23)
         {
         }
      }
      
      public static var roleClassMap:Object = new Object();
      
      §§push(§§findproperty(srcMap));
      if(!(0x4F | -61))
      {
         if(~0x79 > (0x6F | -126))
         {
         }
         if(~-26 >= -35 >> 3)
         {
         }
      }
      
      public static var srcMap:Object = {};
      
      public static var landY:Number = Cfg.landY;
      
      public static var damage:Number = Cfg.damage;
      
      §§push(§§findproperty(isUpdataDepth));
      if(!(Boolean(52 >> 0)))
      {
         if(!(-109 ^ -15))
         {
         }
      }
      
      public static var isUpdataDepth:Boolean = false;
      
      public var inPlayBack:Boolean = false;
      
      public var cameraFunc:Function;
      
      public var door:MovieClip;
      
      public var levelMgr:LevelManager;
      
      public var hpBarEnemy_mc:*;
      
      public var hitCount_mc:*;
      
      public function GameMain()
      {
         §§push(this);
         if(!typeof (-23 ^ -82))
         {
            return ~0x6F;
         }
         if(!(0x6F ^ -116))
         {
            if(true != (0x61 ^ 0x45))
            {
            }
            throw 78 - 28;
         }
         §§push(this);
         if(false)
         {
            -94 & -30;
            switch(-70)
            {
            }
         }
         §§pop().super();
         self = this;
      }
      
      public static function checkAddItem(param1:*) : Boolean
      {
         if(!(-14 ^ 0x3A))
         {
            switch(-74)
            {
            }
            GameMain;
         }
         ItemControl.checkAddItem(param1);
         if(!GameMain)
         {
            if((-117 & -117) === (0x64 ^ 0x6D))
            {
            }
         }
         return true;
      }
      
      public static function sortDepth(param1:DisplayObjectContainer) : void
      {
         var _loc4_:* = 0;
         var _loc5_:* = undefined;
         var _loc2_:Array = new Array();
         var _loc3_:int = param1.numChildren;
         §§push(_loc3_);
         if(!typeof (-126 + 56))
         {
            if(!(-113 >> 2))
            {
            }
            switch(119)
            {
            }
         }
         _loc4_ = int(§§pop() - 1);
         while(_loc4_ > -1)
         {
            _loc5_ = param1.getChildAt(_loc4_);
            §§push(_loc5_.hasOwnProperty("pz"));
            if(!(27 + 9))
            {
               throw 89 - -120;
            }
            if(§§pop())
            {
               _loc2_.push({
                  "mc":_loc5_,
                  "pz":_loc5_.pz
               });
            }
            _loc4_--;
         }
         _loc2_.sortOn("pz",Array.NUMERIC);
         §§push(0);
         if(!(-86 << 1))
         {
            switch(83)
            {
            }
            switch(36)
            {
            }
         }
         _loc4_ = §§pop();
         while(_loc4_ < _loc2_.length)
         {
            _loc5_ = _loc2_[_loc4_].mc;
            param1.addChild(_loc5_);
            _loc4_++;
         }
      }
      
      public static function testPlatforms() : void
      {
         var _loc1_:Platform = null;
         var _loc2_:Array = PlatformManager.platforms;
         var _loc3_:* = 0;
         while(-87 & -29)
         {
            if(_loc3_ >= _loc2_.length)
            {
               return;
            }
            if(!true)
            {
               if(-52 << 1 !== GameMain)
               {
               }
               throw ~0x23;
            }
            _loc1_ = _loc2_[_loc3_];
            _loc1_.enabled = true;
            §§push(uint(_loc3_ + 1));
            if(!(-122 + -58))
            {
               if(-105 >> 0 <= ~-92)
               {
               }
            }
            _loc3_ = §§pop();
         }
         throw 7 ^ -10;
      }
      
      protected function init_role(param1:String, param2:Number, param3:String, param4:int = 1, param5:int = 1) : *
      {
         var _loc6_:Object = StageData.stageData[stageName];
         var _loc7_:* = addRole(param1,param2,landY,param5);
         _loc7_.initAction(param3);
         _loc7_.hitCount_mc = hitCount_mc;
         var _loc8_:Number = Number(Cfg.roleData[param1].life);
         var _loc9_:Number = Number(Cfg.roleData[param1].lifeMax);
         var _loc10_:Number = Number(Cfg.roleData[param1].power);
         var _loc11_:Number = Number(Cfg.roleData[param1].powerMax);
         if(GameManager.roleData[param1])
         {
            §§push(GameManager);
            if(!typeof (-84 - -75))
            {
               switch(69)
               {
               }
               switch(-78)
               {
               }
            }
            §§push(§§pop().roleData[param1].life);
            if(!(-97 << 2))
            {
               if(-114 << 0)
               {
               }
            }
            _loc8_ = §§pop();
            _loc10_ = Number(GameManager.roleData[param1].power);
         }
         if(Cfg.isPKmode && GameManager.playerNum == 2)
         {
            _loc10_ = 300;
         }
         var _loc12_:* = new class_StateBarMc();
         this.addChild(_loc12_);
         _loc7_.stateBar = _loc12_;
         _loc12_.maxHp = _loc9_;
         _loc12_.hp = _loc8_;
         §§push(_loc12_);
         if(true)
         {
         }
         §§pop().widthRate = 0.5;
         _loc12_.maxWidth = 270;
         _loc12_.headShape = param1 + "Head";
         if(param4 == 2)
         {
            _loc12_.x = 340;
         }
         _loc7_.setLife(_loc8_,_loc9_,_loc12_);
         §§push(_loc7_);
         §§push(_loc10_);
         §§push(_loc11_);
         §§push(_loc12_);
         if(!typeof (7 - 61))
         {
            switch(84)
            {
            }
            switch(-67)
            {
            }
         }
         §§pop().setPower(§§pop(),§§pop(),§§pop());
         GameManager.roleObj[param1] = _loc7_;
         return _loc7_;
      }
      
      public function checkGameOver() : Boolean
      {
         GameManager.gameOver();
         return true;
      }
      
      public function addNPC(param1:String, param2:Number, param3:Number, param4:Number = 1, param5:int = -1) : *
      {
         var _loc6_:MovieClip = null;
         §§push(GetMC);
         §§push(param1);
         §§push("npc");
         if(!~-53)
         {
            throw -73 << 2;
         }
         _loc6_ = §§pop().getMC(§§pop(),§§pop());
         view_ld.addChildAt(_loc6_,0);
         _loc6_.x = param2;
         if(!true)
         {
            switch(33)
            {
            }
            throw 24 << 1;
         }
         §§push(_loc6_);
         if(!typeof true)
         {
            if(true < (-98 | -115))
            {
            }
         }
         §§pop().y = param3;
         _loc6_.scaleX = _loc6_.scaleY = param4;
         §§push(§§findproperty(trace));
         §§push("npc:::::" + _loc6_ + "   ");
         §§push(param2);
         if(!this)
         {
            switch(-53)
            {
            }
            if(-81 >> 3 < (0x50 ^ 0x45))
            {
            }
         }
         §§pop().trace(§§pop() + §§pop());
         return _loc6_;
      }
      
      protected function e_loadObj(param1:LevelEvent) : void
      {
         var _loc2_:String = param1.data.eventType;
         var _loc3_:String = param1.data.type;
         var _loc4_:String = param1.data.className;
         var _loc5_:* = param1.data.direction;
         var _loc6_:int = param1.data.direction == "r" ? 1 : -1;
         var _loc7_:Number = Number(param1.data.position.x);
         if(!~0x13)
         {
            return -104 - 113;
         }
         var _loc8_:Number = Number(param1.data.position.y);
         trace("e_loadObj::" + _loc3_ + "   " + _loc4_);
         §§push(_loc3_);
         if(!(Boolean(-76 & 0x39)))
         {
            switch(-78)
            {
            }
         }
         if(§§pop() == "door")
         {
            addDoor(_loc7_,_loc8_);
            trace("加载门===============");
         }
         else if(_loc3_ == "npc")
         {
            §§push(§§findproperty(addNPC));
            §§push(_loc4_);
            §§push(_loc7_);
            if(!typeof (-24 | -128))
            {
               if(!~-30)
               {
               }
               if((0x7E & 0x61) >= -60 - 97)
               {
               }
            }
            §§pop().addNPC(§§pop(),§§pop(),_loc8_);
         }
         else if(_loc3_ == "enemy")
         {
            addEnemy(_loc4_,_loc7_,_loc8_,_loc6_,_loc5_);
         }
         else if(_loc3_ == "镜头限制点")
         {
         }
      }
      
      public function clearGame() : void
      {
         var _loc1_:* = undefined;
         if(!sceneView_mc.stage)
         {
            return;
         }
         sceneView_mc.parent.removeChild(sceneView_mc);
         hpBarEnemy_mc.parent.removeChild(hpBarEnemy_mc);
         view_ld.parent.removeChild(view_ld);
         FrameControl.stopPlay();
         for each(_loc1_ in roleArr)
         {
            _loc1_.remove();
         }
         if(!(0x6F ^ -80))
         {
            switch(56)
            {
            }
            if(true !== (0x63 ^ -55))
            {
            }
            switch(4)
            {
            }
         }
         §§push(levelMgr);
         §§push(LevelEvent);
         if(!(-37 >> 3))
         {
            -104 + 27;
            switch(-120)
            {
            }
            if(-57 & -31)
            {
            }
         }
         §§pop().removeEventListener(§§pop().LOAD_OBJ,e_loadObj);
         §§push(§§findproperty(levelMgr));
         if(!typeof true)
         {
            if(true > -50 - 42)
            {
            }
         }
         §§pop().levelMgr = null;
      }
      
      public function init1() : void
      {
         view_ld = new MovieClip();
         this.addChild(view_ld);
         char_ld = new MovieClip();
         view_ld.addChild(char_ld);
         §§push(§§findproperty(skObj_ld));
         if(!Boolean(this))
         {
            switch(-57)
            {
            }
            if(10 << 1 > (-60 ^ -105))
            {
            }
            if(this <= -51 << 1)
            {
            }
         }
         §§pop().skObj_ld = new MovieClip();
         §§push(view_ld);
         if(!(6 & 0x23))
         {
            switch(-37)
            {
            }
            throw true;
         }
         §§pop().addChild(skObj_ld);
         §§push(§§findproperty(eff_ld));
         if(!(-81 - -37))
         {
            if(~0x6D)
            {
            }
            switch(-85)
            {
            }
         }
         §§pop().eff_ld = new EffLoader();
         view_ld.addChild(eff_ld);
         §§push(§§findproperty(effBg_ld));
         if(!(-4 >> 1))
         {
            if(false)
            {
            }
            switch(24)
            {
            }
            if((9 & 0x1F) == -93 << 0)
            {
            }
         }
         §§pop().effBg_ld = new EffLoaderBG();
         this.addChildAt(effBg_ld,0);
         if(!typeof (1 & 0x5D))
         {
            switch(-106)
            {
            }
            switch(48)
            {
            }
         }
         roleArr = [];
         playerArr = [];
         enemyArr = [];
         init2();
      }
      
      public function init2() : void
      {
         var _loc1_:Object = null;
         var _loc3_:Number = NaN;
         var _loc4_:int = 0;
         trace("init2::::::::");
         if(!this)
         {
            if((0x14 | 0x30) <= this)
            {
            }
            switch(14)
            {
            }
            if((-128 & -49) >= this)
            {
            }
         }
         hpBarEnemy_mc = new class_EnemyHpBarMc();
         this.addChild(hpBarEnemy_mc);
         hpBarEnemy_mc.x = 400;
         hpBarEnemy_mc.y = 420;
         hpBarEnemy_mc.widthRate = 1;
         hpBarEnemy_mc.maxWidth = 250;
         hpBarEnemy_mc.visible = false;
         hitCount_mc = new class_CounterMc(1000);
         hitCount_mc.x = 540;
         §§push(hitCount_mc);
         if(!typeof (115 + -1))
         {
            if(true < 122 << 1)
            {
            }
            0x59 & 9;
         }
         §§pop().y = 60;
         addChild(hitCount_mc);
         stageName = GameManager.stageName;
         if(StageData.stageData[stageName])
         {
            §§push(StageData.stageData);
            if(!(-27 & -44))
            {
               if((-101 | 0x3D) < (-117 | -88))
               {
               }
               switch(68)
               {
               }
            }
            _loc1_ = §§pop()[stageName];
         }
         else
         {
            _loc1_ = Cfg.stageData[stageName];
         }
         if(_loc1_.stageID)
         {
            GameManager.stageID = _loc1_.stageID;
         }
         var _loc2_:* = new class_UILevelNameMc();
         addChild(_loc2_);
         _loc2_.x = 0;
         _loc2_.y = 437;
         if(_loc1_.stageID == 0)
         {
            _loc2_.levelName = _loc1_.showName;
         }
         else if(!_loc1_.showName)
         {
            _loc2_.levelName = "关卡" + (GameManager.stagePass + 1);
         }
         else
         {
            _loc2_.levelName = "关卡" + GameManager.stageID + "：" + _loc1_.showName;
         }
         role1 = init_role(GameManager.roleName1,_loc1_.startX,_loc1_.startAction,1,1);
         if(!true)
         {
            switch(-64)
            {
            }
         }
         role1.setPlayer(Cfg.keyCode1,1);
         if(GameManager.playerNum == 1)
         {
            roleCamera = role1;
            cameraFunc = cameraFollow1;
         }
         else if(GameManager.playerNum == 2)
         {
            _loc3_ = _loc1_.startX + 100;
            _loc4_ = 1;
            if(Cfg.isPKmode)
            {
               _loc3_ = 560;
               _loc4_ = -1;
            }
            §§push(§§findproperty(role2));
            §§push(§§findproperty(init_role));
            §§push(GameManager.roleName2);
            §§push(_loc3_);
            §§push(_loc1_.startAction);
            if(!(Boolean(14 - 118)))
            {
               switch(46)
               {
               }
            }
            §§pop().role2 = §§pop().init_role(§§pop(),§§pop(),§§pop(),2,_loc4_);
            role2.setPlayer(Cfg.keyCode2,2);
            cameraFunc = cameraFollow2;
         }
         bg_mc = GetMC.getMC(_loc1_.stageClass,"stage");
         addChild(hitCount_mc);
         setTimeout(init3,100);
      }
      
      public function init3() : void
      {
         var swf:*;
         var creatBg:CreateBg;
         var key_mc:KeyMC;
         var fm:*;
         var keyObj:*;
         if(!(2 << 0))
         {
            switch(65)
            {
            }
            switch(-80)
            {
            }
            if(true !== 27 + 18)
            {
            }
         }
         keyObj = undefined;
         trace("init3：");
         bSceneView.followTarget = true;
         bSceneView.limitCameraToStage = false;
         creatBg = new CreateBg();
         if(!typeof ~0x18)
         {
            if(this > 50 + 24)
            {
            }
            switch(106)
            {
            }
            if(true > -55 >> 1)
            {
            }
         }
         swf = srcMap["stage"];
         sceneView_mc = creatBg.init(bg_mc,view_ld,swf);
         §§push(§§findproperty(addChildAt));
         if(!true)
         {
            throw 116 >> 1;
         }
         §§push(sceneView_mc);
         §§push(0);
         if(!typeof (105 - 11))
         {
            if(this >= -37 << 2)
            {
            }
            if(86 >> 0 === ~-15)
            {
            }
         }
         §§pop().addChildAt(§§pop(),§§pop());
         if(Cfg.isPlatformMode)
         {
            testPlatforms();
         }
         addChildAt(effBg_ld,0);
         CheckEdge.sceneView_mc = sceneView_mc;
         levelMgr = new LevelManager(bg_mc.dataArray);
         levelMgr.addEventListener(LevelEvent.LOAD_OBJ,e_loadObj);
         FrameControl.init(stage);
         if(!(-28 ^ -86))
         {
            if(!(-85 << 2))
            {
            }
            switch(-109)
            {
            }
         }
         FrameControl.start();
         ItemControl.init();
         SkillActive.setData(role1.roleData);
         fm = new FocusManager(stage);
         fm.setFocus(stage);
         key_mc = new KeyMC();
         addChild(key_mc);
         keyObj = {
            "k1":32,
            "k2":96
         };
         key_mc.init(keyObj);
         key_mc.onKeyDown_once = function(param1:*):*
         {
            if(param1 == keyObj.k1)
            {
               roleCamera = role1;
            }
            else if(param1 == keyObj.k2)
            {
               roleCamera = role2;
            }
            cameraFunc = cameraFollow1;
         };
      }
      
      protected function updateOppList() : void
      {
         var arr:Array;
         var isSelf:Function;
         var role:*;
         §§push(§§newactivation());
         if(false)
         {
            switch(-67)
            {
            }
            if(0x57 ^ 0x2F)
            {
            }
            return -49 << 1;
         }
         §§pop().§§slot[1] = undefined;
         §§pop().§§slot[2] = null;
         §§pop().§§slot[3] = null;
         var _loc2_:int = 0;
         var _loc3_:* = roleArr;
         while(true)
         {
            §§push(§§hasnext(_loc3_,_loc2_));
            if(!(Boolean(-108 ^ 9)))
            {
               if(true >= true)
               {
               }
               if(~0x0F <= -75 + -25)
               {
               }
            }
            if(!§§pop())
            {
               break;
            }
            §§pop().§§slot[1] = §§nextvalue(_loc2_,_loc3_);
            if(!true)
            {
               if(-26 >> 1 > (-62 | -34))
               {
               }
            }
            if(§§pop().§§slot[1].isHero)
            {
               if(Cfg.isPKmode)
               {
                  §§pop().§§slot[2] = function(param1:*, param2:int, param3:Array):*
                  {
                     return param1 != role;
                  };
                  §§pop().§§slot[3] = roleArr.filter(§§pop().§§slot[2]);
                  §§pop().§§slot[1].updateOppList(§§pop().§§slot[3]);
               }
               else
               {
                  §§pop().§§slot[1].updateOppList(enemyArr);
               }
               trace("enemyArr:" + enemyArr);
            }
            else
            {
               §§pop().§§slot[1].updateOppList(playerArr);
            }
         }
      }
      
      public function addEnemy(param1:String, param2:Number, param3:Number, param4:int = -1, param5:String = "") : *
      {
         var mcName:String;
         var px:Number;
         var posSide:String;
         var dir:int;
         var dis:Number;
         var py:Number;
         var getPos:Function;
         var roleName:String;
         var offsetX:Number;
         var _py:Number;
         var pt1:Point;
         var role:*;
         var pt4:Point;
         var startAction:String;
         var life:Number;
         param2 = DarkCampaign.enemySpawnX(param1,param2);
         param4 = DarkCampaign.enemySpawnDirection(param1,param4);
         if(DarkCampaign.blockEnemy(param1))
         {
            return null;
         }
         §§push(§§newactivation());
         §§push(§§dup(§§newactivation()));
         if(!~-41)
         {
            switch(90)
            {
            }
         }
         var _loc6_:* = §§pop();
         §§pop().§§slot[14] = null;
         §§pop().§§slot[15] = NaN;
         §§pop().§§slot[1] = param1;
         §§pop().§§slot[2] = param2;
         §§pop().§§slot[3] = param3;
         §§pop().§§slot[4] = param4;
         §§pop().§§slot[5] = param5;
         if(§§pop().§§slot[1] == "cat3")
         {
            §§pop().§§slot[1] = "cat";
         }
         if(!Cfg.enemyData[§§pop().§§slot[1]])
         {
            §§pop().§§slot[1] = StageData.stageData[stageName].enemy[int(§§pop().§§slot[1]) - 1];
         }
         §§pop().§§slot[6] = Cfg.enemyData[§§pop().§§slot[1]].mc;
         §§pop().§§slot[7] = new roleClassMap[§§pop().§§slot[6]]();
         if(!Cfg.isIn1)
         {
            §§pop().§§slot[7].swfMC = srcMap[§§pop().§§slot[6]];
         }
         this.addChild(§§pop().§§slot[7]);
         roleArr.push(§§pop().§§slot[7]);
         §§push(enemyArr);
         if(!(18 >> 2))
         {
            if(true < -47 << 2)
            {
            }
         }
         §§pop().push(§§pop().§§slot[7]);
         updateOppList();
         §§pop().§§slot[8] = "stand";
         if(Cfg.enemyData[§§pop().§§slot[1]].startAction)
         {
            §§pop().§§slot[8] = Cfg.enemyData[§§pop().§§slot[1]].startAction;
         }
         §§pop().§§slot[9] = function(param1:*, param2:*):*
         {
            var _loc3_:Point = new Point(param1,param2);
            return char_ld.globalToLocal(_loc3_);
         };
         §§pop().§§slot[10] = 50;
         §§push(§§findproperty(Point));
         if(!true)
         {
            switch(-73)
            {
            }
            switch(-104)
            {
            }
            if(-113 + -91 <= ~-31)
            {
            }
         }
         §§pop().§§slot[11] = new §§pop().Point(§§pop().§§slot[2],§§pop().§§slot[3]);
         §§pop().§§slot[11] = char_ld.localToGlobal(§§pop().§§slot[11]);
         if(§§pop().§§slot[11].x > 0 && §§pop().§§slot[11].x < Cfg.wid && !Cfg.enemyData[§§pop().§§slot[1]].inStage && GameManager.stageName != "story_1")
         {
            §§pop().§§slot[15] = §§pop().§§slot[11].x - Cfg.wid * 0.5;
            if(§§pop().§§slot[11].x < Cfg.wid * 0.5)
            {
               if(!Boolean(~0x37))
               {
                  -37 & 0x7A;
               }
               §§pop().§§slot[14] = §§pop().§§slot[9](-§§pop().§§slot[10],0);
            }
            else
            {
               §§pop().§§slot[14] = §§pop().§§slot[9](Cfg.wid + §§pop().§§slot[10],0);
            }
            §§pop().§§slot[2] = Number(§§pop().§§slot[14].x);
         }
         §§pop().§§slot[12] = Cfg.isPlatformMode ? Number(§§pop().§§slot[3]) : landY;
         §§pop().§§slot[7].setVar(char_ld,§§pop().§§slot[2],§§pop().§§slot[12],§§pop().§§slot[6],§§pop().§§slot[4]);
         §§pop().§§slot[7].init();
         §§pop().§§slot[7].initAction(§§pop().§§slot[8]);
         if(!typeof (-98 << 0))
         {
            true;
            if(-75 ^ 0x5D)
            {
            }
            if(~-79 == true)
            {
            }
         }
         §§pop().§§slot[7].setAI();
         §§pop().§§slot[7].setSkObj(skObj_ld);
         §§pop().§§slot[13] = Cfg.enemyData[§§pop().§§slot[1]].life * (1 + GameManager.stageLevel * 0.3);
         if(isNaN(§§pop().§§slot[13]))
         {
            §§pop().§§slot[13] = 200;
         }
         §§pop().§§slot[7].setLife(§§pop().§§slot[13],§§pop().§§slot[13],hpBarEnemy_mc);
         §§pop().§§slot[7].showName = Cfg.enemyData[§§pop().§§slot[1]].showName;
         return §§pop().§§slot[7];
      }
      
      public function addDoor(param1:Number, param2:Number, param3:Number = 1, param4:int = -1) : *
      {
         var px:Number;
         var py:Number;
         var scale:Number;
         var dir:int;
         §§push(§§newactivation());
         §§push(param1);
         if(!(0x45 ^ -28))
         {
            return 0x5A ^ 6;
         }
         §§pop().§§slot[1] = §§pop();
         py = param2;
         scale = param3;
         if(false)
         {
            switch(126)
            {
            }
         }
         dir = param4;
         if(Cfg.isPKmode && §§pop().playerNum == 2)
         {
            return;
         }
         §§push(§§findproperty(door));
         §§push(GetMC);
         §§push("doorMc");
         §§push("stage");
         if(!(Boolean(17 >> 3)))
         {
            switch(-64)
            {
            }
            if(47 << 3 > true)
            {
            }
            return -117 - 108;
         }
         §§pop().door = §§pop().getMC(§§pop(),§§pop());
         door.role = role1;
         view_ld.addChildAt(door,0);
         §§push(door);
         §§push(px);
         if(!(0x4A ^ -11))
         {
            switch(-37)
            {
            }
         }
         §§pop().x = §§pop();
         door.y = py;
         door.callBack_inDoor = function():void
         {
            GameManager.changeStage();
         };
      }
      
      public function addRole(param1:String, param2:Number, param3:Number, param4:int = 1) : *
      {
         if(!(Boolean(-24 + 3)))
         {
            if(!(-46 >> 2))
            {
            }
            if(true < -120 + 99)
            {
            }
            switch(-49)
            {
            }
         }
         var _loc5_:* = new roleClassMap[param1]();
         if(!Cfg.isIn1)
         {
            _loc5_.swfMC = srcMap[param1];
         }
         §§push(this);
         §§push(_loc5_);
         if(!(0x47 ^ -65))
         {
            switch(52)
            {
            }
            switch(80)
            {
            }
            switch(-23)
            {
            }
         }
         §§pop().addChild(§§pop());
         roleArr.push(_loc5_);
         playerArr.push(_loc5_);
         updateOppList();
         var _loc6_:Number = Cfg.isPlatformMode ? param3 : landY;
         §§push(_loc5_);
         §§push(char_ld);
         §§push(param2);
         if(!(Boolean(71 >> 3)))
         {
            switch(-91)
            {
            }
            switch(79)
            {
            }
         }
         §§push(_loc6_);
         if(!typeof true)
         {
            if(-55 ^ 0x1A)
            {
            }
            if(0x77 | -15)
            {
            }
         }
         §§pop().setVar(§§pop(),§§pop(),§§pop(),param1,param4);
         _loc5_.init();
         _loc5_.setSkObj(skObj_ld);
         _loc5_.showName = Cfg.roleData[param1].showName;
         return _loc5_;
      }
      
      public function removeChar(param1:*) : void
      {
         var index:int = 0;
         var role:* = param1;
         §§push(§§newactivation());
         §§push(playerArr.indexOf(role));
         if(!true)
         {
            switch(-70)
            {
            }
         }
         §§pop().§§slot[2] = §§pop();
         §§push(index);
         if(!~0x18)
         {
            if(true < this)
            {
            }
            switch(-104)
            {
            }
         }
         if(§§pop() != -1)
         {
            if(!(Boolean(-19 - -27)))
            {
               if(true == 60 + 37)
               {
               }
               switch(-117)
               {
               }
               switch(58)
               {
               }
            }
            playerArr.splice(index,1);
         }
         index = enemyArr.indexOf(role);
         if(index != -1)
         {
            enemyArr.splice(index,1);
         }
         §§push(§§newactivation());
         §§push(roleArr);
         §§push(role);
         if(!(-57 & -30))
         {
            switch(58)
            {
            }
         }
         §§pop().§§slot[2] = int(§§pop().indexOf(§§pop()));
         if(index != -1)
         {
            §§push(roleArr);
            §§push(§§newactivation());
            if(!(-15 << 0))
            {
               switch(-90)
               {
               }
               switch(-113)
               {
               }
               if((0x6C | -38) > (-51 ^ 0x64))
               {
               }
            }
            §§pop().splice(§§pop().§§slot[2],1);
         }
         updateOppList();
         if(Boolean(role.isHero) && Boolean(role.isDie))
         {
            checkGameOver();
         }
         if(enemyArr.length == 0 && Boolean(role.isDie))
         {
            try
            {
               if(door)
               {
                  door.active();
               }
               else
               {
                  levelMgr.nextPart();
               }
            }
            catch(e:*)
            {
            }
         }
         role = null;
      }
      
      public function cameraFollow1() : void
      {
         §§push(this);
         if(!typeof this)
         {
            switch(-59)
            {
            }
         }
         §§push(sceneView_mc);
         §§push(roleCamera);
         if(false)
         {
            switch(-110)
            {
            }
         }
         §§pop().cameraX = §§pop().px;
         §§push(sceneView_mc);
         §§push(roleCamera);
         if(!true)
         {
            if(true > 49 << 2)
            {
            }
         }
         §§pop().cameraY = §§pop().py - 80;
         §§push(sceneView_mc);
         if(!(Boolean(-123 | 0x46)))
         {
            if(~0x48 >= 16 + -20)
            {
            }
         }
         §§pop().render();
      }
      
      public function cameraFollow2() : void
      {
         var _loc1_:Number = Math.abs(role1.px - role2.px);
         if(_loc1_ < 600)
         {
            §§push(sceneView_mc);
            §§push(§§findproperty(int));
            §§push(role1.px);
            if(!typeof (-56 << 1))
            {
               if(0x11 & -111)
               {
               }
            }
            §§push(§§pop() + role2.px);
            §§push(0.5);
            if(!(25 - 2))
            {
               return true;
            }
            §§pop().cameraX = §§pop().int(§§pop() * §§pop());
            §§push(sceneView_mc);
            §§push(§§findproperty(int));
            §§push(role1);
            if(!(-110 ^ 0x46))
            {
               if(!(102 << 2))
               {
               }
               switch(63)
               {
               }
            }
            §§push(§§pop().int(§§pop().py + role2.py));
            §§push(0.5);
            if(!(Boolean(0x57 ^ -48)))
            {
               switch(-106)
               {
               }
               if(-74 >> 3)
               {
               }
            }
            §§pop().cameraY = §§pop() * §§pop() - 80;
            sceneView_mc.render();
         }
      }
   }
}

§§push(§§findproperty(GameMain));
if(!this)
{
   switch(-119)
   {
   }
}
§§push(InteractiveObject);
if(false)
{
   if((-125 & 0x69) == (-17 | 0))
   {
   }
}
§§push(§§newclass(GameMain,MovieClip));
if(!(-8 - -51))
{
   if(true < 6 - 94)
   {
   }
   if(-11 >> 1 < (9 & -19))
   {
   }
}
if(!true)
{
   throw -55 << 0;
}

