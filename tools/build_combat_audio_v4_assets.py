#!/usr/bin/env python3
"""Build eight distinct, transient-led Foley sets; keep speech and music intact."""
from pathlib import Path
import copy, hashlib, json, subprocess, wave
import numpy as np
from build_combat_audio_assets import PROFILES as OLD_PROFILES, source as old_source

ROOT=Path(__file__).resolve().parents[1];OUT=ROOT/'audio-assets/combat-v4';SRC=OUT/'sources';CLIPS=OUT/'clips';SR=44100
PROFILES=copy.deepcopy(OLD_PROFILES)
DETAILS={
 'DT':dict(hits=[14,17,26],bodyRate=.96,metalFile='thud2.wav',material='rock',decay=.18,identity='土石重击、裂地刀、落地碎石'),
 'HX':dict(hits=[12,23,16],bodyRate=1.02,metalFile='clink2.wav',material='water',decay=.17,identity='硬甲拳击、枪锋穿刺、水压爆发'),
 'XA':dict(hits=[24,25,37],bodyRate=.84,metalFile='bong1.wav',material='anvil',decay=.22,identity='沉重斧刃、金属闷击、短促震雷'),
 'EM':dict(hits=[17,14,23],bodyRate=.93,metalFile='bing1.wav',material='gold',decay=.20,identity='厚重拳击、明亮剑锋、宽厚能量冲击'),
 'XT':dict(hits=[10,11,31],bodyRate=1.08,metalFile='clink1_0.wav',material='fire',decay=.145,identity='利落拳掌、火刑剑切击、快枪爆破'),
 'FYA':dict(hits=[22,28,29],bodyRate=1.20,metalFile='clink3.wav',material='wind',decay=.115,identity='短促连踢、轻刀快斩、疾影箭穿透'),
 'JG':dict(hits=[14,26,24],bodyRate=.81,metalFile='thud3.wav',material='machine',decay=.24,identity='机械重拳、钻头咬合、重炮冲击'),
 'XL':dict(hits=[19,25,37],bodyRate=.89,metalFile='thud2.wav',material='arc',decay=.19,identity='低沉刀锋、魔匕突刺、电弧炼狱劈斩')}
for role,p in PROFILES.items():p.update(DETAILS[role])
CONTACTS={
 'DT':['blade','earth','shot'],'HX':['blade','earth','shot'],'XA':['blade','earth','shot'],
 'EM':['blade','seal','finisher','shot'],'XT':['blade','shot','palm'],
 'FYA':['blade','arrow','kick'],'JG':['drill','shot','earth'],
 'XL':['blade','dagger','palm','kick','cleave']}
CACHE={};RECORDS=[]
def source(kind,n):
 if kind=='punch':return SRC/f'punches/hits/hit{n:02d}.mp3.flac'
 if kind=='metal':return SRC/'metal'/n
 if kind=='earth':return SRC/'earth/Earth Element Magic Spell_0.flac'
 if kind=='water':return SRC/f'water/ezwa-water_splash/water_splash-{n:02d}.flac'
 return old_source(kind,n)
def L(kind,n=0,gain=1,rate=1,delay=0,duration=None,hp=65,lp=8500,attack=False):
 return dict(source=str(source(kind,n).relative_to(ROOT)),gain=gain,rate=rate,delay=delay,duration=duration,hp=hp,lp=lp,attack=attack)
def read(spec):
 key=(spec['source'],spec['attack'])
 if key not in CACHE:
  a=np.frombuffer(subprocess.check_output(['ffmpeg','-v','error','-i',str(ROOT/spec['source']),'-f','f32le','-ac','1','-ar',str(SR),'pipe:1']),dtype='<f4').astype(float)
  a-=a.mean();peak=np.max(abs(a));active=np.flatnonzero(abs(a)>peak*.035);assert len(active)
  a=a[max(0,int(active[0])-88):min(len(a),int(active[-1])+1102)]
  if spec['attack']:
   # Remove the recorded lead-in, keeping eight milliseconds before contact.
   contact=int(np.argmax(abs(a[:int(SR*.24)])));a=a[max(0,contact-int(.008*SR)):]
  a*=.72/max(.001,float(np.max(abs(a))));CACHE[key]=a
 a=CACHE[key].copy();r=spec['rate'];a=np.interp(np.arange(0,len(a)-1,r),np.arange(len(a)),a)
 if spec['duration'] is not None:a=a[:round(spec['duration']*SR)]
 # Zero-padding avoids circular wrap-around when filtering short impacts.
 length=len(a);n=1<<(length*2-1).bit_length();f=np.fft.rfftfreq(n,1/SR)
 eq=(1/(1+(spec['hp']/np.maximum(1,f))**4))/(1+(f/spec['lp'])**6)
 a=np.fft.irfft(np.fft.rfft(a,n)*eq,n)[:length]
 fade=min(round(.014*SR),length//4);a[-fade:]*=np.linspace(1,0,fade)
 a[:min(65,length)]*=np.linspace(0,1,min(65,length));return a
def metrics(a):
 peak=float(max(abs(a)));sp=abs(np.fft.rfft(a))**2;f=np.fft.rfftfreq(len(a),1/SR);total=max(1e-12,sp.sum());nz=np.flatnonzero(abs(a)>.005)
 return dict(peak=round(peak,5),rms=round(float(np.sqrt(np.mean(a*a))),5),attackRms=round(float(np.sqrt(np.mean(a[:round(.07*SR)]**2))),5),onsetMs=round(float(nz[0])/SR*1000,2) if len(nz) else None,peakAtMs=round(float(np.argmax(abs(a)))/SR*1000,2),bodyBandRatio=round(float(sp[(f>=220)&(f<=2200)].sum()/total),5),harshBandRatio=round(float(sp[f>6500].sum()/total),5))
def write(path,a):
 assert max(abs(a))<1
 with wave.open(str(path),'wb') as f:f.setnchannels(1);f.setsampwidth(2);f.setframerate(SR);f.writeframes(np.round(a*32767).astype('<i2').tobytes())
def make(role,key,layers,duration,category='release',loop=False):
 length=round(duration*SR);mix=np.zeros(length)
 for spec in layers:
  a=read(spec)
  if loop:a=np.tile(a,int(np.ceil(length/len(a)))+1)
  at=round(spec['delay']*SR);n=min(len(a),length-at)
  if n>0:mix[at:at+n]+=a[:n]*spec['gain']
 t=np.arange(length)/SR
 if category in ['impact','heavy','contact']:
  # Strong, audible midrange attack; short, controlled decay between combos.
  p=PROFILES[role];decay=p['decay']*(1.25 if category!='impact' else 1)
  mix*=np.exp(-np.maximum(0,t-.045)/decay)
  size=1<<(length*2-1).bit_length();f=np.fft.rfftfreq(size,1/SR)
  body=1+.45*np.exp(-.5*(np.log2(np.maximum(1,f)/650)/1.2)**2)
  mix=np.fft.irfft(np.fft.rfft(mix,size)*body,size)[:length]
 mix-=mix.mean();tail=min(round(.028*SR),length//4);mix[-tail:]*=np.linspace(1,0,tail);mix[:65]*=np.linspace(0,1,65)
 targets={'swing':(.43,.095),'prepare':(.45,.085),'release':(.77,.17),'impact':(.86,.24),'heavy':(.89,.25),'contact':(.88,.24),'loop':(.30,.065)}
 peak,rms=targets[category];gain=min(peak/max(.001,max(abs(mix))),rms/max(.001,np.sqrt(np.mean(mix*mix))));mix*=gain
 if category=='heavy':
  # Parallel-style soft saturation adds density to the body of a heavy blow
  # while keeping the original attack peak and a bounded, non-clipped output.
  original=mix.copy();goal=.32 if role in ['XA','EM','JG','XL'] else .29
  for drive in [1.15,1.45,1.8,2.2,2.8,3.5]:
   if np.sqrt(np.mean(mix[:round(.07*SR)]**2))>=goal:break
   mix=np.tanh(original*drive/peak)*(peak/np.tanh(drive))
 if loop:mix[-1]=mix[0]=0
 file=CLIPS/f'{role}_audio_{key}.wav';write(file,mix)
 RECORDS.append(dict(key=file.stem,file=str(file.relative_to(ROOT)),duration=duration,category=category,loop=loop,layers=layers,sha256=hashlib.sha256(file.read_bytes()).hexdigest(),**metrics(mix)));return mix
def material(role,n,gain=.3,delay=.012,duration=.22):
 p=PROFILES[role];r=p['bodyRate'];m=p['material']
 if m=='rock':return [L('impact',f'impactMining_{n%5:03d}',gain,r,delay,duration,200,4800,True),L('earth',gain=gain*.35,rate=1.15,delay=delay+.015,duration=duration,hp=350,lp=3800)]
 if m=='water':return [L('water',n%6+1,gain,1.25,delay,duration,180,5600,True)]
 if m=='anvil':return [L('metal','bong1.wav',gain,.81,delay,duration,220,4800,True)]
 if m=='gold':return [L('metal','bing1.wav',gain*.7,.86,delay,duration,350,5800,True),L('fx','shieldhit.wav',gain*.4,1.02,delay,.18,100,3200,True)]
 if m=='fire':return [L('scifi','thrusterFire_001',gain*.7,1.2,delay,duration,300,4300,True)]
 if m=='wind':return [L('swish',2,gain*.7,1.4,delay,min(duration,.14),450,6200)]
 if m=='machine':return [L('metal','thud3.wav',gain,.8,delay,duration,180,4200,True),L('scifi','engineCircular_001',gain*.35,.85,delay+.018,duration,190,2200)]
 return [L('fx','spark.wav',gain*.65,.84,delay,duration,350,4300,True)]
def contact_layers(role,n,kind='punch',heavy=False):
 p=PROFILES[role];r=p['bodyRate'];kick=kind=='kick';blade=kind in ['blade','dagger','cleave'];big=heavy or kind in ['earth','cleave','finisher','shot']
 # A dry contact crack, body thump and armor/material layer have separate jobs.
 layers=[L('punch',p['hits'][(n+(1 if kick else 0))%3],1,r*(.94 if kick else 1),duration=.28 if not big else .42,hp=100,lp=7200,attack=True),
  L('impact',f'impactPunch_heavy_{(n+2)%5:03d}',.55 if kick else .42,r,.002,.23,75,2200,True),
  L('metal',p['metalFile'],.32 if not blade else .58,r,.005,.18 if not big else .29,250,5700,True)]
 layers+=material(role,n,.38 if big else .23,duration=.30 if big else .18)
 if blade:layers.append(L('clash',(n*3+list(PROFILES).index(role))%10+1,.48,r*(1.3 if kind=='dagger' else 1),.003,.17 if kind=='dagger' else .30,450,6500,True))
 if kind in ['shot','arrow','seal','finisher','cleave']:layers.append(L('scifi','explosionCrunch_00'+str(n%3),.55 if kind!='arrow' else .27,r,.008,.38,110,3600,True))
 if kind=='drill':layers.append(L('scifi','engineCircular_001',.55,.84,.012,.38,180,3600,True))
 if big:layers.append(L('scifi','lowFrequency_explosion_001',.28,r,.009,.35,60,750,True))
 return layers
def release_layers(role,kind,n=0):
 p=PROFILES[role];r=p['bodyRate'];base=material(role,n,.24,0,.24)
 if kind in ['blade','dagger','cleave']:
  base += [L('swish',p['air'][n%5],.6,r,0,.19,250,7000),L('sword',(n*3+list(PROFILES).index(role))%10+1,.95,r*(1.18 if kind=='dagger' else 1),0,.28 if kind!='cleave' else .42,180,6200,True)]
  if kind=='cleave':base += [L('fx','spark.wav',.25,.8,.018,.30,220,4000,True),L('scifi','lowFrequency_explosion_001',.40,.86,.02,.55,60,900,True)]
 elif kind in ['earth','palm','combo','kick']:
  base += [L('swish',p['air'][n%5],.75,r,0,.20,180,6000),L('fx','groundhit.wav',.25,r,.008,.24,160,3000,True)]
  if kind=='earth':base+=material(role,n,.45,.015,.36)
 elif kind=='drill':base += [L('scifi','engineCircular_001',.9,.84,0,.48,150,3600,True),L('metal','clink2.wav',.35,.8,0,.18,500,5000,True)]
 elif kind in ['shot','arrow']:
  laser='laserSmall_003' if role in ['XT','FYA'] else 'laserLarge_004'
  base += [L('scifi',laser,.72,r,0,.33,150,6200,True),L('scifi','explosionCrunch_000',.35 if kind=='arrow' else .65,r,.004,.33,100,3300,True)]
 elif kind in ['teleport','dash']:
  base += [L('fx','teleport_1.wav',.65,1.12,0,.36,180,4800),L('swish',3,.7,1.3,0,.22,250,6500)]
 elif kind in ['shield','seal','transform']:
  base += [L('fx','shieldhit.wav',.65,r,0,.42,110,3500,True),L('fx','charge.wav',.26,r,.035,.42,220,3800)]
 else:base += [L('fx','deathboom.wav',.7,r,0,.65,80,3600,True),L('scifi','lowFrequency_explosion_001',.35,r,.01,.60,60,1100,True),L('clash',6,.45,r,.006,.32,400,5800,True)]
 return base
def main():
 CLIPS.mkdir(parents=True,exist_ok=True)
 for role,p in PROFILES.items():
  for kind in ['p','k']:
   for combo in range(1,6):
    duration=(.14 if kind=='p' else .18)+(combo-1)*.008+(1-p['bodyRate'])*.10
    make(role,f'swing_{kind}{combo}',[L('swish',p['air'][(combo-1+(2 if kind=='k' else 0))%5],1,p['bodyRate']*(1+(combo-3)*.025),duration=duration,hp=240,lp=6500)],duration,'swing')
  for n in range(3):
   make(role,'impact'+('_'+str(n) if n else ''),contact_layers(role,n),.25+(1-p['bodyRate'])*.15,'impact')
   make(role,'kick_impact_'+str(n),contact_layers(role,n,'kick'),.29+(1-p['bodyRate'])*.15,'impact')
   make(role,'skill_impact_'+str(n),contact_layers(role,n,'earth',True),.46,'contact')
   if n<2:
    make(role,'melee_'+str(n),[L('swish',p['air'][n],1,p['bodyRate'],duration=.18,hp=220,lp=6200)],.18,'swing')
    make(role,'received_'+str(n),contact_layers(role,n),.23,'impact')
  for kind,key in [('punch','heavy'),('kick','heavy_k')]:make(role,key,contact_layers(role,2,kind,True),.39+(1-p['bodyRate'])*.15,'heavy')
  for kind in CONTACTS[role]:
   for n in range(2):make(role,f'contact_{kind}_{n}',contact_layers(role,n,kind),.38 if kind in ['dagger','kick','arrow'] else .60 if kind in ['cleave','finisher'] else .48,'contact')
  make(role,'dodge',[L('swish',p['air'][1],1,1.22,duration=.22,hp=220,lp=6000)],.24,'swing')
  for slot,kind in enumerate(p['skills']):
   dur=.18 if kind in ['blade','dagger','kick','drill'] else .28 if kind in ['shot','arrow','earth','palm','combo','dash','teleport'] else .46
   prep=material(role,slot,.20,0,dur)+[L('fx','charge.wav',.22,p['bodyRate'],duration=dur,hp=220,lp=3200)]
   if kind in ['blade','dagger','drill']:prep=[L('metal',p['metalFile'],.6,1.1,duration=dur,hp=400,lp=4800)]
   make(role,'prepare_'+str(slot),prep,dur,'prepare')
   duration=.32 if kind in ['blade','dagger','kick'] else .48 if kind in ['shot','arrow','earth','palm','combo','drill','dash','teleport'] else .72 if kind in ['shield','seal','transform'] else .92
   make(role,'release_'+str(slot),release_layers(role,kind,slot),duration)
  if role in ['XT','FYA','JG']:
   for n,kind in enumerate({'XT':['palm','blade','shot'],'FYA':['kick','blade','arrow'],'JG':['earth','drill','shot']}[role]):make(role,'finisher_'+str(n),release_layers(role,kind,n),.48+n*.1)
  if role=='EM':
   make(role,'pulse',release_layers(role,'shot'),.46)
   make(role,'guard_hit',[L('metal','bing1.wav',.7,.95,duration=.26,hp=240,lp=6000,attack=True),L('fx','shieldhit.wav',.45,.93,duration=.32,hp=140,lp=3500,attack=True)],.38,'contact')
   make(role,'charge_loop',[L('fx','shieldloop.wav',.65,1,hp=180,lp=2600),L('fx','crackleelectricityloop.wav',.12,1,hp=280,lp=3500)],1,'loop',True)
   for n,key in enumerate(['gate_open','gate_pass','sword','element_0','element_1','element_2','element_3','element_4']):
    kind='teleport' if n<2 else 'blade' if n==2 else ['earth','shot','blade','palm','cleave'][n-3]
    make(role,'phase_'+key,release_layers(role,kind,n),.55 if n<3 else .72)
  print(role,len([r for r in RECORDS if r['key'].startswith(role+'_')]),flush=True)
 old=json.loads((ROOT/'audio-assets/combat-v3/manifest.json').read_text());assert {r['key'] for r in old['clips']} <= {r['key'] for r in RECORDS}
 # Audition pairs use the corresponding in-game per-event levels, same master.
 preview=[];pairs=[]
 for role in PROFILES:
  for version in ['combat-v3','combat-v4']:
   block=np.zeros(round(2.7*SR))
   for key,at in [('swing_p1',.08),('impact',.19),('swing_k3',.65),('kick_impact_1' if version=='combat-v4' else 'impact_1',.78),('release_0',1.36),('contact_'+CONTACTS[role][0]+'_0' if version=='combat-v4' else 'skill_impact_0',1.47),('heavy',2.10)]:
    with wave.open(str(ROOT/'audio-assets'/version/'clips'/f'{role}_audio_{key}.wav'),'rb') as f:a=np.frombuffer(f.readframes(f.getnframes()),dtype='<i2').astype(float)/32768
    gain=(.62 if 'swing' in key else 1.05 if 'release' in key else 1.25) if version=='combat-v4' else .9 if 'swing' in key else 1.05
    offset=round(at*SR);length=min(len(a),len(block)-offset);block[offset:offset+length]+=a[:length]*gain*.62
   block=.92*np.tanh(block/.92);preview.append(block)
  pairs.append(dict(role=role,name=PROFILES[role]['name'],beforeStart=len(pairs)*5.4,afterStart=len(pairs)*5.4+2.7))
 write(OUT/'before-after.wav',np.concatenate(preview))
 write(OUT/'combat-preview.wav',np.concatenate(preview[1::2]))
 manifest=dict(version='0.132.0',sampleRate=SR,channels=1,format='16-bit PCM',profiles=PROFILES,contactKinds=CONTACTS,clips=RECORDS,preview=pairs,preserved=['炎龙原声音','风鹰原声音','原有人声','背景音乐'],sources='SOURCES.json')
 (OUT/'manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n');print('total',len(RECORDS))
if __name__=='__main__':main()
