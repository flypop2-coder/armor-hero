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

