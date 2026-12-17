// Runtime regression checks against the actual Ruffle game, including screenshots.
const fs = require('fs');
const path = require('path');
const {chromium} = require(process.env.PLAYWRIGHT_MODULE);
const out = path.resolve(__dirname, '../build/giant-skills-qa');
const checks = [], samples = {}, errors = [];
const near = (a, b, epsilon = .015) => Math.abs(a - b) < epsilon;
function check(name, passed, detail) {
  checks.push({name, passed: !!passed, detail});
  console.log(`${passed ? 'PASS' : 'FAIL'} ${name}`);
  if (!passed) throw Error(name + ': ' + JSON.stringify(detail));
}
let page;
const call = (name, ...args) => page.evaluate(({name, args}) => player.ruffle().callExternalInterface(name, ...args), {name, args});
const state = () => call('armorState');
async function waitReady() {
  await page.waitForFunction(() => player.ruffle().callExternalInterface('armorState').p1?.skillBar?.length === 6);
}
async function fresh(giant = false, mode = 'story') {
  await call('armorSelect', 5, mode, 5, 1);
  await waitReady();
  await call('armorTrainingClear');
  await call('armorTrainingCooldown', true);
  await idle();
  if (giant) {
    check('giant transformation accepted', await call('armorSkill', 4));
    await idle();
    check('giant body reaches 1.8 times normal', near((await state()).p1.scale, 2.16));
  }
  await call('armorTestPosition', 200, 370);
}
async function idle() {
  await call('armorSetPaused', false, 'panel');
  await page.waitForFunction(() => {
    const s = player.ruffle().callExternalInterface('armorState');
    return s.effects.length === 0 && s.p1?.action === 'stand';
  }, null, {timeout: 20000});
}
async function frame(slot, age, name, side = 1, image = false) {
  await call('armorSetPaused', false, 'panel');
  await page.waitForFunction(({slot, age, side}) => {
    const s = player.ruffle().callExternalInterface('armorState');
    const e = s.effects.find(e => e.slot === slot && e.side === side);
    if (!e || e.age < age) return false;
    window.giantSample = s;
    player.ruffle().callExternalInterface('armorSetPaused', true, 'panel');
    return true;
  }, {slot, age, side}, {timeout: 15000, polling: 'raf'});
  const s = await page.evaluate(() => window.giantSample);
  samples[name] = s;
  if (image) await page.screenshot({path: path.join(out, name + '.png')});
  return s.effects.find(e => e.slot === slot && e.side === side);
}
async function cast(slot, side = 1) {
  await call('armorSetPaused', false, 'panel');
  await call('armorTrainingRestore', side);
  check(`skill ${slot} side ${side} accepted`, await call('armorSkill', slot, side));
}
async function finishers() {
  for (const giant of [false, true]) {
    const form = giant ? 'giant' : 'normal';
    await fresh(giant);
    await cast(2);
    await frame(2, 23, `${form}-gates-open`, 1, true);
    await frame(2, 32, `${form}-gates-strike`, 1, true);
    await frame(2, 38, `${form}-gates-release`);
    await idle();
    const gateLog = (await state()).sequenceLog.at(-1);
    check(`${form} crosses all five gates with one strike`, gateLog.passed === 5 && gateLog.strikes.length === 1 && gateLog.strikes[0].damage === (giant ? 1350 : 675), gateLog.strikes);
    await call('armorTestPosition', 200, 370);
    await cast(5);
    for (const age of [17, 37, 57, 77, 97, 114, 125]) {
      await frame(5, age, `${form}-saints-${age}`, 1, [17, 125].includes(age));
    }
    await idle();
    const saintLog = (await state()).sequenceLog.at(-1);
    check(`${form} retains all seven finisher hits and damage`, saintLog.strikes.length === 7 && saintLog.strikes.reduce((n, h) => n + h.damage, 0) === (giant ? 7000 : 3500), saintLog.strikes);
  }
  const fx = (key) => samples[key].effects[0].sequence;
  for (let i = 0; i < 5; i++) {
    const a = fx('normal-gates-open').gateVisuals[i].geometry;
    const b = fx('giant-gates-open').gateVisuals[i].geometry;
    check(`gate ${i + 1} scales its visual footprint by 1.8`, near(b.width / a.width, 1.8) && near(b.height / a.height, 1.8) && near(a.x, b.x), {normal: a, giant: b});
  }
  for (const [label, component] of [['gates-strike', 'blade'], ['gates-release', 'release'], ['saints-114', 'blade'], ['saints-125', 'dragon']]) {
    const a = fx(`normal-${label}`).graphics[component], b = fx(`giant-${label}`).graphics[component];
    check(`${label} ${component} scales in both axes`, near(b.scaleX / a.scaleX, 1.8) && near(b.scaleY / a.scaleY, 1.8) && near(b.y / a.y, 1.8), {normal: a, giant: b});
  }
  for (const age of [17, 37, 57, 77, 97]) {
    const a = fx(`normal-saints-${age}`), b = fx(`giant-saints-${age}`);
    check(`saint relay ${age} scales its body and elemental attack`, a.saints.every((s, i) => near(b.saints[i].bodyHeight / s.bodyHeight, 1.8) && near(b.saints[i].ratio, s.ratio)) && near(b.graphics.wave.scaleY / a.graphics.wave.scaleY, 1.8), {normal: a.saints, giant: b.saints});
  }
  check('five-saints hit area scales with the attack', near(fx('giant-saints-17').hitBounds.width / fx('normal-saints-17').hitBounds.width, 1.8) && near(fx('giant-saints-17').hitBounds.height / fx('normal-saints-17').hitBounds.height, 1.8));
}
async function otherSkillsAndReversion() {
  for (const giant of [false, true]) {
    await fresh(giant);
    for (const slot of [0, 1, 3]) {
      await cast(slot);
      const e = await frame(slot, slot === 1 ? 17 : 12, `${giant ? 'giant' : 'normal'}-skill-${slot}`);
      const scale = giant ? 1.8 : 1;
      check(`${giant ? 'giant' : 'normal'} skill ${slot} and charge share body scale`, near(e.effectScale, scale) && near(e.foregroundScale, scale) && near(e.spriteScale, scale * 1.2), e);
      await idle();
      await call('armorTestPosition', 200, 370);
    }
    await call('armorTestInput', 75, true);
    await page.waitForFunction(() => player.ruffle().callExternalInterface('armorState').p1?.melee?.chargeProgress >= .5, null, {timeout: 10000});
    const charged = await state();
    samples[`${giant ? 'giant' : 'normal'}-charge`] = charged;
    await call('armorTestInput', 75, false);
    await page.waitForFunction(() => player.ruffle().callExternalInterface('armorState').pulses.length > 0);
    const pulse = (await state()).pulses[0];
    check(`${giant ? 'giant' : 'normal'} K projectile uses launch body ratio`, near(pulse.effectScale, giant ? 1.8 : 1), pulse);
    await idle();
  }
  await fresh(true);
  await cast(5);
  await frame(5, 20, 'before-reversion');
  await call('armorSetPaused', false, 'panel');
  check('R reverts during finisher', await call('armorSkill', 4));
  const shrinking = await frame(5, 25, 'shrinking');
  const p1 = samples.shrinking.p1;
  check('finisher follows gradual shrinking', shrinking.effectScale > 1 && shrinking.effectScale < 1.8 && near(shrinking.effectScale, p1.scale / 1.2), {p1, effect: shrinking});
  const normal = await frame(5, 36, 'reverted');
  check('active finisher and foreground return to ordinary size', near(normal.sequence.effectScale, 1) && near(normal.foregroundScale, 1) && !samples.reverted.p1.giant);
  await idle();
}
async function boundariesAndCoop() {
  await fresh(true);
  await call('armorTestPosition', 900, 370);
  await call('armorTestInput', 65, true);
  await page.waitForFunction(() => player.ruffle().callExternalInterface('armorState').p1.dir === -1);
  await call('armorTestInput', 65, false);
  await cast(2);
  const mirrored = await frame(2, 32, 'giant-gates-left', 1, true);
  check('left-facing enlarged sword mirrors with the actor', mirrored.sequence.dir === -1 && mirrored.sequence.graphics.blade.scaleX < 0 && near(mirrored.sequence.graphics.blade.scaleY, 1.26));
  await idle();
  await call('armorTestPosition', 0, 370);
  await cast(2);
  await frame(2, 32, 'giant-gates-left-wall');
  await idle();
  const wall = await state();
  check('wall-limited dash finishes without stuck movement', wall.p1.collisionMode === 'solid' && Number.isFinite(wall.p1.x) && wall.sequenceLog.at(-1).passed === 5, {x: wall.p1.x, arena: wall.arena});
  await fresh(true, 'double');
  await call('armorTestPosition', 450, 370, 2);
  await cast(2, 1);
  await cast(2, 2);
  await frame(2, 23, 'coop-giant-and-normal', 1, true);
  const s = await state();
  const a = s.effects.find(e => e.side === 1), b = s.effects.find(e => e.side === 2);
  check('co-op Emperor skills use each owners form independently', near(a.sequence.effectScale, 1.8) && near(b.sequence.effectScale, 1) && near(s.p2.scale, 1.2), {p1: a.sequence.effectScale, p2: b.sequence.effectScale});
  await call('armorBack');
  await fresh();
  check('new match clears giant effects', near((await state()).p1.scale, 1.2) && (await state()).effects.length === 0);
}
async function combatAndPictures() {
  await fresh();
  await cast(4);
  await page.waitForFunction(() => {
    const s = player.ruffle().callExternalInterface('armorState');
    if (!(s.p1.scale > 1.2 && s.p1.scale < 2.15)) return false;
    window.giantSample = s;
    player.ruffle().callExternalInterface('armorSetPaused', true, 'panel');
    return true;
  });
  samples['transformation-growth'] = await page.evaluate(() => window.giantSample);
  const growth = samples['transformation-growth'].effects.find(e => e.slot === 4);
  check('transformation shockwave follows the growing body', growth.effectScale > 1 && growth.effectScale < 1.8 && near(growth.foregroundScale, growth.effectScale) && near(growth.spriteScale, samples['transformation-growth'].p1.scale), growth);
  await idle();
  for (const slot of [2, 5]) {
    await fresh(true);
    await call('armorTestTargets');
    await call('armorTestEnemyPosition', 360, 370);
    await cast(slot);
    if (slot === 2) {
      await frame(2, 23, 'giant-gates-open', 1, true);
      await frame(2, 32, 'giant-gates-strike', 1, true);
    } else {
      await frame(5, 17, 'giant-saints-17', 1, true);
      await frame(5, 125, 'giant-saints-125', 1, true);
    }
    await idle();
    const s = await state(), seq = s.sequenceLog.at(-1);
    const audit = await call('armorCombatAudit');
    samples[`actual-hit-${slot}`] = {state: s, audit};
    check(`giant finisher ${slot} hits real targets in every attack phase`, seq.strikes.every(hit => hit.contacts > 0), seq.strikes);
    const damage = s.damageEvents.filter(e => e.target === 'bull2').reduce((sum, e) => sum + e.amount, 0);
    check(`giant finisher ${slot} applies its original giant-form damage`, near(damage, slot === 2 ? 1350 : 5000, 1), s.damageEvents);
  }
}
async function main() {
  const browser = await chromium.launch({headless: true, channel: 'chrome'});
  try {
    page = await browser.newPage({viewport: {width: 990, height: 738}});
    page.on('pageerror', e => errors.push(e.message));
    await page.goto('http://127.0.0.1:61144/build/giant-skills-qa/preview.html?test');
    await page.waitForFunction(() => window.player?.armorState, null, {timeout: 60000});
    if (await page.locator('#campaign-intro-close').isVisible()) await page.locator('#campaign-intro-close').click();
    check('new SWF loads', (await state()).version === '0.135.0');
    if (process.argv.includes('--combat-only')) {
      const previous = JSON.parse(fs.readFileSync(path.join(out, 'verification.json')));
      if (!previous.passed) throw Error('Run the full suite before adding combat-only results');
      checks.push(...previous.checks);
      Object.assign(samples, JSON.parse(fs.readFileSync(path.join(out, 'samples.json'))));
    } else {
      await finishers();
      await otherSkillsAndReversion();
      await boundariesAndCoop();
    }
    await combatAndPictures();
    check('no browser runtime errors', errors.length === 0, errors);
  } catch (e) {
    errors.push(e.stack);
    console.error(e.stack);
    if (page) {
      await page.screenshot({path: path.join(out, 'failure.png')}).catch(() => {});
      samples.failure = await state().catch(() => null);
    }
    process.exitCode = 1;
  } finally {
    if (errors.length === 0) delete samples.failure;
    fs.writeFileSync(path.join(out, 'verification.json'), JSON.stringify({checks, errors, passed: errors.length === 0 && checks.every(c => c.passed)}, null, 2));
    fs.writeFileSync(path.join(out, 'samples.json'), JSON.stringify(samples, null, 2));
    await browser.close();
  }
}
main();
