const assert = require('node:assert/strict');
const { chromium } = require(process.env.PLAYWRIGHT_MODULE || 'playwright');

const base = (process.env.GAME_BASE || 'http://127.0.0.1:61144').replace(/\/$/, '');
const mobile = process.argv.includes('--mobile');
const platform = mobile ? 'mobile' : 'desktop';

(async () => {
  const browser = await chromium.launch({ channel: 'chrome', headless: true, args: ['--enable-unsafe-swiftshader'] });
  try {
    const page = await browser.newPage({ hasTouch: mobile, viewport: mobile ? { width: 844, height: 390 } : { width: 960, height: 720 } });
    const errors = [];
    page.on('pageerror', err => errors.push(String(err)));
    page.on('console', msg => { if (/Error running AVM2|Error in AVM2|Error #\d+|Unhandled|panicked at/i.test(msg.text())) errors.push(msg.text()); });
    const call = (name, ...args) => page.evaluate(([name, args]) => window.armorMobile
      ? window.armorMobile.call(name, ...args)
      : window.player.ruffle().callExternalInterface(name, ...args), [name, args]);
    const state = () => call('armorState');
    const auto = () => call('armorAutoState');
    const ready = () => page.waitForFunction(() => window.player?.armorState || window.armorMobile?.ready, null, { timeout: 60000 });
    async function until(read, predicate, description, limit = 10000) {
      const end = Date.now() + limit;
      do {
        const result = await read();
        if (predicate(result)) return result;
        await page.waitForTimeout(100);
      } while (Date.now() < end);
      throw Error('Timed out waiting for ' + description);
    }
    const at = name => until(state, g => g.page === '[object ' + name + ']', name);
    async function clickGameButton(button) {
      assert.ok(button && button.width > 0 && button.height > 0);
      const area = await page.locator(mobile ? '#touch-surface' : 'ruffle-player').boundingBox();
      const scale = Math.min(area.width / 660, area.height / 460);
      const x = area.x + (area.width - 660 * scale) / 2 + (button.x + button.width / 2) * scale;
      const y = area.y + (area.height - 460 * scale) / 2 + (button.y + button.height / 2) * scale;
      if (mobile) await page.touchscreen.tap(x, y);
      else await page.mouse.click(x, y);
    }
    async function resultChoice(label) {
      await at('GameOverPage');
      const buttons = (await call('armorLobbyState')).buttons;
      assert.ok(buttons.some(b => b.label === '退出对局'), JSON.stringify(buttons));
      await clickGameButton(buttons.find(b => b.label === label));
    }
    async function match(mode, level = 1) {
      await call('armorSelect', 5, mode, 5, level);
      await until(state, g => g.page === '[object Sprite]' && g.p1?.hp > 0 && (mode === 'story' || g.p2?.hp > 0), 'playable ' + mode);
    }

    // Observe both page loads from the normal platform chooser.
    await page.goto(base + '/?test');
    await page.locator('#' + platform + '-choice').click();
    for (let load = 0; load < 2; load++) {
      if (load) await page.reload();
      await ready();
      await at('MainMenuPage');
      assert.equal(await page.locator('#campaign-intro').count(), 0);
      assert.equal(await page.evaluate(() => performance.getEntriesByType('resource').some(r => r.name.includes('campaign-intro'))), false);
    }
    await match('story');
    // Use an actual hit through Emperor's armor and the native animation/teardown.
    await call('armorTestHit', 999999);
    await resultChoice('退出对局');
    await at('MainMenuPage');
    await call('armorMenu', 'story');
    await at('FastArmorSelectPage');
    const cards = (await call('armorLobbyState')).buttons;
    await clickGameButton(cards.find(b => b.id === 'EM'));
    await until(state, g => g.p1?.id === 'EM' && g.p1.hp === g.p1.maxHp, 'new game from the menu');
    console.log(platform, 'lethal hit, exit button and new match passed');

    await call('armorBack');
    await match('double');
    await call('armorAutoCombat', 1, true, 'battle');
    await call('armorAutoCombat', 2, true, 'battle');
    await call('armorTestDamage', 999999, 1);
    await until(auto, a => !a.players[0].enabled && !a.players[0].keys.length && a.players[1].enabled, 'survivor continues');
    const initialAttacks = (await auto()).players[1].attacks;
    await until(auto, a => a.players[1].attacks > initialAttacks, 'surviving partner attacks', 20000);
    assert.ok((await state()).p2.hp > 0);
    await call('armorTestDamage', 999999, 2);
    await resultChoice('重新挑战');
    await until(state, g => g.p1?.hp > 0 && g.p2?.hp > 0, 'co-op retry');
    assert.ok((await auto()).players.every(s => !s.enabled && !s.keys.length));
    console.log(platform, 'co-op survived first defeat and retried after both fell');

    // Both death animations can finish during the same engine frame.
    await page.evaluate(() => {
      const hit = side => window.armorMobile
        ? window.armorMobile.call('armorTestDamage', 999999, side)
        : window.player.ruffle().callExternalInterface('armorTestDamage', 999999, side);
      hit(1);
      hit(2);
    });
    await resultChoice('退出对局');
    await at('MainMenuPage');
    await match('pk');
    const before = (await auto()).players;
    await call('armorAutoCombat', 1, true, 'battle');
    await call('armorAutoCombat', 2, true, 'battle');
    const fought = await until(auto, a => a.players.every((s, i) =>
      s.attacks >= before[i].attacks + 4 && s.evades > before[i].evades), 'both players counterattack after evading', 55000);
    await until(state, g => g.p1.hp < g.p1.maxHp && g.p2.hp < g.p2.maxHp, 'both opponents land hits', 60000);
    await call('armorTestDamage', 999999, 2);
    await resultChoice('重新选角');
    await at('FastArmorSelectPage');
    console.log(platform, 'PK attacks and dodges', fought.players.map((s, i) => [s.attacks - before[i].attacks, s.evades - before[i].evades]));

    await match('story');
    await call('armorTestEnergy', 900);
    assert.equal(await call('armorSkill', 5), true);
    await call('armorTestDamage', 999999);
    await resultChoice('退出对局');
    await at('MainMenuPage');

    for (const level of [5, 10]) {
      await match('story', level);
      await until(() => call('armorCampaignState'), g => g.level === level && g.fighters?.length, 'dark arena ' + level);
      for (const move of ['sk_p1', 'sk_k1']) {
        const first = (await call('armorCampaignTestDarkAction', move)).fighters[0];
        assert.equal(first.action, move);
        await until(() => call('armorCampaignState'), s => s.fighters[0]?.action === 'stand', first.armor + ' recovers from ' + move);
      }
      await call('armorBack');
      await at('MainMenuPage');
    }
    assert.deepEqual(errors, []);
    console.log(platform, 'dark arena punch and kick recoveries passed');

    // No spawned opponents, teleports, unlimited energy or forced stage transitions.
    await match('story');
    await call('armorAutoCombat', 1, true, 'battle');
    await until(() => call('armorCampaignState'), s => s.level >= 2, 'automatic battle finds the next waves and completes stage one', 180000);
    assert.ok((await auto()).players[0].enabled);
    assert.deepEqual(errors, []);
    console.log(platform, 'ordinary auto battle completed stage one');
  } finally {
    await browser.close();
  }
})().catch(err => { console.error(err); process.exitCode = 1; });
