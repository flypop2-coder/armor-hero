/* One lightweight introduction per page load; no extra loading screen or media. */
(() => {
  const dialog=document.createElement('dialog');dialog.id='campaign-intro';dialog.setAttribute('aria-labelledby','campaign-intro-title');
  dialog.innerHTML=`<section class="campaign-intro-card">
    <p class="campaign-intro-kicker">铠甲勇士 · 黑暗对立面</p>
    <h1 id="campaign-intro-title">新的挑战，已经到来</h1>
    <p class="campaign-intro-lead">召唤你的铠甲，迎战更强的怪兽与黑暗中的自己。</p>
    <div class="campaign-intro-rule"><span>01</span><div><h2>24 关 · 精英增援</h2><p>普通关怪兽从右侧进入，高级增援每波 2—9 名，双人再多 1 名。黑白炎龙或风鹰在出口待命，清怪后迎战。</p></div></div>
    <div class="campaign-intro-rule"><span>02</span><div><h2>第 6 关起 · 黑魔兽来袭</h2><p>第 6—9 关各有 1 只暗影黑魔兽，第 11—23 关中的普通关各有 2 只。黑暗对决关不出现黑魔兽。击败全部敌人才能过关。</p></div></div>
    <div class="campaign-intro-rule"><span>03</span><div><h2>黑暗对决 · 黑魔兽终关</h2><p>第 5、10、15、20 关只有黑暗铠甲，单人共 4—7 名、双人共 6—9 名。第 24 关只有黑魔兽，共 9 只，按 2、2、2、2、1 只分批登场。</p></div></div>
    <p class="campaign-intro-controls">测试面板 → 选择关卡，可直接进入第 1—24 关。<br>适用于单人闯关与双人合作 · A / D 移动，W 跳跃，J / K 拳脚。</p>
    <button type="button" id="campaign-intro-close">开始挑战</button>
    <p class="campaign-intro-dismiss">点击空白处也可关闭</p>
  </section>`;
  let shown=false;
  function close(){if(dialog.open){dialog.close();window.player?.focus();}}
  function show(){if(shown)return;shown=true;document.getElementById('game-shell').append(dialog);dialog.showModal();dialog.querySelector('button').focus();}
  dialog.addEventListener('click',e=>{e.stopPropagation();if(e.target===dialog||e.target.id==='campaign-intro-close')close();});
  dialog.addEventListener('cancel',e=>{e.preventDefault();close();});
  window.addEventListener('keydown',e=>{if(!dialog.open)return;e.stopImmediatePropagation();if(e.key==='Escape'){e.preventDefault();close();}},true);
  window.addEventListener('keyup',e=>{if(dialog.open)e.stopImmediatePropagation();},true);
  if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',show,{once:true});else show();
})();
