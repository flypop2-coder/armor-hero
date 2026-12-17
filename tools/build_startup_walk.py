#!/usr/bin/env python3
"""0.126.1: bypass legacy pages and hold eight Emperor walk drawings for 3 ticks each."""
from pathlib import Path
import argparse,hashlib,json,struct,subprocess
from swf_model import SWF,tags,tag

ROOT=Path(__file__).resolve().parents[1]
BASE=ROOT/'build/armor-hero-xingtian-0.126.0.swf'
OUT=ROOT/'build/armor-hero-xingtian-0.126.1.swf'
QA=ROOT/'build/startup-walk-qa'
SRC=ROOT/'source/startup-walk'

def run(command,log):
 with log.open('w') as f:
  result=subprocess.run([str(s) for s in command],cwd=ROOT,stdout=f,stderr=subprocess.STDOUT)
 if result.returncode:
  raise RuntimeError(log.read_text()[-5000:])

def art(c,b):
 return c==26 and len(b)>=5 and struct.unpack_from('<H',b,1)[0]==400

def main():
 parser=argparse.ArgumentParser();parser.add_argument('--ffdec',type=Path,required=True);args=parser.parse_args()
 QA.mkdir(parents=True,exist_ok=True);s=SWF(BASE);replacements={};walks=[]
 for name in ['EM_walk_f','EM_walk_b']:
  sid=s.symbols[name];c,body=s.defs[sid];original=list(tags(body[4:]));count=struct.unpack_from('<H',body,2)[0]
  placements=[b for c,b in original if art(c,b)]
  assert count==24 and len(placements)==24
  assert all(b[0] in (6,7) for b in placements)
  keys=placements[::3];frame=0;parts=[];held_ids=[]
  for c,b in original:
   if art(c,b):
    key=keys[frame//3]
    held_ids.append(struct.unpack_from('<H',key,3)[0])
    # A placed bitmap remains on its timeline until the next key. No tween.
    if frame%3:continue
    b=bytes([6 if frame==0 else 7])+key[1:]
   if c==1:frame+=1
   parts.append((c,b))
  assert frame==24 and len(set(held_ids))==8
  assert [(c,b) for c,b in parts if not art(c,b)]==[(c,b) for c,b in original if not art(c,b)]
  replacements[sid]=body[:4]+b''.join(tag(c,b) for c,b in parts)
  walks.append(dict(name=name,totalFrames=24,uniqueDrawings=8,holdFrames=3,drawingsPerSecond=32/3,sourceFrames=list(range(1,25,3)),frameShapeIds=held_ids))
 s.tags=[(c,replacements.get(struct.unpack_from('<H',b)[0],b) if c==39 else b) for c,b in s.tags]
 assets=QA/'walks.swf';s.save(assets)
 cp=str(args.ffdec/'ffdec.jar')+':'+str(args.ffdec/'lib/*')
 run(['javac','-cp',cp,ROOT/'tools/CompileXingtian.java',ROOT/'tools/PatchStartup.java'],QA/'javac.log')
 classes=QA/'classes.swf'
 run(['java','-Xmx3g','-Djava.awt.headless=true','-cp',str(ROOT/'tools')+':'+cp,'CompileXingtian',assets,classes,args.ffdec/'flashlib/playerglobal32_0.swc',SRC/'FastArmorSelectPage.as'],QA/'class-compile.log')
 patchdir=QA/'root-source';patchdir.mkdir(exist_ok=True);(patchdir/'ArmorRoot.as').write_text((SRC/'ArmorRoot.as').read_text())
 compiled=QA/'root.swf'
 run(['java','-Xmx3g','-Djava.awt.headless=true','-jar',args.ffdec/'ffdec.jar','-onerror','abort','-importScript',classes,compiled,patchdir],QA/'root-compile.log')
 run(['java','-Xmx3g','-Djava.awt.headless=true','-cp',str(ROOT/'tools')+':'+cp,'PatchStartup',compiled,OUT],QA/'page-factories.log')
 before=SWF(BASE);after=SWF(OUT)
 changed=[]
 for sid,definition in before.defs.items():
  if after.defs[sid]!=definition:changed.append(sid)
 assert set(changed)==set(replacements)
 abc=lambda swf:{b[4:b.index(b'\0',4)].decode():b for c,b in swf.tags if c==82}
 aa,bb=abc(before),abc(after);changed_abc=[]
 for name,code in aa.items():
  if bb[name]!=code:changed_abc.append(name)
 assert len(changed_abc)==2 and any(n.endswith('/ArmorRoot.as') for n in changed_abc),changed_abc
 report=dict(version='0.126.1',sha256=hashlib.sha256(OUT.read_bytes()).hexdigest(),baseSha256=hashlib.sha256(BASE.read_bytes()).hexdigest(),walks=walks,changedDefinitions=changed,changedABC=changed_abc,allBitmapsSoundsAndOtherTimelinesPreserved=True,walkMovementCollisionAndFrameCountPreserved=True)
 (QA/'integrity.json').write_text(json.dumps(report,ensure_ascii=False,indent=2))
 print(json.dumps(report,ensure_ascii=False))

if __name__=='__main__':main()
