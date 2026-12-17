const assert = require('node:assert/strict');
const { chromium } = require(process.env.PLAYWRIGHT_MODULE || 'playwright');
const { actions } = require('../assets/xingtian-combo/actions.json');

const mobile = process.argv.includes('--mobile');
const base = process.env.GAME_BASE || 'http://127.0.0.1:61144';
(async () => {
  const browser = await chromium.launch({ channel: 'chrome', args: ['--enable-unsafe-swiftshader'] });
  try {
    const page = await browser.newPage({
      hasTouch: mobile,
      viewport: mobile ? { width: 844, height: 390 } : { width: 960, height: 720 }
    });
    const errors = [];
    page.on('pageerror', e => errors.push(e.message));
    page.on('console', m => { if (/Error running AVM2|Error in AVM2|panicked at/i.test(m.text())) errors.push(m.text()); });
    await page.goto(base+'/?test');
    await page.locator(mobile ? '#mobile-choice' : '#desktop-choice').click();
    await page.waitForFunction(() => window.armorMobile?.ready || window.player?.armorState, null, { timeout: 60000 });
    await page.evaluate(() => {
      window.xtCall = (name,...args) => window.armorMobile ? armorMobile.call(name,...args) : player.ruffle().callExternalInterface(name,...args);
    });
    const call = (name,...args) => page.evaluate(([n,a]) => xtCall(n,...a), [name,args]);
    const state = () => call('armorState');
    assert.equal((await state()).version, mobile ? 'mobile-0.1.11' : '0.135.10');
    const idle = () => page.waitForFunction(() => xtCall('armorState').p1?.action === 'stand', null, { timeout: 6000 });
    await call('armorSelect',6,'story',1,1);
    await idle();
    async function advanceTicks(count) {
      const goal=(await state()).tick+count;
      await page.waitForFunction(goal => xtCall('armorState').tick>=goal, goal, { timeout:6000 });
    }
    await advanceTicks(18);
    await call('armorTestPosition',310);
    const touches = mobile ? await page.context().newCDPSession(page) : null;
    if (!mobile) await page.locator('ruffle-player').click({position:{x:310,y:210}});
    for (const [dir,key,code] of [[1,'d',68],[-1,'a',65]]) {
      const start=(await state()).p1.x;
      if (mobile) {
        const button=(await call('armorMobileState')).controls.find(c=>c.key===code);
        await touches.send('Input.dispatchTouchEvent',{type:'touchStart',touchPoints:[
          {x:button.x+button.width/2,y:button.y+button.height/2}
        ]});
      } else await page.keyboard.down(key);
      try {
        await page.waitForFunction(([dir,start])=>{
          const r=xtCall('armorState').p1;
          return r.dir===dir && /^walk_/.test(r.action) && (r.x-start)*dir>8;
        },[dir,start],{timeout:4000});
        if (process.env.XT_WALK_SHOTS) await page.screenshot({path:
          require('node:path').join(process.env.XT_WALK_SHOTS,(mobile?'mobile':'desktop')+(dir===1?'-right.png':'-left.png'))});
      } finally {
        if (mobile) await touches.send('Input.dispatchTouchEvent',{type:'touchEnd',touchPoints:[]});
        else await page.keyboard.up(key);
      }
      await idle();
    }
    async function freshTarget(distance) {
      await call('armorTrainingClear');
      await call('armorTrainingMonster','bull2',3,1);
      await call('armorTestSetup');
      await call('armorTestPosition',200);
      await call('armorTestEnemyPosition',distance);
    }
    for (const action of actions) {
      for (const stepping of [false,true]) {
        await freshTarget(280);
        const hp = (await state()).p1.enemies[0].hp;
        const key = stepping && action.key==='p1' ? 'p' : action.key;
        const name = 'sk_'+(stepping?'step_':'')+key;
        const start = await call('armorTestAction',name);
        assert.equal(start.action,name);
        assert.equal(start.melee.name,action.name);
        assert.equal(start.totalFrames,action.length);
        assert.equal(start.melee.hitAt,action.hit);
        if (action.chain) assert.equal(start.melee.chainAt,action.chain);
        try {
          await idle();
        } catch (error) {
          const end=await state();
          throw Error(JSON.stringify({name, page:end.page, action:end.p1?.action, frame:end.p1?.frame, hp:end.p1?.hp, errors})+' '+error);
        }
        assert.equal(hp-(await state()).p1.enemies[0].hp,start.melee.damage,name+' single contact damage');
      }
    }
    await freshTarget(580);
    await advanceTicks(12);
    let punch;
    if (mobile) {
      const box = (await call('armorMobileState')).controls.find(c=>c.key===74);
      punch = () => page.touchscreen.tap(box.x+box.width/2,box.y+box.height/2);
    } else {
      const box = await page.locator('ruffle-player').boundingBox();
      await page.mouse.click(box.x+box.width/2,box.y+box.height-20);
      punch = () => page.keyboard.press('j',{delay:20});
    }
    await punch();
    for (let i=1;i<=5;i++) {
      await page.waitForFunction(n => {
        const r=xtCall('armorState').p1;
        return r.action==='sk_p'+n && r.frame>=3;
      },i,{timeout:4000,polling:'raf'});
      if (i<5) await punch();
    }
    await idle();
    assert.deepEqual(errors,[]);
    console.log((mobile?'Mobile touch':'Desktop keyboard')+' five-hit chain, recovery and 14 combat timelines passed');
  } finally {
    await browser.close();
  }
})().catch(err=>{console.error(err);process.exitCode=1;});
