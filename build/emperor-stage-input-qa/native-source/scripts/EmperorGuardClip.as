package
{
   import flash.filters.GlowFilter;
   
   public dynamic class EmperorGuardClip extends ArmorActionClip
   {
      
      public var blocks:int = 0;
      
      private var flash:int = 0;
      
      private var sustained:Boolean = false;
      
      public function EmperorGuardClip()
      {
         super();
         this.inf_mc = {
            "mcName":"aurora_guard",
            "f_cancel":24
         };
         this.bodyInf_mc = {
            "hitable":true,
            "hardBody":true,
            "nohurt":false,
            "canPass":false
         };
      }
      
      public function prepare(held:Boolean) : void
      {
         if(currentFrame >= 11 && currentFrame <= 14 && held)
         {
            gotoAndStop(11);
            sustained = true;
         }
         else if(sustained && !held && currentFrame <= 14)
         {
            gotoAndStop(15);
            sustained = false;
         }
      }
      
      public function get active() : Boolean
      {
         return Boolean(this.roleCon) && !this.roleCon.isDie && this.roleCon.act_mc === this && currentFrame >= 1 && currentFrame <= 21;
      }
      
      public function block(direction:int) : Boolean
      {
         var r:* = this.roleCon;
         if(!r || r.isDie || r.inAir || !active || direction != -r.dir)
         {
            return false;
         }
         if(flash == 0)
         {
            ArmorAudio.guard(r);
         }
         ++blocks;
         flash = 6;
         filters = [new GlowFilter(16770458,0.9,5,5,2)];
         return true;
      }
      
      public function step() : void
      {
         if(flash > 0 && --flash == 0)
         {
            filters = [];
         }
      }
      
      public function snapshot() : Object
      {
         return {
            "name":"极光盾",
            "active":active,
            "held":this.roleCon && Main.mainMc.emperorGuardHeld(this.roleCon),
            "sustained":sustained,
            "remaining":(active ? 22 - currentFrame : 0),
            "blocks":blocks,
            "flash":flash,
            "stationary":true
         };
      }
   }
}

