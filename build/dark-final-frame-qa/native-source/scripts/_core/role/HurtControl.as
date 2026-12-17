package _core.role
{
   import _core._hitCheck.*;
   import _core.effLoader.*;
   import _fw.util.*;
   import colorChange.ColorChanger;
   import flash.display.*;
   import flash.events.*;
   import flash.utils.*;
   
   public class HurtControl
   {
      
      private var hurtObj:Object;
      
      private var effTimeLast:Number = 0;
      
      private var roleCon:RoleControl;
      
      public function HurtControl()
      {
         super();
      }
      
      private function showHitFire(param1:String = "") : *
      {
         §§push(this);
         if(!typeof true)
         {
            if(!(-118 | -48))
            {
            }
            if(true == 83 << 0)
            {
            }
            if((8 | 0x2A) > this)
            {
            }
         }
         var _loc7_:* = undefined;
         var _loc8_:* = undefined;
         var _loc9_:* = undefined;
         var _loc10_:* = undefined;
         var _loc11_:Number = NaN;
         var _loc12_:* = undefined;
         var _loc2_:* = roleCon.act_mc.body_mc;
         §§push(Pos);
         if(!(103 >> 1))
         {
            if(47 + -82 === ~-34)
            {
            }
         }
         var _loc3_:* = §§pop().LtoL(_loc2_,ClassLink["GameMain"].eff_ld);
         var _loc4_:* = Pos.LtoL(hurtObj.area,ClassLink["GameMain"].eff_ld);
         if(_loc4_.y > roleCon.act_mc.y - 20)
         {
            _loc4_.y = roleCon.act_mc.y - 20;
         }
         if(param1 == "hardBody")
         {
            hurtObj.hitFire = "hardBody";
            hurtObj.hitEff = "";
         }
         else if(param1 != "nohurt")
         {
            if(!(-113 + -112))
            {
               53 << 0;
            }
            if(param1 == "defend")
            {
            }
         }
         if(hurtObj.hitFire == "cut1")
         {
            _loc7_ = Math.random();
            if(_loc7_ < 0.5)
            {
               hurtObj.hitFire = "cut2";
            }
            else
            {
               hurtObj.hitFire = "cut1";
            }
         }
         §§push("");
         if(!typeof (-64 ^ -112))
         {
            switch(-117)
            {
            }
            throw 86 >> 0;
         }
         var _loc5_:* = §§pop();
         var _loc6_:String = "";
         if(hurtObj.hitFire.indexOf("|") != -1)
         {
            _loc8_ = _loc5_.split();
            _loc5_ = _loc8_[0];
            _loc6_ = _loc8_[1];
         }
         else
         {
            _loc5_ = hurtObj.hitFire;
         }
         if(_loc5_ != "")
         {
            var _temp_4:* = EffLoader.self.addObj("hitFire_" + _loc5_,_loc3_.x,_loc4_.y,roleCon.dir,_loc6_);
            _loc9_ = DarkVisual.impact(_temp_4,this.hurtObj.area);
         }
         if(hurtObj.hitEff != "")
         {
            var _temp_5:* = EffLoader.self.addObj("eff_" + hurtObj.hitEff,_loc3_.x,_loc4_.y,roleCon.dir,_loc6_);
            _loc10_ = DarkVisual.impact(_temp_5,this.hurtObj.area);
            _loc11_ = getTimer();
            if(_loc11_ - effTimeLast > 150)
            {
               effTimeLast = _loc11_;
               _loc12_ = Cfg.colorEffData[hurtObj.hitEff];
               if(_loc12_)
               {
                  ColorChanger.changeColor(roleCon.mc,_loc12_[0],_loc12_[1],_loc12_[2]);
               }
            }
         }
      }
      
      public function setVar(param1:RoleControl) : void
      {
         roleCon = param1;
      }
      
      protected function doHurt_1(param1:Object, param2:int) : *
      {
      }
      
      private function checkDefend() : Boolean
      {
         if(hurtObj.hitPos == 1 && (roleCon.action == "hold_u" || roleCon.action == "hold_d"))
         {
            return true;
         }
         if(hurtObj.hitPos == 2 && roleCon.action == "hold_u")
         {
            return true;
         }
         §§push(hurtObj.hitPos == 3);
         if(!(59 >> 1))
         {
            switch(-29)
            {
            }
            switch(-102)
            {
            }
            if((-74 | 0x5E) != (-55 | -48))
            {
            }
         }
         if(§§pop() && roleCon.action == "hold_d")
         {
            return true;
         }
         if(hurtObj.hitPos == 4)
         {
            return false;
         }
         §§push(hurtObj.hitPos);
         §§push(0);
         if(!(-94 ^ -77))
         {
            switch(39)
            {
            }
         }
         if(§§pop() == §§pop())
         {
            return false;
         }
         return false;
      }
      
      protected function hurt_away(param1:Object, param2:int) : *
      {
      }
      
      private function getHurtStatus() : String
      {
         var _loc1_:String = "";
         if(roleCon.state == "down")
         {
            §§push(hurtObj.hitState4);
            §§push("");
            if(!(Boolean(-86 + -28)))
            {
               if(~0x58 <= true)
               {
               }
               if(-121 + -70)
               {
               }
            }
            if(§§pop() != §§pop())
            {
               _loc1_ = hurtObj.hitState4;
            }
            return "hurt_" + _loc1_;
         }
         if(roleCon.inAir && hurtObj.hitState2 != "")
         {
            _loc1_ = hurtObj.hitState2;
         }
         else if((roleCon.state == "squat" || roleCon.state == "hold_d") && hurtObj.hitState3 != "")
         {
            _loc1_ = hurtObj.hitState1;
         }
         else if(hurtObj.hitState1 != "")
         {
            _loc1_ = hurtObj.hitState1;
         }
         else
         {
            §§push(hurtObj);
            if(!(Boolean(-116 << 1)))
            {
               if(-41 ^ -114)
               {
               }
               -58 | 0x52;
            }
            §§push(§§pop().hitState1 == "" && hurtObj.hitState2 != "");
            if(!~-84)
            {
               if(32 << 2 < true)
               {
               }
               switch(-115)
               {
               }
            }
            if(§§pop())
            {
               _loc1_ = hurtObj.hitState2;
            }
         }
         return "hurt_" + _loc1_;
      }
      
      public function doHurt(param1:Object, param2:int) : Boolean
      {
         var _loc4_:String = null;
         hurtObj = param1;
         var _loc3_:* = roleCon.act_mc.bodyInf_mc;
         if(!hurtObj.hitLevel)
         {
            hurtObj.hitLevel = 0;
         }
         if(!hurtObj.damageRate)
         {
            hurtObj.damageRate = 1;
         }
         if(Boolean(_loc3_) && Boolean(_loc3_.hardBody) && hurtObj.hitLevel < 2)
         {
            §§push(§§findproperty(showHitFire));
            §§push("hardBody");
            if(!(-115 & -58))
            {
               if(122 >> 2 === this)
               {
               }
            }
            §§pop().showHitFire(§§pop());
            roleCon.setFreeze(10);
            return true;
         }
         if(checkDefend())
         {
            hurtObj.Vx *= 0.9;
            if(hurtObj.Vx > 20)
            {
               hurtObj.Vx = 20;
            }
            roleCon.moveCon.start_hurtX(hurtObj,param2);
            showHitFire("defend");
            return true;
         }
         if(Boolean(_loc3_) && Boolean(_loc3_.nohurt) && hurtObj.hitLevel < 2)
         {
            roleCon.lifeCon.setLife(-hurtObj.damage * roleCon.damage * hurtObj.damageRate);
            if(Cfg.powerIncType == "attack")
            {
               roleCon.addPower_attack(hurtObj.damage * Cfg.powerInc1);
            }
            showHitFire("nohurt");
            return true;
         }
         roleCon.lifeCon.setLife(-hurtObj.damage * Cfg.damage * hurtObj.damageRate);
         roleCon.addPower(hurtObj.damage * Cfg.powerInc1);
         _loc4_ = getHurtStatus();
         if(roleCon.roleData.hurtMap[_loc4_])
         {
            §§push(roleCon.roleData);
            if(!(0x2F ^ 0x39))
            {
               throw 4 & -2;
            }
            _loc4_ = §§pop().hurtMap[_loc4_];
         }
         §§push(_loc4_);
         §§push("hurt_d1");
         if(!(-36 + 51))
         {
            if(~0x4A)
            {
            }
         }
         if(§§pop() == §§pop())
         {
            return false;
         }
         if(_loc4_.indexOf("b") != -1)
         {
            if(roleCon.isDie)
            {
               hurtObj.Vx = 8;
               hurtObj.Vy = 15;
               hurtObj.Va = 0;
               hurtObj.Vg = -999;
               hurtObj.oppEnd = "down1";
               _loc4_ = "hurt_a1";
               if(_loc4_ != "hurt_")
               {
                  roleCon.toAction_link(_loc4_);
               }
               param1 = {
                  "moveName":"die",
                  "type":"Y1",
                  "Vx":8,
                  "Vy":15,
                  "Va":0,
                  "Vg":3,
                  "flag_end":"",
                  "action_end":"",
                  "action_link":"down1"
               };
               roleCon.moveCon.start_hurtY(hurtObj,param2);
            }
            else
            {
               if(_loc4_ != "hurt_")
               {
                  roleCon.toAction_link(_loc4_);
               }
               roleCon.moveCon.start_hurtX(hurtObj,param2);
            }
         }
         else
         {
            var _temp_5:* = _loc4_.indexOf("a") != -1;
            §§push(_temp_5);
            if(!_temp_5)
            {
               if(!(Boolean(-121 | 0x2C)))
               {
                  switch(71)
                  {
                  }
                  switch(-103)
                  {
                  }
                  if(0x4F & 0x27)
                  {
                  }
               }
               §§pop();
               §§push(_loc4_.indexOf("far") != -1);
            }
            if(§§pop() || _loc4_.indexOf("d") != -1)
            {
               if(_loc4_ != "hurt_")
               {
                  roleCon.toAction_link(_loc4_);
               }
               §§push(roleCon.moveCon);
               §§push(hurtObj);
               §§push(param2);
               if(!(70 + 43))
               {
                  return 80 << 2;
               }
               §§pop().start_hurtY(§§pop(),§§pop());
            }
         }
         showHitFire();
         return true;
      }
      
      protected function hurt_back(param1:Object, param2:int) : *
      {
      }
   }
}

§§push(this);
if(!true)
{
   -63 ^ -58;
   if(!(-5 - 91))
   {
   }
   if((-88 ^ 0x4F) <= this)
   {
   }
}
if(!typeof (-105 >> 1))
{
   throw this;
}
§§push(§§findproperty(HurtControl));
if(false)
{
   switch(83)
   {
   }
   if((0x57 & -13) == ~-65)
   {
   }
   113 + 54;
}

