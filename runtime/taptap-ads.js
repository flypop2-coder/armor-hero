(() => {
  const adUnitId = window.armorAdUnitId || '';
  const firstAdDelay = 60_000;
  const playbackTimeout = 180_000;
  const rewards = {
    training: { title: '打开测试面板', rules: '完整看完一段视频广告，即可打开本次测试面板。', watch: '观看广告打开测试面板', back: '返回游戏' },
    revive: { title: '铠甲复活', rules: '完整看完一段视频广告，倒下的铠甲将满血原地复活。', watch: '观看广告复活', back: '返回战败页面' },
  };

  let openRequest;
  window.armorRequestReward = (kind, ticket) => openRequest?.(kind, ticket) === true;

  function tapHost() {
    if (!adUnitId) return null;
    if (typeof window.tap?.createRewardedVideoAd === 'function') return window.tap;
    try {
      if (typeof window.parent.tap?.createRewardedVideoAd === 'function') return window.parent.tap;
    } catch { /* An external embedding page can have a different origin. */ }
    return null;
  }

  function firstPlayAt() {
    const now = Date.now();
    try {
      const stored = Number(localStorage.getItem('armor-first-play-at'));
      if (stored > 0 && stored <= now) return stored;
      localStorage.setItem('armor-first-play-at', String(now));
    } catch { /* Storage is optional in embedded browsers. */ }
    return now;
  }

  function mount({ container, call, musicFocus }) {
    const eligibleAt = firstPlayAt() + firstAdDelay;
    const dialog = document.createElement('dialog');
    dialog.className = 'taptap-reward';
    dialog.setAttribute('aria-labelledby', 'armor-reward-title');
    const title = document.createElement('h2');
    title.id = 'armor-reward-title';
    const rules = document.createElement('p');
    const status = document.createElement('p');
    status.role = 'status';
    const watch = document.createElement('button');
    const back = document.createElement('button');
    watch.type = back.type = 'button';
    dialog.append(title, rules, watch, back, status);
    container.append(dialog);

    let gate, ad, attempt, timer;
    const safeCall = (name, ...args) => {
      try { return call(name, ...args); } catch { return null; }
    };
    const setFocus = value => { safeCall('armorAudioFocus', value); musicFocus?.(value); };

    function prepare() {
      if (ad) return ad;
      const host = tapHost();
      if (!host) return null;
      try {
        ad = host.createRewardedVideoAd({ adUnitId });
        Promise.resolve(ad.load()).catch(() => {});
      } catch { ad = null; }
      return ad;
    }

    function endAttempt() {
      const run = attempt;
      if (!run) return;
      attempt = null;
      clearTimeout(run.timeout);
      const instance = ad;
      ad = null;
      try {
        instance?.offClose?.(run.close);
        instance?.offError?.(run.error);
        instance?.destroy?.();
      } catch { /* The host can already have disposed its instance. */ }
      setFocus(true);
    }

    function dismiss(watched) {
      const current = gate;
      if (!current) return;
      gate = null;
      clearInterval(timer);
      endAttempt();
      if (dialog.open) dialog.close();
      safeCall('armorRewardDecision', current.ticket, watched);
      const target = container.querySelector('ruffle-player,canvas');
      target?.focus?.({ preventScroll: true });
    }

    function refresh() {
      if (!gate) return;
      if (safeCall('armorRewardPending', gate.ticket) !== true) { dismiss(false); return; }
      const seconds = Math.max(0, Math.ceil((eligibleAt - Date.now()) / 1000));
      const host = tapHost();
      watch.disabled = Boolean(attempt || seconds || !host);
      status.textContent = attempt ? '正在播放广告…'
        : !host ? '请在 TapTap 客户端内打开这款游戏观看广告。'
        : seconds ? `首次进入满 60 秒后可观看，还剩 ${seconds} 秒。`
        : gate.message;
      if (host && !ad && !attempt && !gate.message) prepare();
    }

    function play() {
      if (!gate || attempt || watch.disabled || document.hidden || Date.now() < eligibleAt ||
          safeCall('armorRewardPending', gate.ticket) !== true) return;
      const instance = prepare();
      if (!instance) { gate.message = '广告暂时无法加载，请稍后重试。'; refresh(); return; }
      const run = { gate };
      attempt = run;
      const current = () => attempt === run && gate === run.gate;
      const fail = message => {
        if (!current()) return;
        gate.message = message;
        endAttempt();
        refresh();
      };
      run.close = event => {
        if (!current()) return;
        if (event?.isEnded === true) dismiss(true);
        else fail('视频未看完，可以重试或返回。');
      };
      run.error = () => fail('广告暂时无法播放，可以重试或返回。');
      setFocus(false);
      refresh();
      run.timeout = setTimeout(run.error, playbackTimeout);
      try {
        instance.onClose(run.close);
        instance.onError(run.error);
        // First show runs in the explicit watch-button gesture. Retry once if still loading.
        Promise.resolve(instance.show()).catch(async () => {
          if (!current()) return;
          try {
            await instance.load();
            if (current()) await instance.show();
          } catch { run.error(); }
        });
      } catch { run.error(); }
    }

    openRequest = (kind, ticket) => {
      if (!Object.hasOwn(rewards, kind) || !Number.isInteger(ticket)) return false;
      if (gate) return gate.ticket === ticket;
      const current = { ticket, message: '' };
      gate = current;
      // Ruffle cannot receive a callback until its outbound ExternalInterface call returns.
      queueMicrotask(() => {
        if (gate !== current) return;
        const copy = rewards[kind];
        title.textContent = copy.title;
        rules.textContent = copy.rules;
        watch.textContent = copy.watch;
        back.textContent = copy.back;
        try {
          dialog.showModal();
          refresh();
          if (gate === current) timer = setInterval(refresh, 500);
        } catch { dismiss(false); }
      });
      return true;
    };
    watch.addEventListener('click', play);
    back.addEventListener('click', () => dismiss(false));
    dialog.addEventListener('cancel', event => { event.preventDefault(); dismiss(false); });
    window.addEventListener('pagehide', () => dismiss(false));
    prepare();
  }

  window.armorTapTapAds = { mount };
})();
