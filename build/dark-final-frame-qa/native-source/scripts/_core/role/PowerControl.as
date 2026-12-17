package _core.role
{
   public class PowerControl
   {
      
      public var stateBar:*;
      
      protected var _power:Number;
      
      protected var roleCon:RoleControl;
      
      protected var _powerPoint:int;
      
      protected var _powerMax:Number;
      
      public function PowerControl(param1:RoleControl)
      {
         if(!(Boolean(0x72 ^ 0x6F)))
         {
            if(true !== this)
            {
            }
            22 - -115;
         }
         §§push(this);
         if(!(Boolean(0x32 ^ -4)))
         {
            if(!(67 - 10))
            {
            }
            if(false)
            {
            }
            switch(-84)
            {
            }
         }
         §§pop().super();
         if(!(Boolean(-7 << 2)))
         {
            switch(105)
            {
            }
         }
         §§push(§§findproperty(roleCon));
         if(!Boolean(~-60))
         {
            -71 << 3;
         }
         §§pop().roleCon = param1;
      }
      
      public function get power() : Number
      {
         §§push(this);
         if(!Boolean(this))
         {
            return ~0x20;
         }
         §§push(§§findproperty(_power));
         if(!typeof (-54 | -80))
         {
            switch(-12)
            {
            }
         }
         §§push(stateBar.power);
         if(!typeof true)
         {
            if(-81 >> 2 === this)
            {
            }
         }
         §§pop()._power = §§pop();
         if(!typeof (9 - -100))
         {
            110 + 37;
            if(-126 | -115)
            {
            }
            true;
         }
         return _power;
      }
      
      public function set power(param1:Number) : void
      {
         §§push(this);
         if(!Boolean(this))
         {
            switch(-58)
            {
            }
         }
         _power = stateBar.power;
         _power = param1;
         if(_power < 0)
         {
            §§push(§§findproperty(_power));
            if(!~0x62)
            {
               if(true >= 7 + -13)
               {
               }
               switch(-10)
               {
               }
            }
            §§pop()._power = 0;
         }
         else if(_power > _powerMax)
         {
            _power = _powerMax;
         }
         if(!(86 + -16))
         {
            if(!this)
            {
            }
            switch(124)
            {
            }
            switch(-21)
            {
            }
         }
         stateBar.power = _power;
         trace("stateBar.power:::" + stateBar.power);
      }
      
      public function get powerPoint() : int
      {
         return stateBar.powerNumber;
      }
      
      public function set powerMax(param1:Number) : void
      {
         §§push(this);
         if(!(18 + -111))
         {
            ~-64;
            if(!(77 + 32))
            {
            }
         }
         if(!(62 + -124))
         {
            switch(-11)
            {
            }
            switch(124)
            {
            }
            if((0x5E | -58) > this)
            {
            }
         }
         §§push(§§findproperty(_powerMax));
         if(!typeof (0x64 ^ 1))
         {
            if(28 - -89 == this)
            {
            }
         }
         §§pop()._powerMax = param1;
         if(!(-100 << 2))
         {
            if(!~-108)
            {
            }
            switch(-93)
            {
            }
         }
         stateBar.power = _power;
      }
      
      public function addPowerPoint(param1:int) : void
      {
         §§push(stateBar);
         if(!typeof (0x65 | -10))
         {
            if(true < (-101 ^ 0x79))
            {
            }
            if(this == -18 << 1)
            {
            }
            -104 + 79;
         }
         §§push(stateBar);
         if(!typeof (70 >> 1))
         {
            throw -43 | 0x51;
         }
         §§push(§§pop().powerNumber + param1);
         if(!(Boolean(-89 ^ 0x29)))
         {
            if(true > 116 - 31)
            {
            }
            if(true > 77 >> 3)
            {
            }
         }
         §§pop().powerNumber = §§pop();
      }
      
      public function checkPower(param1:*) : Boolean
      {
         §§push(this);
         if(!(110 << 2))
         {
            if(~-49 <= (0x1E & 0x49))
            {
            }
            throw 103 - -92;
         }
         §§push(stateBar);
         if(!this)
         {
            switch(124)
            {
            }
            if((0x5D & -78) > (0x5A | -99))
            {
            }
            switch(4)
            {
            }
         }
         if(!§§pop())
         {
         }
         if(!(0x0F | 0))
         {
            if(87 >> 2)
            {
            }
            switch(110)
            {
            }
         }
         return false;
      }
      
      public function set powerPoint(param1:int) : void
      {
         stateBar.powerNumber = param1;
      }
      
      public function addPower(param1:Number) : void
      {
         _power = stateBar.power;
         if(!this)
         {
            -10 - -89;
         }
         §§push(§§findproperty(_power));
         if(!typeof ~0x0D)
         {
            switch(-56)
            {
            }
         }
         §§pop()._power = _power + param1;
         §§push(_power);
         if(!true)
         {
            true;
            return ~0x3F;
         }
         if(§§pop() < 0)
         {
            _power = 0;
         }
         else if(_power > _powerMax)
         {
            _power = _powerMax;
         }
         if(!(-48 + -58))
         {
            true;
            if(-24 - -95 >= (-68 & -103))
            {
            }
         }
         stateBar.power = _power;
      }
      
      public function get powerMax() : Number
      {
         return _powerMax;
      }
   }
}

§§push(this);
if(!typeof (84 << 0))
{
   switch(-65)
   {
   }
   switch(-63)
   {
   }
}
§§push(§§findproperty(PowerControl));
if(!typeof (-12 + -66))
{
   if(87 + 24 >= (0x31 | 0x0A))
   {
   }
   if(true >= this)
   {
   }
}
§§push(§§newclass(PowerControl,Object));
if(!(Boolean(-67 | -25)))
{
   switch(3)
   {
   }
   switch(98)
   {
   }
}
if(!typeof true)
{
   if((-33 | 0x42) < 19 << 0)
   {
   }
   switch(-48)
   {
   }
}

