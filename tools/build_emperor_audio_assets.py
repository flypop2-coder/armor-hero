"""Emperor-only mix: original screen effects, dry contacts, no unrelated dialogue."""
from pathlib import Path
import hashlib,json
import numpy as np
import soundfile as sf
from scipy.signal import stft,istft,butter,sosfiltfilt
from scipy.ndimage import gaussian_filter
from build_combat_audio_v4_assets import read as foley_read,L,metrics

ROOT=Path(__file__).resolve().parents[1];OUT=ROOT/'audio-assets/emperor-v5';SRC=OUT/'sources';CLIPS=OUT/'clips';SR=44100
OFFSETS={'film-gates':4975,'film-saints':4832,'film-hits':4700,'tv-hits':575,'tv-electric':629}
CACHE={};ROWS=[]
def original(name,start,end,contact=False,hp=85,lp=10500):
 if name not in CACHE:
  tracks=[sf.read(SRC/(name+'-'+s+'.wav'),dtype='float64',always_2d=True)[0].mean(axis=1) for s in ['effect','music','dialog']]
  spectra=[stft(x,fs=SR,nperseg=1024,noverlap=768)[2] for x in tracks]
  power=abs(spectra[0])**2
  mask=gaussian_filter(power/(power+1.8*abs(spectra[1])**2+2.6*abs(spectra[2])**2+1e-12),(.6,.7))
  _,clean=istft(spectra[0]*(.04+.96*np.sqrt(mask)),fs=SR,nperseg=1024,noverlap=768)
  CACHE[name]=clean[:len(tracks[0])]
 a=CACHE[name][round((start-OFFSETS[name])*SR):round((end-OFFSETS[name])*SR)].copy();assert len(a)>100
 a=sosfiltfilt(butter(2,[hp,lp],btype='bandpass',fs=SR,output='sos'),a)
 if contact:
  # Keep contact itself, not the preceding wind-up or trailing second blow.
  peak=int(np.argmax(abs(a[:min(len(a),round(.20*SR))])));a=a[max(0,peak-round(.004*SR)):]
 a*=.72/max(.001,max(abs(a)))
 return a,{'type':'original-screen-effect','source':name,'start':start,'end':end,'pitchChanged':False,'musicAndDialogueSuppressed':True,'contactAligned':contact,'highpass':hp,'lowpass':lp}
def foley(kind,n,gain=1,**kwargs):
 spec=L(kind,n,gain=gain,**kwargs);return foley_read(spec),dict(type='licensed-foley',**spec)
def original_callout(name,start,end):
 # Electronic summon voices straddle the effect/dialog tracks. Preserve both
 # as one intact phrase rather than splitting syllables across effect cues.
 tracks=[sf.read(SRC/(name+'-'+s+'.wav'),dtype='float64',always_2d=True)[0].mean(axis=1) for s in ['effect','dialog','music']]
 a,b=round((start-OFFSETS[name])*SR),round((end-OFFSETS[name])*SR)
 signal=tracks[0][a:b]+tracks[1][a:b];music=tracks[2][a:b]
 _,_,z=stft(signal,fs=SR,nperseg=1024,noverlap=768);_,_,m=stft(music,fs=SR,nperseg=1024,noverlap=768)
 mask=gaussian_filter(abs(z)**2/(abs(z)**2+1.5*abs(m)**2+1e-12),(.5,.6))
 _,x=istft(z*(.12+.88*np.sqrt(mask)),fs=SR,nperseg=1024,noverlap=768)
 x=sosfiltfilt(butter(2,[110,10500],btype='bandpass',fs=SR,output='sos'),x[:len(signal)])
 return x,{'type':'original-movie-skill-callout','source':name,'start':start,'end':end,'pitchChanged':False,'musicSuppressed':True,'syntheticSpeech':False}
def build(key,parts,duration,category='release',peak=.82,rms=.17,decay=None,loop=False):
 a=np.zeros(round(duration*SR));refs=[]
 for wave,ref,gain,delay in parts:
  at=round(delay*SR);n=min(len(wave),len(a)-at)
  if n>0:a[at:at+n]+=wave[:n]*gain
  refs.append(dict(ref,mixGain=gain,delay=delay))
 a-=a.mean()
 if decay is not None:a*=np.exp(-np.maximum(0,np.arange(len(a))/SR-.045)/decay)
 # Preserve the attack; keep ring and energy tails below the next combo hit.
 a*=min(peak/max(.001,max(abs(a))),rms/max(.001,np.sqrt(np.mean(a*a))))
 fade=min(round(.025*SR),len(a)//5);a[-fade:]*=np.linspace(1,0,fade);a[:66]*=np.linspace(0,1,66)
 if loop:
  n=round(.045*SR);blend=np.linspace(0,1,n);bridge=a[-n:]*(1-blend)+a[:n]*blend;a=np.r_[bridge,a[n:-n]]
 file=CLIPS/('EM_audio_'+key+'.wav');sf.write(file,a,SR,subtype='PCM_16')
 ROWS.append({'key':file.stem,'file':str(file.relative_to(ROOT)),'duration':len(a)/SR,'category':category,'loop':loop,'layers':refs,'sha256':hashlib.sha256(file.read_bytes()).hexdigest(),**metrics(a)})
 return a
def part(pair,gain=1,delay=0):return (*pair,gain,delay)
def main():
 CLIPS.mkdir(parents=True,exist_ok=True)
 hits=[original('tv-hits',578.99,579.55,True),original('film-hits',4702.05,4702.65,True),original('film-hits',4711.03,4711.65,True)]
 for n in range(3):
  body=foley('impact',f'impactPunch_heavy_{n:03d}',duration=.24,hp=70,lp=2300,attack=True)
  build('impact'+('_'+str(n) if n else ''),[part(hits[n]),part(body,.24,.004)],.29,'impact',.86,.22,.13)
  build('kick_impact_'+str(n),[part(hits[(n+1)%3]),part(body,.38,.003)],.35,'impact',.87,.23,.17)
  build('skill_impact_'+str(n),[part(hits[n]),part(body,.28,.005)],.43,'contact',.84,.21,.20)
  if n<2:build('received_'+str(n),[part(hits[n],.8),part(body,.18)],.26,'impact',.65,.14,.11)
 for n,key in enumerate(['heavy','heavy_k']):
  body=foley('impact',f'impactPunch_heavy_{n+2:03d}',duration=.34,hp=60,lp=2600,attack=True)
  build(key,[part(hits[n+1]),part(body,.42,.004)],.42,'heavy',.89,.25,.20)
 sword=original('film-saints',4846.23,4846.90,True)
 blast=original('film-gates',5003.34,5004.10,True)
 dragon=original('film-saints',4854.0,4854.85,True)
 electric=original('tv-electric',640.02,640.70,True,hp=140,lp=7500)
 seal=original('tv-electric',630.45,631.10,hp=150,lp=6500)
 for kind,pairs in {'blade':[sword,original('film-saints',4843.30,4843.95,True)],'seal':[seal,electric],'shot':[electric,blast],'finisher':[blast,dragon]}.items():
  for n,pair in enumerate(pairs):build(f'contact_{kind}_{n}',[part(pair),part(hits[n],.18)],.48 if kind!='finisher' else .65,'contact',.83,.19,.23)
 # Every five-gates/five-saints cue comes from that move's original movie scene.
 cues={
  'prepare_2':('film-gates',4997.02,4997.30,.28),
  'phase_gate_open':('film-gates',5001.78,5002.30,.50),
  'phase_gate_pass':('film-gates',4997.85,4998.07,.20),
  'release_2':('film-gates',5003.30,5004.16,.85),
  'prepare_5':('film-saints',4833.58,4834.10,.52),
  'phase_sword':('film-saints',4846.20,4846.88,.65),
  'release_5':('film-saints',4853.96,4855.00,1.0),
  'prepare_0':('film-saints',4841.32,4841.56,.22),
  'release_0':('film-saints',4843.30,4843.85,.50),
  'prepare_1':('tv-electric',630.45,630.83,.36),
  'release_1':('tv-electric',633.08,633.75,.62),
  'prepare_3':('tv-electric',639.76,640.02,.23),
  'release_3':('tv-electric',640.02,640.55,.48),
  'prepare_4':('tv-electric',630.45,630.95,.48),
  'release_4':('tv-electric',633.08,633.90,.78),
  'pulse':('tv-electric',640.02,640.65,.58),
 }
 for key,(name,start,end,duration) in cues.items():
  prep=key.startswith('prepare');gate=key=='phase_gate_pass'
  build(key,[part(original(name,start,end,hp=110 if prep else 75))],duration,'prepare' if prep else 'release',.50 if prep else .58 if gate else .82,.09 if prep else .12 if gate else .17)
 for n,start in enumerate([4834.83,4835.17,4835.69,4841.30,4843.31]):
  build('phase_element_'+str(n),[part(original('film-saints',start,start+.43))],.42,'release',.70,.135)
 build('charge_loop',[part(original('tv-electric',630.45,632.05,hp=140,lp=5500))],1.6,'loop',.32,.075,loop=True)
 # Dry metal deflection is reserved for the shield, never every punch.
 shield=foley('fx','shieldhit.wav',duration=.32,hp=250,lp=6500,attack=True)
 build('guard_hit',[part(shield),part(hits[0],.18)],.32,'contact',.72,.15,.14)
 build('dodge',[part(foley('swish',7,duration=.16,hp=260,lp=5000))],.18,'swing',.36,.07)
 for n in range(2):build('melee_'+str(n),[part(foley('swish',7+n,duration=.15,hp=220,lp=5500))],.16,'swing',.36,.07)
 # Replace the complete embedded definitions: neither old TV sentence remains.
 build('voice_2',[part(original_callout('film-gates',4998.74,5000.52))],1.78,'original-skill-callout',.68,.14)
 build('voice_5',[part(original_callout('film-saints',4841.28,4842.62))],1.34,'original-skill-callout',.68,.14)
 original_keys={c['key'] for c in json.loads((ROOT/'audio-assets/combat-v4/manifest.json').read_text())['clips'] if c['key'].startswith('EM_') and 'swing_' not in c['key']}
 assert original_keys|{'EM_audio_voice_2','EM_audio_voice_5'}=={c['key'] for c in ROWS}
 manifest={'version':'0.134.0','sampleRate':SR,'clips':ROWS,'replacedDialogue':['EM_audio_voice_2','EM_audio_voice_5'],'removedLines':['无坚不能摧','只要团结一心'],'originalSkillScenes':{'五门必杀':[4998.74,5004.16],'五圣必杀':[4833.58,4855.00]},'speechPolicy':'Intact original movie electronic skill cues; no synthetic speech or unrelated TV dialogue','source':'sources/provenance.json'}
 (OUT/'manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n')
 preview=np.zeros(round(8*SR))
 for key,at in [('impact',.1),('kick_impact_0',.7),('heavy',1.4),('release_0',2.2),('release_2',3.1),('phase_sword',4.5),('release_5',5.5),('pulse',7.0)]:
  a,_=sf.read(CLIPS/('EM_audio_'+key+'.wav'));o=round(at*SR);preview[o:o+len(a)]+=a*.8
 sf.write(OUT/'emperor-preview.wav',preview,SR,subtype='PCM_16')
 print('Emperor cues:',len(ROWS))
if __name__=='__main__':main()
