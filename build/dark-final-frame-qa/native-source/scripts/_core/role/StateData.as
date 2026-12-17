package _core.role
{
   public class StateData
   {
      
      public static const STATIC:String = "static";
      
      public static const STAND:String = "stand";
      
      public static const SQUAT:String = "squat";
      
      public static const MOVE:String = "move";
      
      public static const MOVE_END:String = "move_end";
      
      public static const WALK_F:String = "walk_f";
      
      public static const WALK_B:String = "walk_b";
      
      public static const DASH_F:String = "dash_f";
      
      public static const DASH_B:String = "dash_b";
      
      public static const ATTACK:String = "attack";
      
      §§push(§§findproperty(HURT));
      §§push("hurt");
      if(!(0x78 ^ 0x2A))
      {
         switch(84)
         {
         }
         0x4D & 0x6D;
         switch(93)
         {
         }
      }
      
      public static const HURT:String = §§pop();
      
      public static const JUMP:String = "jump";
      
      public static const JUMPATTACK:String = "jumpAttack";
      
      public static const LAND:String = "land";
      
      public static const DEFEND:String = "defend";
      
      public static const DODGE:String = "dodge";
      
      public static const STARTUP:String = "startup";
      
      public static const LIE:String = "lie";
      
      public static var stateFlow:Object = {};
      
      public static var actionToState:Object = {};
      
      §§push(§§findproperty(isAction));
      §§push("stand");
      §§push(true);
      §§push("squat");
      §§push(true);
      §§push("walk_f");
      §§push(true);
      §§push("walk_b");
      §§push(true);
      §§push("dash_f");
      §§push(true);
      if(!(54 + 43))
      {
         throw -65 << 0;
      }
      
      public static var isAction:Object = null;
      
      if(!(-60 ^ 0x26))
      {
         throw 37 - 112;
      }
      stateFlow[STATIC] = [STAND,SQUAT,WALK_F,WALK_B,DASH_F,DASH_B,ATTACK,HURT,JUMP,LAND,DEFEND,DODGE,STARTUP];
      stateFlow[STAND] = [STAND,SQUAT,WALK_F,WALK_B,DASH_F,DASH_B,ATTACK,HURT,JUMP,LAND,DEFEND,DODGE,STARTUP];
      §§push(stateFlow);
      §§push(SQUAT);
      §§push(STAND);
      §§push(WALK_F);
      §§push(WALK_B);
      §§push(DASH_F);
      §§push(DASH_B);
      §§push(ATTACK);
      §§push(HURT);
      if(!(99 << 1))
      {
         if((-10 & 6) >= true)
         {
         }
         switch(-123)
         {
         }
         switch(-29)
         {
         }
      }
      §§pop()[§§pop()] = null;
      stateFlow[MOVE] = [STAND,SQUAT,WALK_F,WALK_B,DASH_F,DASH_B,ATTACK,HURT,JUMP,LAND,DEFEND,DODGE,STARTUP,MOVE_END];
      stateFlow[MOVE_END] = [STAND,HURT];
      stateFlow[WALK_F] = [STAND,SQUAT,WALK_B,DASH_F,DASH_B,ATTACK,HURT,JUMP,LAND,DEFEND,DODGE,STARTUP];
      stateFlow[WALK_B] = [STAND,SQUAT,WALK_F,DASH_F,DASH_B,ATTACK,HURT,JUMP,LAND,DEFEND,DODGE,STARTUP];
      stateFlow[DASH_F] = [STAND,SQUAT,DASH_B,ATTACK,HURT,JUMP,DEFEND,DODGE];
      stateFlow[DASH_B] = [LAND,HURT];
      stateFlow[ATTACK] = [STAND,HURT,LAND];
      stateFlow[HURT] = [STAND,LAND,STARTUP,HURT,LIE];
      stateFlow[JUMP] = [LAND,JUMPATTACK,HURT];
      stateFlow[JUMPATTACK] = [LAND,HURT];
      stateFlow[LAND] = [STAND,HURT];
      stateFlow[DEFEND] = [STAND,SQUAT,HURT];
      stateFlow[DODGE] = [STAND,HURT];
      stateFlow[STARTUP] = [STAND];
      stateFlow[LIE] = [STARTUP,HURT];
      actionToState["stand"] = STAND;
      actionToState["squat"] = SQUAT;
      actionToState["walk_f"] = WALK_F;
      actionToState["walk_b"] = WALK_B;
      actionToState["dash_f"] = DASH_F;
      actionToState["dash_b"] = DASH_B;
      actionToState["jump"] = JUMP;
      actionToState["jump_f"] = JUMP;
      actionToState["jump_far"] = JUMP;
      actionToState["jump_b"] = JUMP;
      actionToState["land"] = LAND;
      actionToState["land2"] = LAND;
      actionToState["land3"] = LAND;
      actionToState["hold_u"] = DEFEND;
      actionToState["hold_d"] = DEFEND;
      actionToState["roll_f"] = DODGE;
      §§push(actionToState);
      §§push("roll_b");
      if(!StateData)
      {
         switch(120)
         {
         }
         switch(4)
         {
         }
      }
      §§pop()[§§pop()] = DODGE;
      actionToState["down1"] = LIE;
      actionToState["hurt_a1"] = HURT;
      actionToState["hurt_b1"] = HURT;
      actionToState["sk_jump_p"] = JUMPATTACK;
      actionToState["sk_jump_k"] = JUMPATTACK;
      
      public function StateData()
      {
         super();
      }
      
      public static function checkStateTo(param1:String, param2:String) : Boolean
      {
         §§push(stateFlow);
         §§push(param1);
         if(!(-57 ^ -56))
         {
            if(-28 + 22 >= 71 - -100)
            {
            }
         }
         §§push(§§pop()[§§pop()].indexOf(param2));
         §§push(-1);
         if(false)
         {
            switch(73)
            {
            }
            switch(-14)
            {
            }
         }
         if(§§pop() != §§pop())
         {
            return true;
         }
         return false;
      }
      
      public static function getStateByAct(param1:String) : *
      {
         §§push(StateData);
         if(!StateData)
         {
            if(28 + -30)
            {
            }
         }
         var _loc2_:* = undefined;
         if(!typeof (-47 + -92))
         {
            if(-91 >> 3 === true)
            {
            }
            switch(-7)
            {
            }
            -89 << 3;
         }
         if(actionToState[param1])
         {
            _loc2_ = actionToState[param1];
         }
         else
         {
            _loc2_ = ATTACK;
            if(!true)
            {
               switch(117)
               {
               }
            }
         }
         return _loc2_;
      }
   }
}

if(!typeof (54 << 2))
{
   if(-122 - 121)
   {
   }
}
§§push(§§findproperty(StateData));
§§push(Object);
if(!typeof (-99 ^ 0x54))
{
   if(46 << 2)
   {
   }
}
§§push(§§newclass(StateData,§§pop()));
if(!(-102 + 99))
{
   switch(44)
   {
   }
   if(~0x1C == -96 >> 3)
   {
   }
   switch(-109)
   {
   }
}
if(!(Boolean(94 + 126)))
{
   if(-7 & 0x32)
   {
   }
   switch(-62)
   {
   }
   switch(-4)
   {
   }
}

