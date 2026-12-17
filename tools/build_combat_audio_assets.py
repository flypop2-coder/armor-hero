#!/usr/bin/env python3
"""Mix downloaded CC0 Foley into eight armor-specific combat sound sets.

Only source recordings are mixed/resampled/EQ'd. Speech and music are untouched.
Every clip retains a source recipe, onset/RMS/peak metrics and an SHA-256 hash.
"""
from pathlib import Path
import hashlib,json,subprocess,wave
import numpy as np

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'audio-assets/combat-v3';SRC=OUT/'sources';CLIPS=OUT/'clips'
SR=44100
PROFILES={
 'DT':dict(name='地虎',rate=.91,metal=.40,body=.95,air=[5,7,9,6,10],texture='earth',skills=['blade','blade','earth','shot']),
 'HX':dict(name='黑犀',rate=.96,metal=.50,body=.72,air=[6,9,7,11,8],texture='water',skills=['blade','shot','earth','shot']),
 'XA':dict(name='雪獒',rate=.83,metal=.95,body=.90,air=[9,10,12,8,13],texture='metal',skills=['blade','blade','earth','shot']),
 'EM':dict(name='帝皇',rate=.94,metal=.80,body=.80,air=[7,8,10,11,12],texture='light',skills=['blade','seal','finisher','shot','transform','finisher']),
 'XT':dict(name='刑天',rate=1.06,metal=.75,body=.74,air=[3,5,6,8,7],texture='fire',skills=['blade','shot','palm','teleport','finisher']),
 'FYA':dict(name='飞影',rate=1.24,metal=.42,body=.52,air=[1,2,3,4,6],texture='wind',skills=['blade','arrow','kick','dash','finisher']),
 'JG':dict(name='金刚',rate=.80,metal=.86,body=1.0,air=[8,9,11,12,13],texture='drill',skills=['drill','shot','earth','shield','finisher']),
 'XL':dict(name='修罗',rate=.88,metal=.92,body=.87,air=[6,8,10,12,9],texture='electric',skills=['blade','dagger','combo','teleport','cleave'])
}
CACHE={};RECORDS=[]
def source(kind,n=0):
 if kind=='swish':return SRC/f'swishes/swishes/swish-{n}.wav'
 if kind=='sword':return SRC/f'sword-attacks/sword - StarNinjas/sword.{n}.ogg'
 if kind=='clash':return SRC/f'sword-clashes/sword_clash.{n}.ogg'
 if kind=='fx':return SRC/n
 if kind=='impact':return ROOT/f'audio-assets/v1/sources/impact/Audio/{n}.ogg'
 return ROOT/f'audio-assets/v1/sources/scifi/Audio/{n}.ogg'
def read(path):
 key=str(path)
 if key not in CACHE:
  data=subprocess.check_output(['ffmpeg','-v','error','-i',key,'-f','f32le','-ac','1','-ar',str(SR),'pipe:1'])
  a=np.frombuffer(data,dtype='<f4').astype(np.float64);a-=np.mean(a)
  peak=float(np.max(np.abs(a)));assert peak>.0001,(key,'silent source')
  active=np.flatnonzero(np.abs(a)>max(.001,peak*.018));a=a[max(0,int(active[0])-int(SR*.002)):min(len(a),int(active[-1])+int(SR*.025))]
  # Bring source recordings to a common level before preserving mix ratios.
  a*=min(2,.72/max(.001,float(np.max(np.abs(a)))))
  CACHE[key]=a
 return CACHE[key].copy()
def layer(kind,n=0,gain=1,rate=1,delay=0,duration=None,start=0):
 return dict(source=str(source(kind,n).relative_to(ROOT)),gain=gain,rate=rate,delay=delay,duration=duration,start=start)
def make(role,key,layers,duration,peak=.7,rms=.14,loop=False):
 length=round(duration*SR);mix=np.zeros(length)
 for spec in layers:
  a=read(ROOT/spec['source']);start=round(spec['start']*SR);a=a[start:]
  if spec['duration'] is not None:a=a[:round(spec['duration']*SR)]
  if len(a)<2:raise ValueError(spec)
  speed=spec['rate'];a=np.interp(np.arange(0,len(a)-1,speed),np.arange(len(a)),a)
  if loop:a=np.tile(a,int(np.ceil(length/len(a)))+1)
  at=round(spec['delay']*SR);n=min(len(a),length-at)
  if n>0:mix[at:at+n]+=a[:n]*spec['gain']
 # Remove subsonic noise and soften the scratchiest high frequencies.
 freq=np.fft.rfftfreq(length,1/SR);spectrum=np.fft.rfft(mix)
 eq=(freq/np.maximum(1,np.sqrt(freq*freq+45**2)))/(1+(freq/12500)**4)
 mix=np.fft.irfft(spectrum*eq,n=length);mix-=mix.mean()
 if loop:
  # Gentle zero-crossing boundaries avoid clicks in the held charge loop.
  fade=round(.006*SR);ramp=np.sin(np.linspace(0,np.pi/2,fade))**2
  mix[:fade]*=ramp;mix[-fade:]*=ramp[::-1]
 else:
  fade_in=min(round(.002*SR),length//10);fade_out=min(round(.035*SR),length//5)
  mix[:fade_in]*=np.linspace(0,1,fade_in);mix[-fade_out:]*=np.linspace(1,0,fade_out)
 raw_peak=float(np.max(np.abs(mix)));raw_rms=float(np.sqrt(np.mean(mix*mix)));assert raw_peak>0
 gain=min(peak/raw_peak,rms/max(.001,raw_rms));mix*=gain
 if loop:mix[-1]=mix[0]
 pcm=np.round(mix*32767).astype('<i2');path=CLIPS/f'{role}_audio_{key}.wav'
 with wave.open(str(path),'wb') as f:f.setnchannels(1);f.setsampwidth(2);f.setframerate(SR);f.writeframes(pcm.tobytes())
 nz=np.flatnonzero(np.abs(mix)>.005)
 record=dict(key=path.stem,file=str(path.relative_to(ROOT)),duration=duration,peak=round(float(np.max(np.abs(mix))),5),rms=round(float(np.sqrt(np.mean(mix*mix))),5),onsetMs=round(float(nz[0])/SR*1000,2) if len(nz) else None,loop=loop,layers=layers,sha256=hashlib.sha256(path.read_bytes()).hexdigest())
 RECORDS.append(record);return mix
def texture(p,gain=.2,delay=0):
 t=p['texture'];r=p['rate']
 if t=='earth':return layer('impact','impactWood_heavy_000',gain,r,delay)
 if t=='water':return layer('scifi','slime_000',gain,r,delay,.45)
 if t=='metal':return layer('clash',4,gain,r,delay,.45)
 if t=='light':return layer('fx','shieldhit.wav',gain,1.1,delay,.5)
 if t=='fire':return layer('scifi','thrusterFire_001',gain,1.12,delay,.45)
 if t=='wind':return layer('swish',2,gain,1.3,delay,.3)
 if t=='drill':return layer('scifi','engineCircular_001',gain,.86,delay,.6)
 return layer('fx','crackleelectricityloop.wav',gain,.86,delay,.45)
def release_layers(role,p,kind,n=0):
 r=p['rate']*(.94+min(8,n)*.035);shift=(n%3)*.025
 if kind in ['blade','dagger','cleave']:
  return [layer('swish',p['air'][n%5],.48,r,0,.35),layer('sword',(n*3+list(PROFILES).index(role))%10+1,.88,r,shift,.48),texture(p,.3,.025)]+([layer('fx','spark.wav',.28,.85,.06),layer('scifi','lowFrequency_explosion_001',.35,.8,.08,.8)] if kind=='cleave' else [])
 if kind in ['earth','palm','combo']:
  return [layer('swish',p['air'][2],.40,r,0,.24),layer('impact','impactSoft_heavy_001',.85,r,.018),layer('fx','groundhit.wav',.62,r,.025),texture(p,.32,.02)]
 if kind=='kick':return [layer('swish',4,.75,1.18),layer('swish',8,.35,1.32,.04,.36),layer('scifi','forceField_002',.18,1.3,.04,.3)]
 if kind=='drill':return [layer('scifi','engineCircular_001',.65,.86,0,.65),layer('clash',7,.40,.85),layer('fx','continuousspark.wav',.2,.85,.04),texture(p,.2,.08)]
 if kind in ['shot','arrow']:
  laser='laserSmall_003' if role in ['XT','FYA'] else 'laserLarge_001' if role=='EM' else 'laserLarge_004'
  return [layer('scifi',laser,.75,r,0,.65),layer('fx','spark.wav',.22,r),texture(p,.3,.025),layer('scifi','lowFrequency_explosion_000',.12 if kind=='arrow' else .30,r,.025,.6)]
 if kind in ['teleport','dash']:
  return [layer('fx','teleport_1.wav',.7,r,0,.6),layer('swish',3,.45,1.2),texture(p,.18,.04)]
 if kind in ['shield','seal','transform']:
  if kind=='transform':return [layer('fx','chargestart.wav',.5,r,0,.8),layer('scifi','lowFrequency_explosion_000',.28,r,.05,.8),texture(p,.30,.04)]
  if kind=='seal':return [layer('fx','charge.wav',.42,r,0,.75),layer('fx','shieldhit.wav',.4,r,.025,.7),texture(p,.18,.045)]
  return [layer('fx','shieldhit.wav',.65,r,0,.7),layer('fx','shieldloop.wav',.24,r,.035,.55),texture(p,.25,.045)]
 return [layer('fx','deathboom.wav',.55,r,0,1.2),layer('scifi','lowFrequency_explosion_001',.42,r,.018,1.2),layer('clash',6,.50,r,.025),texture(p,.30,.06)]
def main():
 CLIPS.mkdir(parents=True,exist_ok=True)
 for role,p in PROFILES.items():
  r=p['rate']
  for kind in ['p','k']:
   for combo in range(1,6):
    rate=r*(1+(combo-3)*.035);dur=(.17 if kind=='p' else .22)+(combo-1)*.014+(1-r)*.10
    make(role,f'swing_{kind}{combo}',[layer('swish',p['air'][(combo-1+(2 if kind=='k' else 0))%5],.9,rate,0,dur*rate),texture(p,.065)],dur,.48,.105)
  for n in range(3):
   hit=[layer('impact',f'impactSoft_heavy_{n:03d}',p['body'],r),layer('impact',f'impactMetal_medium_{n:03d}',p['metal']*.62,r,.006),texture(p,.20,.009)]
   make(role,'impact'+('_'+str(n) if n else ''),hit,.34+n*.025,.71,.17)
   heavy=hit+[layer('fx','groundhit.wav',.35,r,.008),layer('scifi',f'explosionCrunch_{n:03d}',.24,r,.012,.5)]
   make(role,'skill_impact_'+str(n),heavy,.62+n*.04,.73,.16)
   if n==0:make(role,'heavy',heavy+[layer('clash',5,.35,r,.018)],.52,.74,.18)
   if n<2:
    make(role,'melee_'+str(n),[layer('swish',p['air'][n],.9,r),texture(p,.08)],.23,.48,.105)
    make(role,'received_'+str(n),[layer('impact',f'impactSoft_heavy_{n+2:03d}',.8,r),layer('impact',f'impactMetal_light_{n:03d}',.55,r,.005)],.28,.60,.14)
  make(role,'dodge',[layer('swish',p['air'][1],.8,1.18),texture(p,.18)],.32,.53,.105)
  for slot,kind in enumerate(p['skills']):
   dur=.26 if kind in ['blade','dagger','kick','drill'] else .38 if kind in ['shot','arrow','earth','palm','combo','dash','teleport'] else .62
   prep=[layer('fx','charge.wav',.18 if kind=='blade' else .4,r*(.94+slot*.055),0,dur),texture(p,.18,slot*.003)]
   if kind in ['blade','dagger','drill']:prep.append(layer('clash',slot+2,.18,1.12,0,.2))
   make(role,'prepare_'+str(slot),prep,dur,.48,.095)
   duration=.48 if kind in ['blade','dagger','kick'] else .68 if kind in ['shot','arrow','earth','palm','combo','drill','dash','teleport'] else .95 if kind in ['shield','seal','transform'] else 1.25
   make(role,'release_'+str(slot),release_layers(role,p,kind,slot),duration,.72,.15)
  if role in ['XT','FYA','JG']:
   modes={'XT':['palm','blade','shot'],'FYA':['kick','blade','arrow'],'JG':['earth','drill','shot']}[role]
   for n,kind in enumerate(modes):make(role,'finisher_'+str(n),release_layers(role,p,kind,n)+[layer('scifi','lowFrequency_explosion_001',.2+n*.08,r,.025,.75)],.65+n*.15,.74,.17)
  if role=='EM':
   make(role,'pulse',release_layers(role,p,'shot'),.70,.72,.16)
   make(role,'guard_hit',[layer('clash',8,.7,.92),layer('fx','shieldhit.wav',.65,.95),layer('fx','spark.wav',.16)],.48,.70,.15)
   make(role,'charge_loop',[layer('fx','shieldloop.wav',.45,1),layer('fx','crackleelectricityloop.wav',.16,1)],1,.34,.08,True)
   for n,key in enumerate(['gate_open','gate_pass','sword','element_0','element_1','element_2','element_3','element_4']):
    kind='teleport' if n<2 else 'blade' if n==2 else ['earth','shot','blade','palm','cleave'][n-3]
    make(role,'phase_'+key,release_layers(role,p,kind,n),.8 if n<3 else 1.0,.72,.15)
  print(role,'mixed',len([a for a in RECORDS if a['key'].startswith(role+'_')]),flush=True)
 # Short in-game-order listening reel: swing, contact and characteristic release.
 reel=[]
 for role in PROFILES:
  block=np.zeros(round(2.4*SR))
  for key,at in [('swing_p1',.1),('impact',.34),('release_0',.95)]:
   with wave.open(str(CLIPS/f'{role}_audio_{key}.wav'),'rb') as f:a=np.frombuffer(f.readframes(f.getnframes()),dtype='<i2').astype(float)/32767
   i=round(at*SR);n=min(len(a),len(block)-i);block[i:i+n]+=a[:n]*.8
  reel.append(block)
 a=np.concatenate(reel)
 with wave.open(str(OUT/'combat-preview.wav'),'wb') as f:f.setnchannels(1);f.setsampwidth(2);f.setframerate(SR);f.writeframes(np.round(a*32767).astype('<i2').tobytes())
 sources=[dict(name='20 Sword Sound Effects',author='StarNinjas',url='https://opengameart.org/content/20-sword-sound-effects-attacks-and-clashes',license='CC0'),dict(name='Swishes Sound Pack',author='artisticdude',url='https://opengameart.org/content/swishes-sound-pack',license='CC0'),dict(name='Electricity Game Sound Pack',author='faxcorp',url='https://opengameart.org/content/electricity-game-sound-pack',license='CC0'),dict(name='Electricity Sound Effects',author='Brian MacIntosh / BMacZero',url='https://opengameart.org/content/electricity-sound-effects-0',license='CC0'),dict(name='Impact Sounds',author='Kenney',url='https://kenney.nl/assets/impact-sounds',license='CC0',localLicense='audio-assets/v1/sources/impact/License.txt'),dict(name='Sci-Fi Sounds',author='Kenney',url='https://kenney.nl/assets/sci-fi-sounds',license='CC0',localLicense='audio-assets/v1/sources/scifi/License.txt')]
 manifest=dict(version='0.131.0',sampleRate=SR,channels=1,format='16-bit PCM',profiles=PROFILES,clips=RECORDS,sources=sources,previewOrder=list(PROFILES),preserved=['炎龙所有原配音','风鹰所有原配音','原有人声','背景音乐'])
 (OUT/'manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n')
 print(json.dumps(dict(clips=len(RECORDS),maxPeak=max(c['peak'] for c in RECORDS),maxOnsetMs=max(c['onsetMs'] for c in RECORDS),sources=len(CACHE))))
if __name__=='__main__':main()
