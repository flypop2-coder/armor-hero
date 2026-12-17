/* Audio follows page lifetime, not window focus. User volume/mute stays intact. */
(() => {
  let player, active = false, disposed = false;
  const call = (name, ...args) => {
    if (!player?.armorState) return null;
    try { return player.ruffle().callExternalInterface(name, ...args); } catch { return null; }
  };
  function sync() {
    if (!player) return;
    active = !disposed;
    window.armorMusic?.focus(active);
    call('armorAudioFocus', active);
  }
  // Hidden tabs continue through Ruffle's background worker. Only navigation
  // parks audio; neither another tab nor a blur event may steal it.
  window.addEventListener('pagehide', () => { disposed = true; sync(); });
  window.addEventListener('pageshow', () => { disposed = false; sync(); });
  window.armorAudioSession = {
    attach(value) { player = value; sync(); },
    snapshot() { return {owner:active, backgroundAudio:true, autoPaused:false, visible:!document.hidden, volume:player?.ruffle().volume}; }
  };
})();
