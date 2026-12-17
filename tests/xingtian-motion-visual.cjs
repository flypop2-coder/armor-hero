const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const out=path.resolve('build/xingtian-motion-v2-qa'),report={checks:[],errors:[],bounds:{}};let b,p;
function check(name,ok,detail){report.checks.push({name,passed:!!ok,detail});if(!ok)throw Error(name+': '+JSON.stringify(detail));}
(async()=>{
 b=await chromium.launch({headless:true,channel:'chrome'});p=await b.newPage({viewport:{width:960,height:720}});p.on('pageerror',e=>report.errors.push(String(e)));
 const c=(n,...a)=>p.evaluate(([n,a])=>player.ruffle().callExternalInterface(n,...a),[n,a]),state=()=>c('armorState');
 async function load(url){await p.goto(url);await p.locator('#campaign-intro-close').click();await p.waitForFunction(()=>window.player?.armorState,null,{timeout:60000});}
 async function select(index){await c('armorSelect',index,'story',1,1);await p.waitForTimeout(800);await c('armorTrainingClear');await c('armorTrainingMonster','bull2',3,1);await c('armorTestSetup');await c('armorTestPosition',310);await c('armorTestEnemyPosition',850);await p.waitForTimeout(120);}
 for(const [key,url] of [['before','http://127.0.0.1:61144/?test'],['after','http://127.0.0.1:61144/build/xingtian-motion-v2-qa/preview.html?test']]){
  await load(url);await select(9);const a=await c('armorCombatAudit');report.bounds[key]=a.controllers.find(r=>r.id==='XL');await p.screenshot({path:path.join(out,'XL-size-'+key+'.png')});
 }
 const a=report.bounds.before,z=report.bounds.after;check('Shura artwork is uniformly 12 percent larger',Math.abs(z.artwork.h/a.artwork.h-1.12)<.005&&Math.abs(z.artwork.w/a.artwork.w-1.12)<.005,{before:a.artwork,after:z.artwork});
 check('Shura body collision geometry is unchanged',Math.abs(a.body.w-z.body.w)<.01&&Math.abs(a.body.h-z.body.h)<.01,{before:a.body,after:z.body});
 for(const [index,id] of [[6,'XT'],[7,'FYA'],[8,'JG'],[9,'XL']]){
  await select(index);const r=await p.locator('ruffle-player').boundingBox();await p.mouse.click(r.x+r.width*.7,r.y+r.height*.65);
  await p.keyboard.down('a');await p.waitForTimeout(180);await p.keyboard.up('a');await p.waitForTimeout(200);
  check(id+' turns left with actual keyboard',(await state()).p1.dir===-1);
  await c('armorTestEnemyPosition',100);const before=(await state()).p1.enemies[0].hp;check(id+' left-facing skill casts',await c('armorSkill',0));await p.waitForTimeout(480);await p.screenshot({path:path.join(out,id+'-left-skill.png')});
  await p.waitForFunction(()=>{let s=player.ruffle().callExternalInterface('armorState');return s.p1.action==='stand'&&s.xingtianEffects.length===0;},null,{timeout:8000});
  check(id+' left-facing skill still hits and cleans up',(await state()).p1.enemies[0].hp<before);
 }
 await c('armorSelect',5,'story',1,24);await p.waitForTimeout(800);await c('armorTrainingOpen',true);await p.waitForTimeout(100);
 const r=await p.locator('ruffle-player').boundingBox(),scale=Math.min(r.width/660,r.height/460);
 await p.mouse.click(r.x+(r.width-660*scale)/2+556*scale,r.y+(r.height-460*scale)/2+126*scale);await p.waitForTimeout(100);
 check('test panel final selection reports nine',(await c('armorTrainingStages')).levels[23].shadowEnemies===9);await p.screenshot({path:path.join(out,'nine-shadow-selector.png')});
 check('no visual runtime errors',report.errors.length===0,report.errors);report.passed=true;
})().catch(e=>{report.failure=String(e);report.passed=false;process.exitCode=1;console.error(e);}).finally(async()=>{fs.writeFileSync(path.join(out,'visual-tests.json'),JSON.stringify(report,null,2)+'\n');console.log(JSON.stringify(report));if(b)await b.close();});
