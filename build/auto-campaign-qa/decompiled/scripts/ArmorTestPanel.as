package
{
   import flash.display.*;
   import flash.events.MouseEvent;
   import flash.external.ExternalInterface;
   import flash.text.*;
   
   public class ArmorTestPanel extends Sprite
   {
      
      public var opened:Boolean = false;
      
      public var side:int = 1;
      
      public var rank:int = 1;
      
      public var tab:String = "monsters";
      
      public var selectedLevel:int = 1;
      
      private var host:*;
      
      private var launcher:Sprite = new Sprite();
      
      private var modal:Sprite = new Sprite();
      
      private var content:Sprite = new Sprite();
      
      private var feedback:String = "";
      
      public function ArmorTestPanel(owner:*)
      {
         super();
         host = owner;
         mouseEnabled = false;
         addChild(launcher);
         addChild(modal);
         modal.addChild(content);
         modal.visible = false;
         launcher.x = 574;
         launcher.y = 12;
         button(launcher,"测试面板","open",0,0,76,28,2311258);
         modal.addEventListener(MouseEvent.CLICK,absorb);
         modal.addEventListener(MouseEvent.MOUSE_DOWN,absorb);
         modal.addEventListener(MouseEvent.MOUSE_UP,absorb);
      }
      
      private function absorb(e:MouseEvent) : void
      {
         e.stopPropagation();
      }
      
      private function label(parent:Sprite, text:String, x:Number, y:Number, w:Number, h:Number, size:int = 12, color:uint = 14477809) : TextField
      {
         var t:TextField = new TextField();
         t.defaultTextFormat = new TextFormat("Arial",size,color,true);
         t.text = text;
         t.x = x;
         t.y = y;
         t.width = w;
         t.height = h;
         t.wordWrap = true;
         t.selectable = false;
         t.mouseEnabled = false;
         parent.addChild(t);
         return t;
      }
      
      private function button(parent:Sprite, text:String, key:String, x:Number, y:Number, w:Number, h:Number, color:uint = 1914183) : void
      {
         var b:Sprite = new Sprite();
         b.name = key;
         b.x = x;
         b.y = y;
         b.buttonMode = true;
         b.mouseChildren = false;
         b.graphics.lineStyle(1,5337220);
         b.graphics.beginFill(color);
         b.graphics.drawRoundRect(0,0,w,h,5);
         b.graphics.endFill();
         label(b,text,6,5,w - 10,h - 5,12);
         b.addEventListener(MouseEvent.CLICK,clicked);
         parent.addChild(b);
      }
      
      public function update(playing:Boolean) : void
      {
         visible = playing;
         launcher.y = GameManager.playerNum == 2 ? 116 : 12;
         if(!playing && opened)
         {
            host.trainingOpen(false);
         }
      }
      
      public function show(value:Boolean) : void
      {
         opened = value;
         modal.visible = value;
         launcher.visible = !value;
         if(value)
         {
            feedback = "";
            draw();
         }
      }
      
      public function draw() : void
      {
         while(content.numChildren)
         {
            content.removeChildAt(0);
         }
         content.graphics.clear();
         modal.graphics.clear();
         modal.graphics.beginFill(330256,0.82);
         modal.graphics.drawRect(0,0,660,460);
         modal.graphics.endFill();
         var g:Graphics = content.graphics;
         g.lineStyle(1,6325656);
         g.beginFill(1056556,0.99);
         g.drawRoundRect(28,58,604,360,12);
         g.endFill();
         label(content,"对局测试",45,71,150,30,20,16769441);
         button(content,"关闭 / 继续","close",514,70,100,29);
         button(content,host.cooldownsDisabled ? "☑ 无冷却＋无限能量" : "□ 无冷却＋无限能量","cooldown",257,70,192,29,host.cooldownsDisabled ? 3631169 : 1914183);
         button(content,"怪兽管理","tab:monsters",45,112,98,29,tab == "monsters" ? 4546681 : 1914183);
         button(content,"直接释放技能","tab:skills",153,112,118,29,tab == "skills" ? 4546681 : 1914183);
         button(content,"自动战斗","tab:auto",281,112,100,29,tab == "auto" ? 4546681 : 1914183);
         button(content,"背景音乐","tab:music",391,112,100,29,tab == "music" ? 4546681 : 1914183);
         button(content,"选择关卡","tab:levels",501,112,113,29,tab == "levels" ? 4546681 : 1914183);
         var info:Object = host.trainingInfo(side,rank);
         if(tab == "monsters")
         {
            var rankIndex:int = 1;
            while(rankIndex <= 3)
            {
               button(content,["原级 ×1","强化 ×2","狂暴 ×4"][rankIndex - 1],"rank:" + rankIndex,318 + (rankIndex - 1) * 98,149,90,26,rank == rankIndex ? 7362350 : 1914183);
               rankIndex++;
            }
            label(content,"场上 " + info.total + " / 20 · 当前强度各类数量",45,151,270,23,11,11519443);
            var i:int = 0;
            while(i < info.monsters.length)
            {
               var m:Object = info.monsters[i];
               var x:Number = 45 + i % 2 * 290;
               var y:Number = 181 + int(i / 2) * 41;
               label(content,m.name + "  " + m.count + " 只",x,y + 5,171,26,12);
               button(content,"−","remove:" + m.id,x + 174,y,37,29);
               button(content,"＋","add:" + m.id,x + 221,y,37,29);
               i++;
            }
            button(content,"清空场上怪兽","clear",45,361,138,30);
         }
         else if(tab == "levels")
         {
            var stages:Object = host.trainingStages();
            label(content,(stages.current > 0 ? "当前：第 " + stages.current + " 关" : "当前：独立对局") + "  ·  共 24 关",45,151,565,24,13,11519443);
            i = 1;
            while(i <= stages.total)
            {
               button(content,stages.levels[i - 1].shadowOnly ? "24 · 黑魔兽" : (stages.levels[i - 1].arena ? i + " · 黑暗对决" : "第 " + i + " 关"),"level:" + i,45 + (i - 1) % 6 * 95,180 + int((i - 1) / 6) * 35,87,29,selectedLevel == i ? 7362350 : (stages.current == i ? 3631169 : (stages.levels[i - 1].arena || stages.levels[i - 1].shadowOnly ? 4210003 : 1914183)));
               i++;
            }
            var chosen:Object = stages.levels[selectedLevel - 1];
            var summary:String = chosen.shadowOnly ? "黑魔兽终关 · 共 " + chosen.shadowEnemies + " 只 · 每批 " + chosen.shadowBatch + " 只" : (chosen.arena ? "黑暗对决 · " + chosen.arenaEnemies + " 名黑暗铠甲" : "每波追加 " + chosen.elites + " 名高级怪兽") + (chosen.shadowEnemies > 0 ? " ＋ " + chosen.shadowEnemies + " 只黑魔兽" : "");
            label(content,"第 " + selectedLevel + " 关 · " + summary,45,320,565,24,13,16769441);
            label(content,"保留当前铠甲与单／双人模式，重新开始所选关卡。",45,347,565,23,11,11519443);
            label(content,feedback || (stages.available ? "5、10、15、20 关黑暗对决；24 关黑魔兽终关。" : "关卡选择适用于单人闯关与双人合作。"),45,379,400,27,11,13943966);
            if(stages.available)
            {
               button(content,"进入第 " + selectedLevel + " 关","stage:enter",453,374,161,29,3631169);
            }
         }
         else if(tab == "auto")
         {
            var players:Array = host.autoState().players;
            i = 0;
            while(i < players.length)
            {
               var a:Object = players[i];
               var ax:Number = 45 + i * 290;
               label(content,(i == 0 ? "主玩家 · 1P" : "副玩家 · 2P") + (a.role ? " · " + ArmorRoot.names[ArmorRoot.ids.indexOf(a.role)] : ""),ax,161,273,30,15,16769441);
               label(content,a.present ? (a.enabled ? "自动战斗已开启" : "当前由玩家操作") : "该玩家未出场，请先开始双人对局",ax,198,270,35,12,11519443);
               button(content,a.present ? (a.enabled ? "关闭自动战斗" : "开启自动战斗") : "玩家未出场 / 已倒下","auto:" + (i + 1),ax,242,258,34,a.enabled ? 3631169 : 1914183);
               i++;
            }
            label(content,"主动接敌，前进 J/K 和近身普攻为主，技能为辅；转身追击、躲避危险，拾取能量和生命包。",45,295,558,42,13,14477809);
            label(content,"两个玩家可以分别开启，也可以同时开启。手动按键会暂时接管，停止操作后自动继续。",45,339,558,37,12,11519443);
         }
         else if(tab == "music")
         {
            label(content,"背景音乐 · 独立控制",45,162,550,30,17,16769441);
            label(content,"切换游戏原配乐或导入本地音乐，可设置音量与单曲循环。\n刑天曲目与帝皇专属配乐可分别绑定音频文件。",45,202,550,58,14,11519443);
            button(content,"打开音乐库","music:open",45,278,180,34,3631169);
            button(content,"恢复游戏原配乐","music:default",244,278,180,34);
         }
         else
         {
            button(content,"1P","side:1",534,149,36,29,side == 1 ? 7362350 : 1914183);
            if(info.hasP2)
            {
               button(content,"2P","side:2",580,149,36,29,side == 2 ? 7362350 : 1914183);
            }
            label(content,info.role + " · 测试释放自动补足能量、清除冷却",45,151,475,24,12,11519443);
            i = 0;
            while(i < info.skills.length)
            {
               var s:Object = info.skills[i];
               button(content,s.name,"cast:" + s.key,45 + i % 3 * 190,181 + int(i / 3) * (info.skills.length > 12 ? 35 : 40),178,29);
               i++;
            }
            button(content,"恢复生命与能量","restore",45,361,153,30);
         }
         if(tab != "levels")
         {
            label(content,feedback || (tab == "music" ? "音乐页中对局暂停，音乐可播放；关闭面板后继续对局。" : (tab == "auto" ? "关闭面板后开始自动战斗；按当前能量和冷却设置出招。" : "面板打开时对局暂停；点击技能后关闭面板并播放招式。")),tab == "auto" || tab == "music" ? 45 : 210,tab == "auto" ? 382 : 365,tab == "auto" || tab == "music" ? 558 : 400,35,11,13943966);
         }
      }
      
      private function clicked(e:MouseEvent) : void
      {
         var key:String;
         var parts:Array;
         var result:Object;
         var player:Object;
         e.stopImmediatePropagation();
         key = e.currentTarget.name;
         if(key == "open")
         {
            host.trainingOpen(true);
            return;
         }
         if(key == "close")
         {
            host.trainingOpen(false);
            return;
         }
         parts = key.split(":");
         if(parts[0] == "tab")
         {
            tab = parts[1];
            feedback = "";
            if(tab == "levels")
            {
               selectedLevel = Math.max(1,host.trainingStages().current);
            }
         }
         else if(parts[0] == "level")
         {
            selectedLevel = Math.max(1,Math.min(24,int(parts[1])));
         }
         else if(key == "stage:enter")
         {
            result = host.trainingStage(selectedLevel);
            if(result.ok)
            {
               return;
            }
            feedback = result.message;
         }
         else if(parts[0] == "rank")
         {
            rank = int(parts[1]);
         }
         else if(parts[0] == "side")
         {
            side = int(parts[1]);
         }
         else if(parts[0] == "auto")
         {
            player = host.autoState().players[int(parts[1]) - 1];
            if(player.present)
            {
               host.trainingAuto(int(parts[1]),!player.enabled);
               feedback = (parts[1] == "1" ? "主玩家" : "副玩家") + "自动战斗已" + (player.enabled ? "关闭" : "开启");
            }
            else
            {
               feedback = "该玩家未出场，请先开始双人对局。";
            }
         }
         else if(parts[0] == "add" || parts[0] == "remove")
         {
            feedback = host.trainingMonster(parts[1],rank,parts[0] == "add" ? 1 : -1);
         }
         else if(key == "cooldown")
         {
            host.trainingCooldown(!host.cooldownsDisabled);
            feedback = "双方无冷却、无限能量；状态已保存，重开或刷新后保留。";
         }
         else if(key == "clear")
         {
            feedback = host.trainingClear();
         }
         else if(key == "restore")
         {
            feedback = host.trainingRestore(side);
         }
         else if(key == "music:default")
         {
            if(ExternalInterface.available)
            {
               ExternalInterface.call("armorMusicDefault");
            }
            else
            {
               ArmorAudio.musicSettings("auto",1,true);
            }
            feedback = "已恢复游戏原配乐。";
         }
         else if(parts[0] == "cast")
         {
            feedback = host.trainingCast(parts.slice(1).join(":"),side);
            if(!opened)
            {
               return;
            }
         }
         draw();
         if(key == "tab:music" || key == "music:open")
         {
            if(ExternalInterface.available)
            {
               try
               {
                  ExternalInterface.call("armorMusicOpen");
               }
               catch(error:Error)
               {
                  feedback = "音乐库未加载，请从启动脚本打开游戏。";
                  draw();
               }
            }
         }
      }
      
      public function snapshot() : Object
      {
         var a:Object = host.autoState();
         return {
            "cooldownsDisabled":host.cooldownsDisabled,
            "open":opened,
            "side":side,
            "rank":rank,
            "tab":tab,
            "selectedLevel":selectedLevel,
            "totalLevels":24,
            "autoPlayers":a.players
         };
      }
   }
}

