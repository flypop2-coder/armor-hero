package
{
   import enemy.bull.Enemy_bull3;
   import flash.display.*;
   import flash.events.Event;
   import flash.utils.getDefinitionByName;
   
   public class ShadowBoss extends Enemy_bull3
   {
      
      public var attack:String = "arrival";
      
      public var age:int = 0;
      
      public var enraged:Boolean = false;
      
      public var attackLog:Array = [];
      
      public var shotLog:Array = [];
      
      public var autonomous:Boolean = true;
      
      public var trainingPower:Number = 1;
      
      public var engageDistance:Number = 475;
      
      private var shots:Array = [];
      
      private var cue:MovieClip;
      
      private var counter:int = 0;
      
      private var cooldown:int = 0;
      
      private var deathFrames:int = 0;
      
      private var targetX:Number = 0;
      
      private var targetY:Number = 0;
      
      private var shotDamage:Number = 1;
      
      public function ShadowBoss()
      {
         super();
         preName = "shadow";
         class_RoleData = ShadowData;
         scale = 2.16;
         bodyWid_half = 49;
         bodyHei = 208;
         vRate_x = 1;
         vRate_y = 1;
         skObjSwfName = "skObj_enemy";
         addEventListener(Event.REMOVED_FROM_STAGE,clean);
      }
      
      override public function setAI() : void
      {
         AICon = null;
      }
      
      override public function doHurt(h:*, direction:*) : Boolean
      {
         if(isDie)
         {
            return false;
         }
         var rate:Number = h.damageRate ? Number(h.damageRate) : 1;
         lifeCon.setLife(-Math.max(1,Number(h.damage) * Cfg.damage * rate * 0.85));
         if(isDie)
         {
            attack = "die";
            age = 0;
            moveCon.clearVar();
            actArr = [];
            actLinkArr = [];
            actCon.doAction("die");
            clearShots();
            hideCue();
         }
         else if(attack == "" && cooldown > 8)
         {
            actCon.doAction("hurt");
            cooldown = 14;
         }
         return true;
      }
      
      override public function process(event:*) : *
      {
         var waiting:Boolean = PageCfg.paused || f_frz > 0;
         var result:* = super.process(event);
         if(waiting || !stage)
         {
            return result;
         }
         if(isDie)
         {
            if(attack != "die")
            {
               attack = "die";
               actCon.doAction("die");
               clearShots();
               hideCue();
            }
            ++deathFrames;
            if(deathFrames > 64)
            {
               remove();
            }
            return result;
         }
         if(lifeCon && lifeCon.life < lifeCon.lifeMax * 0.5 && !enraged)
         {
            enraged = true;
            cooldown = 0;
         }
         var i:int = shots.length - 1;
         while(i >= 0)
         {
            if(!shots[i].update())
            {
               shotLog.push(shots[i].snapshot());
               if(shotLog.length > 50)
               {
                  shotLog.shift();
               }
               shots[i].dispose();
               shots.splice(i,1);
            }
            i--;
         }
         if(attack && action != attack)
         {
            beginAttack(attack);
         }
         if(attack)
         {
            perform();
            return result;
         }
         if(!autonomous)
         {
            return result;
         }
         var target:* = nearest();
         if(!target)
         {
            return result;
         }
         if(cooldown > 0)
         {
            --cooldown;
            if(cooldown == 0)
            {
               actCon.doAction("stand");
            }
            return result;
         }
         dir = target.px >= px ? 1 : -1;
         if(Math.abs(target.px - px) > engageDistance)
         {
            if(action != "walk_f")
            {
               actCon.doAction("walk_f");
            }
            moveCon.doMoveX(dir * 2.4);
            return result;
         }
         var sequence:Array = enraged ? ["palms","chest","storm","mouth"] : ["palms","mouth","chest","storm"];
         beginAttack(sequence[counter++ % 4]);
         return result;
      }
      
      private function nearest() : *
      {
         var found:* = null;
         var distance:Number = 99999;
         if(oppArr)
         {
            for each(var r in oppArr)
            {
               if(r && r.stage && !r.isDie && Math.abs(r.px - px) < distance)
               {
                  found = r;
                  distance = Math.abs(r.px - px);
               }
            }
         }
         return found;
      }
      
      public function beginAttack(name:String) : void
      {
         if(isDie || ["palms","mouth","chest","storm","arrival"].indexOf(name) < 0)
         {
            return;
         }
         hideCue();
         attack = name;
         age = 0;
         moveCon.clearVar();
         actArr = [];
         actLinkArr = [];
         var t:* = nearest();
         if(t)
         {
            dir = t.px >= px ? 1 : -1;
            targetX = t.px;
            targetY = t.py + t.pz - 65;
         }
         shotDamage = (enraged ? 1.3 : 1) * trainingPower;
         actCon.doAction(name);
         attackLog.push({
            "kind":name,
            "enraged":enraged
         });
         if(attackLog.length > 30)
         {
            attackLog.shift();
         }
         var cls:Class = getDefinitionByName("shadow_fx_3") as Class;
         cue = new cls();
         cue.stop();
         cue.blendMode = BlendMode.ADD;
         char_ld.addChild(cue);
      }
      
      private function perform() : void
      {
         ++age;
         var fire:int = attack == "storm" ? 48 : (attack == "chest" ? 34 : (attack == "arrival" ? 42 : 24));
         if(!cue && attack == "arrival")
         {
            beginAttack("arrival");
            return;
         }
         if(cue)
         {
            cue.x = px + dir * scale * (attack == "mouth" ? 24 : (attack == "palms" ? 53 : 12));
            cue.y = py + pz - scale * (attack == "mouth" ? 200 : (attack == "storm" ? 205 : 128));
            cue.gotoAndStop(1 + int(age / 3) % cue.totalFrames);
            var swell:Number = Math.min(1,age / fire);
            cue.scaleX = cue.scaleY = 0.25 + swell * (attack == "storm" ? 2.2 : 0.8);
            cue.alpha = age <= fire ? 0.35 + swell * 0.65 : Math.max(0,1 - (age - fire) / 10);
         }
         if(attack == "palms" && (age == 24 || age == 33 || age == 42))
         {
            aim("orb",62,129,10,160);
         }
         if(attack == "mouth" && age == 24)
         {
            aim("orb",32,195,12,210);
         }
         if(attack == "chest" && age == 34)
         {
            aim("beam",28,112,1,280);
         }
         if(attack == "storm" && age >= 48 && age <= 72 && (age - 48) % 3 == 0)
         {
            var n:int = (age - 48) / 3;
            var offset:Number = Number([-175,130,-90,205,0,-220,75,245,-30][n]);
            launch("rain",targetX + offset,py - 320,0,8 + n % 3,105);
         }
         var duration:int = attack == "storm" ? 100 : (attack == "chest" ? 72 : (attack == "palms" ? 66 : (attack == "arrival" ? 64 : 56)));
         if(age >= duration)
         {
            hideCue();
            attack = "";
            cooldown = enraged ? 20 : 38;
            actCon.doAction("stand");
         }
      }
      
      private function aim(type:String, ox:Number, oy:Number, speed:Number, damage:Number) : void
      {
         var x:Number = px + dir * ox * scale;
         var y:Number = py + pz - oy * scale;
         var dx:Number = targetX - x;
         var dy:Number = targetY - y;
         var length:Number = Math.max(1,Math.sqrt(dx * dx + dy * dy));
         launch(type,x,y,dx / length * speed,dy / length * speed,damage);
      }
      
      private function launch(type:String, x:Number, y:Number, vx:Number, vy:Number, damage:Number) : void
      {
         var shot:ShadowShot = new ShadowShot(this,type,x,y,vx,vy,damage * shotDamage);
         shots.push(shot);
      }
      
      private function hideCue() : void
      {
         ArmorDisplay.release(cue);
         cue = null;
      }
      
      private function clearShots() : void
      {
         for each(var shot in shots)
         {
            shot.dispose();
         }
         shots = [];
      }
      
      private function clean(e:Event) : void
      {
         clearShots();
         hideCue();
      }
      
      public function autoThreat(r:*) : Object
      {
         for each(var shot in shots)
         {
            if(shot.threatens(r))
            {
               return {
                  "x":shot.view.x,
                  "damage":shot.damage,
                  "kind":(shot.kind == "rain" ? "暗影雷雨" : "来袭能量炮"),
                  "urgent":true
               };
            }
         }
         if(attack == "arrival" || attack == "" || !cue || !cue.stage)
         {
            return null;
         }
         var fire:int = attack == "storm" ? 48 : (attack == "chest" ? 34 : 24);
         if(age < 6 || age > fire + 3)
         {
            return null;
         }
         if(attack == "storm")
         {
            if(Math.abs(r.px - targetX) < 280)
            {
               return {
                  "x":targetX,
                  "damage":105 * shotDamage,
                  "kind":"暗影雷雨预兆",
                  "urgent":true
               };
            }
         }
         else if(Math.abs(r.px - targetX) < 150 && Math.abs(r.py + r.pz - 65 - targetY) < 145)
         {
            return {
               "x":px,
               "damage":(attack == "chest" ? 280 : (attack == "mouth" ? 210 : 160)) * shotDamage,
               "kind":"能量炮蓄力",
               "urgent":true
            };
         }
         return null;
      }
      
      public function snapshot() : Object
      {
         var list:Array = [];
         for each(var shot in shots)
         {
            list.push(shot.snapshot());
         }
         var fire:int = attack == "storm" ? 48 : (attack == "chest" ? 34 : (attack == "arrival" ? 42 : 24));
         return {
            "phase":(attack == "" ? "准备" : (age < fire ? "蓄力" : (age < fire + (attack == "storm" ? 25 : (attack == "palms" ? 20 : 12)) ? "发射" : "收招"))),
            "scale":scale,
            "bodyWidth":96 * scale,
            "bodyHeight":201 * scale,
            "id":"shadow",
            "name":"暗影黑魔兽",
            "hp":(lifeCon ? lifeCon.life : 0),
            "maxHp":(lifeCon ? lifeCon.lifeMax : 0),
            "damageTakenMultiplier":0.85,
            "enraged":enraged,
            "dead":isDie,
            "action":action,
            "attack":attack,
            "age":age,
            "frame":(act_mc ? act_mc.currentFrame : 0),
            "x":px,
            "y":py,
            "shots":list,
            "attackLog":attackLog,
            "shotLog":shotLog,
            "telegraph":cue && cue.parent && cue.alpha > 0,
            "autonomous":autonomous
         };
      }
   }
}

