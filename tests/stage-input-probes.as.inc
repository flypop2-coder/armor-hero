     ExternalInterface.addCallback("armorStageInputProbe",function(mode:String,side:int=1):Object {
      var r:* =side==2?GameMain.role2:GameMain.role1;var key:* =r.keyCon.key_mc;
      if(mode=="rebind") {key.remove_onKeyDown_con();key.onKeyDown_con=key._onKeyDown_con;}
      else if(mode=="lateInit")key.init(r.keyCon.keys);
      else if(mode=="reattach") {key.deconstruct();key.init(r.keyCon.keys);}
      else if(mode=="dropTick")key.remove_onKeyDown_con();
      return {ownTick:key.hasEventListener(Event.ENTER_FRAME),ancestorTick:key.willTrigger(Event.ENTER_FRAME),callback:key._onKeyDown_con!=null,ready:"armorInputReady" in key&&key.armorInputReady===true,left:key.isDown(side==2?37:65),right:key.isDown(side==2?39:68)};
     });
