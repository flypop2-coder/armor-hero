package _core.role
{
   import utils.Tooltip;
   
   public class MoveControl_area extends MoveControl_core
   {
      
      public function MoveControl_area()
      {
         super();
      }
      
      override public function move_Y1() : *
      {
         §§push(§§findproperty(doMoveX));
         §§push(Vx);
         §§push(moveDir);
         if(!typeof (0x7C | -112))
         {
            switch(22)
            {
            }
         }
         §§pop().doMoveX(§§pop() * §§pop());
         if(roleCon.py + Vy >= GameMain.landY)
         {
            move_Y1_end();
         }
         else
         {
            doMoveY(Vy);
            Vy += Vg;
         }
      }
      
      override protected function doMoveY(param1:*) : *
      {
         §§push(roleCon);
         if(false)
         {
            117 >> 3;
            switch(-99)
            {
            }
            if((0x56 ^ 0x73) < -105 >> 2)
            {
            }
         }
         if(Boolean(§§pop().act_mc.pos_mc) && Boolean(roleCon.act_mc.pos_mc.stage))
         {
            roleCon.py += param1;
            §§push(roleCon.act_mc);
            §§push(roleCon.act_mc.y);
            if(false)
            {
               if(8 + -98 < 36 + -128)
               {
               }
            }
            §§pop().y = §§pop() + param1;
         }
         else
         {
            §§push(roleCon);
            §§push(roleCon);
            if(!(95 - -112))
            {
               if(79 << 3 !== (-46 ^ -31))
               {
               }
               if(-59 >> 2 >= -70 << 0)
               {
               }
               switch(99)
               {
               }
            }
            §§pop().py = §§pop().py + param1;
            roleCon.act_mc.y = roleCon.py + roleCon.pz;
         }
      }
      
      protected function doMoveZ(param1:*) : *
      {
         if(Boolean(roleCon.act_mc.pos_mc) && Boolean(roleCon.act_mc.pos_mc.stage))
         {
            if(!(Boolean(-93 ^ -116)))
            {
               if(12 - 113 >= (0x64 & -83))
               {
               }
            }
            §§push(roleCon);
            §§push(roleCon);
            if(!(0x1A | -63))
            {
               switch(18)
               {
               }
               switch(-120)
               {
               }
               if((0x74 ^ 0x75) !== (-10 & 0x75))
               {
               }
            }
            §§pop().pz = §§pop().pz + param1;
            if(!(Boolean(0x29 & -52)))
            {
               switch(-45)
               {
               }
               if(!(-39 >> 1))
               {
               }
            }
            roleCon.act_mc.y += param1;
         }
         else
         {
            roleCon.pz += param1;
            §§push(roleCon.act_mc);
            §§push(roleCon.pz + roleCon.landY);
            if(!(62 << 3))
            {
               switch(-101)
               {
               }
               switch(-20)
               {
               }
            }
            §§pop().y = §§pop();
         }
         GameMain.isUpdataDepth = true;
         roleCon.mc.pz = roleCon.pz + roleCon.landY;
         roleCon.pos_mc.x = roleCon.act_mc.x;
         if(!typeof ~0x27)
         {
            switch(-80)
            {
            }
         }
         roleCon.pos_mc.y = roleCon.pz + roleCon.landY;
      }
      
      override public function process() : void
      {
         if(Boolean(onProcess))
         {
            onProcess();
            return;
         }
         if(!roleCon.keyCon)
         {
            return;
         }
         var _loc1_:Number = 0;
         var _loc2_:Number = Number(roleCon.roleData.moveData.walk_u);
         if(roleCon.action == "walk_f")
         {
            if(roleCon.keyCon.checkPress("u"))
            {
               doMoveZ(-_loc2_);
            }
            else if(roleCon.keyCon.checkPress("d"))
            {
               doMoveZ(_loc2_);
            }
         }
         else if(roleCon.action == "dash_f")
         {
            if(roleCon.keyCon.checkPress("u"))
            {
               §§push(§§findproperty(doMoveZ));
               if(!typeof (28 >> 1))
               {
                  switch(25)
                  {
                  }
                  if(-47 - -51 <= ~-59)
                  {
                  }
                  switch(66)
                  {
                  }
               }
               §§pop().doMoveZ(-_loc2_);
            }
            else
            {
               §§push(roleCon);
               if(!(7 + -8))
               {
                  switch(0)
                  {
                  }
                  -89 ^ 0x27;
                  switch(-79)
                  {
                  }
               }
               if(§§pop().keyCon.checkPress("d"))
               {
                  doMoveZ(_loc2_);
               }
            }
         }
         else if(roleCon.action == "walk_u")
         {
            doMoveZ(-_loc2_);
         }
         else if(roleCon.action == "walk_d")
         {
            §§push(§§findproperty(doMoveZ));
            if(false)
            {
               switch(99)
               {
               }
               if(!(0x3F | -87))
               {
               }
            }
            §§pop().doMoveZ(_loc2_);
            if(!typeof (-123 << 1))
            {
               if(76 >> 2 >= -65 - 45)
               {
               }
               if(0x30 & 0x7C)
               {
               }
               ~0x64;
            }
         }
      }
   }
}

§§push(§§findproperty(MoveControl_area));
§§push(MoveControl_core);
if(!(114 >> 3))
{
   -102 + -50;
}
§§push(§§newclass(MoveControl_area,MoveControl_core));
if(!Boolean(~-43))
{
   -80 - -46;
   switch(-45)
   {
   }
   throw 111 + 4;
}

