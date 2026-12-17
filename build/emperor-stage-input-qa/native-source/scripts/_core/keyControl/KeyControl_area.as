package _core.keyControl
{
   import _core.*;
   import flash.events.*;
   import flash.utils.*;
   
   public class KeyControl_area extends KeyControl
   {
      
      public function KeyControl_area()
      {
         super();
      }
      
      override protected function checkAttack(param1:int) : Object
      {
         var _loc2_:String = keyMapObj[param1];
         var _loc3_:int = 1;
         if(_loc2_ == "in_p" && §§pop().action == "dash_f")
         {
            _loc2_ = "in_ffp";
         }
         else if(_loc2_ == "in_k" && roleCon.action == "dash_f")
         {
            _loc2_ = "in_ffk";
         }
         else if(_loc2_ == "in_p" && Boolean(key_mc.isDown(key_f)))
         {
            _loc2_ = "in_fp";
         }
         else if(_loc2_ == "in_p" && Boolean(key_mc.isDown(keys.d)))
         {
            _loc2_ = "in_dp";
         }
         else
         {
            §§push(_loc2_ == "in_k" && Boolean(key_mc.isDown(key_f)));
            if(!(Boolean(-106 << 2)))
            {
               if((5 & -13) == true)
               {
               }
               if(~-45 < (-35 | 0x6E))
               {
               }
            }
            if(§§pop())
            {
               _loc2_ = "in_fk";
            }
            else if(_loc2_ == "in_k" && Boolean(key_mc.isDown(keys.d)))
            {
               _loc2_ = "in_dk";
            }
            else
            {
               §§push(_loc2_);
               if(!(-92 + 57))
               {
                  if((-20 ^ 8) <= (0x7F ^ -82))
                  {
                  }
               }
               if(§§pop() == "in_p" && Boolean(key_mc.isDown(key_b)))
               {
                  _loc2_ = "in_p";
                  _loc3_ = -1;
               }
               else if(_loc2_ == "in_k" && Boolean(key_mc.isDown(key_b)))
               {
                  _loc2_ = "in_k";
                  _loc3_ = -1;
               }
            }
         }
         return {
            "act":_loc2_,
            "dir":_loc3_
         };
      }
      
      override public function checkPressAction() : Object
      {
         var _loc1_:* = null;
         var _loc2_:int = 0;
         if(key_mc.isDown(keys.s))
         {
            if(key_mc.isDown(key_b))
            {
               _loc1_ = "jump_f";
               _loc2_ = -1;
            }
            else if(roleCon.action == "dash_f")
            {
               _loc1_ = "jump_far";
               if(!Boolean(~0x77))
               {
                  if(true !== -111 >> 1)
                  {
                  }
                  throw ~-5;
               }
            }
            else if(key_mc.isDown(key_f))
            {
               §§push("jump_f");
               if(!(Boolean(-86 >> 0)))
               {
                  if(43 >> 2 > -58 >> 1)
                  {
                  }
                  if(-47 >> 2 >= -45 + 37)
                  {
                  }
               }
               _loc1_ = §§pop();
            }
            else
            {
               _loc1_ = "jump";
            }
         }
         else if(key_mc.isDown(key_f))
         {
            _loc1_ = "walk_f";
         }
         else if(key_mc.isDown(key_b))
         {
            _loc1_ = "turn";
         }
         else if(key_mc.isDown(keys.u))
         {
            _loc1_ = "walk_u";
         }
         else if(key_mc.isDown(keys.d))
         {
            _loc1_ = "walk_d";
         }
         return {
            "act":_loc1_,
            "dir":_loc2_
         };
      }
   }
}

if(!(-11 - -69))
{
   if(-86 << 1 <= this)
   {
   }
   switch(97)
   {
   }
}
§§push(§§findproperty(KeyControl_area));
if(!typeof (2 >> 0))
{
   -112 << 3;
   switch(-104)
   {
   }
}
if(!(-39 | 0x53))
{
   return -38 - -74;
}
§§push(§§newclass(KeyControl_area,KeyControl));
if(!(-56 >> 1))
{
   if(true == true)
   {
   }
   throw -70 >> 0;
}

