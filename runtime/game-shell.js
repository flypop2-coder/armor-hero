/* Fullscreen contains both the game and its controls, preserving the live match. */
(() => {
  const shell = document.getElementById('game-shell');
  const button = document.getElementById('fullscreen-button');
  const label = document.getElementById('fullscreen-label');
  const status = document.getElementById('fullscreen-status');
  const toolbar = document.getElementById('game-toolbar');
  const current = () => document.fullscreenElement || document.webkitFullscreenElement || document.webkitCurrentFullScreenElement || (document.webkitIsFullScreen ? shell : null);
  let pending = false;
  function sync() {
    const active = Boolean(current());
    toolbar.hidden = active;
    shell.classList.toggle('is-fullscreen', active);
    label.textContent = active ? '退出全屏' : '全屏';
    button.title = active ? '退出全屏' : '进入全屏';
    button.setAttribute('aria-pressed', String(active));
    if (active) status.textContent = '';
  }
  async function toggle() {
    if (pending) return;
    pending = true; button.disabled = true; status.textContent = '';
    button.dataset.fullscreenRequest = 'pending';
    try {
      if (current()) {
        const exit = document.exitFullscreen || document.webkitExitFullscreen;
        if (!exit) throw new Error('unsupported');
        await exit.call(document);
      } else {
        const enter = shell.requestFullscreen || shell.webkitRequestFullscreen;
        if (!enter) throw new Error('unsupported');
        button.dataset.fullscreenApi = shell.requestFullscreen ? 'standard' : 'webkit';
        await enter.call(shell);
      }
      button.dataset.fullscreenRequest = current() ? 'entered' : 'exited';
      // Return keyboard input to the same player; never recreate the SWF.
      window.player?.focus({preventScroll:true});
    } catch {
      button.dataset.fullscreenRequest = 'failed';
      status.textContent = '当前浏览器未能进入全屏，请允许全屏后重试。';
    } finally {
      pending = false; button.disabled = false; sync();
    }
  }
  button.addEventListener('click', toggle);
  // The fullscreen toolbar is hidden. Capture Escape before the game consumes
  // it as Pause, including embedded browsers without a native Escape exit.
  document.addEventListener('keydown', event => {
    if (event.key !== 'Escape' || event.repeat || !current()) return;
    event.preventDefault(); event.stopImmediatePropagation();
    void toggle();
  }, true);
  document.addEventListener('fullscreenchange', sync);
  document.addEventListener('webkitfullscreenchange', sync);
  sync();
})();
