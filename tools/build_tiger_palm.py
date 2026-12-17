#!/usr/bin/env python3
"""Retiming and registration correction of the existing native Tiger palm.

All bitmap, shape, sound, hitbox and action bytecode resources stay intact.
This edits only the DT_canon_2 display timeline and the version string.
"""
from pathlib import Path
import hashlib,json,struct
from swf_model import SWF,tags,tag,Bits,signed_size

ROOT=Path(__file__).resolve().parents[1]
BASE=ROOT/'build/armor-hero-tiger-proportions-0.130.1.swf'
OUT=ROOT/'build/armor-hero-tiger-palm-0.130.2.swf'
QA=ROOT/'build/tiger-palm-qa'
ART=ROOT/'assets/tiger-palm'

class Reader:
 def __init__(self,data):self.bits=''.join(f'{x:08b}' for x in data);self.pos=0
 def read(self,n,signed=False):
  if not n:return 0
  v=int(self.bits[self.pos:self.pos+n],2);self.pos+=n
  return v-(1<<n) if signed and v&(1<<(n-1)) else v
 def matrix(self):
  a=d=1;b=c=0
  if self.read(1):
   n=self.read(5);a=self.read(n,True)/65536;d=self.read(n,True)/65536
  if self.read(1):
   n=self.read(5);b=self.read(n,True)/65536;c=self.read(n,True)/65536
  n=self.read(5);return [a,b,c,d,self.read(n,True)/20,self.read(n,True)/20]

def matrix(a,b,c,d,x,y):
 bits=Bits();scaled=a!=1 or d!=1;bits.put(scaled,1)
 if scaled:
  aa,dd=round(a*65536),round(d*65536);n=signed_size(aa,dd);bits.put(n,5);bits.put(aa,n);bits.put(dd,n)
 rotated=b!=0 or c!=0;bits.put(rotated,1)
 if rotated:
  bb,cc=round(b*65536),round(c*65536);n=signed_size(bb,cc);bits.put(n,5);bits.put(bb,n);bits.put(cc,n)
 tx,ty=round(x*20),round(y*20);n=signed_size(tx,ty);bits.put(n,5);bits.put(tx,n);bits.put(ty,n)
 return bits.bytes()

def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()

def main():
 QA.mkdir(parents=True,exist_ok=True)
 motion=json.loads((ART/'motion.json').read_text());version=motion['version'];source=SWF(BASE)
 sid=source.symbols[motion['sourceSymbol']];body=source.defs[sid][1];original=list(tags(body[4:]));frame=1;draw=None;drawings={}
 assert struct.unpack_from('<H',body,2)[0]==motion['sourceFrames']
 for c,b in original:
  if c==26:
   assert b[0] in [6,7] and struct.unpack_from('<H',b,1)[0]==400
   draw=b
  elif c==1:
   assert draw is not None;drawings[frame]=draw;frame+=1
  else:assert c==0,(c,b)
 parts=[];timeline=[];frame=1
 for phase in motion['phases']:
  old=drawings[phase['sourceFrame']];shape=struct.unpack_from('<H',old,3)[0]
  a,b,c,d,x,y=Reader(old[5:]).matrix();scale=phase['scale'];px,py=phase['pivot']
  # Uniform scale about the waist for airborne drawings keeps their flight
  # position stable. Grounded drawings stay anchored at the planted soles.
  corrected=[a*scale,b*scale,c*scale,d*scale,px+(x-px)*scale,py+(y-py)*scale]
  if frame>1:parts.append((28,struct.pack('<H',400)))
  placement=bytes([6])+struct.pack('<HH',400,shape)+matrix(*corrected)
  parts.append((26,placement))
  timeline.append(dict(phase=phase['name'],frame=frame,endFrame=frame+phase['ticks']-1,sourceFrame=phase['sourceFrame'],shape=shape,scale=scale,pivot=phase['pivot'],originalMatrix=[a,b,c,d,x,y],matrix=corrected))
  parts.extend((1,b'') for _ in range(phase['ticks']));frame+=phase['ticks']
 assert frame-1==motion['targetFrames']
 assert next(p['frame'] for p in timeline if p['phase']=='palm')==motion['contactFrame']
 parts.append((0,b''));replacement=struct.pack('<HH',sid,motion['targetFrames'])+b''.join(tag(c,b) for c,b in parts)
 output=[];roots=0
 for c,b in source.tags:
  if c==39 and struct.unpack_from('<H',b)[0]==sid:b=replacement
  if c==82 and b[4:b.index(b'\0',4)].decode().endswith('/ArmorRoot.as'):
   assert b.count(b'0.130.1')==1;b=b.replace(b'0.130.1',version.encode());roots+=1
  output.append((c,b))
 assert roots==1;source.tags=output;source.save(OUT)
 before,after=SWF(BASE),SWF(OUT);changed=[i for i in before.defs if before.defs[i]!=after.defs[i]]
 assert changed==[sid] and set(before.defs)==set(after.defs)
 abc=lambda s:{b[4:b.index(b'\0',4)].decode():b for c,b in s.tags if c==82}
 aa,bb=abc(before),abc(after);changed_abc=[n for n in aa if aa[n]!=bb[n]]
 assert set(aa)==set(bb) and len(changed_abc)==1 and changed_abc[0].endswith('/ArmorRoot.as')
 assert aa[changed_abc[0]].replace(b'0.130.1',version.encode())==bb[changed_abc[0]]
 report=dict(version=version,sourceSwf=str(BASE.relative_to(ROOT)),sourceSha256=sha(BASE),sha256=sha(OUT),changedSprite=motion['sourceSymbol'],framesBefore=72,framesAfter=40,contactFrame=18,gameplayBytecodeUnchanged=True,allOriginalArtAndSoundsPreserved=True,otherTimelinesPreserved=True,changedABC=changed_abc,timeline=timeline)
 (QA/'integrity.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n')
 (ART/'manifest.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n')
 preview=(ROOT/'index.html').read_text().replace('armor-hero-tiger-proportions-0.130.1.swf?v=0.130.1','armor-hero-tiger-palm-0.130.2.swf?v=0.130.2').replace('<html lang="zh-CN">','<html lang="zh-CN">\n<base href="/">')
 (QA/'preview.html').write_text(preview)
 print(json.dumps({k:v for k,v in report.items() if k!='timeline'}))

if __name__=='__main__':main()
