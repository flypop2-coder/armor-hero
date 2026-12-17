  // Mobile controls live in the same canvas as the game, including on Douyin.
  public static var mobilePadding:Number=0;
  private var mobileLayer:Sprite=new Sprite();
  private var mobileButtons:Array=[];
  private var mobileWidth:Number=0;
  private var mobileHeight:Number=0;
  private var mobileSafe:Array=[0,0,0,0];
  private var mobileActor:String="";
  private var mobileKeys:Object={};
  private function installMobile():void {
   addChild(mobileLayer);mobileLayer.mouseEnabled=false;mobileLayer.mouseChildren=false;
   stage.scaleMode=StageScaleMode.NO_SCALE;stage.align=StageAlign.TOP_LEFT;
   if(PageControl.instance.mask)PageControl.instance.mask.visible=false;
   PageControl.instance.mask=null;
   if(ExternalInterface.available){
    ExternalInterface.addCallback("armorMobileViewport",mobileViewport);
    ExternalInterface.addCallback("armorMobileInput",mobileInput);
    ExternalInterface.addCallback("armorMobileRelease",mobileRelease);
    ExternalInterface.addCallback("armorMobileState",mobileState);
   }
  }
  private function mobileViewport(w:Number,h:Number,l:Number=0,t:Number=0,r:Number=0,b:Number=0):Object {
   mobileRelease();mobileWidth=Math.max(320,w);mobileHeight=Math.max(200,h);mobileSafe=[l,t,r,b];
   var fit:Number=Math.min(mobileHeight/460,mobileWidth/660);
   scaleX=scaleY=fit;x=(mobileWidth-660*fit)/2;y=(mobileHeight-460*fit)/2;
   mobilePadding=x/fit;mobileActor="";mobileRefresh();
   if(GameMain.sceneView_mc)ArmorBackdrop.refresh(GameMain.sceneView_mc);
   return mobileState();
  }
  private function mobileButton(key:int,text:String,xx:Number,yy:Number,w:Number,h:Number,skill:int=-1):void {
   var s:Sprite=new Sprite();s.x=xx;s.y=yy;mobileLayer.addChild(s);
   var tf:TextField=label(s,text,2,8,w-4,h-10,skill>=0?11:17,0xEAF3F9);
   tf.defaultTextFormat=new TextFormat("Arial",skill>=0?11:17,0xEAF3F9,true,null,null,null,null,"center");tf.text=text;tf.mouseEnabled=false;
   mobileButtons.push({key:key,mc:s,label:tf,text:text,w:w,h:h,slot:skill,paint:""});
  }
  private function mobileRefresh():void {
   // The bottom-right Flashwing image is the external more-games button.
   if(PageCfg.currentPage is MainMenuPage){
    var menu:MainMenuPage=PageCfg.currentPage as MainMenuPage;
    if(menu.logoMc){menu.logoMc.visible=false;menu.logoMc.mouseEnabled=false;menu.logoMc.mouseChildren=false;}
    if(menu.moreGamesBtn){menu.moreGamesBtn.visible=false;menu.moreGamesBtn.mouseEnabled=false;menu.moreGamesBtn.mouseChildren=false;}
   }
   if(mobileWidth<=0)return;
   var r:* =GameMain.role1;var actor:String=r&&r.stage?r.roleName:"";
   var playing:Boolean=hud.visible&&actor!="";
   mobileLayer.visible=playing&&!(testPanel&&testPanel.opened)&&!PageCfg.paused;
   if(playing){for each(var bar:Sprite in skillBars)bar.visible=false;for each(var hint:TextField in nativeHints)hint.visible=false;PageCfg.gameMenuMc.visible=false;}
   if(mobileActor!=actor){
    mobileActor=actor;mobileButtons=[];while(mobileLayer.numChildren)mobileLayer.removeChildAt(0);
    // Keep a physical thumb margin even when the stage is scaled down.
    // Portrait layouts retain room between the direction and action groups.
    var inset:Number=mobileWidth>mobileHeight?Math.max(28,Math.min(44,mobileWidth*.045)):22;
    var left:Number=-mobilePadding+(mobileSafe[0]+inset)/scaleX;
    var right:Number=660+mobilePadding-mobileSafe[2]/scaleX-14;
    var bottom:Number=(mobileHeight-y-mobileSafe[3])/scaleY-12;
    mobileButton(65,"◀",left,bottom-58,58,58);
    mobileButton(68,"▶",left+120,bottom-58,58,58);
    mobileButton(87,"跳",left+60,bottom-118,58,58);
    mobileButton(83,"蹲",left+60,bottom-58,58,58);
    mobileButton(74,"拳",right-190,bottom-58,60,58);
    mobileButton(75,actor=="EM"?"电球":"腿",right-126,bottom-58,60,58);
    mobileButton(76,actor=="EM"?"盾":"闪避",right-62,bottom-58,60,58);
    var index:int=ids.indexOf(actor);var count:int=index<2?3:index==5?6:skillCount(index);
    var codes:Array=[85,73,79,81,82,72];
    if(index>=0)for(var i:int=0;i<count;i++)mobileButton(codes[i],skills[index][i],right-190+(i%3)*64,bottom-180+int(i/3)*59,60,55,i);
    var top:Number=Math.max(75,mobileSafe[1]/scaleY+48);
    mobileButton(-2,"退出",right-190,top,60,40);
    mobileButton(27,"暂停",right-126,top,60,40);
    mobileButton(-1,"测试",right-62,top,60,40);
   }
   if(!mobileLayer.visible)return;
   var rec:Object=records[r];
   for each(var item:Object in mobileButtons){
    var cooldown:int=rec&&item.slot>=0?Math.ceil(rec.cool[item.slot]/32):0;
    var pressed:Boolean=mobileKeys[item.key]===true;
    var text:String=item.text+(cooldown>0?"\n"+cooldown+"秒":"");
    if(item.key==82&&actor=="EM"&&giantActive(r))text="恢复体型";
    var paint:String=text+":"+pressed;if(item.paint==paint)continue;item.paint=paint;item.label.text=text;
    var g:Graphics=item.mc.graphics;g.clear();g.lineStyle(2,pressed?0xFFE3A4:item.slot>=0?0xBD9857:0x89B6CC,.9);
    g.beginFill(pressed?0x7D5424:0x101F2D,pressed?0.94:0.76);g.drawRoundRect(0,0,item.w,item.h,12);g.endFill();
   }
   if(mobileLayer.parent&&getChildIndex(mobileLayer)!=numChildren-1)setChildIndex(mobileLayer,numChildren-1);
  }
  private function mobileInput(code:int,down:Boolean):Boolean {
   if(code==-2){if(down&&hud.visible){mobileRelease();backToMenu();}return true;}
   if(code==-1){if(down){mobileRelease();trainingOpen(true);}return true;}
   if([65,68,87,83,74,75,76,85,73,79,81,82,72,27].indexOf(code)<0)return false;
   if(down&&(!hud.visible||PageCfg.paused&&code!=27||testPanel.opened))return false;
   if(down&&mobileKeys[code])return true;
   if(down)mobileKeys[code]=true;else delete mobileKeys[code];
   stage.dispatchEvent(new KeyboardEvent(down?KeyboardEvent.KEY_DOWN:KeyboardEvent.KEY_UP,false,false,0,code));return true;
  }
  private function mobileRelease():void {for(var key:String in mobileKeys)stage.dispatchEvent(new KeyboardEvent(KeyboardEvent.KEY_UP,false,false,0,int(key)));mobileKeys={};}
  private function mobileState():Object {
   var controls:Array=[];
   if(mobileLayer.visible)for each(var item:Object in mobileButtons){var b:Rectangle=item.mc.getBounds(stage);controls.push({key:item.key,label:item.label.text,x:b.x,y:b.y,width:b.width,height:b.height,pressed:mobileKeys[item.key]===true});}
   return {version:"mobile-0.1.8",width:mobileWidth,height:mobileHeight,padding:mobilePadding,sceneWidth:660+2*mobilePadding,scale:scaleX,playing:hud.visible,paused:PageCfg.paused,controls:controls};
  }
