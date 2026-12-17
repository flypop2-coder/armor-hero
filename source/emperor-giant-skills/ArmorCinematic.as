package
{
   import flash.display.*;
   import flash.filters.GlowFilter;
   import flash.geom.*;
   import flash.text.*;
   import flash.utils.getDefinitionByName;
   
   public class ArmorCinematic
   {
      
      public var back:Sprite = new Sprite();
      
      public var front:Sprite = new Sprite();
      
      private var background:MovieClip;
      
      private var portrait:MovieClip;
      
      private var charge:MovieClip;
      
      private var impact:MovieClip;
      
      private var streaks:Sprite = new Sprite();
      
      private var particles:Sprite = new Sprite();
      
      private var ghosts:Sprite = new Sprite();
      
      private var weaponArc:Sprite = new Sprite();
      
      private var clips:Array = [];
      
      private var role:*;
      
      private var slot:int;
      
      private var color:uint;
      
      private var duration:int;
      
      private var hitAt:int;
      
      private var title:TextField = new TextField();
      
      public var phase:String = "蓄力";
      
      public var age:int = 0;
      
      public function ArmorCinematic(r:*, index:int, s:int, life:int, hit:int)
      {
         super();
         role = r;
         slot = s;
         duration = life;
         hitAt = hit;
         color = [0,0,16762714,7794068,15661311,16766051][index];
         back.mouseEnabled = false;
         back.mouseChildren = false;
         front.mouseEnabled = false;
         front.mouseChildren = false;
         GameMain.view_ld.addChildAt(back,0);
         r.char_ld.addChild(front);
         background = asset(r.roleName + "_effect_background");
         back.addChild(background);
         if(index == 5 && (s == 2 || s == 5))
         {
            background.alpha = 0.82;
         }
         if(index == 3)
         {
            background.transform.colorTransform = new ColorTransform(0.5,1.15,0.62,1,0,7,0);
         }
         back.addChild(streaks);
         portrait = asset(r.roleName + "_effect_cutin");
         portrait.scaleX = portrait.scaleY = 1.8;
         back.addChild(portrait);
         title.defaultTextFormat = new TextFormat("Arial",26,color,true);
         title.text = ArmorRoot.skills[index][s];
         title.width = 340;
         title.height = 42;
         title.x = 282;
         title.y = 93;
         title.mouseEnabled = false;
         title.filters = [new GlowFilter(462878,1,5,5,5)];
         back.addChild(title);
         front.addChild(ghosts);
         weaponArc.blendMode = BlendMode.ADD;
         front.addChild(weaponArc);
         charge = asset("eff_super1_armor");
         charge.blendMode = BlendMode.ADD;
         charge.transform.colorTransform = tint(index);
         front.addChild(charge);
         impact = asset("eff_super1_armor");
         impact.blendMode = BlendMode.ADD;
         impact.transform.colorTransform = tint(index);
         front.addChild(impact);
         front.addChild(particles);
         update(0);
      }
      
      public function get bodyEchoCount() : int
      {
         return ghosts.numChildren;
      }
      
      private function asset(name:String) : MovieClip
      {
         var c:Class = getDefinitionByName(name) as Class;
         var m:MovieClip = new c();
         m.stop();
         return m;
      }
      
      private function tint(index:int) : ColorTransform
      {
         if(index == 3)
         {
            return new ColorTransform(0.3,1,0.38,1,5,35,6);
         }
         if(index == 4)
         {
            return new ColorTransform(0.85,0.9,1,1,40,40,40);
         }
         return new ColorTransform(1,0.65,0.25,1,50,25,0);
      }
      
      public function update(frame:int) : void
      {
         age = frame;
         phase = age < hitAt ? "蓄力" : (age < hitAt + 8 ? "爆发" : "收招");
         var swordMotion:Boolean = role.roleName == "EM" && (slot == 0 || slot == 3);
         var anchor:Point = GameMain.view_ld.globalToLocal(role.root.localToGlobal(new Point(0,0)));
         back.x = anchor.x;
         back.y = anchor.y;
         back.scaleX = back.scaleY = GameMain.sceneView_mc ? 1 / GameMain.sceneView_mc.scale : 1;
         var fade:Number = Math.min(1,(age + 1) / 4,(duration - age + 1) / 7);
         back.alpha = fade * (slot == 0 ? 0.76 : 1);
         background.scaleX = background.scaleY = 1.06;
         background.x = -20 + int(Math.sin(age * 0.45) * 5);
         background.y = -14;
         portrait.visible = slot > 0 && age < Math.min(hitAt + 3,23) && !swordMotion && role.roleName != "DT" && !(role.roleName == "EM" && slot == 1);
         portrait.alpha = Math.min(0.95,fade);
         portrait.x = -30 + Math.min(1,age / 6) * 50;
         portrait.y = 132;
         title.visible = age < Math.min(hitAt + 6,32) && !(role.roleName == "EM" && (slot == 2 || slot == 5));
         title.x = 282 + Math.max(0,5 - age) * 18;
         var g:Graphics = streaks.graphics;
         g.clear();
         var i:int = 0;
         while(i < 20)
         {
            var yy:int = (i * 29 + age * (i % 2 == 0 ? 3 : -2) + 4600) % 460;
            var xx:int = (i * 113 + age * (slot == 0 ? 16 : 27)) % 850 - 160;
            g.beginFill(color,0.1 + i % 3 * 0.06);
            g.drawRect(xx,yy,55 + i % 4 * 33,2 + i % 2);
            g.endFill();
            i++;
         }
         if(slot == 4)
         {
            i = 0;
            while(i < 7)
            {
               g.beginFill(i % 2 == 0 ? 16773824 : color,0.12 + Math.min(0.23,age * 0.009));
               g.drawRect(185 + i * 44,-460 + Math.min(460,age * 25),10 + i % 3 * 7,460);
               g.endFill();
               i++;
            }
         }
         front.x = role.px;
         front.y = role.py;
         var figureScale:Number = ArmorRoot.emperorEffectScale(role);
         front.scaleX = role.dir * figureScale;
         front.scaleY = figureScale;
         front.alpha = fade;
         charge.x = 0;
         charge.y = -65;
         charge.scaleX = charge.scaleY = 0.65 + Math.min(1,age / Math.max(1,hitAt)) * 0.6;
         if(swordMotion)
         {
            charge.x = 20;
            charge.y = -94;
            charge.scaleX = charge.scaleY = 0.38 + Math.min(1,age / Math.max(1,hitAt)) * 0.22;
            charge.alpha = 0.6;
         }
         charge.visible = age < hitAt + 3;
         charge.gotoAndStop(1 + age % charge.totalFrames);
         impact.visible = age >= hitAt && age < hitAt + 12;
         impact.x = 65;
         impact.y = -66;
         impact.scaleX = slot == 4 ? 3.5 : (slot == 2 ? 1.8 : 1.1);
         impact.scaleY = slot == 4 ? 2.5 : (slot == 2 ? 1.8 : 1.1);
         impact.gotoAndStop(1 + Math.max(0,age - hitAt) % impact.totalFrames);
         if(swordMotion)
         {
            impact.x = 110;
            impact.y = slot == 0 ? -58 : -110;
            impact.scaleX = impact.scaleY = 0.65;
            impact.alpha = 0.7;
         }
         if(role.roleName == "DT" && slot == 2)
         {
            phase = age < 12 ? "蓄势" : (age < 38 ? "跃起" : (age < 43 ? "蓄掌" : (age < hitAt ? "下砸" : (age < hitAt + 8 ? "落地冲击" : "收招"))));
            impact.x = 35;
            impact.y = -8;
            impact.scaleX = 2.5;
            impact.scaleY = 0.7;
         }
         drawWeaponArc(age);
         if(!swordMotion && role.roleName != "DT" && role.roleName != "XA" && age >= Math.max(2,hitAt - 8) && age <= hitAt + 6 && age % 3 == 0)
         {
            var cls:Class = getDefinitionByName(role.roleName + "_canon_" + slot) as Class;
            var echo:MovieClip = new cls();
            echo.gotoAndStop(role.act_mc.currentFrame);
            // The foreground already follows the actor; avoid scaling echoes twice.
            echo.scaleX = echo.scaleY = role.scale / figureScale;
            echo.alpha = 0.28;
            echo.transform.colorTransform = new ColorTransform(0.3,0.3,0.3,1,(color >> 16 & 0xFF) * 0.5,(color >> 8 & 0xFF) * 0.5,(color & 0xFF) * 0.5);
            ghosts.addChild(echo);
            clips.push({
               "mc":echo,
               "life":9
            });
         }
         i = clips.length - 1;
         while(i >= 0)
         {
            var item:Object = clips[i];
            var _loc16_:Object = item;
            var _loc17_:Number = Number(_loc16_.life) - 1;
            _loc16_.life = _loc17_;
            item.mc.x -= 3;
            item.mc.alpha = 0.28 * item.life / 9;
            if(item.life <= 0)
            {
               ArmorDisplay.release(item.mc);
               clips.splice(i,1);
            }
            i--;
         }
         g = particles.graphics;
         g.clear();
         i = 0;
         while(i < 24)
         {
            var angle:Number = i * 2.399;
            var radius:Number = age < hitAt ? 72 - (age * 3 + i * 11) % 64 : 12 + ((age - hitAt) * 13 + i * 7) % 150;
            var x:Number = Math.cos(angle) * radius + (age < hitAt ? 0 : 65);
            var y:Number = -62 + Math.sin(angle) * radius * 0.64;
            g.beginFill(i % 3 == 0 ? 16777215 : color,0.8);
            g.drawRect(int(x),int(y),i % 3 == 0 ? 4 : 2,2);
            g.endFill();
            i++;
         }
      }
      
      private function drawWeaponArc(frame:int) : void
      {
         var g:Graphics = weaponArc.graphics;
         g.clear();
         if(slot > 1 || role.roleName == "EM")
         {
            return;
         }
         var swing:int = frame - hitAt;
         if(swing < -3 || swing > 5)
         {
            return;
         }
         var alpha:Number = Math.min(1,(swing + 4) / 3,(6 - swing) / 4);
         if(role.roleName == "HX")
         {
            g.lineStyle(2,12582896,alpha * 0.75);
            g.moveTo(26,-79);
            g.lineTo(155 + Math.min(3,swing) * 7,-79);
            g.lineStyle(1,6674849,alpha * 0.6);
            g.moveTo(30,-83);
            g.lineTo(143,-83);
            return;
         }
         var finish:Number = -1.3 + Math.min(1,(swing + 3) / 5) * 2.05;
         var layer:int = 0;
         while(layer < 3)
         {
            var radius:Number = 82 - layer * 4;
            g.lineStyle(layer == 0 ? 3 : 1,layer == 0 ? 16777215 : color,alpha * (0.68 - layer * 0.18));
            var i:int = 0;
            while(i <= 14)
            {
               var angle:Number = finish - 1 + i / 14;
               var x:Number = 12 + Math.cos(angle) * radius;
               var y:Number = -96 + Math.sin(angle) * radius;
               if(i == 0)
               {
                  g.moveTo(x,y);
               }
               else
               {
                  g.lineTo(x,y);
               }
               i++;
            }
            layer++;
         }
      }
      
      public function elementPhase(index:int) : void
      {
         background.transform.colorTransform = index == 0 ? new ColorTransform(1,0.38,0.16,1) : (index == 1 ? new ColorTransform(0.25,0.9,2,1) : (index == 2 ? new ColorTransform(0.2,0.5,2.4,1) : (index == 3 ? new ColorTransform(1,0.85,0.4,1) : (index == 4 ? new ColorTransform(0.75,1.1,1.7,1) : new ColorTransform()))));
      }
      
      public function dispose() : void
      {
         ArmorDisplay.release(back);
         ArmorDisplay.release(front);
         clips = [];
      }
   }
}

