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
  private var fieldInk:Sprite;
  private var fieldPixels:BitmapData;
  private var fieldOriginX:Number=160;
  private var fieldOriginY:Number=160;
  private var shuraBody:ArmorActionClip;
  private var sparks:Array=[];
  private var visualBeats:int=0;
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
   field=new Sprite();root.addChild(field);fieldInk=new Sprite();
   var shura:Boolean=r.roleName=="XL"&&s==4;
   if(shura){
    fieldOriginX=200;fieldOriginY=176;
    shuraBody=r.act_mc as ArmorActionClip;
    if(shuraBody){shuraBody.isPlay=false;shuraBody.driveSequence(1);}
   }
   fieldPixels=new BitmapData(shura?400:320,shura?224:200,true,0);var fieldView:Bitmap=new Bitmap(fieldPixels,"never",false);
   fieldView.x=-fieldOriginX*2;fieldView.y=-fieldOriginY*2;fieldView.scaleX=fieldView.scaleY=2;field.addChild(fieldView);
   title=new TextField();title.defaultTextFormat=new TextFormat("Arial",15,color,true,null,null,null,null,"center");
   title.width=400;title.height=44;title.selectable=false;title.filters=[new GlowFilter(0x071021,1,4,4,5)];root.addChild(title);
   origin=destination=r.px;
   if(slot==4)phase=r.roleName=="XL"?"炼狱刀 · 魔匕合戟":"封印领域展开";
   title.text=String(data.name);
   ArmorAudio.cast(r,slot);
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
   role.moveCon.clearVar();role.px+=distance;role.setPos(role.px,role.py);destination=role.px;ghost(destination);ArmorAudio.release(role,3);
  }
  private function strike(b:Object):void {
   phase=String(b.caption);captions.push(phase);title.text=phase;
   var picture:Sprite=new Sprite();root.addChild(picture);
   var pixels:BitmapData=new BitmapData(224,176,true,0);var view:Bitmap=new Bitmap(pixels,"never",false);
   view.x=-96;view.y=-176;view.scaleX=view.scaleY=2;picture.addChild(view);
   var box:ArmorHitbox=new ArmorHitbox(role,Number(b.damage),Boolean(b.heavy),"",0,ArmorAudio.skillContact(role,slot,String(b.mode),strikes.length));
   strikes.push({box:box,picture:picture,ink:new Sprite(),pixels:pixels,beat:b,at:age,x:role.px,y:role.py+role.pz,dir:role.dir,seen:0,closed:false,released:false});visualBeats++;
   ArmorAudio.skillBeat(role,slot,String(b.mode),strikes.length-1);
  }
  // All effect artwork is rasterized at half resolution, then enlarged with
  // nearest-neighbour sampling. The body and VFX share a crisp pixel scale.
  private function polygon(g:Graphics,points:Array,c:uint,a:Number=1):void {
   g.lineStyle();g.beginFill(c,a);g.moveTo(points[0],points[1]);
   for(var i:int=2;i<points.length;i+=2)g.lineTo(points[i],points[i+1]);g.lineTo(points[0],points[1]);g.endFill();
  }
  private function ring(g:Graphics,x:Number,y:Number,rx:Number,ry:Number,c:uint,a:Number=1,w:Number=2,rotation:Number=0,steps:int=16):void {
   g.lineStyle(w,c,a);for(var i:int=0;i<=steps;i++){var angle:Number=rotation+i*Math.PI*2/steps;
    var xx:Number=Math.round(x+Math.cos(angle)*rx);var yy:Number=Math.round(y+Math.sin(angle)*ry);if(i==0)g.moveTo(xx,yy);else g.lineTo(xx,yy);}
  }
  private function dot(g:Graphics,x:Number,y:Number,c:uint,size:int=3,a:Number=1):void {g.lineStyle();g.beginFill(c,a);g.drawRect(Math.round(x/2)*2,Math.round(y/2)*2,size,size);g.endFill();}
  private function lightning(g:Graphics,x:Number,y:Number,dx:Number,dy:Number,t:int,c:uint):void {
   g.lineStyle(3,c,.9);g.moveTo(x,y);for(var i:int=1;i<=7;i++){var wobble:Number=i==7?0:((i*13+t*7)%17-8);g.lineTo(x+dx*i/7+wobble,y+dy*i/7-wobble);}
  }
  private function ribbon(g:Graphics,rx:Number,ry:Number,a0:Number,a1:Number,width:Number,c:uint,alpha:Number):void {
   var pts:Array=[];var i:int;var a:Number;
   for(i=0;i<=12;i++){a=a0+(a1-a0)*i/12;pts.push(Math.cos(a)*rx,Math.sin(a)*ry);}
   for(i=12;i>=0;i--){a=a0+(a1-a0)*i/12;pts.push(Math.cos(a)*(rx-width),Math.sin(a)*(ry-width));}
   polygon(g,pts,c,alpha);
  }
  private function shuraStage():String {
   if(age<18)return "刀匕合戟";
   if(age<46)return "举戟";
   if(age<65)return "聚能";
   if(age<69)return "挥戟";
   if(age<84)return "灭绝劈";
   return "收势";
  }
  private function paintShuraCleave(g:Graphics,t:int):void {
   var fade:Number=Math.max(0,1-t/22);
   // A broad curved wake follows the halberd; its narrow white leading edge
   // and violet afterimages remain separate from the fighter's silhouette.
   polygon(g,[-61,-144,-10,-124,71,-74,182,1,290,78,270,96,151,22,30,-45,-39,-101],0x54247F,.36*fade);
   polygon(g,[-48,-140,-5,-119,83,-67,191,7,294,80,280,89,170,20,56,-53,-23,-111],0x9B5CF0,.82*fade);
   polygon(g,[-40,-137,3,-112,92,-58,202,16,298,81,285,86,188,23,76,-55,-22,-118],0xE6B7FF,.95*fade);
   polygon(g,[-31,-132,15,-102,107,-48,215,27,302,82,295,84,208,34,97,-40,6,-96],0xFFFFFF,fade);
   if(t<5){
    ribbon(g,148+t*7,123+t*4,-1.56,.7,10-t,0xDDABFF,.55-t*.08);
    lightning(g,-13,-113,262,187,int(t/2),0xFFFFFF);
   }
   for(var n:int=0;n<14;n++){
    var along:Number=n/13;var x:Number=-20+along*302+t*(n%3+1);var y:Number=-109+along*189-(n%3-1)*(12+t*2);
    dot(g,x,y,n%3==0?0xFFF7DD:n%2?0xC887FA:0x7544B2,2+n%3,fade*.85);
   }
   // Local impact flare at the forward edge, not a full-screen flash.
   if(t<7){var r:Number=11+t*8;ring(g,192,62,r,r*.36,0xEFD3FF,1-t/7,3,0,12);}
  }
  private function paintShuraField(g:Graphics):void {
   var d:int=role.dir;var n:int;var a:Number;var x:Number;var y:Number;
   var hit:int=int(data.beats[0].at);var t:int=age-hit;
   if(age<hit){
    var build:Number=Math.min(1,age/28);var radius:Number=58+build*47;
    ring(g,0,3,radius,15+build*4,0x8C54CB,.45,2,0,24);
    ring(g,0,3,radius-12,11+build*4,0xD1A3FC,.36,2,0,16);
    for(n=0;n<8;n++){a=n*Math.PI/4-Math.floor(age/3)*.045;x=Math.cos(a)*radius;y=3+Math.sin(a)*18;
     polygon(g,[x-4,y,x,y-3,x+4,y,x,y+3],0xDDACFF,.65);}
    if(age<18){
     var converge:Number=1-age/18;
     for(n=0;n<6;n++){a=n*Math.PI/3+age*.08;x=d*(24+Math.cos(a)*(12+converge*48));y=-98+Math.sin(a)*(9+converge*18);dot(g,x,y,n%2?0xEEE9F7:0xD4A65F,3,.8);}
     ring(g,d*24,-98,5+age*.3,5+age*.3,0xF5E1B6,.65,2,0,8);
    }else if(age<46){
     // Blade-tip anchors follow the discrete whole-body atlas poses.
     x=d*(age<23?128:age<30?104:age<38?114:107);
     y=age<23?-74:age<30?-79:age<38?-162:-173;
     ring(g,x,y,11,7,0xBB7EED,.65,2,age*.1,10);
     for(n=0;n<5;n++)dot(g,x-d*(5+n*8),y+6+n*5,0xDFC1F7,3,.6-n*.08);
    }else if(age<65){
     var charge:Number=(age-46)/19;
     x=d*(age<55?117:108);y=age<55?-167:-160;
     ring(g,x,y,15+charge*13,10+charge*8,0xB277EF,.85,3,age*.14,12);
     ring(g,x,y,8+charge*7,6+charge*5,0xFFF1FF,.8,2,-age*.18,10);
     lightning(g,-d*65,y+3,d*(age<55?182:173),-3,int(age/2),0xAC6FDF);
     for(n=0;n<10;n++){a=n*Math.PI/5+age*.12;var r:Number=24+((n*13+age*4)%40);dot(g,x+Math.cos(a)*r,y+Math.sin(a)*r*.55,n%2?0xCF9CFF:0xFFEFCC,2+n%3,.85);}
     polygon(g,[x-5,y,x,y-8,x+5,y,x,y+8],0xFFFAFF,.9);
    }else{
     // Four quick frames of blade travel lead directly into the contact pose.
     var progress:Number=(age-65)/4;
     g.lineStyle(3,0xF0CFFF,.9);g.moveTo(d*90,-178);g.curveTo(d*188,-121,d*(151+progress*80),-70+progress*62);
     lightning(g,d*93,-174,d*(70+progress*80),96+progress*55,int(age/2),0xC28AFF);
    }
   }else if(t<31){
    var impactFade:Number=Math.max(0,1-t/31);var shock:Number=16+Math.min(t,23)*7;
    ring(g,d*184,5,shock,shock*.20,0xBF88F1,impactFade*.8,3,0,28);
    ring(g,d*184,5,shock*.72,shock*.13,0xF5DEFF,impactFade*.8,2,0,20);
    // Broken, short ground lines communicate weight without obscuring actors.
    var crack:Array=[18,4,45,-2,72,7,98,-5,128,4,154,-2,187,9,216,-1,249,7,279,2,310,10];
    for(var layer:int=0;layer<2;layer++){
     g.lineStyle(layer==0?6:2,layer==0?0x542371:0xE9C8FD,impactFade*(layer==0 ? .65:.9));
     g.moveTo(d*crack[0],crack[1]);for(n=2;n<crack.length;n+=2)g.lineTo(d*crack[n],crack[n+1]);
    }
    for(n=0;n<15;n++){
     x=d*(90+n*13+(n%5-2)*t*2);y=5-(4+n%4)*t+.19*t*t;
     if(y<28)dot(g,x,y,n%3==0?0xE8D6FA:n%2?0x9561B9:0x51405B,3+n%4,impactFade);
    }
    if(t<9)lightning(g,d*168,-31,d*88,36,int(t/2),0xE2A9FF);
   }
  }
  private function paintStrike(st:Object,t:int):void {
   var g:Graphics=st.ink.graphics;g.clear();var b:Object=st.beat;var id:String=role.roleName;
   var reach:Number=Number(b.reach);var r:Number=Math.min(148,reach*.64);var q:Number=Math.min(1,t/Math.max(2,int(b.life)-1));
   var accent:uint=id=="XT"?0xFFBD55:id=="FYA"?0xB8FCFF:id=="JG"?0xFFF3A6:0xF0CEFF;
   var n:int;var x:Number;var y:Number;var a:Number;
   if(b.mode=="arrow"){
    polygon(g,[-88,-4,-12,-14,37,0,-12,14,-88,4,-34,0],0x207DDA,.45);
    polygon(g,[-60,-2,-6,-9,42,0,-6,9,-60,2,-24,0],color,.95);
    polygon(g,[-25,-2,12,-4,44,0,12,4,-25,2],0xEDFFFF);
    for(n=0;n<3;n++){x=-20-n*24-(t%3)*3;g.lineStyle(2,accent,.7-n*.15);g.moveTo(x-11,-15);g.lineTo(x,-5);g.moveTo(x-11,15);g.lineTo(x,5);}
   }else if(b.mode=="shot"){
    var big:Boolean=id=="JG";var h:Number=big?24:18;
    polygon(g,[-90,0,-48,-h*.45,-24,-h,14,-h*.8,36,0,14,h*.8,-24,h,-48,h*.45],color,.45);
    for(n=3;n>=0;n--){x=-n*15;ring(g,x,0,22-n*2,h-n*2,n==0?accent:color,.8-n*.15,3);}
    polygon(g,[-40,0,-9,-h*.52,18,-h*.42,35,0,18,h*.42,-9,h*.52],accent);
    polygon(g,[-17,0,5,-6,31,0,5,6],0xFFFFFF);
    for(n=0;n<8;n++){x=-76+n*12;y=Math.sin(n*.9+t*.7)*(big?18:11);dot(g,x,y,n%2?accent:color,3,.8);}
   }else if(b.mode=="cleave"&&id=="XL"&&slot==4){
    paintShuraCleave(g,t);
   }else if(b.mode=="cleave"){
    var end:Number=Math.min(276,reach-45);var width:Number=13+Math.sin(q*Math.PI)*22;
    polygon(g,[-28,-145,-8-width,-125,end-width,87,end+20,110,end+width,68,10+width,-130],0x7939B6,.4);
    polygon(g,[-16,-139,-5-width*.5,-116,end-width*.45,81,end+16,98,end+width*.4,69,8+width*.45,-126],color,.95);
    polygon(g,[-8,-133,0,-115,end+10,86,end+17,94,end+20,82,7,-126],0xF9F0FF);
    lightning(g,0,-125,end,215,t,accent);ring(g,end*.72,66,34+t*6,12+t*2,color,.7,3);
   }else if(b.mode=="punch"){
    if(id=="JG"&&(slot==0||String(b.caption).indexOf("钻")>=0)){
     polygon(g,[-35,-26,85,-19,132,0,85,19,-35,26],color,.24);
     for(n=0;n<6;n++){x=n*20-15;ring(g,x,0,9,28-n*4,n%2?accent:color,.9,3,(t+n)*.65,10);}
     polygon(g,[85,-9,132,0,85,9,99,0],0xFFFEDE);
    }else if(id=="XT"){
     ring(g,35,0,25+t*4,30+t*4,color,.85,4,0,12);ring(g,35,0,15+t*3,20+t*3,accent,.9,2,0,12);
     for(n=0;n<5;n++){a=n*Math.PI*2/5-.3;g.lineStyle(3,accent,.9);g.moveTo(35+Math.cos(a)*18,Math.sin(a)*18);g.lineTo(35+Math.cos(a)*34,Math.sin(a)*34);}
     polygon(g,[-38,-7,8,-13,35,0,8,13,-38,7,-8,0],0xFFEED6,.8);
    }else{
     ring(g,40,0,22+t*6,27+t*5,color,.85,5,t*.12,8);ring(g,40,0,14+t*4,19+t*3,accent,.9,2,-t*.12,8);
     polygon(g,[-36,-11,27,-18,69,0,27,18,-36,11,1,0],color,.4);
     for(n=0;n<5;n++){x=-8+n*18;y=((n*17+t*13)%41)-20;dot(g,x,y,accent,4,.9);}
    }
   }else{
    // Three discrete blade edges give the sweep depth without covering the armor.
    var flip:Number=(visualBeats%2==0)?-1:1;var start:Number=-1.55+q*.6;var endAngle:Number=.8+q*.5;
    if(id=="FYA"&&slot==2){start=-1.1+q*.4;endAngle=1.1+q*.6;}
    ribbon(g,r,r*.86,start*flip,endAngle*flip,22,id=="XL"?0x653AA3:color,.24);
    ribbon(g,r-5,r*.86-5,start*flip,endAngle*flip,10,color,.92);
    ribbon(g,r-8,r*.86-8,(start+.12)*flip,(endAngle-.06)*flip,3,accent,1);
    for(n=0;n<7;n++){a=start+(endAngle-start)*n/6;x=Math.cos(a)*(r+8+t*2);y=Math.sin(a)*r*.86*flip;dot(g,x,y,n%2?accent:color,n%2?2:4,.85);}
    if(id=="XL")lightning(g,16,-70,r-5,120,t,accent);
   }
   if(st.seen>0){
    var dt:int=age-int(st.impactAt);
    if(dt<9){var bx:Number=(b.mode=="shot"||b.mode=="arrow")?12:Math.min(100,reach*.5)-45;
     for(n=0;n<10;n++){a=n*Math.PI/5;var rr:Number=10+dt*7;var len:Number=20-dt*1.5;g.lineStyle(n%2?2:4,n%2?0xFFFFFF:accent,1-dt/10);g.moveTo(bx+Math.cos(a)*rr,Math.sin(a)*rr*.8);g.lineTo(bx+Math.cos(a)*(rr+len),Math.sin(a)*(rr+len)*.8);}
    }
   }
   st.pixels.fillRect(st.pixels.rect,0);st.pixels.draw(st.ink,new Matrix(.5,0,0,.5,48,88));
  }
  private function paintField():void {
   var g:Graphics=fieldInk.graphics;g.clear();var id:String=role.roleName;var n:int;var a:Number;var x:Number;var y:Number;
   var first:int=data.beats.length?int(data.beats[0].at):5;var fade:Number=Math.min(1,age/5,Math.max(0,(int(data.frames)+10-age)/10));
   field.x=role.px;field.y=role.py;field.alpha=fade;
   if(id=="XL"&&slot==4){
    paintShuraField(g);fieldPixels.fillRect(fieldPixels.rect,0);fieldPixels.draw(fieldInk,new Matrix(.5,0,0,.5,fieldOriginX,fieldOriginY));return;
   }
   if(slot==4){
    var spread:Number=Math.min(1,age/12);ring(g,0,2,185*spread,27*spread,color,.65,3,0,32);ring(g,0,2,162*spread,21*spread,color,.35,2,0,24);
    for(n=0;n<12;n++){a=n*Math.PI/6+Math.floor(age/3)*.06;x=Math.cos(a)*174*spread;y=2+Math.sin(a)*25*spread;polygon(g,[x-5,y,x,y-5,x+5,y,x,y+5],n%2?color:0xF5F0FF,.8);}
    if(id=="XL"){
     if(age<69){for(n=0;n<3;n++)lightning(g,-46+n*46,-40,((age+n*17)%47)-23,-70-Math.min(100,age*2),int(age/2)+n,color);ring(g,0,-170,30+age*.25,11,color,.6,2);}
     else if(age<88){var ct:int=age-69;ring(g,75,3,38+ct*11,8+ct*2,color,Math.max(0,1-ct/19),4);}
    }else{
     ring(g,0,-88,106,100,color,.22,2,-age*.02,12);
     for(n=0;n<6;n++){a=n*Math.PI/3+Math.floor(age/3)*.05;x=Math.cos(a)*112;y=-88+Math.sin(a)*100;
      g.lineStyle(3,color,.75);g.moveTo(x-7,y-8);g.lineTo(x-7,y+7);g.lineTo(x+7,y+7);g.moveTo(x,y-8);g.lineTo(x+7,y-8);dot(g,x+3,y-2,0xFFF6DD,3);}
    }
   }
   if(slot==3){
    if(id=="JG"){
     polygon(g,[-46,-112,0,-148,46,-112,41,-33,0,5,-41,-33],0xD99727,.12);
     ring(g,0,-72,52,77,color,.88,3,Math.PI/6,6);ring(g,0,-72,43,67,0xFFF5AF,.7,2,Math.PI/6,6);
     for(n=0;n<5;n++){y=-122+n*24+age%6;g.lineStyle(2,color,.45);g.moveTo(-30,y);g.lineTo(30,y);}
    }else{
     for(n=0;n<7;n++){x=-role.dir*((n*23+age*17)%145);y=-24-n*19;
      g.lineStyle(n%2?2:4,color,.7-n*.05);g.moveTo(x,y);g.lineTo(x-role.dir*(22+n*3),y);dot(g,x-role.dir*6,y-5,0xF5EDFF,3,.8);}
     if(moved){ring(g,origin-role.px,-70,26,76,color,Math.max(0,1-(age-5)/16),3);ring(g,0,-70,32,82,color,Math.max(0,1-(age-5)/16),2);}
    }
   }else if(age<first){
    var ratio:Number=age/first;var handX:Number=role.dir*(slot==1?43:30);var handY:Number=role.pz-88;
    for(n=0;n<8;n++){a=n*Math.PI/4+age*.13;var rr:Number=45*(1-ratio)+9;x=handX+Math.cos(a)*rr;y=handY+Math.sin(a)*rr*.7;dot(g,x,y,n%2?color:0xFFF5DD,3+(n%2),.8);}
    ring(g,handX,handY,8+ratio*9,8+ratio*9,color,.7,2,0,8);
   }
   if(id=="JG"&&(slot==0||slot==2||slot==4)){
    for each(var st:Object in strikes){var t:int=age-st.at;if(t<0||t>12)continue;var fadeOut:Number=1-t/13;
     ring(g,role.dir*80,3,30+t*8,5+t*2,color,fadeOut*.8,3);
     for(n=0;n<8;n++){x=role.dir*(40+n*14+(n-3)*t*2);y=-(12+(n%3)*7)*Math.sin(t*Math.PI/13);dot(g,x,y,n%2?color:0xA87E45,4+n%3,fadeOut);}
    }
   }
   fieldPixels.fillRect(fieldPixels.rect,0);fieldPixels.draw(fieldInk,new Matrix(.5,0,0,.5,160,160));
  }
  public function step():void {
   if(done)return;
   if(!role||!role.stage||role.isDie||!root.stage){dispose();return;}
   age++;
   // The native timeline can advance faster than the combat tick. Drive this
   // finisher with the same clock as its hitbox, blade trail and release sound.
   if(shuraBody&&role.act_mc===shuraBody&&role.action=="canon_4"){
    shuraBody.isPlay=false;
    shuraBody.driveSequence(age);
    if(age>=int(data.frames)){shuraBody.finishSequence();shuraBody=null;}
   }
   if(role.roleName=="XL"&&slot==4&&age<69){title.text=age<18?"炼狱刀 · 魔匕合戟":age<46?"修罗炼狱戟":"神魔灭绝劈 · 聚能";}
   if(age==2)capture();
   for each(var held:Object in captured)if(held.role.stage&&!held.role.isDie)held.role.f_frz=Math.max(2,held.role.f_frz);
   if(slot==3){
    if(role.roleName=="XT"||role.roleName=="XL"){if(age==5)shift();phase=role.roleName=="XL"?"移形换景":"移形换影";}
    else if(role.roleName=="FYA"&&age>=3&&age<=10){ghost(role.px);role.moveCon.doMoveX(ArmorCollision.limit(role,role.dir*14));phase="疾如风";}
    else if(role.roleName=="JG")phase="金刚防御";
    if(role.roleName=="FYA"&&age==3||role.roleName=="JG"&&age==2)ArmorAudio.release(role,3);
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
    var st:Object=strikes[i];var t:int=age-st.at;var b:Object=st.beat;
    contacts+=st.box.contacts;
    if(t>int(b.life)&&!st.closed){st.box.dispose();st.closed=true;}
    if(t>int(b.life)+7){if(!st.released){ArmorDisplay.release(st.picture);st.pixels.dispose();st.released=true;}continue;}
    if(st.box.contacts>st.seen){st.seen=st.box.contacts;st.impactAt=age;}
    var x:Number=st.x;var y:Number=st.y-75;
    var projectile:Boolean=b.mode=="shot"||b.mode=="arrow";
    if(projectile)x+=st.dir*(66+t*Number(b.speed));else{x=role.px+st.dir*55;y=role.py-75;}
    st.picture.x=x;st.picture.y=y;st.picture.scaleX=st.dir;st.picture.alpha=Math.min(1,(int(b.life)+8-t)/8);
    if(projectile){
     if(!st.closed)st.box.place(x,y,-34,-24,76,76);
    }else{
     var reach:Number=Number(b.reach);
     if(!st.closed)st.box.place(role.px,role.py+role.pz,role.dir==1?-12:-reach,-145,reach+12,160);
    }
    paintStrike(st,t);
   }
   title.x=role.px-200;title.y=role.py-(role.roleName=="XL"?227:211);paintField();
   for(i=echoes.length-1;i>=0;i--){echoes[i].view.alpha*=.82;if(echoes[i].view.alpha<.025){ArmorDisplay.release(echoes[i].view);echoes[i].pixels.dispose();echoes.splice(i,1);}}
   if(age>=int(data.frames)+18)dispose();
  }
  public function snapshot():Object{return {role:role.roleName,slot:slot,age:age,name:data.name,phase:phase,phases:captions.concat(),contacts:contacts,from:origin,to:destination,finished:done,visualStyle:role.roleName=="XL"&&slot==4?"pixel-shura-v3":"pixel-v2",sequenceStage:role.roleName=="XL"&&slot==4?shuraStage():"",visualBeats:visualBeats,pixelScale:2};}
  public function dispose():void {
   if(done)return;done=true;
   if(shuraBody){if(role&&role.stage&&!role.isDie&&role.act_mc===shuraBody)shuraBody.finishSequence();shuraBody=null;}
   for each(var st:Object in strikes){st.box.dispose();if(!st.released){st.pixels.dispose();st.released=true;}}
   if(fieldPixels){fieldPixels.dispose();fieldPixels=null;}if(fieldInk)fieldInk.graphics.clear();
   for each(var echo:Object in echoes){ArmorDisplay.release(echo.view);echo.pixels.dispose();}echoes=[];
   for each(var h:Object in captured)if(h.role&&h.role.stage&&!h.role.isDie)h.role.f_frz=h.freeze>0?h.freeze:-1;captured=[];
   if(role&&role.act_mc){role.act_mc.alpha=1;if(role.action=="canon_"+slot&&role.act_mc.bodyInf_mc)role.act_mc.bodyInf_mc.hitable=true;}
   ArmorDisplay.release(root);
  }
 }
}
