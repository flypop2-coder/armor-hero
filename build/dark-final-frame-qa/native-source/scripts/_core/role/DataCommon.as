package _core.role
{
   public class DataCommon
   {
      
      public var actionActiveListBasic:Array = [];
      
      public var skillMap:Object = {};
      
      public var hurtMap:Object = {};
      
      public var stateList:Object;
      
      public var actList:Object = {};
      
      public var isComboActiveAll:Boolean = false;
      
      public var comboData:Object = {};
      
      public var comboData2:Object = [];
      
      public var moveData:Object = {};
      
      public var comboDataArray:Array = [];
      
      public var isActionActiveAll:Boolean = false;
      
      public var keyMapArr:Array = new Array();
      
      protected var roleCon:RoleControl;
      
      public var actionActiveListEx:Array;
      
      protected var key:Object = {};
      
      public var skillLevel:Object = {};
      
      public var mcLink:Object = {};
      
      public var startAction:String = "stand";
      
      public var comboActiveList:Object;
      
      public var keyMapObj:Object = new Object();
      
      public var actionActiveList:Array;
      
      public function DataCommon()
      {
         §§push(§§findproperty(actionActiveListEx));
         if(!~0x63)
         {
            if(32 - 110 != ~-115)
            {
            }
            return -98 | 0x70;
         }
         §§pop().actionActiveListEx = [];
         actionActiveList = [];
         §§push(§§findproperty(comboActiveList));
         if(!(-16 - 58))
         {
            switch(92)
            {
            }
            26 >> 3;
         }
         §§pop().comboActiveList = {};
         if(!(122 << 1))
         {
            if(12 >> 3 !== -49 << 1)
            {
            }
            switch(11)
            {
            }
         }
         stateList = {};
         super();
         §§push(§§findproperty(init0));
         if(!(89 >> 0))
         {
            if(40 << 3 > (0x77 ^ -85))
            {
            }
            if(-87 + 99 <= (-117 | -14))
            {
            }
         }
         §§pop().init0();
         init();
         updateActionActiveList();
      }
      
      public function setKeyMap(param1:Object) : void
      {
      }
      
      public function init() : void
      {
      }
      
      public function updateActionActiveList() : void
      {
         §§push(§§findproperty(actionActiveList));
         §§push(actionActiveListBasic[0]);
         if(!this)
         {
            return ~-60;
         }
         §§push(actionActiveListBasic[1]);
         if(false)
         {
            if(18 - 10 < (-1 & 0x32))
            {
            }
            switch(-76)
            {
            }
            return 93 >> 0;
         }
         §§push(actionActiveListBasic);
         if(!(Boolean(0x3C & 0x36)))
         {
            if((0x56 | 5) != (0x66 ^ -26))
            {
            }
            switch(-43)
            {
            }
            switch(-85)
            {
            }
         }
         §§push(2);
         if(!(0x69 ^ -110))
         {
            if(~-58 !== -54 >> 2)
            {
            }
            return 31 + 120;
         }
         §§push(§§pop().concat(§§pop(),§§pop()[§§pop()],actionActiveListEx));
         if(!true)
         {
            return -69 - -78;
         }
         §§pop().actionActiveList = §§pop();
      }
      
      public function checkAttack(param1:int) : Object
      {
         return {};
      }
      
      public function setVar(param1:*) : *
      {
         roleCon = param1;
      }
      
      public function init0() : void
      {
         actList.start = {};
         actList.start.name = "start";
         actList.start.intro = "开始";
         actList.start.state = ["start"];
         actList.start.actAllow = ["stand"];
         actList.start.stateAllow = ["normal"];
         actList.stand = {};
         actList.stand.name = "stand";
         actList.stand.intro = "站立";
         actList.stand.state = ["normal"];
         actList.stand.actAllow = ["stand","squat","turn","walk_f","walk_u","walk_d","dash_f","jump","jump_f","dodge_f","dodge_b"];
         actList.stand.stateAllow = ["normal","move","jump","attack","special"];
         actList.squat = {};
         actList.squat.name = "squat";
         actList.squat.intro = "下蹲";
         actList.squat.state = ["normal"];
         actList.squat.actAllow = ["stand","squat_end","turn","walk_f","dash_f","jump","jump_f","dodge_f","dodge_b"];
         actList.squat.stateAllow = ["normal","move","jump","attack","special"];
         actList.squat_end = {};
         actList.squat_end.name = "squat_end";
         actList.squat_end.intro = "下蹲结束";
         actList.squat_end.state = ["normal"];
         actList.squat_end.actAllow = [];
         actList.squat_end.stateAllow = ["normal","move","jump","attack","special"];
         actList.turn = {};
         actList.turn.name = "turn";
         actList.turn.intro = "转身";
         actList.turn.state = ["normal"];
         actList.turn.actAllow = ["walk_f","dodge_f","dodge_b"];
         actList.turn.stateAllow = ["normal","move","jump","attack","special"];
         actList.turn_end = {};
         actList.turn_end.name = "turn_end";
         actList.turn_end.intro = "转身_end";
         actList.turn_end.state = ["normal"];
         actList.turn_end.actAllow = ["dodge_f","dodge_b"];
         actList.walk_f = {};
         actList.walk_f.name = "walk_f";
         actList.walk_f.intro = "前进";
         actList.walk_f.state = ["move"];
         §§push(actList.walk_f);
         §§push("walk_f_end");
         §§push("dash_f");
         §§push("turn");
         §§push("jump_f");
         if(!typeof true)
         {
            switch(123)
            {
            }
            if(!this)
            {
            }
            if(17 << 3 === this)
            {
            }
         }
         §§pop().actAllow = null;
         actList.walk_f_end = {};
         actList.walk_f_end.name = "walk_f_end";
         actList.walk_f_end.intro = "walk_f_end";
         actList.walk_f_end.state = ["normal"];
         actList.walk_f_end.actAllow = [];
         actList.walk_b = {};
         actList.walk_b.name = "walk_b";
         actList.walk_b.intro = "后退";
         actList.walk_b.state = ["move"];
         actList.walk_b.actAllow = [];
         actList.walk_u = {};
         actList.walk_u.name = "walk_u";
         actList.walk_u.intro = "前进";
         actList.walk_u.state = ["move"];
         actList.walk_u.actAllow = ["walk_f_end","dash_f","turn","jump_f","dodge_f"];
         actList.walk_d = {};
         actList.walk_d.name = "walk_d";
         actList.walk_d.intro = "前进";
         actList.walk_d.state = ["move"];
         §§push(actList.walk_d);
         §§push(["walk_f_end","dash_f","turn","jump_f","dodge_f"]);
         if(!typeof (-113 >> 2))
         {
            switch(126)
            {
            }
            switch(-8)
            {
            }
            if(8 << 3 >= 32 << 0)
            {
            }
         }
         §§pop().actAllow = §§pop();
         actList.dash_f = {};
         actList.dash_f.name = "dash_f";
         actList.dash_f.intro = "前冲";
         actList.dash_f.state = ["move"];
         actList.dash_f.actAllow = ["dash_f_end","stand","jump_f","jump_far","dodge_f"];
         actList.dash_f_end = {};
         actList.dash_f_end.name = "dash_f_end";
         actList.dash_f_end.intro = "dash_f_end";
         actList.dash_f_end.state = ["normal"];
         actList.dash_f_end.actAllow = [];
         actList.dash_b = {};
         actList.dash_b.name = "dash_b";
         actList.dash_b.intro = "急退";
         actList.dash_b.state = ["special"];
         actList.dash_b.actAllow = [];
         actList.dodge_f = {};
         actList.dodge_f.name = "dodge_f";
         actList.dodge_f.intro = "闪避_前";
         actList.dodge_f.state = ["attack"];
         actList.dodge_f.actAllow = ["stand"];
         actList.dodge_f.level = 30;
         actList.dodge_b = actList.dodge_f;
         actList.jump = {};
         actList.jump.name = "jump";
         actList.jump.intro = "跳跃";
         actList.jump.state = ["jump","air"];
         actList.jump.actAllow = ["sk_jump_p","sk_jump_k","land"];
         actList.jump_f = {};
         actList.jump_f.name = "jump_f";
         actList.jump_f.intro = "前跳";
         actList.jump_f.state = ["jump","air"];
         actList.jump_f.actAllow = ["sk_jump_p","sk_jump_k","land"];
         actList.jump_b = {};
         actList.jump_b.name = "jump_b";
         actList.jump_b.intro = "后跳";
         actList.jump_b.state = ["jump","air"];
         actList.jump_b.actAllow = ["sk_jump_p","sk_jump_k","land"];
         actList.jump_far = {};
         actList.jump_far.name = "jump_far";
         actList.jump_far.intro = "远跳";
         actList.jump_far.state = ["jump","air"];
         actList.jump_far.actAllow = ["sk_jump_p","sk_jump_k","land"];
         actList.fall = {};
         actList.fall.name = "fall";
         actList.fall.intro = "掉落";
         actList.fall.state = ["jump"];
         actList.fall.actAllow = ["sk_jump_p","sk_jump_k","land"];
         actList.fall.allowAir = true;
         actList.land = {};
         actList.land.name = "land";
         actList.land.intro = "着地";
         actList.land.state = ["land"];
         actList.land.actAllow = ["dodge_f"];
         actList.land2 = {};
         actList.land2.name = "land2";
         actList.land2.intro = "着地2";
         actList.land2.state = ["land"];
         actList.land2.actAllow = ["dodge_f"];
         actList.land3 = {};
         actList.land3.name = "land3";
         actList.land3.intro = "着地3";
         actList.land3.state = ["land"];
         actList.land3.actAllow = ["dodge_f"];
         actList.defend = {};
         actList.defend.name = "defend";
         actList.defend.intro = "防御";
         actList.defend.state = ["defend"];
         actList.defend.actAllow = [];
         actList.defend_d = {};
         actList.defend_d.name = "defend_d";
         actList.defend_d.intro = "防御_蹲";
         actList.defend_d.state = ["defend"];
         actList.defend_d.actAllow = [];
         actList.defend_a = {};
         if(false)
         {
            0x7C | 0x48;
            switch(92)
            {
            }
         }
         actList.defend_a.name = "defend_a";
         actList.defend_a.intro = "防御_空中";
         actList.defend_a.state = ["defend"];
         actList.defend_a.actAllow = [];
         actList.hurt_b1 = {};
         actList.hurt_b1.name = "hurt_b1";
         actList.hurt_b1.intro = "受伤_击退1";
         actList.hurt_b1.state = ["hurt"];
         actList.hurt_b1.actAllow = ["dodge_f"];
         actList.hurt_b1_w = {};
         actList.hurt_b1_w.name = "hurt_b1_w";
         actList.hurt_b1_w.intro = "受伤_击退1_轻";
         actList.hurt_b1_w.state = ["hurt"];
         actList.hurt_b1_w.actAllow = ["dodge_f"];
         actList.hurt_b2 = {};
         actList.hurt_b2.name = "hurt_b2";
         actList.hurt_b2.intro = "受伤_击退2";
         actList.hurt_b2.state = ["hurt"];
         actList.hurt_b2.actAllow = ["dodge_f"];
         actList.hurt_b2_w = {};
         actList.hurt_b2_w.name = "hurt_b2_w";
         actList.hurt_b2_w.intro = "受伤_击退2_轻";
         actList.hurt_b2_w.state = ["hurt"];
         actList.hurt_b2_w.actAllow = ["dodge_f"];
         actList.hurt_a1 = {};
         actList.hurt_a1.name = "hurt_a1";
         actList.hurt_a1.intro = "受伤_击飞1";
         actList.hurt_a1.state = ["hurt"];
         actList.hurt_a1.actAllow = [];
         actList.hurt_a1.allowAir = true;
         actList.hurt_a2 = {};
         actList.hurt_a2.name = "hurt_a2";
         actList.hurt_a2.intro = "受伤_击飞2";
         actList.hurt_a2.state = ["hurt"];
         actList.hurt_a2.actAllow = [];
         actList.hurt_a2.allowAir = true;
         actList.hurt_far1 = {};
         actList.hurt_far1.name = "hurt_far1";
         actList.hurt_far1.intro = "受伤_击飞远1";
         actList.hurt_far1.state = ["hurt"];
         actList.hurt_far1.actAllow = [];
         actList.hurt_far1.allowAir = true;
         actList.hurt_far2 = {};
         actList.hurt_far2.name = "hurt_far2";
         actList.hurt_far2.intro = "受伤_击飞远2";
         actList.hurt_far2.state = ["hurt"];
         actList.hurt_far2.actAllow = [];
         actList.hurt_far2.allowAir = true;
         actList.down1 = {};
         actList.down1.name = "down1";
         actList.down1.intro = "倒地1";
         actList.down1.state = ["down"];
         actList.down1.actAllow = ["dodge_f","dodge_b"];
         actList.down2 = {};
         actList.down2.name = "down2";
         actList.down2.intro = "倒地2";
         actList.down2.state = ["down"];
         actList.down2.actAllow = ["dodge_f","dodge_b"];
         actList.hurt_down1 = actList.down1;
         actList.hurt_down2 = actList.down2;
         actList.getup1 = {};
         actList.getup1.name = "getup1";
         actList.getup1.intro = "getup1";
         actList.getup1.state = ["down"];
         actList.getup1.actAllow = [];
         actList.getup2 = {};
         actList.getup2.name = "getup2";
         actList.getup2.intro = "getup2";
         actList.getup2.state = ["down"];
         actList.getup2.actAllow = [];
         actList.die = {};
         actList.die.name = "die";
         actList.die.intro = "死亡";
         actList.die.state = ["die"];
         actList.die.actAllow = [];
         actList.die2 = {};
         actList.die2.name = "die2";
         actList.die2.intro = "死亡2";
         actList.die2.state = ["die"];
         actList.die2.actAllow = [];
         actList.die3 = {};
         actList.die3.name = "die3";
         actList.die3.intro = "死亡3";
         actList.die3.state = ["die"];
         actList.die3.actAllow = [];
         actList.sk_jump_p = {};
         actList.sk_jump_p.name = "sk_jump_p";
         actList.sk_jump_p.intro = "跳跃拳";
         actList.sk_jump_p.state = ["attack"];
         actList.sk_jump_p.actAllow = [];
         actList.sk_jump_p.level = 10;
         actList.sk_jump_p.allowAir = true;
         actList.sk_jump_k = {};
         actList.sk_jump_k.name = "sk_jump_k";
         actList.sk_jump_k.intro = "跳跃腿";
         actList.sk_jump_k.state = ["attack"];
         actList.sk_jump_k.actAllow = [];
         actList.sk_jump_k.level = 10;
         actList.sk_jump_k.allowAir = true;
         stateList.hurt = {};
         stateList.hurt.notAllow = ["attack"];
         stateList.die = {};
         stateList.die.notAllow = ["attack"];
         stateList.land = {};
         stateList.land.notAllow = ["attack"];
         stateList.down = {};
         stateList.down.notAllow = ["attack"];
         stateList.attack = {};
         stateList.attack.notAllow = ["attack"];
         stateList.jump = {};
         stateList.jump.notAllow = ["attack"];
         mcLink.hurt_down1 = "down1";
         mcLink.hurt_down2 = "down1";
         mcLink.walk_u = "walk_u";
         mcLink.walk_d = "walk_u";
         mcLink.die3 = "die";
      }
   }
}

§§push(this);
if(!(-65 << 1))
{
   throw -123 ^ 0x6C;
}
§§push(§§findproperty(DataCommon));
§§push(§§newclass(DataCommon,Object));
if(!typeof true)
{
   if((-85 ^ 0x1E) !== (-126 ^ -121))
   {
   }
}

