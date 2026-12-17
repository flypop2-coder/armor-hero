package {
 import flash.display.*;
 import flash.text.*;
 import flash.geom.*;
 import flash.filters.*;
 import flash.utils.getDefinitionByName;
 import _core._func.CheckEdge;
 /** One timeline owns the gates, five borrowed visual attacks and native damage. */
 public class EmperorFinisher {
  public var view:Sprite=new Sprite();
  public var phase:String="五门展开";
  public var passed:int=0;
  public var contacts:int=0;
  public var strikes:Array=[];
  public var hitbox:ArmorHitbox;
  public var dragonVisible:Boolean=false;
  public var gatePositions:Array=[];
  private var role:*;
  private var backdrop:ArmorCinematic;
  private var hidden:Boolean;
  private var origin:Number;
  private var baseY:Number;
  private var dir:int;
  private var distance:Number;
  private var multiplier:Number;
  private var figureScale:Number=1;
  private var gates:Array=[];
  private var echo:MovieClip;
  private var wave:MovieClip;
  private var blade:MovieClip;
  private var dragon:MovieClip;
  private var echoIndex:int=-1;
  private var banner:TextField=new TextField();
  private var prisoners:Array=[];
  private var hitEnd:int=-1;
  private var hitRecord:Object;
  private var lastX:Number;
  private var trail:Sprite=new Sprite();
  private var trails:Array=[];
  private var energy:Sprite=new Sprite();
  private var release:MovieClip;
  private var beamVisible:Boolean=false;
  private var releaseVisible:Boolean=false;
  private var saints:Array=[];
  // Reveal the formation from the nearest position to the farthest.
  private var saintOrder:Array=[3,1,0,4,2];
  private var relayStep:int=-1;
  private var saintLayer:Sprite=new Sprite();
  private var emperorHeight:Number=0;
  private var pose:ArmorActionClip;
  // TV EP52 14:14-14:18: present sword, snap forward, golden silhouettes.
  // Game frames run at 32 fps; the attack is condensed, not the TV edit length.
  public static const GATE_FRAMES:int=50;
  public static const GATE_LIFE:int=52;
  public static const GATE_OPEN:int=18;
  public static const GATE_CHARGE:int=30;
  public static const GATE_DASH:int=5;
  public static const GATE_BEAM_TAIL:int=7;
  public static const GATE_RELEASE:int=12;
  // The packer reads these same constants to retime the Emperor's bitmap pose.
  public static const SAINT_FRAMES:int=140;
  public static const SAINT_LIFE:int=142;
  public static const SAINT_INTRO:int=6;
  public static const SAINT_BEAT:int=20;
  public static const SAINT_REVEAL:int=4;
  public static const SAINT_MOTION:int=12;
  public static const SAINT_WAVE:int=9;
  public static const SAINT_CONTACT:int=10;
  public static const SAINT_GATHER:int=106;
  public static const SAINT_MERGE:int=4;
  public static const SAINT_DASH_START:int=110;
  public static const SAINT_DASH:int=5;
  public static const SAINT_SWORD_HIT:int=113;
  public static const SAINT_DRAGON_START:int=119;
  public static const SAINT_DRAGON_HIT:int=124;
  public static const SAINT_DRAGON_END:int=136;
  private static const SAINT_FRONT_SCALE:Number=.70;
  private static const SAINT_BACK_SCALE:Number=.64;
  private static const SAINT_ATTACK_ALPHA:Number=.96;
  private var relayLocal:int=0;
  private var revealProgress:Number=0;
  public function EmperorFinisher(r:*,isHidden:Boolean,cinema:ArmorCinematic,boost:Number) {
   role=r;backdrop=cinema;hidden=isHidden;origin=r.px;baseY=r.py+r.pz;dir=r.dir;lastX=origin;multiplier=boost;
   figureScale=ArmorRoot.emperorEffectScale(r);
   pose=r.act_mc as ArmorActionClip;if(pose)pose.driveSequence(1);
   // Keep all gates ahead of the caster, even when the camera or a wall limits a dash.
   distance=Math.max(0,Math.abs(Number(ArmorArena.check(r,dir*430))));
   view.mouseEnabled=false;view.mouseChildren=false;r.char_ld.addChild(view);view.y=baseY;
   for(var i:int=0;i<5;i++){
    var gate:EmperorGate=new EmperorGate(i,false);gate.x=origin+dir*distance*(i+1)/6;gate.visible=!hidden;gatePositions.push(gate.x);gates.push(gate);view.addChild(gate);
   }
   view.addChild(trail);
   energy.blendMode=BlendMode.ADD;view.addChild(energy);
   blade=asset("EM_effect_3");blade.blendMode=BlendMode.ADD;blade.transform.colorTransform=new ColorTransform(1,.85,.25,1);view.addChild(blade);blade.visible=false;
   dragon=asset("EM_effect_dragon");dragon.blendMode=BlendMode.ADD;view.addChild(dragon);dragon.visible=false;
   release=asset("eff_super1_armor");release.blendMode=BlendMode.ADD;release.transform.colorTransform=new ColorTransform(1,.88,.38,1);view.addChild(release);release.visible=false;
   if(hidden)initSaints();
   banner.defaultTextFormat=new TextFormat("Arial",16,0xFFF1B0,true,null,null,null,null,"center");banner.x=60;banner.y=109;banner.width=540;banner.height=35;banner.mouseEnabled=false;banner.filters=[new GlowFilter(0x111326,1,5,5,4)];cinema.back.addChild(banner);
   if(hidden&&r.oppArr)for each(var enemy:* in r.oppArr){
    var forward:Number=(enemy.px-origin)*dir;
    if(enemy&&!enemy.isDie&&forward>=-55*figureScale&&forward<=720*figureScale&&Math.abs(enemy.pz-r.pz)<=Cfg.offsetZ_attack){
     prisoners.push({role:enemy,x:enemy.px,y:enemy.py,freeze:enemy.f_frz});Main.mainMc.observeHealth(enemy);
    }
   }
  }
  private function asset(name:String):MovieClip {var c:Class=getDefinitionByName(name) as Class;var m:MovieClip=new c();m.stop();return m;}
  private function holdTargets(reset:Boolean=false):void {
   for each(var entry:Object in prisoners){var enemy:* =entry.role;if(!enemy.stage||enemy.isDie)continue;
    enemy.moveCon.clearVar();enemy.f_frz=Math.max(enemy.f_frz,2);
    if(reset){enemy.actArr=[];enemy.actLinkArr=[];enemy.actCon.doAction("stand");}
    enemy.px=entry.x;enemy.py=entry.y;enemy.setPos(entry.x,entry.y);
   }
  }
  private function beginHit(name:String,damage:Number,age:int,heavy:Boolean=false):void {
   endHit();hitbox=new ArmorHitbox(role,damage*multiplier,heavy);hitEnd=age+5;
   hitRecord={name:name,damage:damage*multiplier,contacts:0};strikes.push(hitRecord);
  }
  private function endHit():void {if(hitbox){contacts+=hitbox.contacts;if(hitRecord)hitRecord.contacts=hitbox.contacts;hitbox.dispose();hitbox=null;}hitRecord=null;}
  private function moveTo(progress:Number):void {
   ArmorCollision.travel(role,true);
   var target:Number=origin+dir*distance*Math.max(0,Math.min(1,progress));role.moveCon.doMoveX(target-role.px);
  }
  private function updateTrail(age:int):void {
   if(age%1==0){
    var c:Class=getDefinitionByName(hidden?"EM_effect_echo_saints":"EM_effect_echo_EM") as Class;var image:MovieClip=new c();image.gotoAndStop(Math.min(image.totalFrames,role.act_mc.currentFrame));image.scaleX=role.scale*dir;image.scaleY=role.scale;image.x=role.px;image.alpha=.35;image.transform.colorTransform=new ColorTransform(1,.83,.28,1,35,22,0);image.blendMode=BlendMode.ADD;trail.addChild(image);trails.push({mc:image,life:8});
   }
  }
  public function update(age:int):void {
   // Scale each graphic about its own world anchor. Scaling the whole view
   // would also move the gates away from the collision-limited dash path.
   figureScale=ArmorRoot.emperorEffectScale(role);
   // EXIT_FRAME throttling can otherwise let the native movie run ahead of
   // the effect clock. Sword pose, dash, hit and recovery share this clock.
   if(pose&&role.act_mc===pose){if(age<(hidden?SAINT_FRAMES:GATE_FRAMES))pose.driveSequence(age+1);else pose.finishSequence();}
   if(hitbox&&age>=hitEnd)endHit();
   for(var t:int=trails.length-1;t>=0;t--){var item:Object=trails[t];item.life--;item.mc.alpha=item.life*.035;item.mc.scaleX=role.scale*dir;item.mc.scaleY=role.scale;if(item.life<=0){ArmorDisplay.release(item.mc);trails.splice(t,1);}}
   if(hidden)updateSaints(age);else updateGates(age);
   if(banner.text!=phase)banner.text=phase;
  }
  private function updateGates(age:int):void {
   if(age==GATE_OPEN)ArmorAudio.phase(role,"gate_open");
   phase=age<GATE_OPEN?"五门必杀 · 五行技能门展开":age<GATE_CHARGE?"极光剑 · 蓄力锁定":age<GATE_CHARGE+GATE_DASH?"五门必杀 · 极光穿杀":"五门贯通 · 收剑";
   if(age==GATE_CHARGE){ArmorAudio.release(role,2);beginHit("五门穿杀",675,age,true);hitEnd=GATE_CHARGE+GATE_DASH+3;}
   if(age>=GATE_CHARGE&&age<GATE_CHARGE+GATE_DASH){
    var progress:Number=(age-GATE_CHARGE+1)/GATE_DASH;
    var previousPassed:int=passed;
    moveTo(progress);updateTrail(age);passed=0;for(i=0;i<5;i++)if((role.px-gates[i].x)*dir>=-6)passed++;
    if(passed>previousPassed)ArmorAudio.phase(role,"gate_pass");
   }else {ArmorCollision.travel(role,false);}
   for(var i:int=0;i<5;i++){
    var gate:EmperorGate=gates[i];var reveal:Number=Math.min(1,Math.max(0,(age-i*3+1)/6));
    gate.scaleX=Math.min(1,distance/365)*(.12+.88*reveal)*figureScale;gate.scaleY=figureScale;gate.visible=age>=i*3;
    gate.alpha=reveal*Math.min(1,Math.max(0,(GATE_LIFE-age)/12));
    var crossed:Boolean=age>=GATE_CHARGE&&((role.px-gate.x)*dir>=-6||age>=GATE_CHARGE+GATE_DASH);gate.update(age,crossed);
   }
   beamVisible=age>=GATE_CHARGE&&age<GATE_CHARGE+GATE_DASH+GATE_BEAM_TAIL;
   blade.visible=beamVisible;blade.alpha=Math.min(1,(GATE_CHARGE+GATE_DASH+GATE_BEAM_TAIL-age)/5);
   blade.x=role.px+dir*58*figureScale;blade.y=-88*figureScale;blade.scaleX=dir*3.1*figureScale;blade.scaleY=.7*figureScale;blade.gotoAndStop(1+Math.max(0,age-GATE_CHARGE)%blade.totalFrames);
   drawGateEnergy(age);
   if(hitbox){var left:Number=Math.min(lastX,role.px)-24*figureScale;hitbox.place(left,baseY,dir==1?0:-105*figureScale,-166*figureScale,Math.abs(role.px-lastX)+135*figureScale,188*figureScale);if(hitRecord)hitRecord.contacts=hitbox.contacts;}
   lastX=role.px;if(age>=GATE_CHARGE+GATE_DASH)passed=5;
  }
  private function drawGateEnergy(age:int):void {
   var g:Graphics=energy.graphics;g.clear();
   var charge:Number=Math.min(1,age/GATE_CHARGE);var i:int;
   if(age<GATE_CHARGE){
    // Five separate streams feed the sword before the dash, readable even
    // after the generic cinematic charge sprite has finished its own loop.
    for(i=0;i<5;i++)if(age>=i*3){
     var gx:Number=gates[i].x;var cy:Number=-88*figureScale;
     g.lineStyle(figureScale,EmperorGate.colors[i],.12+charge*.25);g.moveTo(origin+dir*25*figureScale,cy);g.lineTo(gx,cy);
     for(var j:int=0;j<3;j++){
      var t:Number=((age*3+j*31+i*7)%100)/100;
      g.beginFill(j==0?0xFFFFFF:EmperorGate.colors[i],.35+charge*.5);g.drawRect(gx+(origin+dir*25*figureScale-gx)*t,cy+Math.sin(t*Math.PI)*(-14+i*5)*figureScale,3*figureScale,2*figureScale);g.endFill();
     }
    }
   }
   if(beamVisible){
    var fade:Number=Math.min(1,(GATE_CHARGE+GATE_DASH+GATE_BEAM_TAIL-age)/6);var end:Number=role.px+dir*125*figureScale;
    // Long tapering ribbons bridge every crossed seal; bright center remains
    // visible behind the figure while its brief thrust finishes.
    for(i=0;i<5;i++){
     var y:Number=(-88+(i-2)*5)*figureScale;g.lineStyle(3*figureScale,EmperorGate.colors[i],fade*.5);g.moveTo(origin,y);g.lineTo(end,y);
    }
    g.lineStyle(0,0,0);g.beginFill(0xFFF4C4,fade*.88);g.moveTo(origin,-91*figureScale);g.lineTo(end-dir*20*figureScale,-96*figureScale);g.lineTo(end,-88*figureScale);g.lineTo(end-dir*20*figureScale,-80*figureScale);g.lineTo(origin,-85*figureScale);g.endFill();
    for(i=0;i<18;i++){
     var x:Number=origin+dir*((age*27+i*37)%(distance+100));var yy:Number=(-88+Math.sin(i*2.39)*(12+(age-GATE_CHARGE)*2))*figureScale;
     g.lineStyle(figureScale,i%3==0?0xFFFFFF:0xFFCA58,fade*.8);g.moveTo(x,yy);g.lineTo(x-dir*(12+i%4*4)*figureScale,yy);
    }
   }
   var endAge:int=age-(GATE_CHARGE+GATE_DASH-1);
   releaseVisible=endAge>=0&&endAge<GATE_RELEASE;release.visible=releaseVisible;
   if(releaseVisible){
    release.x=origin+dir*distance;release.y=-87*figureScale;release.alpha=(GATE_RELEASE-endAge)/GATE_RELEASE;
    release.scaleX=release.scaleY=(1.2+endAge*.12)*figureScale;release.gotoAndStop(Math.min(release.totalFrames,1+endAge*2));
    g.lineStyle(3*figureScale,0xFFDE7E,release.alpha*.75);g.drawEllipse(release.x-(22+endAge*3)*figureScale,(-124-endAge*2)*figureScale,(44+endAge*6)*figureScale,(74+endAge*4)*figureScale);
   }
  }
  private function showEcho(index:int):void {
   if(echoIndex==index)return;echoIndex=index;
   ArmorDisplay.release(echo);ArmorDisplay.release(wave);
   echo=asset("EM_effect_echo_"+EmperorGate.ids[index]);wave=asset("EM_effect_strike_"+EmperorGate.ids[index]);
   muteProjection(echo);view.addChild(echo);view.addChild(wave);wave.blendMode=BlendMode.ADD;wave.alpha=.52;
   var color:uint=EmperorGate.colors[index];wave.transform.colorTransform=new ColorTransform((color>>16&255)/255,(color>>8&255)/255,(color&255)/255,1);
  }
  private function muteProjection(mc:MovieClip):void {
   // Retain each elemental color while compressing the silver highlights.
   // Only borrowed suits are filtered; Emperor and his sword stay luminous.
   var saturation:Number=.88;var contrast:Number=.92;
   var l:Number=contrast*(1-saturation);var c:Number=contrast*saturation;
   mc.filters=[new ColorMatrixFilter([c+l*.2126,l*.7152,l*.0722,0,8,
    l*.2126,c+l*.7152,l*.0722,0,8,l*.2126,l*.7152,c+l*.0722,0,8,0,0,0,1,0])];
  }
  private function initSaints():void {
   var reference:MovieClip=asset("EM_effect_stand_EM");
   var nativeHeight:Number=reference.getBounds(reference).height;
   emperorHeight=nativeHeight*1.2;
   var span:Number=Math.min(250,Math.max(100,distance-105));
   // TV EP52 17:32-17:39: DT/YL/HX in front, FY/XA behind.
   // The relay attacks are the game's adaptation of that five-armor tableau;
   // this is not the movie's diagonal beast-seal formation.
   view.addChild(saintLayer);
   for(var i:int=0;i<5;i++){
    var idle:MovieClip=asset("EM_effect_stand_"+EmperorGate.ids[i]);
    idle.visible=false;
    var bodyHeight:Number=idle.getBounds(idle).height;
    var depth:Number=i==1||i==4?1:0;var ratio:Number=depth==0 ? SAINT_FRONT_SCALE : SAINT_BACK_SCALE;
    muteProjection(idle);
    // Store normal-form measurements, then follow the live Emperor scale.
    // Measure the body without a weapon so all five keep their proportions.
    var size:Number=nativeHeight*1.2*ratio/Math.max(1,bodyHeight);
    var column:Number=[.5,.25,1,0,.75][i];
    saints.push({id:EmperorGate.ids[i],mc:idle,depth:depth,scale:size,bodyHeight:bodyHeight*size,homeX:origin+dir*(64+span*column),homeY:-8-depth*42});
   }
   for each(var order:int in [1,4,3,2,0])saintLayer.addChild(saints[order].mc);
  }
  private function updateFormation(age:int,active:int):void {
   var gather:Number=Math.max(0,Math.min(1,(age-SAINT_GATHER)/SAINT_MERGE));
   var current:int=saintOrder[Math.max(0,Math.min(4,relayStep))];
   var previous:int=relayStep>0?int(saintOrder[Math.min(4,relayStep)-1]):-1;
   for(var i:int=0;i<saints.length;i++){
    var s:Object=saints[i];var idle:MovieClip=s.mc;
    idle.x=s.homeX;idle.y=s.homeY*figureScale;
    idle.scaleX=dir*s.scale*figureScale;idle.scaleY=s.scale*figureScale;
    // Only the outgoing figure remains during the next figure's short reveal.
    // It then clears completely, so it cannot obscure the new attacker.
    idle.visible=age<SAINT_GATHER+SAINT_MERGE&&i!=active&&
     (i==current||i==previous&&active>=0&&relayLocal<SAINT_REVEAL);
    idle.alpha=projectionAlpha(i)*(1-gather);
   }
   var g:Graphics=energy.graphics;g.clear();
   if(gather>0&&gather<1)for(i=0;i<5;i++){
    s=saints[i];g.lineStyle(2*figureScale,EmperorGate.colors[i],Math.sin(gather*Math.PI)*.65);
    g.moveTo(s.homeX,(s.homeY-s.bodyHeight*.55)*figureScale);g.lineTo(origin+dir*24*figureScale,-88*figureScale);
   }
  }
  private function projectionAlpha(index:int):Number {
   var current:int=saintOrder[Math.max(0,Math.min(4,relayStep))];
   if(relayStep<0)return SAINT_ATTACK_ALPHA*revealProgress;
   if(index!=current)return Math.max(0,.85-relayLocal*.12);
   if(relayStep==0)return SAINT_ATTACK_ALPHA;
   if(relayLocal<SAINT_REVEAL)return .15+relayLocal*.08;
   return Math.min(SAINT_ATTACK_ALPHA,.72+(relayLocal-SAINT_REVEAL)*.12);
  }
  private function updateSaints(age:int):void {
   holdTargets();
   relayStep=age<SAINT_INTRO?-1:Math.min(4,int((age-SAINT_INTRO)/SAINT_BEAT));
   relayLocal=age<SAINT_INTRO?0:age-SAINT_INTRO-relayStep*SAINT_BEAT;
   revealProgress=relayStep<0?Math.min(1,(age+1)/SAINT_INTRO):relayStep==0?1:Math.min(1,relayLocal/SAINT_REVEAL);
   var active:int=age<SAINT_INTRO||age>=SAINT_GATHER?-1:int(saintOrder[relayStep]);
   phase=age<SAINT_INTRO?"五圣必杀 · 五行显现":age<SAINT_GATHER?"五圣 "+(relayStep+1)+"/5 · "+["炎龙","风鹰","黑犀","地虎","雪獒"][active]+" · "+EmperorGate.titles[active]:age<SAINT_SWORD_HIT?"五行合一 · 巨剑穿杀":age<SAINT_DRAGON_START?"极光贯穿":age<SAINT_DRAGON_END?"光龙 · 五圣终结":"五圣归一";
   updateFormation(age,active);
   for(var i:int=0;i<5;i++){
    var gate:EmperorGate=gates[i];gate.visible=i==active||saints[i].mc.visible;gate.alpha=i==active ? .30+.35*revealProgress : .12;gate.update(age,age>=SAINT_INTRO+SAINT_CONTACT+saintOrder.indexOf(i)*SAINT_BEAT);
    var projection:Object=saints[i];
    var collapse:Number=Math.max(0,Math.min(1,(age-SAINT_GATHER)/SAINT_MERGE));
    gate.x=projection.homeX+(gatePositions[i]-projection.homeX)*collapse;
    gate.y=projection.homeY*(1-collapse)*figureScale;
    gate.scaleX=gate.scaleY=((.69-projection.depth*.07)*(1-collapse)+collapse)*figureScale;
   }
   if(active>=0){
    backdrop.elementPhase(active);showEcho(active);var local:int=relayLocal;
    var motion:int=Math.min(SAINT_MOTION,Math.max(0,local-SAINT_REVEAL));
    var actor:Object=saints[active];var drive:Number=Math.sin(motion/SAINT_MOTION*Math.PI)*10;
    echo.visible=true;echo.x=actor.homeX+dir*(drive-10*(1-revealProgress))*figureScale;echo.y=(actor.homeY+6*(1-revealProgress))*figureScale;echo.scaleX=dir*actor.scale*figureScale;echo.scaleY=actor.scale*figureScale;echo.alpha=projectionAlpha(active);echo.gotoAndStop(1+int(motion/SAINT_MOTION*(echo.totalFrames-1)));
    wave.visible=local>=SAINT_WAVE&&local<SAINT_BEAT;wave.x=echo.x+dir*(40*figureScale+Math.max(0,local-SAINT_WAVE)*46);wave.y=echo.y-actor.bodyHeight*.55*figureScale;wave.scaleX=dir*1.25*figureScale;wave.scaleY=1.25*figureScale;wave.gotoAndStop(1+Math.max(0,local-SAINT_WAVE)*3%wave.totalFrames);
   }else {if(echo)echo.visible=false;if(wave)wave.visible=false;}
   for(i=0;i<5;i++){
    if(age==SAINT_INTRO+SAINT_CONTACT-2+i*SAINT_BEAT)holdTargets(true);
    if(age==SAINT_INTRO+SAINT_CONTACT+i*SAINT_BEAT){var element:int=saintOrder[i];ArmorAudio.phase(role,"element_"+element);beginHit(EmperorGate.titles[element],200,age);}
   }
   if(age==SAINT_SWORD_HIT-2||age==SAINT_DRAGON_HIT-2)holdTargets(true);
   if(age==SAINT_SWORD_HIT){ArmorAudio.phase(role,"sword");beginHit("极光巨剑穿杀",900,age,true);}
   if(age==SAINT_DRAGON_HIT){ArmorAudio.release(role,5);beginHit("五圣光龙",1600,age,true);}
   if(age==SAINT_GATHER)backdrop.elementPhase(-1);
   if(age>=SAINT_GATHER+2&&age<SAINT_DRAGON_START){
    var swordAge:int=age-SAINT_GATHER-2;
    blade.visible=true;blade.x=role.px+dir*(70+Math.min(1,swordAge/6)*90)*figureScale;blade.y=-86*figureScale;blade.scaleX=dir*(3+Math.min(1,swordAge/SAINT_MERGE)*7)*figureScale;blade.scaleY=1.15*figureScale;blade.gotoAndStop(1+swordAge*2%blade.totalFrames);
    if(age>=SAINT_DASH_START&&age<SAINT_DASH_START+SAINT_DASH){moveTo((age-SAINT_DASH_START+1)/SAINT_DASH);updateTrail(age);passed=Math.min(5,int((age-SAINT_DASH_START+1)*5/SAINT_DASH));}
    else ArmorCollision.travel(role,false);
   }else {blade.visible=false;ArmorCollision.travel(role,false);}
   dragonVisible=age>=SAINT_DRAGON_START&&age<SAINT_DRAGON_END;dragon.visible=dragonVisible;
   if(dragonVisible){var dragonAge:int=age-SAINT_DRAGON_START;dragon.x=origin+dir*(-70*figureScale+dragonAge*40.5);dragon.y=-108*figureScale;dragon.scaleX=dir*2.2*figureScale;dragon.scaleY=1.65*figureScale;dragon.gotoAndStop(1+int(dragonAge*1.8)%dragon.totalFrames);dragon.alpha=Math.min(1,(dragonAge+1)/2,(SAINT_DRAGON_END-age)/4);}
   if(hitbox){hitbox.place(origin,baseY,(dir==1?-55:-720)*figureScale,-255*figureScale,775*figureScale,280*figureScale);if(hitRecord)hitRecord.contacts=hitbox.contacts;}
  }
  public function holds(r:*):Boolean {for each(var entry:Object in prisoners)if(entry.role===r&&!r.isDie)return true;return false;}
  private function graphicState(mc:DisplayObject):Object {
   if(!mc)return null;
   var b:Rectangle=mc.getBounds(role.char_ld);
   return {visible:mc.visible,x:mc.x,y:mc.y,scaleX:mc.scaleX,scaleY:mc.scaleY,left:b.x,top:b.y,width:b.width,height:b.height};
  }
  public function snapshot():Object {var visuals:Array=[];for each(var gate:EmperorGate in gates){var gateState:Object=gate.snapshot();gateState.geometry=graphicState(gate);visuals.push(gateState);}var formation:Array=[];for(var i:int=0;i<saints.length;i++){var s:Object=saints[i];var active:Boolean=echo&&echo.visible&&echoIndex==i;formation.push({id:s.id,depth:s.depth,x:active?echo.x:s.mc.x,y:active?echo.y:s.mc.y,bodyHeight:s.bodyHeight*figureScale,emperorHeight:emperorHeight*figureScale,ratio:s.bodyHeight/emperorHeight,visible:active||s.mc.visible&&s.mc.alpha>.05,active:active,alpha:active?echo.alpha:s.mc.alpha,relayOrder:saintOrder.indexOf(i)});}return {effectScale:figureScale,graphics:{blade:graphicState(blade),dragon:graphicState(dragon),wave:graphicState(wave),echo:graphicState(echo),release:graphicState(release)},hitBounds:hitbox?graphicState(hitbox.area):null,hidden:hidden,phase:phase,origin:origin,dir:dir,gates:gatePositions,gateVisuals:visuals,saints:formation,formation:"near-to-far-two-visible",relayOrder:saintOrder,relayStep:relayStep,relayLocal:relayLocal,revealProgress:revealProgress,echoFrame:echo?echo.currentFrame:0,beatFrames:SAINT_BEAT,beam:beamVisible,release:releaseVisible,afterimages:trails.length,passed:passed,duration:hidden?SAINT_FRAMES:GATE_FRAMES,chargeFrames:hidden?SAINT_DASH_START:GATE_CHARGE,dashFrames:hidden?SAINT_DASH:GATE_DASH,traveling:ArmorCollision.isTraveling(role),dragon:dragonVisible,strikes:strikes,contacts:contacts+(hitbox?hitbox.contacts:0),captured:prisoners.length};}
  public function dispose():void {
   ArmorCollision.travel(role,false);
   endHit();
   for each(var entry:Object in prisoners){var enemy:* =entry.role;if(enemy&&enemy.stage&&!enemy.isDie){enemy.f_frz=entry.freeze>2?Math.min(2,entry.freeze):-1;enemy.moveCon.clearVar();enemy.act_mc.play();}}
   prisoners=[];ArmorDisplay.release(view);ArmorDisplay.release(banner);trails=[];
  }
 }
}
