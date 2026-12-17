package {
 import flash.display.*;
 import flash.geom.*;
 import flash.utils.getQualifiedClassName;
 /** Two independent players. Decisions use live opponents, pickups and visible threats;
  * commands enter the same keyboard path as a human player. No stat mutations. */
 public class ArmorAutoCombat {
  private var host:*;
  private var states:Array=[];
  private var clock:int=0;
  private var drops:Array=[];
  public function ArmorAutoCombat(owner:*) {
   host=owner;
   for(var side:int=1;side<=2;side++)states.push({side:side,enabled:false,mode:"battle",actor:null,scene:null,target:null,item:null,keys:{},release:{},manualUntil:0,nextAttack:0,nextSkill:0,evadeUntil:0,evadeDir:0,nextEvade:0,step:0,moveDir:0,moveSince:0,normalsSinceSkill:0,advances:0,status:"已关闭",decision:"",log:[],attacks:0,skills:0,evades:0,pickups:0,skillTurn:0,level:0,transitions:0,exitGoal:null});
  }
  private function actor(side:int):* {return side==1?GameMain.role1:GameManager.playerNum==2?GameMain.role2:null;}
  private function alive(r:*):Boolean {return r&&r.stage&&!r.isDie&&r.lifeCon&&r.lifeCon.life>0;}
  public function enabled(side:int):Boolean {return side>=1&&side<=2&&states[side-1].enabled;}
  public function setEnabled(side:int,value:Boolean,mode:String="battle"):Boolean {
   if(side<1||side>2||value&&!alive(actor(side)))return false;
   if(value&&mode=="campaign"&&!DarkCampaign.autoRoute().enabled)return false;
   if(mode!="battle"&&mode!="campaign")return false;
   var s:Object=states[side-1];releaseAll(s,true);s.enabled=value;s.actor=actor(side);s.target=null;s.item=null;
   if(value){s.mode=mode;s.skillTurn=0;s.transitions=0;s.lastExit=null;s.level=DarkCampaign.autoRoute().level;}
   s.scene=GameMain.self;s.exitGoal=null;s.counterPending=false;
   s.manualUntil=0;s.nextAttack=0;s.nextSkill=clock+(s.mode=="campaign"?0:128);s.normalsSinceSkill=0;s.evadeUntil=0;s.nextEvade=0;s.step=0;s.status=value?(s.mode=="campaign"?"准备自动通关":"准备自动战斗"):"已关闭";
   return s.enabled;
  }
  public function campaignActive():Boolean {
   for each(var s:Object in states)if(s.enabled&&s.mode=="campaign"&&alive(actor(s.side)))return true;
   return false;
  }
  public function campaignAtExit(x:Number):Boolean {
   for each(var s:Object in states)if(s.enabled&&s.mode=="campaign"&&alive(actor(s.side))&&Math.abs(actor(s.side).px-x)<=36){
    s.lastExit={level:DarkCampaign.autoRoute().level,x:actor(s.side).px,doorX:x,tick:clock,side:s.side};return true;
   }
   return false;
  }
  public function stopCampaign(status:String="已关闭"):void {
   for each(var s:Object in states)if(s.mode=="campaign"){releaseAll(s,true);s.enabled=false;s.target=null;s.exitGoal=null;s.status=status;}
  }
  public function stopAll():void {
   for each(var s:Object in states){
    releaseAll(s,true);s.enabled=false;s.actor=null;s.scene=null;s.target=null;s.item=null;
    s.counterPending=false;s.exitGoal=null;s.status="已关闭";
   }
   drops=[];
  }
  public function manual(side:int):void {
   if(side<1||side>2)return;var s:Object=states[side-1];
   if(s.enabled){releaseAll(s,true);s.manualUntil=clock+48;s.status="手动接管";}
  }
  public function suspend():void {
   for each(var s:Object in states){releaseAll(s,true);s.target=null;s.item=null;s.actor=null;s.evadeUntil=0;}
   drops=[];
  }
  private function key(s:Object,code:int,down:Boolean):void {
   if(down==Boolean(s.keys[code]))return;
   if(down)s.keys[code]=true;else {delete s.keys[code];delete s.release[code];}
   host.autoInput(code,down);
  }
  private function press(s:Object,code:int,frames:int=2):void {key(s,code,true);s.release[code]=clock+frames;}
  private function releaseAll(s:Object,cancelCharge:Boolean=false):void {
   if(cancelCharge&&s.actor&&s.actor.act_mc is ArmorMeleeClip&&ArmorMeleeClip(s.actor.act_mc).isCharging&&s.keys[s.side==1?75:98])s.actor.exitMelee();
   var keys:Array=[];for(var code:String in s.keys)keys.push(int(code));
   for each(var k:int in keys)key(s,k,false);
   s.release={};s.moveDir=0;s.moveSince=clock;
  }
  private function move(s:Object,direction:int):void {
   if(s.moveDir!=direction){s.moveDir=direction;s.moveSince=clock;}
   var left:int=s.side==1?65:37;var right:int=s.side==1?68:39;
   // Release the old direction first, avoiding a contradictory two-key frame.
   if(direction!= -1)key(s,left,false);if(direction!=1)key(s,right,false);
   if(direction)key(s,direction==1?right:left,true);
  }
  private function note(s:Object,kind:String,detail:String):void {
   s.status=detail;
   if(s.decision==kind+":"+detail)return;s.decision=kind+":"+detail;
   s.log.push({tick:clock,kind:kind,detail:detail});if(s.log.length>48)s.log.shift();
  }
  private function foes(r:*):Array {
   var list:Array=[];if(r.oppArr)for each(var e:* in r.oppArr)if(alive(e)&&e!==r&&Math.abs(e.py-r.py)<100)list.push(e);return list;
  }
  private function nearest(r:*,list:Array,previous:*):* {
   var best:* =null;var score:Number=1e9;var hasMonster:Boolean=false;
   for each(var e:* in list)if(!e.isHero)hasMonster=true;
   for each(e in list){
    if(hasMonster&&e.isHero)continue;
    var d:Number=Math.abs(e.px-r.px)+Math.abs(e.py-r.py)*2;
    if(e===previous)d-=30;
    if(d<score){score=d;best=e;}
   }
   return best;
  }
  private function scanDrops():void {
   drops=[];var layer:* =GameMain.eff_ld;if(!layer)return;
   for(var i:int=0;i<layer.numChildren;i++){
    var mc:* =layer.getChildAt(i);var cls:String=getQualifiedClassName(mc).split("::").pop();
    var energy:Boolean=cls.indexOf("item_power")==0;var life:Boolean=cls.indexOf("item_life")==0;
    if((energy||life)&&mc.visible&&mc.stage&&mc is MovieClip&&mc.currentLabel!="effect")drops.push({mc:mc,kind:energy?"energy":"life",name:cls,x:mc.x,y:mc.y});
   }
  }
  private function pickup(s:Object,r:*,list:Array):Object {
   var best:Object=null;var score:Number=1e9;var energy:Number=r.stateBar.power;var ratio:Number=r.lifeCon.life/r.lifeCon.lifeMax;
   for each(var d:Object in drops){
    if(d.kind=="energy"&&energy>=850||d.kind=="life"&&ratio>=.92)continue;
    if(!d.mc.stage||!d.mc.parent||d.mc.currentLabel=="effect")continue;
    var p:Point=r.char_ld.globalToLocal(d.mc.localToGlobal(new Point()));
    if(Math.abs(p.y-r.py)>110)continue;
    var dist:Number=Math.abs(p.x-r.px);if(dist>460)continue;
    // Do not abandon a close fight for an unnecessary distant refill.
    if(d.kind=="energy"&&energy>=300&&dist>125)continue;
    if(d.kind=="life"&&ratio>=.55&&dist>180)continue;
    var safe:Boolean=true;
    for each(var e:* in list)if(Math.abs(e.px-p.x)<80&&Math.abs(e.px-r.px)<dist-25){safe=false;break;}
    if(!safe)continue;
    var other:Object=states[2-s.side];
    if(other.enabled&&other.item===d.mc&&alive(other.actor)&&Math.abs(other.actor.px-p.x)<dist)continue;
    var weight:Number=dist-(d.kind=="life"&&ratio<.35?160:energy<100?90:0);
    if(weight<score){score=weight;best={mc:d.mc,x:p.x,kind:d.kind};}
   }
   return best;
  }
  private function danger(r:*,list:Array):Object {
   var best:Object=null;var severity:Number=0;
   for each(var e:* in list){
    if(e.f_frz>0)continue;
    var threat:Object=null;
    if(e is ShadowBoss)threat=ShadowBoss(e).autoThreat(r);
    else if(e.state=="attack"&&e.act_mc){
     var dx:Number=r.px-e.px;var heavy:Boolean=String(e.action).indexOf("att2")>=0||String(e.action).indexOf("sk_s")>=0||String(e.action).indexOf("canon_")==0;
     var reach:Number=heavy?235:130;
     if(dx*e.dir>=-30&&Math.abs(dx)<reach&&Math.abs(e.py-r.py)<70&&e.act_mc.currentFrame<e.act_mc.totalFrames*.8){
      var actionData:* =e.roleData&&e.roleData.actList?e.roleData.actList[e.action]:null;
      var rate:Number=actionData&&actionData.damageRate?Number(actionData.damageRate):1;
      var damage:Number=(heavy?100:45)*rate*host.autoDamageMultiplier(r);
      if(heavy||damage>=r.lifeCon.life*.65)threat={x:e.px,damage:damage,kind:heavy?"重击预兆":"致命近击",urgent:true};
     }
    }
    if(threat){var n:Number=threat.damage+(threat.urgent?100:0);if(n>severity){severity=n;best=threat;}}
   }
   // Original monsters' travelling shots expose their owner and hit area.
   var layer:* =GameMain.skObj_ld;
   if(layer)for(var i:int=0;i<layer.numChildren;i++){
    var shot:* =layer.getChildAt(i);var owner:* ="roleCon" in shot?shot.roleCon:null;
    if(!owner||list.indexOf(owner)<0||!shot.visible)continue;
    var area:* ="hitArea_mc" in shot?shot.hitArea_mc:null;if(!area||!area.stage)continue;
    var box:Rectangle=area.getBounds(r.char_ld);var body:Rectangle=r.act_mc&&r.act_mc.body_mc?r.act_mc.body_mc.getBounds(r.char_ld):null;
    if(body){body.inflate(85,15);if(body.intersects(box))return {x:box.x+box.width/2,damage:100,kind:"来袭能量弹",urgent:true};}
   }
   return best;
  }
  private function evade(s:Object,r:*,threat:Object):Boolean {
   if(clock<s.nextEvade||r.inAir||!host.autoCanAct(r))return false;
   var away:int=r.px>=threat.x?1:-1;
   // Prefer actual room to retreat. At a boundary jump into the available arena.
   if(Math.abs(ArmorArena.check(r,away*150))<65)away=-away;
   releaseAll(s,true);move(s,away);
   // Emperor L is a stationary shield; use a real moving jump for evasion.
   var jump:Boolean=r.roleName=="EM"||threat.kind.indexOf("炮")>=0||threat.kind.indexOf("雨")>=0||Math.abs(ArmorArena.check(r,away*100))<45;
   var from:String=r.action;
   press(s,s.side==1?(jump?87:76):(jump?38:99),2);
   s.lastEvade={tick:clock,from:from,after:r.action,jump:jump,direction:away};
   s.evadeDir=away;s.evadeUntil=clock+(jump?14:10);s.nextEvade=clock+22;s.nextAttack=clock+18;s.evades++;
   note(s,"evade","闪避 · "+threat.kind);return true;
  }
  private function skillOption(s:Object,r:*,target:*,count:int):Object {
   // Normals establish the fight. Skills supplement a completed melee burst,
   // including with the training panel's unlimited power/cooldown option.
   if(clock<s.nextSkill||s.normalsSinceSkill<6||r.inAir||!host.autoCanAct(r))return null;
   if(target.lifeCon.life<60&&count<2)return null;
   var d:Number=Math.abs(target.px-r.px);var slots:Array=host.autoSkillOptions(r,true);var preference:Array;
   if(r.roleName=="EM")preference=count>=3?[5,2,4,3,0]:target.lifeCon.life>1800?[5,4,2,3,0]:d>190?[3,2]:[0,3];
   else if(r is NativeArmorRole)preference=d>185?[1,3]:count>=2?[2,1,0]:[0,2,3];
   else preference=d>170?[1]:count>=2?[2,0,1]:[0,2];
   for each(var slot:int in preference)for each(var option:Object in slots)if(option.slot==slot&&option.ready){
    if(option.cost+(option.cost>=900?0:80)>r.stateBar.power)continue;
    // Big finishers supplement a longer melee burst against a nearby group.
    if(option.cost>=200&&(count<3||s.normalsSinceSkill<10))continue;
    return option;
   }
   return null;
  }
  private function skill(s:Object,r:*,target:*,count:int):Boolean {
   if(r.state=="attack")return false;
   var option:Object=skillOption(s,r,target,count);
   if(option){
    var slot:int=option.slot;
    var energyBefore:Number=r.stateBar.power;
    move(s,0);press(s,s.side==1?[85,73,79,81,82,72][slot]:[100,101,102,103,104,96][slot]);
    s.nextSkill=clock+(option.cost>=200?384:256);s.nextAttack=clock+12;s.normalsSinceSkill=0;s.skills++;s.lastSkill={slot:slot,cost:option.cost,energyBefore:energyBefore,tick:clock};note(s,"skill","辅助技能 · "+option.name);return true;
   }
   return false;
  }
  private function campaignSkillOption(s:Object,r:*,target:*,nearby:int):Object {
   if(clock<s.nextSkill||!host.autoCanAct(r)||r.inAir)return null;
   var distance:Number=Math.abs(target.px-r.px);var far:Boolean=distance>205;
   if(distance>370||!far&&s.normalsSinceSkill<2)return null;
   var id:String=r.roleName;var choices:Array;
   // Offensive skills only: no teleport, dodge, shield or defensive stalling.
   if(id=="YL"||id=="FY")choices=far?[1,2]:[2,0,1];
   else if(id=="EM")choices=far?[3,2,5]:[5,2,0,3];
   else if(id=="XL")choices=far?(distance<=310?[4]:[]):[4,2,0,1];
   else if(id=="XT"||id=="FYA"||id=="JG")choices=far?[1]:[4,2,0,1];
   else choices=far?[3,1]:[2,0,1,3];
   var options:Array=host.autoSkillOptions(r,true);
   for(var n:int=0;n<choices.length;n++){
    var slot:int=int(choices[(n+int(s.skillTurn))%choices.length]);
    for each(var option:Object in options)if(option.slot==slot&&option.ready&&option.cost<=r.stateBar.power)return option;
   }
   return null;
  }
  private function campaignStep(s:Object,r:*):void {
   var route:Object=DarkCampaign.autoRoute();
   if(!route.enabled){releaseAll(s,true);s.enabled=false;s.status="自动通关仅适用于闯关";return;}
   if(!route.ready){releaseAll(s,true);s.status="等待下一关加载";return;}
   if(s.level!=route.level){if(s.level>0)s.transitions++;s.level=route.level;}
   var list:Array=foes(r);s.target=nearest(r,list,s.target);s.item=null;s.exitGoal=null;
   if(r.act_mc is ArmorMeleeClip&&ArmorMeleeClip(r.act_mc).isCharging){move(s,0);s.status="蓄力出拳";return;}
   if(r.inAir||r.state=="attack"&&!host.autoNormal(r)){move(s,0);s.status="攻击进行中";return;}
   var target:* =s.target;
   if(!target){
    if(route.phase=="finale-wait"||route.queued>0||route.arena&&route.phase!="clear"||route.finalStage){
     move(s,0);note(s,"reinforcements","等待剩余敌人登场");return;
    }
    s.exitGoal={x:route.x,y:route.y,door:route.door,level:route.level};
    var exitDistance:Number=Number(route.x)-r.px;
    move(s,Math.abs(exitDistance)>12?(exitDistance>0?1:-1):0);
    note(s,"exit",route.phase=="clear"?"清场完成 · 走向出口":"向前寻找敌人 / 出口");return;
   }
   var dx:Number=target.px-r.px;var distance:Number=Math.abs(dx);var direction:int=dx>=0?1:-1;
   if(r.dir!=direction){move(s,r.state=="attack"?0:direction);note(s,"turn","转身追击敌人");return;}
   var reach:Number=target.roleName=="shadow"?185:Math.max(85,ArmorCollision.radius(r)+ArmorCollision.radius(target)+34);
   var nearby:int=0;for each(var foe:* in list)if(Math.abs(foe.px-r.px)<=reach+95)nearby++;
   var option:Object=campaignSkillOption(s,r,target,nearby);
   if(option){
    move(s,0);
    if(r.state=="attack"){note(s,"recover","普攻收招后衔接技能");return;}
    var slot:int=option.slot;var energy:Number=r.stateBar.power;
    press(s,s.side==1?[85,73,79,81,82,72][slot]:[100,101,102,103,104,96][slot]);
    s.skillTurn++;s.nextSkill=clock+20;s.nextAttack=clock+4;s.normalsSinceSkill=0;s.skills++;
    s.lastSkill={slot:slot,cost:option.cost,energyBefore:energy,tick:clock};note(s,"skill","持续进攻 · "+option.name);return;
   }
   if(distance>reach+95){move(s,direction);note(s,"approach","追击 · "+target.showName);return;}
   var advance:Boolean=distance>Math.max(68,reach-28);move(s,advance?direction:0);
   if(clock<s.nextAttack||!host.autoCanAct(r))return;
   if(advance&&clock-s.moveSince<2)return;
   var kick:Boolean=(s.step++%3)==2;var charged:Boolean=r.roleName=="EM"&&kick&&!advance;
   press(s,s.side==1?(kick?75:74):(kick?98:97),charged?12:2);
   s.nextAttack=clock+(charged?24:8);s.attacks++;s.normalsSinceSkill++;if(advance)s.advances++;
   s.lastAttack={tick:clock,kind:kick?"k":"j",advancing:advance,distance:distance,direction:direction};
   note(s,"attack",advance?"前进拳脚持续进攻":kick?"连续腿技 / 轰能拳":"连续普攻");
  }
  public function update(tick:int,playing:Boolean,paused:Boolean):void {
   clock=tick;
   if(!playing&&String(PageCfg.currentPage)=="[object GameWinPage]")stopCampaign("已完成全部 24 关");
   if(!playing&&(String(PageCfg.currentPage)=="[object MainMenuPage]"||String(PageCfg.currentPage)=="[object GameOverPage]"))stopCampaign();
   if(!playing||paused){for each(var resting:Object in states){releaseAll(resting,true);if(resting.enabled)resting.status=paused?"暂停":"等待对局";}drops=[];return;}
   if(!states[0].enabled&&!states[1].enabled)return;
   scanDrops();
   for each(var s:Object in states){
    var r:* =actor(s.side);
    if(r!==s.actor||s.scene!==GameMain.self){
     releaseAll(s,true);s.actor=r;s.scene=GameMain.self;s.target=null;s.item=null;s.counterPending=false;s.exitGoal=null;s.nextAttack=clock;s.nextSkill=clock+(s.mode=="campaign"?0:128);s.normalsSinceSkill=0;s.evadeUntil=0;
     var level:int=int(DarkCampaign.autoRoute().level);if(s.enabled&&s.mode=="campaign"&&s.level>0&&level!=s.level)s.transitions++;s.level=level;
    }
    if(!s.enabled)continue;
    if(!alive(r)){releaseAll(s,true);s.target=null;s.item=null;s.status=r&&r.isDie?"铠甲已倒下":"该玩家未出场";if(r&&r.isDie)s.enabled=false;continue;}
    for(var code:String in s.release)if(clock>=s.release[code])key(s,int(code),false);
    if(host.autoHumanHeld(s.side)){s.manualUntil=clock+48;releaseAll(s,true);s.status="手动接管";continue;}
    if(clock<s.manualUntil){s.status="手动接管";continue;}
    if(!host.autoAvailable(r)){releaseAll(s,true);s.status="等待动作恢复";continue;}
    if(s.mode=="campaign"){campaignStep(s,r);continue;}
    var list:Array=foes(r);s.target=nearest(r,list,s.target);
    // Give each dodge an offensive follow-up. A repeating telegraph used to
    // take every decision, including the frames when another dodge was impossible.
    var threat:Object=s.counterPending?null:danger(r,list);
    if(threat&&evade(s,r,threat)){s.counterPending=true;s.item=null;continue;}
    if(clock<s.evadeUntil){move(s,s.evadeDir);continue;}
    if(r.act_mc is ArmorMeleeClip&&ArmorMeleeClip(r.act_mc).isCharging){move(s,0);s.status="蓄力轰能拳";continue;}
    if(r.inAir||r.state=="attack"&&!host.autoNormal(r)){move(s,0);continue;}
    var item:Object=s.counterPending&&s.target?null:pickup(s,r,list);
    if(item&&r.state!="attack"){
     if(s.item!==item.mc){s.pickups++;s.item=item.mc;}
     var ix:Number=item.x-r.px;move(s,Math.abs(ix)>10?(ix>0?1:-1):0);
     note(s,"pickup",item.kind=="energy"?"拾取能量包":"拾取生命包");continue;
    }
    s.item=null;
    var target:* =s.target;
    if(!target){
     var route:Object=host.autoWaveRoute();
     if(route&&route.ready&&route.phase=="normal"&&route.queued==0&&!route.arena&&!route.finalStage){
      var ahead:Number=Number(route.x)-r.px;
      move(s,ahead>85?1:0);
      note(s,"search",ahead>85?"向前寻找下一波敌人":"已到出口 · 等待进门");
     }else{move(s,0);note(s,"wait","等待敌人");}
     continue;
    }
    var dx:Number=target.px-r.px;var direction:int=dx>=0?1:-1;var distance:Number=Math.abs(dx);
    if(r.dir!=direction){
     // Turn through the original walking/turn animation, never mirror an attack mid-frame.
     move(s,r.state=="attack"?0:direction);note(s,"turn","转身面对敌人");continue;
    }
    var reach:Number=target.roleName=="shadow"?185:Math.max(85,ArmorCollision.radius(r)+ArmorCollision.radius(target)+34);
    // Begin the forward strike before walking all the way into stationary
    // punch range. Use the attack's original movement, never teleport/dash it.
    var engage:Number=reach+95;
    if(distance>engage){move(s,direction);note(s,"approach","上前接敌 · "+target.showName);continue;}
    var nearby:int=0;
    for each(var nearbyFoe:* in list)if(Math.abs(nearbyFoe.px-r.px)<=engage&&Math.abs(nearbyFoe.py-r.py)<70)nearby++;
    if(skill(s,r,target,nearby)){s.counterPending=false;continue;}
    // Finish the current normal before an affordable auxiliary skill. Without
    // this brief opening, queued J/K can keep NativeArmorRole attacking forever.
    if(r.state=="attack"&&skillOption(s,r,target,nearby)){
     move(s,0);note(s,"recover","普攻收招后辅助施放");continue;
    }
    var advance:Boolean=distance>Math.max(68,reach-28);
    move(s,advance?direction:0);
    if(clock<s.nextAttack||!host.autoCanAct(r))continue;
    // Original YL/FY poll directional input on the game clock. Let forward
    // register before J/K, so this is a genuine advancing command for all six.
    if(advance&&clock-s.moveSince<2){note(s,"approach","准备前进拳脚");continue;}
    var kick:Boolean=(s.step++%3)==2;
    var charged:Boolean=r.roleName=="EM"&&kick&&!advance;
    press(s,s.side==1?(kick?75:74):(kick?98:97),charged?24:2);
    s.counterPending=false;
    s.nextAttack=clock+(charged?40:12);s.attacks++;s.normalsSinceSkill++;if(advance)s.advances++;
    s.lastAttack={tick:clock,kind:kick?"k":"j",advancing:advance,distance:distance,direction:direction};
    note(s,"attack",advance?(kick?"前进 K 上前攻击":"前进 J 上前攻击"):(kick?"近身 K / 轰能拳":"近身 J 普攻连招"));
   }
  }
  public function snapshot():Object {
   var players:Array=[];
   for each(var s:Object in states){var keys:Array=[];for(var code:String in s.keys)keys.push(int(code));var r:* =actor(s.side);
    players.push({side:s.side,enabled:s.enabled,mode:s.mode,level:s.level,transitions:s.transitions,exitGoal:s.exitGoal,lastExit:s.lastExit,present:alive(r),role:r?r.roleName:null,status:s.status,target:s.target&&s.target.stage?s.target.name:null,targetRole:s.target&&s.target.stage?s.target.roleName:null,keys:keys,attacks:s.attacks,advances:s.advances,normalsSinceSkill:s.normalsSinceSkill,lastAttack:s.lastAttack,skills:s.skills,evades:s.evades,lastEvade:s.lastEvade,lastSkill:s.lastSkill,pickupAttempts:s.pickups,log:s.log.concat()});
   }
   var items:Array=[];for each(var d:Object in drops)items.push({kind:d.kind,name:d.name,x:d.x,y:d.y});
   return {players:players,pickups:items};
  }
 }
}
