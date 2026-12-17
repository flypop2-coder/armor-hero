/* Bundled soundtrack audio and user imports share one isolated BGM player. */
(() => {
  'use strict';
  const storageKey = 'armorMusicSettings-v1';
  let prefs = {selection:'auto',volume:1,loop:true};
  try { const saved=JSON.parse(localStorage.getItem(storageKey)); if(saved) prefs={...prefs,...saved}; } catch {}
  prefs.volume=Number.isFinite(prefs.volume)?Math.max(0,Math.min(1,prefs.volume)):1;
  prefs.loop=prefs.loop!==false;
  let player, native={}, foreground=true, dialog, elements={}, group='xingtian', binding=null;
  let records=new Map(), catalog=[], libraryPromise, databasePromise, generation=0, activeUrl='', activeId='';
  let attached=false, status='使用游戏原配乐', error='', userStopped=false, disposed=false;
  const audio=new Audio(); audio.preload='metadata'; audio.loop=prefs.loop;
  const call=(name,...args)=>{try{return player?.ruffle().callExternalInterface(name,...args);}catch{return null;}};
  const persist=()=>{try{localStorage.setItem(storageKey,JSON.stringify(prefs));}catch{}};
  const control=()=>call('armorMusicControl',['auto','off'].includes(prefs.selection)?prefs.selection:'local',prefs.volume,prefs.loop);
  function database(){
    if(!databasePromise) databasePromise=new Promise((resolve,reject)=>{
      const req=indexedDB.open('armor-music-library',1);
      req.onupgradeneeded=()=>req.result.createObjectStore('tracks',{keyPath:'id'});
      req.onsuccess=()=>resolve(req.result); req.onerror=()=>reject(req.error);
    });
    return databasePromise;
  }
  async function transaction(mode,action){
    const db=await database();return new Promise((resolve,reject)=>{
      const tx=db.transaction('tracks',mode),req=action(tx.objectStore('tracks'));
      tx.oncomplete=()=>resolve(req.result);tx.onerror=()=>reject(tx.error);tx.onabort=()=>reject(tx.error);
    });
  }
  function library(){
    if(!libraryPromise) libraryPromise=Promise.all([
      transaction('readonly',store=>store.getAll()).then(rows=>{records=new Map(rows.map(row=>[row.id,row]));}).catch(()=>{error='浏览器存储不可用，导入的音乐仅在本次打开期间保留。';}),
      fetch('audio-assets/music/catalog.json?v=0.136.0').then(r=>{if(!r.ok)throw new Error();return r.json();}).then(data=>{catalog=data.tracks;}).catch(()=>{error='曲目资料未能加载；仍可导入本地音乐。';})
    ]);
    return libraryPromise;
  }
  function labelFor(id){return records.get(id)?.name||catalog.find(t=>t.id===id)?.title||'本地音乐';}
  function updateStatus(){
    if(!dialog)return;
    elements.now.textContent=prefs.selection==='auto'?'游戏原配乐':prefs.selection==='off'?'背景音乐已关闭':labelFor(prefs.selection);
    elements.status.textContent=error||status;
    elements.status.classList.toggle('music-error',!!error);
    elements.volume.value=String(Math.round(prefs.volume*100));
    elements.volumeValue.textContent=Math.round(prefs.volume*100)+'%';
    elements.loop.checked=prefs.loop;
    elements.replay.disabled=['auto','off'].includes(prefs.selection)||!activeUrl;
    elements.defaultButton.setAttribute('aria-pressed',String(prefs.selection==='auto'));
    elements.off.setAttribute('aria-pressed',String(prefs.selection==='off'));
  }
  function syncPlayback(){
    audio.volume=prefs.volume*.5;audio.muted=!!native.muted;audio.loop=prefs.loop;
    const canPlay=!disposed&&foreground&&native.focused!==false&&native.playing&&(!native.paused||native.preview)&&!userStopped;
    if(!canPlay||prefs.selection==='auto'||prefs.selection==='off'||!activeUrl){
      audio.pause();
      if(activeUrl)status=native.playing?'音乐已暂停':'等待进入对局';
      updateStatus();return;
    }
    if(audio.ended&&!prefs.loop){status='播放结束，可点击重新播放';updateStatus();return;}
    if(audio.paused){
      const expected=generation;
      audio.play().then(()=>{if(expected===generation){status='正在播放 · '+(activeUrl.startsWith('blob:')?'导入音频':'内置配乐');error='';updateStatus();}}).catch(e=>{
        if(expected!==generation||e.name==='AbortError')return;
        error=e.name==='NotAllowedError'?'请点击“重新播放”以启用浏览器音频。':'该音频无法播放，请更换文件。';updateStatus();
      });
    }
    updateStatus();
  }
  function releaseAudio(){audio.pause();audio.removeAttribute('src');audio.load();if(activeUrl.startsWith('blob:'))URL.revokeObjectURL(activeUrl);activeUrl='';activeId='';}
  async function select(id){
    const token=++generation;error='';userStopped=false;
    if(id!=='auto'&&id!=='off'){
      await library();if(token!==generation)return;
      const record=records.get(id)||catalog.find(t=>t.id===id&&t.file);
      if(!record){error='此曲尚未导入音频，请先选择本地文件。';updateStatus();return false;}
      releaseAudio();activeUrl=record.file?(window.armorAssetUrl?.(record.file)||record.file):URL.createObjectURL(record.blob);activeId=id;audio.src=activeUrl;
    }else releaseAudio();
    prefs.selection=id;persist();control();
    status=id==='auto'?'使用游戏原配乐':id==='off'?'背景音乐已关闭；战斗音效保持原设置':'已选择本地音频';
    syncPlayback();renderList();return true;
  }
  function validate(file){
    return new Promise((resolve,reject)=>{
      if(!file.size||file.size>100*1024*1024){reject(new Error('音频不能为空，且每个文件不能超过 100 MB。'));return;}
      const probe=new Audio(),url=URL.createObjectURL(file);
      const timer=setTimeout(()=>finish(new Error('无法读取音频，请使用 MP3、WAV、OGG 或 M4A 文件。')),12000);
      function finish(problem){clearTimeout(timer);probe.onloadedmetadata=null;probe.onerror=null;probe.removeAttribute('src');probe.load();URL.revokeObjectURL(url);problem?reject(problem):resolve();}
      probe.preload='metadata';probe.onloadedmetadata=()=>Number.isFinite(probe.duration)&&probe.duration>0?finish():finish(new Error('音频时长无效。'));
      probe.onerror=()=>finish(new Error('浏览器不支持此文件，请使用 MP3、WAV、OGG 或 M4A 文件。'));probe.src=url;
    });
  }
  async function importFiles(files,slot){
    await library();let count=0,first='';const issues=[];
    for(const file of Array.from(files)){
      try{
        await validate(file);
        const id=slot||'local-'+(crypto.randomUUID?.()||Date.now()+'-'+Math.random().toString(16).slice(2));
        const cue=catalog.find(t=>t.id===id);
        const record={id,name:cue?.title||file.name.replace(/\.[^.]+$/,''),filename:file.name,blob:file,addedAt:Date.now()};
        try{await transaction('readwrite',store=>store.put(record));}catch{issues.push('浏览器无法保存文件，刷新后需要重新导入。');}
        records.set(id,record);count++;if(!first)first=id;
      }catch(e){issues.push(file.name+'：'+e.message);}
      if(slot)break;
    }
    group=slot==='em-victory'?'emperor':slot?'xingtian':'local';
    if(count){await select(first);status='已导入 '+count+' 首音乐。';}
    error=issues.join(' ');renderList();updateStatus();return {count,errors:issues};
  }
  function chooseFile(slot=null){binding=slot;elements.file.multiple=!slot;elements.file.value='';elements.file.click();}
  function button(text,handler,className=''){
    const b=document.createElement('button');b.type='button';b.textContent=text;b.className=className;b.addEventListener('click',handler);return b;
  }
  function renderList(){
    if(!dialog)return;
    const query=elements.search.value.trim().toLocaleLowerCase();
    const rows=group==='local'?Array.from(records.values()).map(r=>({id:r.id,title:r.name,artist:r.filename})):catalog.filter(t=>t.group===group);
    const filtered=rows.filter(r=>(r.title+' '+(r.artist||'')).toLocaleLowerCase().includes(query));
    elements.list.replaceChildren();
    elements.note.textContent=group==='local'?'导入的音频保存在本浏览器中，刷新后仍可选择。':'仅保留刑天主题曲与帝皇专属配乐；点击“游戏原配乐”恢复原版。';
    for(const tab of elements.tabs.children)tab.setAttribute('aria-selected',String(tab.dataset.group===group));
    if(!filtered.length){const p=document.createElement('p');p.className='music-empty';p.textContent=query?'没有匹配的曲目。':'尚未导入音乐。点击“导入本地音频”添加歌曲。';elements.list.append(p);}
    for(const track of filtered){
      const row=document.createElement('article');row.className='music-track';row.dataset.track=track.id;
      if(prefs.selection===track.id)row.classList.add('is-selected');
      const title=document.createElement('strong');title.textContent=track.title;
      const meta=document.createElement('p');meta.className='music-meta';meta.textContent=track.artist||'';
      const badge=document.createElement('span');badge.className='music-badge';badge.textContent=records.has(track.id)?'导入音频':track.file?'已内置':'待导入';
      const copy=document.createElement('div');copy.className='music-track-copy';copy.append(title,badge,meta);
      if(track.note){const note=document.createElement('p');note.className='music-meta';note.textContent=track.note;copy.append(note);}
      if(track.sources?.length){
        const details=document.createElement('details'),summary=document.createElement('summary');summary.textContent='查看原曲来源';details.append(summary);
        for(const source of track.sources){const link=document.createElement('a');link.textContent=source.label;link.href=source.url;link.target='_blank';link.rel='noopener noreferrer';details.append(link);}
        copy.append(details);
      }
      const actions=document.createElement('div');actions.className='music-track-actions';
      if(records.has(track.id)){
        actions.append(button(prefs.selection===track.id?'已选择':'播放',()=>select(track.id),'music-play'));
        actions.append(button('移除',async()=>{try{await transaction('readwrite',s=>s.delete(track.id));}catch{error='未能移除保存的音乐，请重试。';updateStatus();return;}records.delete(track.id);if(prefs.selection===track.id)await select('auto');renderList();}));
      }else if(track.file){actions.append(button(prefs.selection===track.id?'已选择':'播放',()=>select(track.id),'music-play'));actions.append(button('导入音频',()=>chooseFile(track.id)));}
      else actions.append(button('导入音频',()=>chooseFile(track.id),'music-import-track'));
      row.append(copy,actions);elements.list.append(row);
    }
    updateStatus();
  }
  function build(){
    if(dialog)return;
    dialog=document.createElement('dialog');dialog.id='music-library';dialog.setAttribute('aria-labelledby','music-title');
    dialog.innerHTML=`<div class="music-dialog-inner">
      <header><div><p class="music-eyebrow">对局测试 / 音乐</p><h2 id="music-title">背景音乐</h2></div><button type="button" data-close aria-label="关闭音乐库">×</button></header>
      <section class="music-now"><div><span class="music-eyebrow">当前选择</span><strong id="music-now-title"></strong><p id="music-status" role="status" aria-live="polite"></p></div><div class="music-options"><button type="button" id="music-default">游戏原配乐</button><button type="button" id="music-off">关闭音乐</button><button type="button" id="music-replay">重新播放</button></div></section>
      <div class="music-controls"><label>音乐音量 <input id="music-volume" type="range" min="0" max="100" aria-label="背景音乐音量"><output id="music-volume-value"></output></label><label><input id="music-loop" type="checkbox">单曲循环</label><button type="button" id="music-import">导入本地音频</button><input id="music-file" type="file" accept="audio/*,.mp3,.wav,.ogg,.m4a,.aac,.flac" hidden multiple></div>
      <div class="music-filter"><div id="music-tabs" role="tablist" aria-label="曲目分类"></div><input id="music-search" type="search" placeholder="搜索曲名" aria-label="搜索曲名"></div>
      <p id="music-note" class="music-note"></p><div id="music-list" role="region" aria-label="音乐曲目"></div>
      <footer><span>音乐文件仅保存在本机，不会上传。</span><button type="button" data-close>返回测试面板</button><button type="button" id="music-resume">继续游戏</button></footer></div>`;
    document.getElementById('game-shell').append(dialog);
    const find=id=>dialog.querySelector('#music-'+id);
    elements={now:find('now-title'),status:find('status'),volume:find('volume'),volumeValue:find('volume-value'),loop:find('loop'),defaultButton:find('default'),off:find('off'),replay:find('replay'),file:find('file'),search:find('search'),list:find('list'),tabs:find('tabs'),note:find('note')};
    for(const [id,label] of [['local','已导入'],['xingtian','刑天主题曲'],['emperor','帝皇专属']]){
      const b=button(label,()=>{group=id;renderList();});b.dataset.group=id;b.setAttribute('role','tab');elements.tabs.append(b);
    }
    dialog.querySelectorAll('[data-close]').forEach(b=>b.addEventListener('click',close));
    dialog.addEventListener('cancel',e=>{e.preventDefault();close();});
    elements.defaultButton.onclick=()=>select('auto');elements.off.onclick=()=>select('off');
    elements.replay.onclick=()=>{error='';userStopped=false;audio.currentTime=0;syncPlayback();};
    elements.volume.oninput=()=>{prefs.volume=Number(elements.volume.value)/100;persist();control();syncPlayback();};
    elements.loop.onchange=()=>{prefs.loop=elements.loop.checked;persist();control();syncPlayback();};
    find('import').onclick=()=>chooseFile();
    elements.file.onchange=()=>{const files=Array.from(elements.file.files),slot=binding;importFiles(files,slot).catch(e=>{error=e.message;updateStatus();});};
    elements.search.oninput=renderList;
    find('resume').onclick=()=>{close();call('armorTrainingOpen',false);};
    dialog.addEventListener('keydown',e=>e.stopPropagation());
  }
  async function open(){
    build();if(!dialog.open)dialog.showModal();updateStatus();
    await library();if(!dialog.open)return;renderList();elements.search.focus();
  }
  function close(){if(dialog?.open){dialog.close();player?.focus();}}
  audio.addEventListener('ended',()=>{if(!prefs.loop){status='播放结束，可点击重新播放';updateStatus();}});
  audio.addEventListener('error',()=>{if(activeUrl){error='音频读取失败，请重新导入此文件。';userStopped=true;updateStatus();}});
  window.addEventListener('pagehide',()=>{disposed=true;audio.pause();});
  window.addEventListener('pageshow',()=>{disposed=false;syncPlayback();});
  // Ruffle listens above the dialog. Keep search and Escape out of the game.
  window.addEventListener('keydown',e=>{
    if(!dialog?.open)return;e.stopImmediatePropagation();
    if(e.key==='Escape'){e.preventDefault();close();}
  },true);
  window.addEventListener('keyup',e=>{if(dialog?.open)e.stopImmediatePropagation();},true);
  window.armorMusicSync=state=>{native=state||{};if(!native.playing)close();syncPlayback();};
  window.armorMusicOpen=()=>{open().catch(e=>{error=e.message;updateStatus();});};
  window.armorMusicClose=close;
  window.armorMusicDefault=()=>select('auto');
  window.armorMusic={
    attach(value){
      player=value;if(attached)return;attached=true;
      let attempts=0;const timer=setInterval(async()=>{
        if(!player?.armorMusicState){if(++attempts>600)clearInterval(timer);return;}
        clearInterval(timer);native=call('armorMusicState')||{};
        const selected=prefs.selection;
        if(selected!=='auto'&&selected!=='off'){
          const token=generation;await library();if(token!==generation)return;
          if(records.has(selected)||catalog.some(t=>t.id===selected&&t.file)){await select(selected);return;}
          prefs.selection='auto';persist();error='之前选择的音频已不存在，已恢复游戏原配乐。';
        }
        control();syncPlayback();
      },100);
    },
    focus(value){foreground=!!value;syncPlayback();},
    snapshot(){return {selection:prefs.selection,volume:prefs.volume,loop:prefs.loop,dialogOpen:!!dialog?.open,group,tracks:records.size,catalog:catalog.length,bundled:catalog.filter(t=>t.file).length,playing:!audio.paused,position:audio.currentTime,duration:Number.isFinite(audio.duration)?audio.duration:null,activeId,status,error,native:{...native}};}
  };
})();
