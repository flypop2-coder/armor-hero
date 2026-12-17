const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const out=path.resolve('build/dark-final-frame-qa');const report={checks:[],errors:[],skills:[],probes:{}};let b,p;
function check(name,ok,detail){report.checks.push({name,passed:!!ok,detail});if(!ok)throw new Error(name+': '+JSON.stringify(detail));}
(async()=>{
 b=await chromium.launch({headless:true,channel:'chrome'});p=await b.newPage({viewport:{width:960,height:720}});
 p.on('pageerror',e=>report.errors.push(String(e)));p.on('console',m=>{if(m.type()==='error'&&!m.text().includes('404'))report.errors.push(m.text());});
 const c=(n,...a)=>p.evaluate(([n,a])=>player.ruffle().callExternalInterface(n,...a),[n,a]);
 const load=async file=>{await p.goto('http://127.0.0.1:61144/build/dark-final-frame-qa/'+file+'?test');await p.locator('#campaign-intro-close').click();await p.waitForFunction(()=>window.player?.armorCampaignTestDarkAction,null,{timeout:60000});};
 const guardian=async level=>{
  await c('armorBack');await c('armorSelect',1,'story',1,level);await p.waitForFunction(()=>player.ruffle().callExternalInterface('armorCampaignState').phase==='normal');
  await c('armorTestNextStage');await c('armorCampaignTestEnd');
  await p.waitForFunction(()=>{const r=player.ruffle(),s=r.callExternalInterface('armorCampaignState');if(s.phase==='finale-wait')r.callExternalInterface('armorCampaignTestEnd');return s.phase==='guardian';},null,{timeout:15000});
 };
 // Exercise the actual native filter reset immediately, before a later frame
 // can repair it. The baseline must fail so this catches the old blind spot.
 for(const revision of ['before','after']){
  await load('probe-'+revision+'.html');await guardian(1);await c('armorTestSetup');
  const dark=await c('armorDarkTerminalProbe',true),normal=await c('armorDarkTerminalProbe',false);
  const tail=await c('armorDarkTailProbe');report.probes[revision]={dark,normal,tail};
  if(revision==='before'){
   check('baseline exposes the synchronous action/filter-reset gap',dark.dark&&dark.complete&&!dark.transitionGray&&!dark.completeGray,dark);
   check('baseline loses projectile terminal-effect ownership',tail.called&&!tail.gray&&tail.owner==='',tail);
  }else{
   check('new action is gray before the next role tick',dark.transitionGray,dark);
   check('native flash stays gray while active',dark.flashGray,dark);
   check('native terminal filter clear retains monochrome immediately',dark.complete&&dark.completeGray&&dark.filterCount===1,dark);
   check('projectile terminal callback passes its owner to spawned effects',tail.called&&tail.gray&&tail.owner==='FY',tail);
  }
  check(revision+' normal player retains native color behavior',!normal.dark&&!normal.transitionGray&&!normal.completeGray&&normal.filterCount===0,normal);
 }
 // Final artifact: sample every rendered action frame, including the real
 // terminal frame and the following idle interval, rather than 100ms polls.
 await load('preview.html');check('production 0.130.5 loads',(await c('armorState')).version==='0.130.5');
 for(const level of [1,2]){
  await guardian(level);const armor=(await c('armorCampaignState')).fighters[0].armor;
  const actions=armor==='FY'?['sk_p1','sk_p2','sk_p3','sk_p4','sk_p4_2','sk_p5','sk_k1','sk_k2','sk_k3','sk_k5','sk_fdfk','sk_quan1','sk_turn_k','sk_turn_p','sk_yangyan2','sk_p_dash','sk_jump_k','sk_jump_p','sk_s1','sk_s2','sk_s3']:['sk_s1','sk_s2','sk_s3','sk_biao'];
  for(const action of actions){
   await c('armorTrainingRestore',1);await c('armorTestSetup');await c('armorTestPosition',120);await c('armorTestEnemyPosition',430);
   const start=await c('armorCampaignTestDarkAction',action);
   check(armor+' starts '+action,start.fighters[0].action===action,start.fighters[0]);
   const samples=await p.evaluate(({armor,action})=>new Promise((resolve,reject)=>{
    const t=performance.now();let samples=[],last='',endedAt=0;
    function sample(){const s=player.ruffle().callExternalInterface('armorCampaignState'),f=s.fighters[0];
     const a=s.visuals.active.find(v=>v.kind==='action'&&v.clip===armor+'_'+action);
     const current=a||s.visuals.active.find(v=>v.kind==='action'&&v.armor===armor);
     const row={action:f.action,clip:current?.clip,frame:current?.frame||f.frame,total:current?.totalFrames||0,visuals:s.visuals.active};
     const key=JSON.stringify(row);if(key!==last){samples.push(row);last=key;}
     // Native aerial kicks transition to their landing clip before the
     // authored timeline ends; include that actual recovery's final frame.
     if(current&&current.frame===current.totalFrames&&!endedAt)endedAt=performance.now();
     if(endedAt&&performance.now()-endedAt>=250){player.ruffle().suspend();resolve(samples);return;}
     if(performance.now()-t>14000){reject(new Error('Missed terminal frame '+armor+' '+action+' '+JSON.stringify(row)));return;}
     requestAnimationFrame(sample);
    }sample();
   }),{armor,action});
   check(armor+' '+action+' renders its terminal/recovery frame in monochrome',samples.some(s=>s.clip===armor+'_'+action)&&samples.some(s=>s.total>0&&s.frame===s.total)&&samples.every(s=>s.visuals.every(v=>v.gray)),samples.map(s=>({clip:s.clip,frame:s.frame,total:s.total,nonGray:s.visuals.filter(v=>!v.gray)})));
   report.skills.push({armor,action,samples});
   if(action.startsWith('sk_s')||action==='sk_quan1_super'||action==='sk_p4_2'){
    await p.waitForTimeout(60);await p.locator('ruffle-player').evaluate(el=>el.shadowRoot?.querySelector('#play-button')?.style.setProperty('display','none','important'));
    await p.screenshot({path:path.join(out,armor+'-'+action+'-terminal.png')});
   }
   await p.evaluate(()=>player.ruffle().resume());
   console.log(armor+' '+action+' passed ('+samples.length+' frame states)');
  }
 }
 // Mixed scenes and simultaneous dark opponents exercise ownership isolation.
 for(const [mode,level,total] of [['story',5,4],['story',20,7],['double',20,9]]){
  await c('armorBack');await c('armorSelect',1,mode,0,level);await p.waitForFunction(()=>player.ruffle().callExternalInterface('armorCampaignState').phase==='arena');
  await p.waitForTimeout(3600);const s=await c('armorCampaignState'),audit=await c('armorCombatAudit');
  check(mode+' level '+level+' retains dark-only roster and counts',s.arenaTotal===total&&s.enemyBirths.length===0&&audit.enemies.every(e=>s.fighters.some(f=>f.name===e.name)),{total:s.arenaTotal,enemies:audit.enemies.length});
  check(mode+' simultaneous dark visuals remain gray',s.visuals.active.every(v=>v.gray)&&s.fighters.some(f=>f.attacks>0),s.visuals.active);
  await c('armorSetPaused',true);await p.waitForTimeout(100);check('pause retains grayscale',(await c('armorCampaignState')).visuals.active.every(v=>v.gray));await c('armorSetPaused',false);
 }
 await c('armorBack');await c('armorSelect',1,'pk',0);await p.waitForTimeout(350);await c('armorTestSetup');await c('armorTestAction','sk_s2');await p.waitForTimeout(250);
 check('normal PvP remains outside dark ownership',(await c('armorCampaignState')).visuals.history.length===0);
 await p.screenshot({path:path.join(out,'normal-player-color.png')});
 check('no JavaScript or AVM2 errors',report.errors.length===0,report.errors);report.passed=true;
})().catch(async e=>{console.error(e);report.passed=false;report.failure=String(e);process.exitCode=1;if(p){try{report.state=await p.evaluate(()=>player.ruffle().callExternalInterface('armorCampaignState'));await p.screenshot({path:path.join(out,'failure.png')});}catch{}}}).finally(async()=>{
 fs.writeFileSync(path.join(out,'runtime-tests.json'),JSON.stringify(report,null,2)+'\n');console.log(JSON.stringify({passed:report.passed,checks:report.checks.length,skills:report.skills.length,probes:report.probes,errors:report.errors,failure:report.failure}));if(b)await b.close();
});
