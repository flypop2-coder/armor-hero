package {
 import flash.utils.getDefinitionByName;
 import _core.effLoader.EffLoader;
 import _core.mcObj.MCObj;
 import flash.display.*;
 import flash.utils.Dictionary;
 import flash.utils.getQualifiedClassName;
 import comp.AddBgEff;
 import _core.effLoader.EffLoaderBG;
 /** Keep each dark actor's own body, projectiles, portraits and impacts gray. */
 public class DarkVisual {
  private static var active:DarkArmor;
  private static var stack:Array=[];
  private static var marks:Dictionary=new Dictionary(true);
  private static var history:Array=[];
  private static var bgOriginal:Function;
  private static var bgWrapper:Function;
  public static function owner(source:*):DarkArmor {
   if(source is DarkArmor)return source as DarkArmor;
   var node:* =source;var depth:int=0;
   while(node&&depth++<14){
    if(marks[node])return marks[node].owner as DarkArmor;
    try{if("roleCon" in node&&node.roleCon is DarkArmor)return node.roleCon as DarkArmor;}catch(e:Error){}
    try{if("_parent" in node&&node._parent&&node._parent!==node&&"roleCon" in node._parent&&node._parent.roleCon is DarkArmor)return node._parent.roleCon as DarkArmor;}catch(e2:Error){}
    node=node is DisplayObject?DisplayObject(node).parent:null;
   }
   return null;
  }
  public static function enter(source:*):void {stack.push(active);active=owner(source);}
  public static function leave():void {active=stack.length?stack.pop():null;}
  public static function mark(object:*,who:DarkArmor,kind:String):* {
   if(!object||!who||!(object is DisplayObject))return object;
   if(!marks[object]){marks[object]={owner:who,kind:kind};history.push({armor:who.armor,kind:kind,clip:getQualifiedClassName(object)});if(history.length>180)history.shift();}
   object.filters=[DarkArmor.monochrome()];return object;
  }
  public static function role(who:DarkArmor):void {if(!who)return;mark(who.mc,who,"body");mark(who.act_mc,who,"action");}
  public static function effect(object:*):* {return mark(object,active,"effect");}
  public static function background(object:*):* {return mark(object,active,"background");}
  public static function projectile(object:*):* {return mark(object,owner(object),"projectile");}
  public static function impact(object:*,area:*):* {return mark(object,owner(area),"impact");}
  public static function trail(object:*):void {if(object)mark(object,owner(object.target),"trail");}
  private static function children(layer:*):Array {var list:Array=[];if(layer)for(var i:int=0;i<layer.numChildren;i++)list.push(layer.getChildAt(i));return list;}
  private static function added(layer:*,before:Array,who:DarkArmor,kind:String):void {if(layer&&who)for(var i:int=0;i<layer.numChildren;i++){var c:* =layer.getChildAt(i);if(before.indexOf(c)<0)mark(c,who,kind);}}

  public static function testTerminal(dark:Boolean=true):Object {
   var r:* =GameMain.role1;
   if(dark)for each(var e:* in GameMain.enemyArr)if(e is DarkArmor){r=e;break;}
   r.moveCon.clearVar();r.actArr=[];r.actLinkArr=[];r.f_frz=-1;
   if(r is DarkArmor)r.autonomous=false;
   r.actCon.doAction("sk_p2");
   var transition:Boolean=isGray(r.act_mc);
   var changer:colorChange.ColorChanger=new colorChange.ColorChanger(r.mc,0,1,2);
   changer.onEnterFrame();var during:Boolean=isGray(r.mc);
   changer.onEnterFrame();var complete:Boolean=isGray(r.mc);
   return {dark:r is DarkArmor,transitionGray:transition,flashGray:during,completeGray:complete,filterCount:r.mc.filters.length,complete:changer.isOver,action:r.action};
  }
  public static function testProjectileTail():Object {try {
   var r:*;
   for each(var e:* in GameMain.enemyArr)if(e is DarkArmor){r=e;break;}
   var cls:Class=getDefinitionByName("FY_skObj_quan3") as Class;
   var clip:MovieClip=new cls();clip.roleCon=r;GameMain.skObj_ld.addChild(clip);projectile(clip);
   var result:Object={called:false};
   clip.addFrameScript(clip.totalFrames-1,function():void {
    var effect:* =EffLoader.self.addObj("eff_super_ci",400,300,1);
    result.called=true;result.gray=effect?isGray(effect):false;result.owner=effect&&owner(effect)?owner(effect).armor:"";
   });
   clip.gotoAndStop(clip.totalFrames-1);
   var controller:MCObj=new MCObj(clip);controller.process();
   return result;
  }catch(error:Error){return {error:error.toString(),stack:error.getStackTrace()};}}

  public static function configure():void {
   flash.external.ExternalInterface.addCallback("armorDarkTerminalProbe",testTerminal);
   flash.external.ExternalInterface.addCallback("armorDarkTailProbe",testProjectileTail);
   if(!bgWrapper)bgWrapper=function(bg:String,fg:String,file:String,source:MovieClip):void {
    var who:DarkArmor=owner(source);var before:Array=children(EffLoaderBG.self);enter(who);
    try{if(bgOriginal!=null)bgOriginal(bg,fg,file,source);added(EffLoaderBG.self,before,who,"background");}finally{leave();}
   };
   if(AddBgEff.callFunc!==bgWrapper){bgOriginal=AddBgEff.callFunc;AddBgEff.callFunc=bgWrapper;}
  }
  public static function reset():void {active=null;stack=[];marks=new Dictionary(true);history=[];}
  public static function update():void {
   for(var object:* in marks)if(object&&object.stage)object.filters=[DarkArmor.monochrome()];
   if(GameMain.skObj_ld)for(var i:int=0;i<GameMain.skObj_ld.numChildren;i++)projectile(GameMain.skObj_ld.getChildAt(i));
  }
  public static function isGray(object:*):Boolean {return describe(object).gray;}
  private static function describe(object:*):Object {
   var fs:Array=object.filters;var f:* = fs.length?fs[fs.length-1]:null;var matrix:Array=f is flash.filters.ColorMatrixFilter?f.matrix:null;
   var gray:Boolean=matrix!=null;
   if(gray)for(var i:int=0;i<5;i++)if(Math.abs(matrix[i]-matrix[i+5])>.0001||Math.abs(matrix[i]-matrix[i+10])>.0001)gray=false;
   var rect:flash.geom.Rectangle=object.getBounds(object.stage);
   var ct:flash.geom.ColorTransform=object.transform.colorTransform;
   return {clip:getQualifiedClassName(object),gray:gray,filters:fs.length,frame:object is MovieClip?object.currentFrame:0,total:object is MovieClip?object.totalFrames:0,x:rect.x,y:rect.y,w:rect.width,h:rect.height,visible:object.visible,alpha:object.alpha,transform:[ct.redMultiplier,ct.greenMultiplier,ct.blueMultiplier,ct.redOffset,ct.greenOffset,ct.blueOffset]};
  }
  public static function snapshot():Object {
   var list:Array=[];for(var object:* in marks)if(object&&object.stage){var m:Object=marks[object];var row:Object=describe(object);row.armor=m.owner.armor;row.kind=m.kind;list.push(row);}
   var unowned:Array=[];
   for each(var layer:* in [GameMain.eff_ld,GameMain.effBg_ld,GameMain.skObj_ld])if(layer)for(var j:int=0;j<layer.numChildren;j++){
    var child:* =layer.getChildAt(j);if(!marks[child]&&child.visible&&child.alpha>0)unowned.push(describe(child));
   }
   return {active:list,history:history.concat(),unowned:unowned};
  }
 }
}
