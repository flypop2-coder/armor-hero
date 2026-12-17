package
{
   import _core._hitCheck.HitCheckControl;
   import flash.display.MovieClip;
   
   public class ArmorHitbox
   {
      
      public var area:MovieClip = new MovieClip();
      
      public var context:Object;
      
      public var targets:Array = [];
      
      private var role:*;
      
      private var groundedOnly:Boolean = false;
      
      private var meleeStop:int = 0;
      
      private var audioKind:String = "skill";
      private var audioStyle:String = "";
      
      public var contacts:int = 0;
      
      public var active:Boolean = false;
      
      public function ArmorHitbox(r:*, damage:Number, heavy:Boolean = false, reaction:String = "", contactStop:int = 0, soundStyle:String = "")
      {
         super();
         meleeStop = contactStop;
         audioKind = contactStop > 0 ? "melee" : "skill";
         audioStyle = soundStyle.length > 0 ? soundStyle : ArmorAudio.contactStyle(r,audioKind);
         role = r;
         groundedOnly = reaction == "ground";
         area.alpha = 0;
         area.mouseEnabled = false;
         area.mouseChildren = false;
         context = {
            "action":"armor_attack",
            "roleData":{"actList":{"armor_attack":{"damageRate":1}}},
            "oppArr":targets,
            "pz":r.pz,
            "dir":r.dir,
            "isHit":false,
            "hitCount_mc":r.hitCount_mc,
            "doHit":onHit,
            "addPower_attack":r.addPower_attack
         };
         area.name = "armor_attack_area";
         r.char_ld.addChild(area);
         area.graphics.beginFill(16777215);
         area.graphics.drawRect(0,-150,1,150);
         area.graphics.endFill();
         refresh();
         var hit:Object = {
            "area":area,
            "type":"normal",
            "damage":damage / Cfg.damage,
            "damageRate":1,
            "hitNum":1,
            "hitInterval":0,
            "hitFrame":1,
            "hitName":"armor_skill",
            "hitLevel":2,
            "hitPos":4,
            "hitState1":(heavy ? "far1" : "b1"),
            "hitState2":"a1",
            "hitState3":"b1",
            "hitState4":"",
            "Vx":(heavy ? 12 : 5),
            "Vy":(heavy ? 12 : 0),
            "Va":-999,
            "Vg":-999,
            "oppEnd":"",
            "stopTime":2,
            "hitFire":"armor",
            "hitEff":"",
            "hitShine":0,
            "freezeTime":0,
            "skakeNum":0,
            "hasCF":true,
            "roleNotStop":true,
            "isSkObj":false
         };
         if(groundedOnly)
         {
            hit.hitState1 = "b1";
            hit.hitState3 = "b1";
            hit.Vx = 3;
            hit.Vy = 0;
         }
         if(meleeStop > 0)
         {
            hit.stopTime = meleeStop;
            hit.roleNotStop = false;
            hit.hitFire = "armor_blunt";
            hit.hitName = "armor_melee";
         }
         HitCheckControl.addCheck(hit,context);
         active = true;
      }
      
      private function onHit(hit:*) : void
      {
         ++contacts;
         role.isHit = true;
         if(contacts == 1)
         {
            ArmorAudio.impact(role,audioKind,audioStyle);
         }
         if(meleeStop == 0 || contacts == 1)
         {
            role.doHit(hit);
         }
      }
      
      public function refresh() : void
      {
         targets.length = 0;
         if(role.oppArr)
         {
            for each(var enemy in role.oppArr)
            {
               if(enemy && !enemy.isDie && enemy.act_mc && enemy.act_mc.body_mc && (!groundedOnly || !enemy.inAir))
               {
                  targets.push(enemy);
                  Main.mainMc.observeHealth(enemy);
               }
            }
         }
      }
      
      public function place(x:Number, y:Number, left:Number, top:Number, w:Number, h:Number) : void
      {
         if(!active)
         {
            return;
         }
         refresh();
         area.x = x;
         area.y = y;
         area.graphics.clear();
         area.graphics.beginFill(16777215);
         area.graphics.drawRect(left,top,w,h);
         area.graphics.endFill();
      }
      
      public function dispose() : void
      {
         if(!active)
         {
            return;
         }
         active = false;
         HitCheckControl.remove(area);
         ArmorDisplay.release(area);
         targets.length = 0;
      }
   }
}

