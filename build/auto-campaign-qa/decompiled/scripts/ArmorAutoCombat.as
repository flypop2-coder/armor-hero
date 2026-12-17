package
{
   import flash.display.*;
   import flash.geom.*;
   import flash.utils.getQualifiedClassName;
   
   public class ArmorAutoCombat
   {
      
      private var host:*;
      
      private var states:Array = [];
      
      private var clock:int = 0;
      
      private var drops:Array = [];
      
      public function ArmorAutoCombat(owner:*)
      {
         super();
         host = owner;
         var side:int = 1;
         while(side <= 2)
         {
            states.push({
               "side":side,
               "enabled":false,
               "actor":null,
               "target":null,
               "item":null,
               "keys":{},
               "release":{},
               "manualUntil":0,
               "nextAttack":0,
               "nextSkill":0,
               "evadeUntil":0,
               "evadeDir":0,
               "nextEvade":0,
               "step":0,
               "moveDir":0,
               "moveSince":0,
               "normalsSinceSkill":0,
               "advances":0,
               "status":"已关闭",
               "decision":"",
               "log":[],
               "attacks":0,
               "skills":0,
               "evades":0,
               "pickups":0
            });
            side++;
         }
      }
      
      private function actor(side:int) : *
      {
         return side == 1 ? GameMain.role1 : (GameManager.playerNum == 2 ? GameMain.role2 : null);
      }
      
      private function alive(r:*) : Boolean
      {
         return Boolean(r) && Boolean(r.stage) && !r.isDie && Boolean(r.lifeCon) && r.lifeCon.life > 0;
      }
      
      public function enabled(side:int) : Boolean
      {
         return side >= 1 && side <= 2 && Boolean(states[side - 1].enabled);
      }
      
      public function setEnabled(side:int, value:Boolean) : Boolean
      {
         if(side < 1 || side > 2 || value && !alive(actor(side)))
         {
            return false;
         }
         var s:Object = states[side - 1];
         releaseAll(s,true);
         s.enabled = value;
         s.actor = actor(side);
         s.target = null;
         s.item = null;
         s.manualUntil = 0;
         s.nextAttack = 0;
         s.nextSkill = clock + 128;
         s.normalsSinceSkill = 0;
         s.evadeUntil = 0;
         s.nextEvade = 0;
         s.step = 0;
         s.status = value ? "准备自动战斗" : "已关闭";
         return s.enabled;
      }
      
      public function manual(side:int) : void
      {
         if(side < 1 || side > 2)
         {
            return;
         }
         var s:Object = states[side - 1];
         if(s.enabled)
         {
            releaseAll(s,true);
            s.manualUntil = clock + 48;
            s.status = "手动接管";
         }
      }
      
      public function suspend() : void
      {
         for each(var s in states)
         {
            releaseAll(s,true);
            s.target = null;
            s.item = null;
            s.actor = null;
            s.evadeUntil = 0;
         }
         drops = [];
      }
      
      private function key(s:Object, code:int, down:Boolean) : void
      {
         if(down == Boolean(s.keys[code]))
         {
            return;
         }
         if(down)
         {
            s.keys[code] = true;
         }
         else
         {
            delete s.keys[code];
            delete s.release[code];
         }
         host.autoInput(code,down);
      }
      
      private function press(s:Object, code:int, frames:int = 2) : void
      {
         key(s,code,true);
         s.release[code] = clock + frames;
      }
      
      private function releaseAll(s:Object, cancelCharge:Boolean = false) : void
      {
         if(cancelCharge && s.actor && s.actor.act_mc is ArmorMeleeClip && ArmorMeleeClip(s.actor.act_mc).isCharging && s.keys[s.side == 1 ? 75 : 98])
         {
            s.actor.exitMelee();
         }
         var keys:Array = [];
         for(var code in s.keys)
         {
            keys.push(int(code));
         }
         for each(var k in keys)
         {
            key(s,k,false);
         }
         s.release = {};
         s.moveDir = 0;
         s.moveSince = clock;
      }
      
      private function move(s:Object, direction:int) : void
      {
         if(s.moveDir != direction)
         {
            s.moveDir = direction;
            s.moveSince = clock;
         }
         var left:int = s.side == 1 ? 65 : 37;
         var right:int = s.side == 1 ? 68 : 39;
         if(direction != -1)
         {
            key(s,left,false);
         }
         if(direction != 1)
         {
            key(s,right,false);
         }
         if(direction)
         {
            key(s,direction == 1 ? right : left,true);
         }
      }
      
      private function note(s:Object, kind:String, detail:String) : void
      {
         s.status = detail;
         if(s.decision == kind + ":" + detail)
         {
            return;
         }
         s.decision = kind + ":" + detail;
         s.log.push({
            "tick":clock,
            "kind":kind,
            "detail":detail
         });
         if(s.log.length > 48)
         {
            s.log.shift();
         }
      }
      
      private function foes(r:*) : Array
      {
         var list:Array = [];
         if(r.oppArr)
         {
            for each(var e in r.oppArr)
            {
               if(alive(e) && e !== r && Math.abs(e.py - r.py) < 100)
               {
                  list.push(e);
               }
            }
         }
         return list;
      }
      
      private function nearest(r:*, list:Array, previous:*) : *
      {
         var best:* = null;
         var score:Number = 1000000000;
         var hasMonster:Boolean = false;
         for each(var e in list)
         {
            if(!e.isHero)
            {
               hasMonster = true;
            }
         }
         for each(e in list)
         {
            if(!(hasMonster && e.isHero))
            {
               var d:Number = Math.abs(e.px - r.px) + Math.abs(e.py - r.py) * 2;
               if(e === previous)
               {
                  d -= 30;
               }
               if(d < score)
               {
                  score = d;
                  best = e;
               }
            }
         }
         return best;
      }
      
      private function scanDrops() : void
      {
         drops = [];
         var layer:* = GameMain.eff_ld;
         if(!layer)
         {
            return;
         }
         var i:int = 0;
         while(i < layer.numChildren)
         {
            var mc:* = layer.getChildAt(i);
            var cls:String = getQualifiedClassName(mc).split("::").pop();
            var energy:Boolean = cls.indexOf("item_power") == 0;
            var life:Boolean = cls.indexOf("item_life") == 0;
            if((energy || life) && mc.visible && mc.stage && mc is MovieClip && mc.currentLabel != "effect")
            {
               drops.push({
                  "mc":mc,
                  "kind":(energy ? "energy" : "life"),
                  "name":cls,
                  "x":mc.x,
                  "y":mc.y
               });
            }
            i++;
         }
      }
      
      private function pickup(s:Object, r:*, list:Array) : Object
      {
         var best:Object = null;
         var score:Number = 1000000000;
         var energy:Number = Number(r.stateBar.power);
         var ratio:Number = r.lifeCon.life / r.lifeCon.lifeMax;
         for each(var d in drops)
         {
            if(!(d.kind == "energy" && energy >= 850 || d.kind == "life" && ratio >= 0.92))
            {
               var p:Point = r.char_ld.globalToLocal(d.mc.parent.localToGlobal(new Point(d.x,d.y)));
               if(Math.abs(p.y - r.py) <= 110)
               {
                  var dist:Number = Math.abs(p.x - r.px);
                  if(dist <= 460)
                  {
                     if(!(d.kind == "energy" && energy >= 300 && dist > 125))
                     {
                        if(!(d.kind == "life" && ratio >= 0.55 && dist > 180))
                        {
                           var safe:Boolean = true;
                           for each(var e in list)
                           {
                              if(Math.abs(e.px - p.x) < 80 && Math.abs(e.px - r.px) < dist - 25)
                              {
                                 safe = false;
                                 break;
                              }
                           }
                           if(safe)
                           {
                              var other:Object = states[2 - s.side];
                              if(!(other.enabled && other.item === d.mc && alive(other.actor) && Math.abs(other.actor.px - p.x) < dist))
                              {
                                 var weight:Number = dist - (d.kind == "life" && ratio < 0.35 ? 160 : (energy < 100 ? 90 : 0));
                                 if(weight < score)
                                 {
                                    score = weight;
                                    best = {
                                       "mc":d.mc,
                                       "x":p.x,
                                       "kind":d.kind
                                    };
                                 }
                              }
                           }
                        }
                     }
                  }
               }
            }
         }
         return best;
      }
      
      private function danger(r:*, list:Array) : Object
      {
         var best:Object = null;
         var severity:Number = 0;
         for each(var e in list)
         {
            if(e.f_frz <= 0)
            {
               var threat:Object = null;
               if(e is ShadowBoss)
               {
                  threat = ShadowBoss(e).autoThreat(r);
               }
               else if(e.state == "attack" && e.act_mc)
               {
                  var dx:Number = r.px - e.px;
                  var heavy:Boolean = String(e.action).indexOf("att2") >= 0 || String(e.action).indexOf("sk_s") >= 0 || String(e.action).indexOf("canon_") == 0;
                  var reach:Number = heavy ? 235 : 130;
                  if(dx * e.dir >= -30 && Math.abs(dx) < reach && Math.abs(e.py - r.py) < 70 && e.act_mc.currentFrame < e.act_mc.totalFrames * 0.8)
                  {
                     var rate:Number = e.roleData.actList[e.action].damageRate ? Number(e.roleData.actList[e.action].damageRate) : 1;
                     var damage:Number = (heavy ? 100 : 45) * rate * host.autoDamageMultiplier(r);
                     if(heavy || damage >= r.lifeCon.life * 0.65)
                     {
                        threat = {
                           "x":e.px,
                           "damage":damage,
                           "kind":(heavy ? "重击预兆" : "致命近击"),
                           "urgent":true
                        };
                     }
                  }
               }
               if(threat)
               {
                  var n:Number = threat.damage + (threat.urgent ? 100 : 0);
                  if(n > severity)
                  {
                     severity = n;
                     best = threat;
                  }
               }
            }
         }
         var layer:* = GameMain.skObj_ld;
         if(layer)
         {
            var i:int = 0;
            while(i < layer.numChildren)
            {
               var shot:* = layer.getChildAt(i);
               var owner:* = "roleCon" in shot ? shot.roleCon : null;
               if(!(!owner || list.indexOf(owner) < 0 || !shot.visible))
               {
                  var area:* = "hitArea_mc" in shot ? shot.hitArea_mc : null;
                  if(!(!area || !area.stage))
                  {
                     var box:Rectangle = area.getBounds(r.char_ld);
                     var body:Rectangle = r.act_mc.body_mc ? r.act_mc.body_mc.getBounds(r.char_ld) : null;
                     if(body)
                     {
                        body.inflate(85,15);
                        if(body.intersects(box))
                        {
                           return {
                              "x":box.x + box.width / 2,
                              "damage":100,
                              "kind":"来袭能量弹",
                              "urgent":true
                           };
                        }
                     }
                  }
               }
               i++;
            }
         }
         return best;
      }
      
      private function evade(s:Object, r:*, threat:Object) : Boolean
      {
         if(clock < s.nextEvade || r.inAir || !host.autoCanAct(r))
         {
            return false;
         }
         var away:int = r.px >= threat.x ? 1 : -1;
         if(Math.abs(ArmorArena.check(r,away * 150)) < 65)
         {
            away = -away;
         }
         releaseAll(s,true);
         move(s,away);
         var jump:Boolean = r.roleName == "EM" || threat.kind.indexOf("炮") >= 0 || threat.kind.indexOf("雨") >= 0 || Math.abs(ArmorArena.check(r,away * 100)) < 45;
         var from:String = r.action;
         press(s,s.side == 1 ? (jump ? 87 : 76) : (jump ? 38 : 99),2);
         s.lastEvade = {
            "tick":clock,
            "from":from,
            "after":r.action,
            "jump":jump,
            "direction":away
         };
         s.evadeDir = away;
         s.evadeUntil = clock + (jump ? 14 : 10);
         s.nextEvade = clock + 22;
         s.nextAttack = clock + 18;
         var _loc7_:Object = s;
         var _loc8_:Number = Number(_loc7_.evades) + 1;
         _loc7_.evades = _loc8_;
         note(s,"evade","闪避 · " + threat.kind);
         return true;
      }
      
      private function skillOption(s:Object, r:*, target:*, count:int) : Object
      {
         if(clock < s.nextSkill || s.normalsSinceSkill < 6 || r.inAir || !host.autoCanAct(r))
         {
            return null;
         }
         if(target.lifeCon.life < 60 && count < 2)
         {
            return null;
         }
         var d:Number = Math.abs(target.px - r.px);
         var slots:Array = host.autoSkillOptions(r,true);
         if(r.roleName == "EM")
         {
            var preference:Array = count >= 3 ? [5,2,4,3,0] : (target.lifeCon.life > 1800 ? [5,4,2,3,0] : (d > 190 ? [3,2] : [0,3]));
         }
         else if(r is NativeArmorRole)
         {
            preference = d > 185 ? [1,3] : (count >= 2 ? [2,1,0] : [0,2,3]);
         }
         else
         {
            preference = d > 170 ? [1] : (count >= 2 ? [2,0,1] : [0,2]);
         }
         for each(var slot in preference)
         {
            for each(var option in slots)
            {
               if(option.slot == slot && option.ready)
               {
                  if(option.cost + (option.cost >= 900 ? 0 : 80) <= r.stateBar.power)
                  {
                     if(!(option.cost >= 200 && (count < 3 || s.normalsSinceSkill < 10)))
                     {
                        return option;
                     }
                  }
               }
            }
         }
         return null;
      }
      
      private function skill(s:Object, r:*, target:*, count:int) : Boolean
      {
         if(r.state == "attack")
         {
            return false;
         }
         var option:Object = skillOption(s,r,target,count);
         if(option)
         {
            var slot:int = int(option.slot);
            var energyBefore:Number = Number(r.stateBar.power);
            move(s,0);
            press(s,s.side == 1 ? [85,73,79,81,82,72][slot] : [100,101,102,103,104,96][slot]);
            s.nextSkill = clock + (option.cost >= 200 ? 384 : 256);
            s.nextAttack = clock + 12;
            s.normalsSinceSkill = 0;
            var _loc8_:Object = s;
            var _loc9_:Number = Number(_loc8_.skills) + 1;
            _loc8_.skills = _loc9_;
            s.lastSkill = {
               "slot":slot,
               "cost":option.cost,
               "energyBefore":energyBefore,
               "tick":clock
            };
            note(s,"skill","辅助技能 · " + option.name);
            return true;
         }
         return false;
      }
      
      public function update(tick:int, playing:Boolean, paused:Boolean) : void
      {
         clock = tick;
         if(!playing || paused)
         {
            for each(var resting in states)
            {
               releaseAll(resting,true);
               if(resting.enabled)
               {
                  resting.status = paused ? "暂停" : "等待对局";
               }
            }
            drops = [];
            return;
         }
         if(!states[0].enabled && !states[1].enabled)
         {
            return;
         }
         scanDrops();
         for each(var s in states)
         {
            var r:* = actor(s.side);
            if(r !== s.actor)
            {
               releaseAll(s,true);
               s.actor = r;
               s.target = null;
               s.item = null;
               s.nextAttack = clock;
               s.nextSkill = clock + 128;
               s.normalsSinceSkill = 0;
               s.evadeUntil = 0;
            }
            if(s.enabled)
            {
               if(!alive(r))
               {
                  releaseAll(s,true);
                  s.target = null;
                  s.item = null;
                  s.status = r && r.isDie ? "铠甲已倒下" : "该玩家未出场";
               }
               else
               {
                  for(var code in s.release)
                  {
                     if(clock >= s.release[code])
                     {
                        key(s,int(code),false);
                     }
                  }
                  if(host.autoHumanHeld(s.side))
                  {
                     s.manualUntil = clock + 48;
                     releaseAll(s,true);
                     s.status = "手动接管";
                  }
                  else if(clock < s.manualUntil)
                  {
                     s.status = "手动接管";
                  }
                  else if(!host.autoAvailable(r))
                  {
                     releaseAll(s,true);
                     s.status = "等待动作恢复";
                  }
                  else
                  {
                     var list:Array = foes(r);
                     s.target = nearest(r,list,s.target);
                     var threat:Object = danger(r,list);
                     if(threat && evade(s,r,threat))
                     {
                        s.item = null;
                     }
                     else if(clock < s.evadeUntil)
                     {
                        move(s,s.evadeDir);
                     }
                     else if(threat)
                     {
                        move(s,0);
                        note(s,"danger","避险中，暂缓前冲");
                     }
                     else if(r.act_mc is ArmorMeleeClip && ArmorMeleeClip(r.act_mc).isCharging)
                     {
                        move(s,0);
                        s.status = "蓄力轰能拳";
                     }
                     else if(r.inAir || r.state == "attack" && !host.autoNormal(r))
                     {
                        move(s,0);
                     }
                     else
                     {
                        var item:Object = pickup(s,r,list);
                        if(item && r.state != "attack")
                        {
                           if(s.item !== item.mc)
                           {
                              var _loc25_:Object = s;
                              var _loc26_:Number = Number(_loc25_.pickups) + 1;
                              _loc25_.pickups = _loc26_;
                              s.item = item.mc;
                           }
                           var ix:Number = item.x - r.px;
                           move(s,Math.abs(ix) > 10 ? (ix > 0 ? 1 : -1) : 0);
                           note(s,"pickup",item.kind == "energy" ? "拾取能量包" : "拾取生命包");
                        }
                        else
                        {
                           s.item = null;
                           var target:* = s.target;
                           if(!target)
                           {
                              move(s,0);
                              note(s,"wait","寻找怪兽");
                           }
                           else
                           {
                              var dx:Number = target.px - r.px;
                              var direction:int = dx >= 0 ? 1 : -1;
                              var distance:Number = Math.abs(dx);
                              if(r.dir != direction)
                              {
                                 move(s,r.state == "attack" ? 0 : direction);
                                 note(s,"turn","转身面对敌人");
                              }
                              else
                              {
                                 var reach:Number = target.roleName == "shadow" ? 185 : Math.max(85,ArmorCollision.radius(r) + ArmorCollision.radius(target) + 34);
                                 var engage:Number = reach + 95;
                                 if(distance > engage)
                                 {
                                    move(s,direction);
                                    note(s,"approach","上前接敌 · " + target.showName);
                                 }
                                 else
                                 {
                                    var nearby:int = 0;
                                    for each(var nearbyFoe in list)
                                    {
                                       if(Math.abs(nearbyFoe.px - r.px) <= engage && Math.abs(nearbyFoe.py - r.py) < 70)
                                       {
                                          nearby++;
                                       }
                                    }
                                    if(!skill(s,r,target,nearby))
                                    {
                                       if(r.state == "attack" && skillOption(s,r,target,nearby))
                                       {
                                          move(s,0);
                                          note(s,"recover","普攻收招后辅助施放");
                                       }
                                       else
                                       {
                                          var advance:Boolean = distance > Math.max(68,reach - 28);
                                          move(s,advance ? direction : 0);
                                          if(!(clock < s.nextAttack || !host.autoCanAct(r)))
                                          {
                                             if(advance && clock - s.moveSince < 2)
                                             {
                                                note(s,"approach","准备前进拳脚");
                                             }
                                             else
                                             {
                                                var kick:Boolean = s.step++ % 3 == 2;
                                                var charged:Boolean = r.roleName == "EM" && kick && !advance;
                                                press(s,s.side == 1 ? (kick ? 75 : 74) : (kick ? 98 : 97),charged ? 24 : 2);
                                                s.nextAttack = clock + (charged ? 40 : 12);
                                                _loc25_ = s;
                                                _loc26_ = Number(_loc25_.attacks) + 1;
                                                _loc25_.attacks = _loc26_;
                                                _loc25_ = s;
                                                _loc26_ = Number(_loc25_.normalsSinceSkill) + 1;
                                                _loc25_.normalsSinceSkill = _loc26_;
                                                if(advance)
                                                {
                                                   _loc25_ = s;
                                                   _loc26_ = Number(_loc25_.advances) + 1;
                                                   _loc25_.advances = _loc26_;
                                                }
                                                s.lastAttack = {
                                                   "tick":clock,
                                                   "kind":(kick ? "k" : "j"),
                                                   "advancing":advance,
                                                   "distance":distance,
                                                   "direction":direction
                                                };
                                                note(s,"attack",advance ? (kick ? "前进 K 上前攻击" : "前进 J 上前攻击") : (kick ? "近身 K / 轰能拳" : "近身 J 普攻连招"));
                                             }
                                          }
                                       }
                                    }
                                 }
                              }
                           }
                        }
                     }
                  }
               }
            }
         }
      }
      
      public function snapshot() : Object
      {
         var players:Array = [];
         for each(var s in states)
         {
            var keys:Array = [];
            for(var code in s.keys)
            {
               keys.push(int(code));
            }
            var r:* = actor(s.side);
            players.push({
               "side":s.side,
               "enabled":s.enabled,
               "present":alive(r),
               "role":(r ? r.roleName : null),
               "status":s.status,
               "target":(s.target && s.target.stage ? s.target.name : null),
               "targetRole":(s.target && s.target.stage ? s.target.roleName : null),
               "keys":keys,
               "attacks":s.attacks,
               "advances":s.advances,
               "normalsSinceSkill":s.normalsSinceSkill,
               "lastAttack":s.lastAttack,
               "skills":s.skills,
               "evades":s.evades,
               "lastEvade":s.lastEvade,
               "lastSkill":s.lastSkill,
               "pickupAttempts":s.pickups,
               "log":s.log.concat()
            });
         }
         var items:Array = [];
         for each(var d in drops)
         {
            items.push({
               "kind":d.kind,
               "name":d.name,
               "x":d.x,
               "y":d.y
            });
         }
         return {
            "players":players,
            "pickups":items
         };
      }
   }
}

