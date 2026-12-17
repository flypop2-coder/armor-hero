package
{
   [Embed(source="/_assets/assets.swf", symbol="symbol6341")]
   public dynamic class EM_sk_step_p extends ArmorMeleeClip
   {
      
      public function EM_sk_step_p()
      {
         super({
            "name":"踏步直拳",
            "frames":10,
            "hit":4,
            "damage":75,
            "reach":150,
            "step":112,
            "advanceStep":112,
            "combo":1,
            "heavy":false,
            "pulse":false,
            "martial":true,
            "activeFrames":2,
            "chain":8,
            "recovery":9,
            "hitStop":3,
            "frameKeys":[[0,1],[1,1],[2,2],[3,3],[4,4],[5,5],[6,6],[7,7],[8,8],[9,10]],
            "driveFrames":{
               "2":0.24,
               "3":0.32,
               "4":0.28,
               "5":0.16
            },
            "drivePixels":{
               "2":27,
               "3":36,
               "4":31,
               "5":18
            },
            "motionRevision":"0.96.0"
         });
      }
   }
}

