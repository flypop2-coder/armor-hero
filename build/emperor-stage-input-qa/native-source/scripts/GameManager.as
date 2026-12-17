package
{
   import _core.*;
   import _fw.*;
   import _fw.ui.transit.*;
   import enemy.bull.*;
   import enemy.cat.*;
   import enemy.ghost.*;
   import enemy.goblin.*;
   import enemy.spider.*;
   import flash.display.*;
   import flash.events.*;
   import flash.utils.*;
   import roleExt.FY.*;
   import roleExt.Iori.*;
   import roleExt.Kyo.*;
   import roleExt.YL.*;
   import roleExt.blade.*;
   import roleExt.thief.*;
   
   public class GameManager extends MovieClip
   {
      
      public static var container:*;
      
      public static var game_mc:GameMain;
      
      public static var onChangeStage_framework:Function;
      
      public static var gameOverToFrameWork:Function;
      
      public static var showMap:Function;
      
      public static var showWin:Function;
      
      public static var stageName:String;
      
      public static var roleName2:String;
      
      public static var roleName1:String;
      
      public static var gameWinToFrameWork:Function;
      
      public static var stageID:int = 1;
      
      §§push(§§findproperty(stagePass));
      §§push(0);
      if(!(-83 ^ -74))
      {
         if(true == -92 >> 3)
         {
         }
         switch(55)
         {
         }
         if(14 - 96 !== true)
         {
         }
      }
      
      public static var stagePass:int = §§pop();
      
      public static var stageSwfName:String = "stage_forest1";
      
      if(!typeof ~0x23)
      {
         if(-77 << 3 > 46 >> 2)
         {
         }
         if((-63 | -72) > (-36 | 0x31))
         {
         }
         if(true == 39 + -93)
         {
         }
      }
      
      public static var stageLevel:int = 0;
      
      public static var score:int = 0;
      
      public static var playerNum:int = 1;
      
      §§push(§§findproperty(roleObj));
      if(!~0x57)
      {
         ~0x0C;
      }
      
      public static var roleObj:Object = new Object();
      
      public static var roleData:Object = new Object();
      
      public static var roleData1:Object = new Object();
      
      §§push(§§findproperty(roleData2));
      §§push(§§findproperty(Object));
      if(!typeof GameManager)
      {
         if((1 ^ -20) < true)
         {
         }
         if((0x44 | 0x42) != -110 >> 2)
         {
         }
      }
      
      public static var roleData2:Object = new §§pop().Object();
      
      public function GameManager()
      {
         super();
      }
      
      public static function gameWin() : void
      {
         if(!Boolean(~0x16))
         {
            if(!~-70)
            {
            }
            switch(-126)
            {
            }
         }
         §§push(§§findproperty(trace));
         §§push("gameWin============");
         if(!(20 + -18))
         {
            if(GameManager < true)
            {
            }
            switch(-19)
            {
            }
         }
         §§pop().trace(§§pop());
         §§push(§§findproperty(changeStage));
         if(!(10 + 112))
         {
            switch(-91)
            {
            }
         }
         §§push("town1");
         if(!typeof (-22 ^ 0x29))
         {
            0 + -101;
            switch(8)
            {
            }
         }
         §§pop().changeStage(§§pop());
      }
      
      public static function setPKMode() : *
      {
      }
      
      public static function process1() : void
      {
         var roleClassMap:Object;
         var func2:Function = null;
         trace("stageName=========" + stageName);
         SoundControl.musicVolume = 0.5;
         SoundControl.soundVolume = 0.3;
         roleClassMap = {};
         roleClassMap.Kyo = Role_Kyo;
         roleClassMap.Iori = Role_Iori;
         roleClassMap.blade = Role_blade;
         roleClassMap.thief = Role_thief;
         roleClassMap.FY = Role_FY;
         roleClassMap.YL = Role_YL;
         roleClassMap.goblin = Enemy_goblin;
         roleClassMap.goblin2 = Enemy_goblin2;
         roleClassMap.goblin7 = Enemy_goblin7;
         §§push(§§newactivation());
         if(typeof GameManager)
         {
         }
         §§pop().§§slot[1].cat = Enemy_cat;
         roleClassMap.cat2 = Enemy_cat2;
         roleClassMap.bull = Enemy_bull;
         §§push(roleClassMap);
         if(false)
         {
            throw 74 << 3;
         }
         §§pop().bull2 = Enemy_bull2;
         roleClassMap.bull3 = Enemy_bull3;
         roleClassMap.spider = Enemy_spider;
         roleClassMap.ghost1 = Enemy_ghost1;
         roleClassMap.ghost2 = Enemy_ghost2;
         §§push(roleClassMap);
         if(!(-99 << 3))
         {
            switch(127)
            {
            }
         }
         §§pop().ghost3 = Enemy_ghost3;
         roleClassMap.rock1 = Enemy_rock1;
         GameMain.roleClassMap = roleClassMap;
         ArmorRoot.configureRoles();
         if(!roleData1.life)
         {
            §§push(Cfg.roleData[roleName2]);
            if(false)
            {
               if(!(13 - -63))
               {
               }
               if(-62 - 65 >= 84 << 1)
               {
               }
               46 + 88;
            }
            if(!§§pop())
            {
            }
         }
         game_mc = new GameMain();
         container.addChild(game_mc);
         game_mc.init1();
         if(onChangeStage_framework != null)
         {
            onChangeStage_framework();
         }
         if(playerNum == 2 && stageName == "forest2")
         {
            func2 = function():void
            {
               var _loc1_:* = GameMain.self.addNPC("npcEvent_2playerHelp",1000,370,1.4,1);
            };
            setTimeout(func2,150);
         }
      }
      
      public static function getStageData(param1:String) : Object
      {
         §§push(GameManager);
         if(!typeof (0x0E | -20))
         {
            switch(78)
            {
            }
            if((0x5A ^ -100) >= true)
            {
            }
            if(true !== (0x52 ^ 0x53))
            {
            }
         }
         §§push(StageData);
         if(!typeof (17 + -97))
         {
            if(~0x25)
            {
            }
            if(GameManager >= true)
            {
            }
         }
         §§push(§§pop().stageData);
         if(!(-124 & -114))
         {
            switch(-66)
            {
            }
         }
         §§push(param1);
         if(!typeof (-124 & 0x67))
         {
            if(!~-112)
            {
            }
            if((0x63 | 0x0F) < (-38 | -104))
            {
            }
         }
         return §§pop()[§§pop()];
      }
      
      public static function changeStage(param1:String = "", param2:String = "") : void
      {
         var getData:*;
         var nextStage:String;
         var _stageSwfName:String;
         if(DarkCampaign.gate(param1,param2,false))
         {
            return;
         }
         if(!(Boolean(0x6A & -43)))
         {
            if(true >= (0x53 | 0x30))
            {
            }
            switch(-123)
            {
            }
            switch(-21)
            {
            }
         }
         nextStage = param1;
         _stageSwfName = param2;
         trace("changeStage============");
         if(false)
         {
            switch(118)
            {
            }
            switch(-98)
            {
            }
            throw -31 | 0x6C;
         }
         getData = function(param1:String):void
         {
            roleData[param1] = {};
            roleData[param1].life = roleObj[param1].lifeCon.life;
            roleData[param1].power = roleObj[param1].powerCon.power;
         };
         getData(roleName1);
         if(GameMain.playerArr.length == 2)
         {
            getData(roleName2);
         }
         Transit.transit(container,container,7,null,15);
         Transit.start();
         clearGame();
         if(nextStage == "")
         {
            if(StageData.stageData[stageName])
            {
               nextStage = StageData.stageData[stageName].toArea;
            }
            else
            {
               nextStage = Cfg.stageData[stageName].toArea;
            }
         }
         §§push(§§newactivation());
         if(!GameManager)
         {
            switch(82)
            {
            }
         }
         if(§§pop().§§slot[1] == "passGame")
         {
            nextStage = "town1";
         }
         else
         {
            if(nextStage == "map")
            {
               if(showMap != null)
               {
                  showMap();
               }
               return;
            }
            if(nextStage == "win")
            {
               if(showWin != null)
               {
                  showWin();
               }
               if(!(-126 ^ -35))
               {
                  return true;
               }
               return;
            }
         }
         §§push(§§newactivation());
         if(!(-36 - 110))
         {
            return 89 << 1;
         }
         if(§§pop().§§slot[2] != "")
         {
            stageSwfName = _stageSwfName;
         }
         stageName = nextStage;
         process1();
         ++stagePass;
         if(onChangeStage_framework != null)
         {
            onChangeStage_framework();
         }
      }
      
      public static function startHardMode() : void
      {
      }
      
      public static function checkPause() : Boolean
      {
         return FrameControl.inPause;
      }
      
      public static function toMainMenu() : void
      {
         §§push(GameManager);
         if(!~0x38)
         {
            if(!(-39 ^ -101))
            {
            }
            throw 103 + 6;
         }
         trace("toMainMenu============");
         §§push(§§findproperty(score));
         §§push(0);
         if(!(Boolean(83 - 42)))
         {
            if(!(0x70 ^ 0x7C))
            {
            }
            switch(18)
            {
            }
            if(true >= (0x3B ^ -98))
            {
            }
         }
         §§pop().score = §§pop();
      }
      
      public static function clearGame(param1:String = "") : void
      {
         trace("clearGame============");
         if(!(0x3D & 8))
         {
            if(!(108 << 2))
            {
            }
         }
         if(Boolean(game_mc) && Boolean(game_mc.stage))
         {
            game_mc.clearGame();
         }
         var _temp_2:* = Boolean(game_mc);
         §§push(_temp_2);
         if(_temp_2)
         {
            §§pop();
            if(!~0x6C)
            {
               if(~0x53 < (-41 ^ -84))
               {
               }
               switch(-9)
               {
               }
            }
            §§push(Boolean(game_mc.stage));
            if(!(0x1C ^ 0x4F))
            {
               if((9 | -49) != ~0x5A)
               {
               }
               switch(-38)
               {
               }
            }
         }
         if(§§pop())
         {
            container.removeChild(game_mc);
         }
      }
      
      public static function gameOver() : void
      {
         §§push(§§findproperty(trace));
         if(!typeof (-84 & -106))
         {
            switch(114)
            {
            }
            if((0x28 ^ -127) !== 53 - -72)
            {
            }
            switch(99)
            {
            }
         }
         §§pop().trace("gameOver============");
         clearGame();
         resetLife();
         if(!GameManager)
         {
            if(GameManager)
            {
            }
         }
         if(gameOverToFrameWork != null)
         {
            gameOverToFrameWork();
         }
      }
      
      public static function gameWin2() : void
      {
         if(DarkCampaign.gate("","",true))
         {
            return;
         }
         §§push(§§findproperty(trace));
         §§push("gameWin============");
         if(!(35 - 19))
         {
            switch(88)
            {
            }
            switch(-99)
            {
            }
            if(-7 - 94 == (0x49 ^ 0x29))
            {
            }
         }
         §§pop().trace(§§pop());
         clearGame();
         if(!(Boolean(-2 << 3)))
         {
            if(false)
            {
            }
            if(0x55 | -118)
            {
            }
         }
         §§push(gameWinToFrameWork);
         if(!true)
         {
            switch(-106)
            {
            }
            if(!~0x24)
            {
            }
            if(!(101 + 101))
            {
            }
         }
         §§push(null);
         if(!typeof (-32 + 25))
         {
            if(-47 >> 2 > GameManager)
            {
            }
            if(54 - -96)
            {
            }
         }
         if(§§pop() != §§pop())
         {
            gameWinToFrameWork();
            if(!typeof (69 + 43))
            {
               switch(83)
               {
               }
            }
         }
      }
      
      public static function resetLife() : *
      {
         try
         {
            roleData[roleName1] = {};
            roleData[roleName1].life = Cfg.roleData[roleName1].lifeMax;
            §§push(roleData[roleName1]);
            §§push(Cfg.roleData);
            §§push(roleName1);
            if(!Boolean(~0x3F))
            {
               switch(-33)
               {
               }
            }
            §§pop().power = §§pop()[§§pop()].powerMax;
            if(GameMain.role1)
            {
               GameMain.role1.lifeCon.life = roleData[roleName1].life;
               GameMain.role1.powerCon.power = roleData[roleName1].power;
            }
            if(GameMain.playerArr.length == 2)
            {
               if(!roleName2)
               {
                  return;
               }
               roleData[roleName2] = {};
               roleData[roleName2].life = Cfg.roleData[roleName2].lifeMax;
               §§push(roleData[roleName2]);
               if(!(104 + -84))
               {
                  0x7D ^ -23;
                  switch(-25)
                  {
                  }
               }
               §§pop().power = Cfg.roleData[roleName2].powerMax;
               §§push(GameMain);
               if(!(18 >> 1))
               {
                  switch(-106)
                  {
                  }
                  GameManager;
               }
               §§push(§§pop().role2);
               if(!(Boolean(100 << 0)))
               {
                  if(~0x78 > -126 << 2)
                  {
                  }
                  -33 << 3;
               }
               if(§§pop())
               {
                  GameMain.role2.lifeCon.life = roleData[roleName2].life;
                  GameMain.role2.powerCon.power = roleData[roleName2].power;
               }
            }
         }
         catch(e:*)
         {
         }
      }
      
      public static function passLevel() : void
      {
         if(!Boolean(~0x32))
         {
            if(~0x2B <= true)
            {
            }
            if(88 >> 1 === (0x6F ^ 0x37))
            {
            }
         }
         §§push(§§findproperty(trace));
         §§push("passLevel============");
         if(!typeof GameManager)
         {
            if(14 >> 1)
            {
            }
            if(0x27 | 0x2E)
            {
            }
         }
         §§pop().trace(§§pop());
         if(!(-128 ^ 0x21))
         {
            switch(18)
            {
            }
            return -7 | -9;
         }
         §§push(§§findproperty(clearGame));
         if(!(Boolean(-51 - 83)))
         {
            switch(83)
            {
            }
         }
         §§pop().clearGame();
      }
      
      public static function pause() : Boolean
      {
         §§push(GameManager);
         if(!(0x5A | 0x7C))
         {
            if(0x7D & -55)
            {
            }
            if(!(-127 | -81))
            {
            }
         }
         §§push(FrameControl.inPause);
         if(!(-74 ^ 0x2C))
         {
            if(!(-14 << 0))
            {
            }
            if(true <= -82 << 2)
            {
            }
            if(!(-79 - -19))
            {
            }
         }
         if(§§pop())
         {
            FrameControl.inPause = false;
         }
         else
         {
            FrameControl.inPause = true;
         }
         §§push(FrameControl);
         if(!typeof (11 - 48))
         {
            if(!~0x25)
            {
            }
            switch(-88)
            {
            }
            if(54 << 0)
            {
            }
         }
         return §§pop().inPause;
      }
   }
}

§§push(§§findproperty(GameManager));
if(!(16 << 3))
{
   switch(-39)
   {
   }
}
§§push(DisplayObjectContainer);
if(!(Boolean(96 >> 3)))
{
   0x4B | 0x0D;
}
if(!(124 << 2))
{
   switch(-97)
   {
   }
   switch(22)
   {
   }
}
§§push(§§newclass(GameManager,MovieClip));
if(!~0x0C)
{
   switch(-8)
   {
   }
}

