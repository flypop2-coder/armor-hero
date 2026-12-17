package {
 import flash.display.*;
 /** Released hand projectile; charge scales the whole orb and its collision footprint. */
 public class EmperorPulse {
  public var role:*;
  public var view:Sprite=new Sprite();
  public var hitbox:ArmorHitbox;
  public var age:int=0;
  public var contacts:int=0;
  public var damage:Number;
  public var originX:Number;
  public var originY:Number;
  private var orb:EmperorOrb;
  private var muzzle:MovieClip;
  private var impact:MovieClip;
  private var wake:MovieClip;
  private var phase:String="flight";
  private var impactAge:int=0;
  private var visualStart:int;
  private var dir:int;
  private var boost:Number;
  private var figureScale:Number;
  private var velocityX:Number;
  private var velocityY:Number;
  public function EmperorPulse(r:*,amount:Number,hand:Object=null,size:Number=1,visualPhase:int=0) {
   role=r;damage=amount;dir=r.dir;velocityX=dir*15;velocityY=r.inAir?6:0;
   // A released projectile retains its launch size, including its impact flash.
   figureScale=ArmorRoot.emperorEffectScale(r);boost=figureScale*size;
   // The build samples the release fist from this action's contact drawing.
   // Mirror about the planted-foot origin and scale once with the actor.
   var handX:Number=hand?Number(hand.x):51*ArmorArt.EM_FIGURE_SCALE;
   var handY:Number=hand?Number(hand.y):-76*ArmorArt.EM_FIGURE_SCALE;
   originX=r.px+dir*handX*r.scale;originY=r.py+r.pz+handY*r.scale;
   if(r.inAir)aimDownward();
   view.x=originX;view.y=originY;view.mouseEnabled=false;view.mouseChildren=false;r.char_ld.addChild(view);
   visualStart=visualPhase;orb=new EmperorOrb(boost);orb.draw(visualStart);
   wake=EmperorOrb.asset("stream");muzzle=EmperorOrb.asset("release");impact=EmperorOrb.asset("impact");
   view.addChild(wake);view.addChild(muzzle);view.addChild(orb);view.addChild(impact);impact.visible=false;
   hitbox=new ArmorHitbox(r,amount,false);place();
   drawFlight();
  }
  private function aimDownward():void {
   // Choose the launch angle once. A nearly horizontal aerial shot used to
   // pass every nearby ground target before it could descend to their body.
   var closest:Number=651;var target:*;
   for each(var enemy:* in role.oppArr){
    if(!enemy||enemy.isDie||!enemy.stage||Math.abs(enemy.pz-role.pz)>Cfg.offsetZ_attack)continue;
    var forward:Number=(enemy.px-role.px)*dir;
    var chest:Number=enemy.py+enemy.pz-Math.max(25,Math.min(75,enemy.bodyHei*.5));
    if(forward>=20&&forward<closest&&chest>originY+8){closest=forward;target=enemy;}
   }
   if(!target)return;
   var dx:Number=Math.max(8,(target.px-originX)*dir);
   var dy:Number=target.py+target.pz-Math.max(25,Math.min(75,target.bodyHei*.5))-originY;
   var length:Number=Math.sqrt(dx*dx+dy*dy);
   velocityX=dir*17*dx/length;velocityY=17*dy/length;
  }
  private function place():void {hitbox.place(view.x,view.y,-24*boost,-24*boost,48*boost,48*boost+Math.max(0,figureScale-1)*106.25);}
  private function drawFlight():void {
   orb.draw(visualStart+age);
   var speed:Number=Math.sqrt(velocityX*velocityX+velocityY*velocityY);
   var angle:Number=Math.atan2(velocityY,velocityX)*180/Math.PI;
   var size:Number=orb.radius/34;
   // The original YL raster wake stretches only as far as the shot has flown.
   EmperorOrb.frame(wake,1+(visualStart+age)%8);wake.rotation=angle;
   wake.scaleX=Math.min(size*1.35,age*speed/94);wake.scaleY=size*.52;
   wake.alpha=.72;wake.visible=age>0;
   muzzle.x=originX-view.x;muzzle.y=originY-view.y;muzzle.rotation=angle;
   muzzle.visible=age<6;EmperorOrb.frame(muzzle,5+Math.min(age,5));
   muzzle.scaleX=muzzle.scaleY=size*.7;muzzle.alpha=1-age/7;
  }
  private function beginImpact():void {
   phase="impact";impactAge=0;hitbox.dispose();orb.visible=false;
   muzzle.visible=false;wake.visible=false;impact.visible=true;drawImpact();
  }
  private function drawImpact():void {
   EmperorOrb.frame(impact,1+Math.min(impact.totalFrames-1,int(impactAge*impact.totalFrames/10)));
   impact.scaleX=impact.scaleY=orb.radius/30;
   impact.alpha=impactAge<7?1:(10-impactAge)/3;
  }
  public function update():Boolean {
   if(!view.stage||role.isDie||!role.stage)return false;
   age++;
   if(phase=="impact"){impactAge++;drawImpact();return impactAge<10;}
   contacts=hitbox.contacts;
   // Read the previous contact before moving, so the flash stays at the hit.
   if(contacts>0){beginImpact();return true;}
   view.x+=velocityX;view.y+=velocityY;place();drawFlight();
   if(velocityY>0&&view.y>=GameMain.landY+64){beginImpact();return true;}
   if(age>56)view.alpha=(62-age)/6;
   return age<62;
  }
  public function dispose():void {hitbox.dispose();ArmorDisplay.release(view);}
  public function snapshot():Object {return {x:view.x,y:view.y,age:age,damage:damage,contacts:contacts,phase:phase,impactAge:impactAge,visualPhase:orb.phase,radius:orb.radius,effectScale:figureScale,hitboxActive:hitbox.active,releaseFlash:phase=="flight"&&age<6};}
 }
}
