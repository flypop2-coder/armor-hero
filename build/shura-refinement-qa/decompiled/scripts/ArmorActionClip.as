package
{
   import flash.display.MovieClip;
   
   public dynamic class ArmorActionClip extends MovieClip
   {
      
      private var sequenceDriven:Boolean = false;
      
      public function ArmorActionClip()
      {
         super();
         this.body_mc = new MovieClip();
         this.body_mc.graphics.beginFill(0);
         this.body_mc.graphics.drawRect(-22,-112,44,112);
         this.body_mc.graphics.endFill();
         this.body_mc.visible = false;
         addChild(this.body_mc);
         this.bodyInf_mc = {
            "hitable":true,
            "hardBody":false,
            "nohurt":false,
            "canPass":false
         };
         this.isPlay = true;
         this.inf_mc = {
            "mcName":"canon",
            "f_cancel":999
         };
         addFrameScript(totalFrames - 1,completeAction);
      }
      
      public function configureDefense(emperor:Boolean, slot:int) : void
      {
         this.bodyInf_mc.hitable = true;
         this.bodyInf_mc.hardBody = true;
      }
      
      public function driveSequence(frame:int) : void
      {
         sequenceDriven = true;
         gotoAndStop(Math.min(totalFrames,Math.max(1,frame)));
      }
      
      public function finishSequence() : void
      {
         sequenceDriven = false;
         completeAction();
      }
      
      private function completeAction() : void
      {
         if(!sequenceDriven && this.roleCon)
         {
            this.roleCon.actionSwitch({
               "end":"stand",
               "link":"",
               "isStop":false,
               "src":this
            });
         }
      }
   }
}

