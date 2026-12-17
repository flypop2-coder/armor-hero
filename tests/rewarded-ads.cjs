const assert = require('node:assert/strict');
const { chromium } = require(process.env.PLAYWRIGHT_MODULE || 'playwright');
const base = (process.env.GAME_BASE || 'http://127.0.0.1:61438').replace(/\/$/, '');
const mobile = process.argv.includes('--mobile');
const platform = mobile ? 'mobile' : 'desktop';

(async () => {
  const browser = await chromium.launch({ channel: 'chrome', headless: true, args: ['--enable-unsafe-swiftshader'] });
  try {
    const page = await browser.newPage({ hasTouch: mobile, viewport: mobile ? { width: 844, height: 390 } : { width: 960, height: 720 } });
    const errors = [];
    page.on('pageerror', e => errors.push(e.message));
    page.on('console', msg => { if (/Error (running|in) AVM2|Error #\d+|panicked at/.test(msg.text())) errors.push(msg.text()); });
    await page.addInitScript(() => {
      window.armorAdUnitId = 'test-reward-unit';
      const qa = window.adFixture = { shows: 0, ids: [], closed: [], fail: false };
      qa.host = { createRewardedVideoAd({ adUnitId }) {
        qa.ids.push(adUnitId);
        return {
          onClose(f) { qa.closed.push(f); }, offClose() {}, destroy() {},
          onError(f) { qa.error = f; }, offError() {}, load() { return Promise.resolve(); },
          show() { qa.shows++; return qa.fail ? Promise.reject(Error('no fill')) : Promise.resolve(); },
        };
      } };
    });
    await page.goto(base + (mobile ? '/手机版/web/index.html?test' : '/desktop.html?test'));
    const call = (name, ...args) => page.evaluate(([name, args]) => window.armorMobile
      ? window.armorMobile.call(name, ...args) : window.player.ruffle().callExternalInterface(name, ...args), [name, args]);
    async function until(read, check, label, timeout = 16000) {
      const start = Date.now(); let last;
      do {
        last = await read();
        if (check(last)) return last;
        await page.waitForTimeout(80);
      } while (Date.now() - start < timeout);
      throw Error(label + ' timed out: ' + JSON.stringify(last)?.slice(0,430) + ' ' + errors.join(' | '));
    }
    await page.waitForFunction(() => window.armorMobile?.ready || typeof window.player?.armorRewardPending === 'function', null, { timeout: 75000 });
    const state = () => call('armorState');
    const training = () => state().then(s => s.testPanel.open);
    const active = () => state().then(s => s.page === '[object Sprite]' && s.p1?.hp > 0);
    const dialog = page.getByRole('dialog');
    const watch = dialog.getByRole('button', { name: /^观看广告/ });
    async function match(mode, level) {
      await call('armorSelect', 5, mode, 0, level);
      await until(active, Boolean, 'battle ready');
      await until(() => call('armorCampaignState'), c => c.level === level && c.enemyBirths.length > 0, 'enemy wave');
    }
    async function clickCanvas(button) {
      const box = await page.locator(mobile ? '#touch-surface' : 'ruffle-player').boundingBox();
      const scale = Math.min(box.width / 660, box.height / 460);
      const x = box.x + (box.width - 660 * scale)/2 + (button.x + button.width/2)*scale;
      const y = box.y + (box.height - 460 * scale)/2 + (button.y + button.height/2)*scale;
      if (mobile) await page.touchscreen.tap(x,y); else await page.mouse.click(x,y);
    }
    async function panel() {
      if (mobile) {
        const buttons = await until(() => call('armorMobileState'), s => s.controls.some(b => b.key === -1), 'touch controls');
        const b = buttons.controls.find(b => b.key === -1);
        // The touch adapter receives the visible SWF controls on its 70 ms poll.
        await page.waitForTimeout(100);
        assert.ok(b, 'touch test button'); await page.touchscreen.tap(b.x+b.width/2,b.y+b.height/2);
      } else await clickCanvas({ x: 608, y: 25, width: 1, height: 1 });
      await dialog.waitFor({timeout:5000});
      assert.equal(await training(),false);
    }
    async function finish(watched, index = -1) {
      await page.evaluate(([watched,i]) => window.adFixture.closed.at(i)({ isEnded: watched }), [watched,index]);
    }
    async function defeatButton(label) {
      const list = await until(() => call('armorLobbyState'), r => r.buttons.some(b => b.label === label), label);
      await clickCanvas(list.buttons.find(b => b.label === label));
    }
    await match('story', 2);
    await panel();
    assert.equal(await watch.isDisabled(),true);
    assert.match(await dialog.innerText(),/TapTap 客户端/);
    await dialog.getByText('返回游戏').click();
    assert.equal((await call('armorPauseState')).paused,false);
    await page.evaluate(() => { window.tap = window.adFixture.host; });
    await panel();
    assert.equal(await watch.isDisabled(),true);
    assert.match(await dialog.getByRole('status').innerText(),/60 秒/);
    assert.equal(await page.evaluate(() => window.adFixture.shows),0);
    await watch.click({timeout:70000});
    await finish(false);
    assert.equal(await training(),false);
    assert.match(await dialog.innerText(), /完整看完/);
    await page.evaluate(() => { window.adFixture.fail = true; });
    await watch.click();
    await dialog.getByRole('status').filter({hasText:'暂时'}).waitFor();
    assert.equal(await training(), false);
    await page.evaluate(() => { window.adFixture.fail = false; });
    await watch.click(); await finish(true,0);
    assert.equal(await training(),false);
    await finish(true);
    await until(training, Boolean, 'panel unlock');
    await call('armorTrainingOpen', false);
    await panel();
    await watch.click(); await dialog.getByText('返回游戏').click(); await finish(true);
    assert.equal(await training(),false);
    assert.equal((await call('armorPauseState')).paused,false);
    console.log(platform, 'panel host check, cancellation, incomplete, failure, stale callback and per-open reward passed');

    await call('armorTestHit',999999);
    await defeatButton('看广告复活'); await dialog.waitFor();
    assert.equal((await state()).p1.hp,0);
    const campaign = await call('armorCampaignState');
    const foes = (await state()).p1.enemies.filter(f=>!f.dead).map(f=>[f.name,f.hp,f.x]);
    assert.ok(foes.length);
    await watch.click(); await finish(false);
    assert.equal((await state()).p1.hp,0);
    await watch.click(); await finish(true);
    const revived = await until(state, s=>s.page==='[object Sprite]' && s.p1.hp>0, 'hero revives');
    assert.ok(revived.p1.hp >= revived.p1.maxHp*.9);
    const after = await call('armorCampaignState');
    assert.equal(after.level,campaign.level);assert.equal(after.waves,campaign.waves);
    assert.deepEqual(revived.p1.enemies.filter(f=>!f.dead).map(f=>[f.name,f.hp]),foes.map(f=>f.slice(0,2)));
    assert.equal((await call('armorPauseState')).paused,false);
    if(mobile)await until(() => call('armorMobileState'), s => s.controls.some(b => b.key === 68), 'revived touch controls');
    await until(() => call('armorInputAudit'), s => s.ready && s.keyStage && s.ownTick, 'revived movement input');
    const initial=revived.p1.x;
    if(mobile) await call('armorMobileInput',68,true); else await page.keyboard.down('d');
    await until(state,s=>Math.abs(s.p1.x-initial)>3,'revived hero movement');
    if(mobile) await call('armorMobileInput',68,false); else await page.keyboard.up('d');
    if(mobile) await call('armorMobileInput',74,true); else await page.keyboard.down('j');
    await until(state,s=>/^sk_(p|step_p)/.test(s.p1.action),'revived hero punch');
    if(mobile) await call('armorMobileInput',74,false); else await page.keyboard.up('j');
    await call('armorTestDamage',999999,1);
    await defeatButton('看广告复活'); await dialog.waitFor();
    await watch.click(); await call('armorBack');
    await finish(true);
    assert.equal((await state()).page,'[object MainMenuPage]');
    await match('double',2);
    await call('armorTestDamage',999999,1);
    await until(state,s=>s.p1.hp===0 && s.p2.hp>0,'partner survives');
    assert.equal((await state()).page,'[object Sprite]');
    await page.waitForTimeout(900);
    await call('armorTestHit',999999,2);
    await defeatButton('看广告复活'); await dialog.waitFor(); await watch.click(); await finish(true);
    await until(state,s=>s.page==='[object Sprite]'&&s.p1.hp>0&&s.p2.hp>0,'party revival');
    await call('armorTestDamage',999999,1); await call('armorTestHit',999999,2);
    await defeatButton('重新挑战');
    await until(active,Boolean,'free retry');
    assert.ok((await page.evaluate(()=>window.adFixture.ids)).every(id=>id==='test-reward-unit'));
    assert.deepEqual(errors,[]);
    console.log(platform,'same-wave revival, controls, stale defeat, co-op and free retry passed');
  } finally { await browser.close(); }
})().catch(e=>{console.error(e); process.exitCode=1;});
