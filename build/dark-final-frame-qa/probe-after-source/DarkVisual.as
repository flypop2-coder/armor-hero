package {
 import flash.utils.getDefinitionByName;
 import _core.effLoader.EffLoader;
 import _core.mcObj.MCObj;
 import flash.display.*;
 import flash.events.Event;
 import flash.filters.ColorMatrixFilter;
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
  private static var renderStage:Stage;
  private static function grayFilter(value:*):Boolean {
   if(!(value is ColorMatrixFilter))return false;
   var values:Array=value.matrix;
   for(var i:int=0;i<5;i++)if(Math.abs(values[i]-values[i+5])>.0001||Math.abs(values[i]-values[i+10])>.0001)return false;
   return true;
  }
  public static function isGray(object:*):Boolean {
   if(!(object is DisplayObject))return false;
   var values:Array=object.filters;
   return values.length>0&&grayFilter(values[values.length-1]);
  }
  /** Native flashing clears filters when it finishes. Keep the final grayscale
   * pass in that very assignment, before a new action can render. */
  public static function keepFilters(object:*,values:Array):Array {
   if(!owner(object))return values;
   var result:Array=values?values.concat():[];
   if(!result.length||!grayFilter(result[result.length-1]))result.push(DarkArmor.monochrome());
   return result;
  }
  private static function applyGray(object:*):void {
   if(object&&!isGray(object))object.filters=keepFilters(object,object.filters);
  }
  private static function watch(stage:Stage):void {
   if(!stage||stage===renderStage)return;
   if(renderStage)renderStage.removeEventListener(Event.RENDER,beforeRender);
   renderStage=stage;renderStage.addEventListener(Event.RENDER,beforeRender,false,-1000,true);
  }
  private static function beforeRender(event:Event):void {
   for(var object:* in marks)if(object&&object.stage)applyGray(object);
  }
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
   applyGray(object);watch(object.stage);return object;
  }
  public static function role(who:*):void {if(!(who is DarkArmor))return;mark(who.mc,who,"body");mark(who.act_mc,who,"action");}
  public static function effect(object:*):* {return mark(object,active,"effect");}
  public static function background(object:*):* {return mark(object,active,"background");}
  public static function projectile(object:*):* {return mark(object,owner(object),"projectile");}
  public static function impact(object:*,area:*):* {return mark(object,owner(area),"impact");}
  public static function trail(object:*):void {if(object)mark(object,owner(object.target),"trail");}
  /** Projectiles advance outside DarkArmor.process, including their last
   * frame. Carry their owner while a frame script creates follow-up effects. */
  public static function advance(object:*):void {
   enter(object);
   try{object.nextFrame();}finally{leave();}
  }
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
  public static function reset():void {
   if(renderStage)renderStage.removeEventListener(Event.RENDER,beforeRender);
   renderStage=null;active=null;stack=[];marks=new Dictionary(true);history=[];
  }
  public static function update():void {
   for(var object:* in marks)if(object&&object.stage)applyGray(object);
   if(GameMain.skObj_ld)for(var i:int=0;i<GameMain.skObj_ld.numChildren;i++)projectile(GameMain.skObj_ld.getChildAt(i));
   if(renderStage)renderStage.invalidate();
  }
  public static function snapshot():Object {
   var list:Array=[];for(var object:* in marks)if(object&&object.stage){var m:Object=marks[object];list.push({armor:m.owner.armor,kind:m.kind,clip:getQualifiedClassName(object),gray:isGray(object),frame:object is MovieClip?object.currentFrame:0,totalFrames:object is MovieClip?object.totalFrames:0});}
   return {active:list,history:history.concat()};
  }
 }
}
