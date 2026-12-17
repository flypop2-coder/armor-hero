package _core.role
{
   public class LifeControl
   {
      
      public var onDie:Function;
      
      public var stateBar:*;
      
      protected var _lifeMax:Number;
      
      protected var roleCon:RoleControl;
      
      protected var _life:Number;
      
      public function LifeControl(param1:RoleControl)
      {
         §§push(this);
         if(!(-68 << 1))
         {
            switch(119)
            {
            }
            ~-28;
         }
         super();
         if(!(-48 ^ 0x0D))
         {
            switch(-42)
            {
            }
            switch(120)
            {
            }
         }
         §§push(§§findproperty(roleCon));
         if(!(0x21 | -119))
         {
            if((-56 & 0x5A) >= (0x19 ^ 0x50))
            {
            }
            return -110 + 32;
         }
         §§push(param1);
         if(!(-86 - 9))
         {
            switch(64)
            {
            }
            if((0x7D | 0x54) < ~0x5B)
            {
            }
         }
         §§pop().roleCon = §§pop();
      }
      
      public function get lifeMax() : Number
      {
         return _lifeMax;
      }
      
      public function set lifeMax(param1:Number) : void
      {
         if(!typeof ~-57)
         {
            return 60 - 125;
         }
         _lifeMax = param1;
         if(!typeof this)
         {
            switch(48)
            {
            }
         }
         §§push(stateBar);
         if(!typeof true)
         {
            switch(23)
            {
            }
            if(~-67 <= -115 << 0)
            {
            }
         }
         §§pop().maxHp = _lifeMax;
      }
      
      public function get life() : Number
      {
         return _life;
      }
      
      public function setLife(param1:Number) : void
      {
         if(_life == 0)
         {
            if(!~-97)
            {
               24 >> 2;
            }
            return;
         }
         §§push(§§findproperty(_life));
         §§push(_life);
         §§push(§§findproperty(int));
         if(!this)
         {
            if(!(-44 - 21))
            {
            }
            true;
         }
         §§pop()._life = §§pop() + §§pop().int(param1);
         if(stateBar)
         {
            stateBar.initState(_life,_lifeMax,roleCon.showName);
         }
         §§push(_life);
         §§push(0);
         if(false)
         {
            if(-110 << 2 == (-30 | 0x3F))
            {
            }
            if(true >= true)
            {
            }
            if(-42 + 32 > (-60 & 0x0D))
            {
            }
         }
         if(§§pop() <= §§pop())
         {
            _life = 0;
            onDie();
         }
         else if(_life > _lifeMax)
         {
            _life = _lifeMax;
         }
      }
      
      public function set life(param1:Number) : void
      {
         _life = param1;
         §§push(_life);
         §§push(0);
         if(!(Boolean(52 >> 0)))
         {
            switch(123)
            {
            }
         }
         if(§§pop() < §§pop())
         {
            _life = 0;
            if(!(Boolean(-34 ^ 0x35)))
            {
               if((0x48 ^ 0x35) !== ~0x31)
               {
               }
            }
         }
         else if(_life > _lifeMax)
         {
            if(!typeof (101 + -53))
            {
               throw 0 + 88;
            }
            _life = _lifeMax;
         }
         stateBar.hp = _life;
      }
   }
}

if(!~0x18)
{
   ~-104;
   switch(-99)
   {
   }
   if(75 << 3 === (0x2C & 0x58))
   {
   }
}
§§push(§§findproperty(LifeControl));
if(!(Boolean(47 << 0)))
{
   switch(-107)
   {
   }
}
§§push(§§newclass(LifeControl,Object));
if(!this)
{
   switch(-121)
   {
   }
   if(20 >> 0 !== 70 >> 0)
   {
   }
}
if(!(-62 ^ -27))
{
   switch(99)
   {
   }
   switch(-39)
   {
   }
}

