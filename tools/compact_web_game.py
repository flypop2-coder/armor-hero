"""Remove unreachable media and encode added PCM effects for the web distribution.
Original SWFs remain untouched. Character IDs, live artwork, bytecode, timelines,
original MP3 sounds and all audio sample counts are preserved.
"""
import os
from pathlib import Path
import sys,json,struct,hashlib,subprocess,concurrent.futures,zlib,gzip
import numpy as np
from scipy.signal import correlate,correlation_lags,butter,sosfilt
sys.path.insert(0,str(Path(__file__).parent))
from swf_model import SWF,tag,DEFINITIONS
ROOT=Path(__file__).resolve().parents[1];QA=ROOT/'build/load-optimization-qa';CACHE=QA/'audio-cache';CACHE.mkdir(exist_ok=True)
base=SWF(ROOT/'build/armor-hero-performance-0.135.3.swf')
ffdec=Path(os.environ.get('FFDEC_JAR', ROOT/'tools/ffdec/ffdec.jar'))
subprocess.run(['javac','-cp',str(ffdec),str(ROOT/'tools/AuditSwfDependencies.java')],check=True)
subprocess.run(['java','-Xmx3g','-Djava.awt.headless=true','-cp',str(ROOT/'tools')+':'+str(ffdec),'AuditSwfDependencies',str(ROOT/'build/armor-hero-performance-0.135.3.swf'),str(QA/'dependencies.json')],check=True)
g=json.loads((QA/'dependencies.json').read_text());live=set();todo=g['roots'][:]
while todo:
 n=todo.pop()
 if n in live:continue
 live.add(n);todo+=g['edges'].get(str(n),[])
dead=set(base.defs)-live
assert all(not i or i in live for i in base.symbols.values())
assert all(x not in dead for n in live for x in g['edges'].get(str(n),[]))
# Reference traversal is performed by JPEXS over exported classes and all SWF tag types.
assert all(base.defs[n][0] in (36,32,39) for n in dead),'Unexpected unused resource type; inspect first'
lowpass=butter(3,250,fs=44100,output='sos')
def encode(item):
 sid,b=item;channels=1+(b[2]&1);frames=struct.unpack_from('<I',b,3)[0];rate=[5512,11025,22050,44100][(b[2]>>2)&3]
 assert rate==44100 and b[2]&2 and len(b[7:])==frames*channels*2
 bitrate=320 if channels==2 else 192
 key=hashlib.sha256(b[2:]+str(bitrate).encode()).hexdigest();dest=CACHE/(key+'.mp3');stat=CACHE/(key+'.json')
 if dest.exists() and stat.exists():mp3=dest.read_bytes();metrics=json.loads(stat.read_text())
 else:
  mp3=subprocess.run(['ffmpeg','-v','error','-f','s16le','-ar','44100','-ac',str(channels),'-i','pipe:0','-c:a','libmp3lame','-b:a',str(bitrate)+'k','-compression_level','0','-write_xing','0','-id3v2_version','0','-write_id3v1','0','-f','mp3','pipe:1'],input=b[7:],capture_output=True,check=True).stdout
  decoded=subprocess.run(['ffmpeg','-v','error','-f','mp3','-i','pipe:0','-f','f32le','-acodec','pcm_f32le','pipe:1'],input=mp3,capture_output=True,check=True).stdout
  source=np.frombuffer(b[7:],dtype='<i2').astype(np.float64).reshape(-1,channels)/32768
  output=np.frombuffer(decoded,dtype='<f4').astype(np.float64).reshape(-1,channels)
  delay=1105;assert len(output)>=frames+delay
  aligned=output[delay:delay+frames]
  power=np.sum(source*source);noise=np.sum((source-aligned)**2)
  gain=10*np.log10(max(np.sum(aligned*aligned),1e-20)/max(power,1e-20));snr=10*np.log10(max(power,1e-20)/max(noise,1e-20))
  bass1=sosfilt(lowpass,source,axis=0);bass2=sosfilt(lowpass,aligned,axis=0)
  bassGain=10*np.log10(max(np.sum(bass2*bass2),1e-20)/max(np.sum(bass1*bass1),1e-20))
  mono=source.mean(axis=1);mono2=output.mean(axis=1)
  lag=int(correlation_lags(len(mono2),len(mono))[np.argmax(correlate(mono2,mono,method='fft'))]) if power>1e-8 else delay
  metrics={'gainDb':float(gain),'bassGainDb':float(bassGain),'snrDb':float(snr),'delaySamples':lag,'frames':frames,'bitrateKbps':bitrate}
  dest.write_bytes(mp3);stat.write_text(json.dumps(metrics))
 # Leave problematic clips in PCM instead of reducing impact or introducing latency.
 use=len(mp3)+9<len(b) and abs(metrics['gainDb'])<0.5 and abs(metrics['bassGainDb'])<0.5 and metrics['snrDb']>24 and metrics['delaySamples']==1105
 new=b[:2]+bytes([(b[2]&15)|0x20])+b[3:7]+struct.pack('<h',1105)+mp3 if use else b
 return sid,new,{'id':sid,'beforeBytes':len(b),'afterBytes':len(new),'compressed':use,**metrics}
sounds=[(sid,b) for sid,(c,b) in base.defs.items() if c==14 and b[2]>>4==3]
with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:results=list(pool.map(encode,sounds))
replacements={sid:b for sid,b,m in results};metrics=[m for sid,b,m in results]
reports=[]
for source,target in [('build/armor-hero-performance-0.135.3.swf','build/armor-hero-web-0.135.3-r2.swf'),('手机版/web/assets/armor-mobile.swf','手机版/web/assets/armor-mobile-web-0.1.4-r2.swf')]:
 swf=SWF(ROOT/source);assert swf.defs==base.defs
 original=swf.tags[:];kept=[]
 for c,b in original:
  sid=struct.unpack_from('<H',b)[0] if c in DEFINITIONS and len(b)>=2 else -1
  if (c,b)==swf.defs.get(sid):
   if sid in dead:continue
   if c==14:b=replacements.get(sid,b)
  kept.append((c,b))
 # Every non-definition tag (including ABC and symbol mappings) stays byte-identical.
 assert [(c,b) for c,b in kept if c==82]==[(c,b) for c,b in original if c==82]
 for sid,(c,b) in swf.defs.items():
  if sid not in dead and c!=14:assert (c,b) in kept
 body=swf.header[8:]+b''.join(tag(c,b) for c,b in kept)
 raw=b'FWS'+swf.header[3:4]+struct.pack('<I',len(body)+8)+body
 out=ROOT/target;out.write_bytes(raw);compressed=gzip.compress(raw,compresslevel=9,mtime=0)
 assert gzip.decompress(compressed)==raw
 reports.append({'source':source,'target':target,'originalBytes':(ROOT/source).stat().st_size,'rawBytes':len(raw),'gzipBytes':len(compressed),'removedDefinitions':len(dead),'removedMediaBytes':sum(len(base.defs[n][1]) for n in dead),'liveArtworkAndBytecodeUnchanged':True,'originalMp3Unchanged':True})
 print(json.dumps(reports[-1],ensure_ascii=False),flush=True)
(QA/'compact-report.json').write_text(json.dumps({'games':reports,'sounds':metrics,'removedIds':sorted(dead)},ensure_ascii=False,indent=2)+'\n')
print('Compressed sounds',sum(x['compressed'] for x in metrics),'of',len(metrics),'retained PCM',sum(not x['compressed'] for x in metrics),flush=True)
