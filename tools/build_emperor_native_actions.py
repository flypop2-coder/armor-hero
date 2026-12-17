#!/usr/bin/env python3
"""Use the game's existing Emperor pose family for J and neutralize J/K gold.

No raster images are painted or resampled. Original display resources and
their exact placement matrices are reused. The color adjustment lives on
the character artwork only, separately from charge and projectile effects.
"""
from pathlib import Path
import hashlib,json,struct
from swf_model import SWF,tags,tag,matrix

ROOT=Path(__file__).resolve().parents[1]
BASE=ROOT/'build/armor-hero-emperor-consistency-0.130.3.swf'
OUT=ROOT/'build/armor-hero-emperor-native-actions-0.130.4.swf'
ART=ROOT/'assets/emperor-native-actions'
QA=ROOT/'build/emperor-unified-qa'

def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def art(code,b):return code==26 and struct.unpack_from('<H',b,1)[0]==400 or code==70 and struct.unpack_from('<H',b,2)[0]==400
def art_control(c,b):return art(c,b) or c==28 and struct.unpack_from('<H',b)[0]==400

def frames(s,name):
 body=s.defs[s.symbols[name]][1];draw=None;result=[]
 for c,b in tags(body[4:]):
  if art(c,b):
   assert c==26 and b[0] in [6,7]
   draw=b
  if c==1:result.append(draw)
 assert len(result)==struct.unpack_from('<H',body,2)[0]
 return result

def color_matrix(spec):
 s,g=spec['saturation'],spec['gain'];l=spec['luma'];result=[]
 for channel in range(3):result.extend([g*((s if k==channel else 0)+(1-s)*l[k]) for k in range(3)]+[0,0])
 return result+[0,0,0,1,0]

def main():
 QA.mkdir(parents=True,exist_ok=True);config=json.loads((ART/'motion.json').read_text());version=config['version']
 before=SWF(BASE);palette=color_matrix(config['palette']);next_id=max(before.defs)+1
 wrappers={};definitions={};wrapper_records=[];replacements={};actions=[]
 def picture(draw):
  nonlocal next_id
  sid=struct.unpack_from('<H',draw,3)[0]
  # Original idle bookends retain their original colors and pixel identity.
  if sid==5897:return 26,bytes([6])+draw[1:]
  key=draw[3:]
  if key not in wrappers:
   wid=next_id;next_id+=1;wrappers[key]=wid
   inner=bytes([6])+struct.pack('<H',1)+draw[3:]
   definitions[wid]=(39,struct.pack('<HH',wid,1)+tag(26,inner)+tag(1,b'')+tag(0,b''))
   wrapper_records.append(dict(wrapper=wid,sourceShape=sid,sourceMatrixHex=draw[5:].hex()))
  wid=wrappers[key]
  # PlaceObject3: HasCharacter + HasMatrix; HasFilterList. A color matrix
  # changes only chroma/lightness, not geometry, texture sampling or alpha.
  filtered=bytes([6,1])+struct.pack('<HH',400,wid)+matrix()+bytes([1,6])+struct.pack('<20f',*palette)
  return 70,filtered
 def replace(name,drawings,kind):
  sid=before.symbols[name];body=before.defs[sid][1];original=list(tags(body[4:]));frame=0;parts=[];last=None;timeline=[];used=[]
  for c,b in original:
   if art_control(c,b):continue
   if c==1:
    drawing=picture(drawings[frame])
    if drawing!=last:
     if last is not None:parts.append((28,struct.pack('<H',400)))
     parts.append(drawing);last=drawing
     if drawing[0]==70:
      wid=struct.unpack_from('<H',drawing[1],4)[0];used.append(wid)
     timeline.append(dict(frame=frame+1,sourceShape=struct.unpack_from('<H',drawings[frame],3)[0],filtered=drawing[0]==70))
    frame+=1
   parts.append((c,b))
  assert frame==len(drawings)
  assert [(c,b) for c,b in parts if not art_control(c,b)]==[(c,b) for c,b in original if not art_control(c,b)]
  replacements[sid]=dict(body=body[:4]+b''.join(tag(c,b) for c,b in parts),wrappers=used)
  actions.append(dict(name=name,kind=kind,frames=frame,timeline=timeline))
 # Real original whole-body poses supply the J windup, contact and recovery;
 # all five native stance/shoulder variations remain distinct.
 for advancing in [False,True]:
  for row in config['punchSources']:
   combo=row['combo'];name='EM_sk_step_p'+('' if combo==1 else str(combo)) if advancing else 'EM_sk_p'+str(combo)
   old=frames(before,name);source=frames(before,row['action']);idle=next(b for b in old if struct.unpack_from('<H',b,3)[0]==5897)
   schedule={p['frame']:idle if p['pose']=='idle' else source[row[p['pose']]-1] for p in config['punchTimeline']}
   drawings=[];current=None
   for f in range(1,len(old)+1):
    if f in schedule:current=schedule[f]
    drawings.append(current)
   replace(name,drawings,'native punch choreography')
 # All other J/K contexts keep their authored poses, positions and timings.
 names=['EM_sk_k'+str(n) for n in range(1,6)]+['EM_sk_step_k'+('' if n==1 else str(n)) for n in range(1,6)]+['EM_sk_jump_k','EM_sk_jump_p','EM_sk_crouch_p']
 for name in names:replace(name,frames(before,name),'palette only')
 assert len(actions)==23
 # Place each wrapper after its original shape but before its first action
 # use. J wrappers may be emitted earlier for the corresponding K timeline.
 output=[];emitted=set();defined=set();roots=0
 for c,b in before.tags:
  if c in [2,6,7,10,11,14,20,21,22,32,33,34,35,36,37,39,46,48,60,75,83,84,87,90,91]:defined.add(struct.unpack_from('<H',b)[0])
  if c==39 and struct.unpack_from('<H',b)[0] in replacements:
   change=replacements[struct.unpack_from('<H',b)[0]]
   for wid in change['wrappers']:
    if wid in emitted:continue
    source_id=next(r['sourceShape'] for r in wrapper_records if r['wrapper']==wid)
    assert source_id in defined,('definition before source',wid,source_id)
    output.append(definitions[wid]);emitted.add(wid)
   b=change['body']
  if c==82 and b[4:b.index(b'\0',4)].decode().endswith('/ArmorRoot.as'):
   assert b.count(b'0.130.3')==1;b=b.replace(b'0.130.3',version.encode());roots+=1
  output.append((c,b))
 assert emitted==set(definitions) and roots==1
 before.tags=output;before.save(OUT)
 original,after=SWF(BASE),SWF(OUT);changed=[sid for sid in original.defs if original.defs[sid]!=after.defs[sid]]
 assert set(changed)==set(replacements)
 assert all(original.defs[sid]==after.defs[sid] for sid,(c,b) in original.defs.items() if c!=39)
 abc=lambda s:{b[4:b.index(b'\0',4)].decode():b for c,b in s.tags if c==82}
 aa,bb=abc(original),abc(after);changed_abc=[n for n in aa if aa[n]!=bb[n]]
 assert set(aa)==set(bb) and len(changed_abc)==1 and changed_abc[0].endswith('/ArmorRoot.as')
 assert aa[changed_abc[0]].replace(b'0.130.3',version.encode())==bb[changed_abc[0]]
 manifest=dict(version=version,sourceSwf=str(BASE.relative_to(ROOT)),sourceSha256=sha(BASE),source='existing native Emperor poses; no generated or edited bitmap',palette=config['palette'],colorMatrix=palette,punchSources=config['punchSources'],wrappers=wrapper_records,actions=actions)
 (ART/'manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n')
 report=dict(version=version,sha256=sha(OUT),changedActions=23,nativeWholeBodyWrappers=len(wrappers),gameplayBytecodeUnchanged=True,allBitmapShapeAndSoundBytesPreserved=True,emperorIdleWalkAndOtherArmorsUnchanged=True,projectileChargeAndSkillEffectsUnchanged=True,changedABC=changed_abc)
 (QA/'integrity.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n')
 preview=(ROOT/'index.html').read_text().replace('armor-hero-emperor-consistency-0.130.3.swf?v=0.130.3','armor-hero-emperor-native-actions-0.130.4.swf?v=0.130.4').replace('<html lang="zh-CN">','<html lang="zh-CN">\n<base href="/">')
 (QA/'preview.html').write_text(preview)
 print(json.dumps(report))

if __name__=='__main__':main()
