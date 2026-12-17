package {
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
  public static function configure():void {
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
  public static function snapshot():Object {
   var list:Array=[];for(var object:* in marks)if(object&&object.stage){var m:Object=marks[object];list.push({armor:m.owner.armor,kind:m.kind,clip:getQualifiedClassName(object),gray:object.filters.length>0});}
   return {active:list,history:history.concat()};
  }
 }
}
