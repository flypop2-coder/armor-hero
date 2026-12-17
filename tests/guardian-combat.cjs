const assert = require('node:assert/strict');
const { chromium } = require(process.env.PLAYWRIGHT_MODULE || 'playwright');

const mobile = process.argv.includes('--mobile');
const base = (process.env.GAME_BASE || 'http://127.0.0.1:61144').replace(/\/$/, '');

(async () => {
  const browser = await chromium.launch({ channel: 'chrome', args: ['--enable-unsafe-swiftshader'] });
  try {
    const page = await browser.newPage({ hasTouch: mobile, viewport: mobile ? { width: 844, height: 390 } : { width: 960, height: 720 } });
    const errors = [];
    page.on('pageerror', e => errors.push(String(e)));
    page.on('console', m => { if (/Error running AVM2|Error in AVM2|Error #\d+|panicked at/i.test(m.text())) errors.push(m.text()); });
    await page.goto(base + '/?test');
    await page.locator(mobile ? '#mobile-choice' : '#desktop-choice').click();
    await page.waitForFunction(() => window.armorMobile?.ready || window.player?.armorCampaignState, null, { timeout: 60000 });
    const call = (name, ...args) => page.evaluate(([n, a]) => window.armorMobile
      ? window.armorMobile.call(n, ...a) : window.player.ruffle().callExternalInterface(n, ...a), [name, args]);
    const state = () => call('armorState');
    const campaign = () => call('armorCampaignState');
    const guardian = async () => (await campaign()).fighters[0];
    const enemies = async () => (await call('armorCombatAudit')).enemies;
    async function until(read, predicate, message, timeout = 7000) {
      const end = Date.now() + timeout;
      let value;
      do {
        value = await read();
        if (predicate(value)) return value;
        await page.waitForTimeout(60);
      } while (Date.now() < end);
      throw Error(message + ' ' + JSON.stringify(value).slice(0, 450));
    }

    const cdp = mobile ? await page.context().newCDPSession(page) : null;
    async function pressControl(key, code) {
      if (mobile) {
        const button = (await call('armorMobileState')).controls.find(b => b.key === code);
        assert.ok(button);
        const pos = { x: button.x + button.width / 2, y: button.y + button.height / 2 };
        await cdp.send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [pos] });
        await page.waitForTimeout(90);
        await cdp.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
      } else {
        await page.keyboard.down(key);
        await page.waitForTimeout(90);
        await page.keyboard.up(key);
      }
    }
    const punch = side => pressControl(side === 2 ? '1' : 'j', 74);
    async function attackInPlace(name, side) {
      const target = (await enemies()).find(e => e.name === name);
      const hero = (await state())[side === 2 ? 'p2' : 'p1'];
      // Set up melee range once. Only the punch button is used from here.
      await call('armorTestPosition', target.x - hero.dir * 49, target.y, side);
      for (let attempt = 0; attempt < 4; attempt++) {
        await punch(side);
        await page.waitForTimeout(150);
        const after = (await enemies()).find(e => e.name === name);
        if (!after || after.hp < target.hp) return [target.hp, after?.hp ?? 0];
      }
      throw Error('Stationary punch missed ' + name + ' at ' + target.x);
    }

    async function finishOrdinaryWaves(done) {
      const deadline = Date.now() + 20000;
      while (Date.now() < deadline) {
        if (done(await campaign())) return;
        await call('armorCampaignTestKillWave');
        await page.waitForTimeout(160);
      }
      throw Error('The native wave did not finish while the players stood still');
    }

    for (const level of [1, 2]) {
      const coop = level === 2;
      const side = coop && !mobile ? 2 : 1;
      await call('armorSelect', 5, coop ? 'double' : 'story', 5, level);
      await until(campaign, s => s.level === level && s.phase === 'normal' && s.fighters[0]?.onStage, 'ordinary stage');
      if (!mobile) await page.locator('ruffle-player').click({ position: { x: 510, y: 245 } });
      const first = await guardian();
      assert.ok(first.inEnemyRoster && !first.waiting);
      assert.equal(first.armor, level === 1 ? 'FY' : 'YL');
      const heroes = await state();
      for (const hero of [heroes.p1, heroes.p2].filter(Boolean)) {
        assert.equal(hero.enemies.filter(e => e.name === first.name).length, 1);
      }
      if (!coop) {
        const ordinary = (await until(enemies, list => list.some(e => e.name !== first.name), 'ordinary enemy')).find(e => e.name !== first.name);
        console.log('ordinary stationary punch', await attackInPlace(ordinary.name, 1));
      }

      // Place the test exit in the current encounter. Ordinary monsters remain alive.
      await call('armorCampaignTestExit', 500);
      await call('armorTestPosition', 305, 370, 1);
      if (coop) await call('armorTestPosition', 310, 370, 2);
      await until(guardian, f => f.x < 580, 'guardian at the local exit');
      if (coop && !mobile) await call('armorTestPosition', 130, 370, 1);
      assert.equal((await campaign()).phase, 'normal');
      if (!coop) {
        const target = await guardian();
        await call('armorTestPosition', target.x - (await state()).p1.dir * 210, target.y, 1);
        await call('armorTestEnergy', 900);
        await pressControl('q', 81);
        const hit = await until(guardian, f => f.hp < target.hp, 'stationary sword projectile');
        console.log('stationary projectile', target.hp, hit.hp);
        await until(state, g => g.p1.action === 'stand', 'skill recovery');
      }
      console.log(first.armor, 'stationary punch before the final wave', await attackInPlace(first.name, side));

      if (!coop) {
        const hp = (await guardian()).hp;
        const target = await guardian();
        await call('armorTestPosition', target.x - (await state()).p1.dir * 48, target.y, 1);
        const heroX = (await state()).p1.x;
        await finishOrdinaryWaves(s => s.phase === 'guardian');
        assert.ok(Math.abs((await state()).p1.x - heroX) < 30, 'the finale must not push the player back');
        assert.equal((await guardian()).name, first.name);
        assert.ok((await guardian()).hp <= hp);
        assert.equal((await enemies()).filter(e => e.name === first.name).length, 1);
        const before = (await guardian()).hp;
        await punch(side);
        await until(guardian, f => f.hp < before, 'first punch after entering the finale, without repositioning');
      }

      // The finishing hit still goes through the native attack and death sequence.
      await call('armorTestEnemyAction', first.name, 'stand', 1);
      console.log(first.armor, 'lethal punch', await attackInPlace(first.name, side));
      if (coop) {
        await until(campaign, s => !s.fighters[0]?.onStage, 'early guardian defeat');
        assert.equal((await campaign()).phase, 'normal');
        assert.ok((await enemies()).some(e => !e.dead && e.name !== first.name));
        await finishOrdinaryWaves(s => s.level !== level || s.phase === 'clear');
      }
      await until(campaign, s => s.level === level + 1 && s.phase === 'normal', 'stage advances after all enemies fall');
      assert.notEqual((await guardian()).name, first.name);
      await call('armorBack');
    }
    assert.deepEqual(errors, []);
    console.log(mobile ? 'Mobile guardian combat passed' : 'Desktop guardian combat passed');
  } finally {
    await browser.close();
  }
})().catch(e => { console.error(e); process.exitCode = 1; });
