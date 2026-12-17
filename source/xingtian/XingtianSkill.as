package {
 import flash.display.*;
 import flash.geom.*;
 import flash.text.*;
 import flash.filters.GlowFilter;
 /** Beat-driven weapons, sealing combinations and legal spatial movement. */
 public class XingtianSkill {
  public var role:*;
  public var slot:int;
  public var age:int=0;
  public var contacts:int=0;
  public var phase:String="召唤武器";
  public var done:Boolean=false;
  private var data:Object;
  private var color:uint;
  private var root:Sprite;
  private var field:Sprite;
  private var title:TextField;
  private var strikes:Array=[];
  private var echoes:Array=[];
  private var captured:Array=[];
  private var captions:Array=[];
  private var moved:Boolean=false;
  private var origin:Number;
  private var destination:Number;
  public function XingtianSkill(r:*,s:int){
   role=r;slot=s;data=XingtianData.skill(r.roleName,s);color=XingtianData.color(r.roleName);
   root=new Sprite();root.mouseEnabled=false;root.mouseChildren=false;r.char_ld.addChild(root);
   field=new Sprite();root.addChild(field);
   title=new TextField();title.defaultTextFormat=new TextFormat("Arial",15,color,true,null,null,null,null,"center");
   title.width=400;title.height=44;title.selectable=false;title.filters=[new GlowFilter(0x071021,1,4,4,5)];root.addChild(title);
   origin=destination=r.px;
   if(slot==4)phase=r.roleName=="XL"?"炼狱刀 · 魔匕合戟":"封印领域展开";
   title.text=String(data.name);
   ArmorAudio.cast(r,Math.min(slot,3));
  }
  private function capture():void {
   // Hold only opponents already inside the seal. Save and restore their state.
   if(slot!=4||role.roleName=="XL")return;
   for each(var e:* in role.oppArr){
    if(!e||!e.stage||e.isDie||Math.abs(e.px-role.px)>310||Math.abs(e.py-role.py)>42)continue;
    captured.push({role:e,freeze:e.f_frz});
   }
  }
  private function ghost(x:Number):void {
   var pixels:BitmapData=new BitmapData(300,220,true,0);
   pixels.draw(role.act_mc,new Matrix(1,0,0,1,145,185));
   var b:Bitmap=new Bitmap(pixels);b.x=x-145*role.scale;b.y=role.py-185*role.scale;b.scaleX=b.scaleY=role.scale;
   if(role.dir<0){b.scaleX=-role.scale;b.x=x+145*role.scale;}
   b.alpha=.38;root.addChildAt(b,0);echoes.push({view:b,pixels:pixels});
  }
  private function freeAt(x:Number):Boolean {
   for each(var other:* in GameMain.roleArr){
    if(!other||other===role||!other.stage||other.isDie||Math.abs(other.py-role.py)>40)continue;
    if(Math.abs(other.px-x)<ArmorCollision.radius(role)+ArmorCollision.radius(other)+5)return false;
   }return true;
  }
  private function shift():void {
   if(moved)return;moved=true;origin=role.px;ghost(origin);
   var distance:Number=Number(ArmorArena.check(role,role.dir*(role.roleName=="XL"?220:160)));
   if(role.roleName=="XL"){
    // Relocate the owner and a nearby opponent together: spatial transfer,
    // constrained to this stage rather than loading an unrelated map.
    var target:*;var best:Number=200;
    for each(var e:* in role.oppArr)if(e&&!e.isDie&&Math.abs(e.py-role.py)<40&&Math.abs(e.px-role.px)<best){best=Math.abs(e.px-role.px);target=e;}
    if(target){var allowed:Number=Number(ArmorArena.check(target,distance));if(Math.abs(allowed)<Math.abs(distance))distance=allowed;
     target.moveCon.clearVar();target.px+=distance;target.setPos(target.px,target.py);
    }
   }
   while(Math.abs(distance)>1&&!freeAt(role.px+distance))distance-=distance>0?4:-4;
   if(Math.abs(distance)<4)distance=0;
   role.moveCon.clearVar();role.px+=distance;role.setPos(role.px,role.py);destination=role.px;ghost(destination);
  }
  private function strike(b:Object):void {
   phase=String(b.caption);captions.push(phase);title.text=phase;
   var picture:Sprite=new Sprite();root.addChild(picture);
   var box:ArmorHitbox=new ArmorHitbox(role,Number(b.damage),Boolean(b.heavy));
   strikes.push({box:box,picture:picture,beat:b,at:age,x:role.px,y:role.py+role.pz,dir:role.dir});
   ArmorAudio.release(role,Math.min(slot,3));
  }
  public function step():void {
   if(done)return;
   if(!role||!role.stage||role.isDie||!root.stage){dispose();return;}
   age++;
   if(age==2)capture();
   for each(var held:Object in captured)if(held.role.stage&&!held.role.isDie)held.role.f_frz=Math.max(2,held.role.f_frz);
   if(slot==3){
    if(role.roleName=="XT"||role.roleName=="XL"){if(age==5)shift();phase=role.roleName=="XL"?"移形换景":"移形换影";}
    else if(role.roleName=="FYA"&&age>=3&&age<=10){ghost(role.px);role.moveCon.doMoveX(ArmorCollision.limit(role,role.dir*14));phase="疾如风";}
    else if(role.roleName=="JG")phase="金刚防御";
   }
   if(role.act_mc&&role.action=="canon_"+slot&&slot==3&&role.roleName!="JG"){
    role.act_mc.alpha=age>=3&&age<=7? .35:1;
    role.act_mc.bodyInf_mc.hitable=!(age>=3&&age<=7);
   }
   for each(var beat:Object in data.beats)if(age==int(beat.at))strike(beat);
   // Short approach impulses belong to melee only, never to ranged shots.
   if(slot==0&&age>=5&&age<=8)role.moveCon.doMoveX(ArmorCollision.limit(role,role.dir*(role.roleName=="FYA"?9:4)));
   if(slot==2&&role.roleName=="FYA"&&age>=8&&age<=15){if(age%2==0)ghost(role.px);role.moveCon.doMoveX(ArmorCollision.limit(role,role.dir*10));}
   contacts=0;
   for(var i:int=strikes.length-1;i>=0;i--){
    var st:Object=strikes[i];var t:int=age-st.at;var b:Object=st.beat;var g:Graphics=st.picture.graphics;
    contacts+=st.box.contacts;
    if(t>int(b.life)){st.box.dispose();ArmorDisplay.release(st.picture);continue;}
    var x:Number=st.x;var y:Number=st.y-75;
    var projectile:Boolean=b.mode=="shot"||b.mode=="arrow";
    if(projectile)x+=st.dir*(66+t*Number(b.speed));else{x=role.px+st.dir*55;y=role.py-75;}
    st.picture.x=x;st.picture.y=y;st.picture.scaleX=st.dir;st.picture.alpha=Math.min(1,(int(b.life)-t+1)/5);
    g.clear();g.lineStyle(3,color,.9);
    if(projectile){
     if(b.mode=="arrow"){g.moveTo(-55,0);g.lineTo(35,0);g.moveTo(15,-12);g.lineTo(36,0);g.lineTo(15,12);g.lineStyle(1,0xFFFFFF,.9);g.moveTo(-40,-3);g.lineTo(30,-3);}
     else{g.beginFill(color,.3);g.drawEllipse(-28,-18,58,36);g.endFill();g.lineStyle(2,0xFFFFFF,.95);g.drawCircle(8,0,10);g.moveTo(-62,0);g.lineTo(-17,0);}
     st.box.place(x,y,-34,-24,76,76);
    }else{
     var reach:Number=Number(b.reach);var radius:Number=reach*.64;
     if(b.mode=="cleave"){g.lineStyle(9,color,.55);g.moveTo(-12,-88);g.lineTo(reach-48,64);g.lineStyle(3,0xFFFFFF);g.moveTo(-12,-88);g.lineTo(reach-48,64);}
     else if(b.mode=="punch"){g.drawCircle(30,0,18+t*3);g.moveTo(-24,0);g.lineTo(58,0);}
     else{g.moveTo(0,-radius);g.curveTo(radius*1.4,0,0,radius);g.lineStyle(1,0xFFFFFF,.9);g.moveTo(6,-radius+7);g.curveTo(radius*1.5,0,6,radius-7);}
     st.box.place(role.px,role.py+role.pz,role.dir==1?-12:-reach,-145,reach+12,160);
    }
   }
   title.x=role.px-200;title.y=role.py-205;
   var fg:Graphics=field.graphics;fg.clear();
   if(slot==4){
    fg.lineStyle(2,color,.7);fg.drawEllipse(role.px-190,role.py-15,380,36);
    if(role.roleName!="XL"){
     fg.lineStyle(1,color,.4);fg.drawEllipse(role.px-180,role.py-160,360,180);
     for(var n:int=0;n<6;n++){var a:Number=(n*60+age*2)*Math.PI/180;var xx:Number=role.px+Math.cos(a)*180;var yy:Number=role.py-65+Math.sin(a)*82;fg.moveTo(xx-8,yy);fg.lineTo(xx+8,yy);fg.moveTo(xx,yy-8);fg.lineTo(xx,yy+8);}
    }
   }else if(slot==3&&role.roleName=="JG"){
    fg.lineStyle(4,color,.8);fg.drawEllipse(role.px-43,role.py-135,86,135);fg.lineStyle(1,0xFFFACD,.8);fg.drawEllipse(role.px-48,role.py-140,96,145);
   }else if(slot==3&&moved){fg.lineStyle(2,color,.6);for(n=0;n<5;n++){fg.moveTo(origin,role.py-20-n*26);fg.lineTo(destination,role.py-20-n*26);}}
   for(i=echoes.length-1;i>=0;i--){echoes[i].view.alpha*=.82;if(echoes[i].view.alpha<.025){ArmorDisplay.release(echoes[i].view);echoes[i].pixels.dispose();echoes.splice(i,1);}}
   if(age>=int(data.frames)+18)dispose();
  }
  public function snapshot():Object{return {role:role.roleName,slot:slot,age:age,name:data.name,phase:phase,phases:captions.concat(),contacts:contacts,from:origin,to:destination,finished:done};}
  public function dispose():void {
   if(done)return;done=true;
   for each(var st:Object in strikes)st.box.dispose();
   for each(var echo:Object in echoes){ArmorDisplay.release(echo.view);echo.pixels.dispose();}echoes=[];
   for each(var h:Object in captured)if(h.role&&h.role.stage&&!h.role.isDie)h.role.f_frz=h.freeze>0?h.freeze:-1;captured=[];
   if(role&&role.act_mc){role.act_mc.alpha=1;if(role.action=="canon_"+slot&&role.act_mc.bodyInf_mc)role.act_mc.bodyInf_mc.hitable=true;}
   ArmorDisplay.release(root);
  }
 }
}
