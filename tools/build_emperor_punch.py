#!/usr/bin/env python3
"""Bake the existing Emperor punch artwork into stable, held pixel frames."""
from pathlib import Path
import argparse,hashlib,json,shutil,struct,subprocess,zlib
from PIL import Image
import numpy as np
from swf_model import SWF,tags,tag,bitmap_shape,placement,DEFINITIONS

ROOT=Path(__file__).resolve().parents[1]
BASE=ROOT/'build/armor-hero-campaign-0.128.0.swf'
OUT=ROOT/'build/armor-hero-emperor-punch-0.128.1.swf'
QA=ROOT/'build/emperor-punch-qa'
ART=ROOT/'assets/emperor-punch'
VERSION='0.128.1'

def run(args,log):
 with (QA/log).open('w') as f:r=subprocess.run([str(x) for x in args],cwd=ROOT,stdout=f,stderr=subprocess.STDOUT)
 if r.returncode:raise RuntimeError((QA/log).read_text()[-5000:])

def is_art(code,body):
 return code==26 and len(body)>=5 and struct.unpack_from('<H',body,1)[0]==400

def main():
 p=argparse.ArgumentParser();p.add_argument('--ffdec',type=Path,required=True);a=p.parse_args()
 QA.mkdir(exist_ok=True);(ART/'frames').mkdir(parents=True,exist_ok=True)
 before=SWF(BASE);source_id=before.symbols['EM_sk_p1']
 source=before.defs[source_id][1]
 placements=[b for c,b in tags(source[4:]) if is_art(c,b)]
 pose_ids=[struct.unpack_from('<H',b,3)[0] for b in placements[:9]]
 assert len(set(pose_ids))==9 and all(before.defs[i][0]==39 for i in pose_ids)
 cp=str(a.ffdec/'ffdec.jar')+':'+str(a.ffdec/'lib/*')
 run(['javac','-cp',cp,ROOT/'tools/ExportSpriteBounds.java'],'bounds-compile.log')
 run(['java','-Xmx1g','-Djava.awt.headless=true','-cp',str(ROOT/'tools')+':'+cp,'ExportSpriteBounds',BASE,source_id],'bounds.json')
 bounds=json.loads((QA/'bounds.json').read_text())
 # Render native artwork at 1x, not at display/browser scale. Both frames and
 # registration bounds come from the same sprite, including its idle bookend.
 raster=QA/'native-raster'
 run(['java','-Xmx2g','-Djava.awt.headless=true','-jar',a.ffdec/'ffdec.jar','-selectid',source_id,'-select',f'{source_id}:1-9','-zoom','1','-export','sprite',raster,BASE],'raster-export.log')
 folder=raster/f'DefineSprite_{source_id}_EM_sk_p1'
 # Two-tick anticipation and contact holds, then a fully drawn retraction.
 keys=[1,1,3,4,4,6,7,9,9]
 next_id=max(before.defs)+1;definitions=[];pictures={};asset_records=[]
 for frame in sorted(set(keys)):
  target=ART/'frames'/f'{frame:02}.png';shutil.copyfile(folder/f'{frame}.png',target)
  im=Image.open(target).convert('RGBA');rgba=np.array(im)
  alpha=rgba[:,:,3].astype(np.uint16);argb=np.empty_like(rgba);argb[:,:,0]=rgba[:,:,3]
  argb[:,:,1:]=((rgba[:,:,:3].astype(np.uint16)*alpha[:,:,None]+127)//255).astype(np.uint8)
  bid,sid=next_id,next_id+1;next_id+=2
  definitions.append((36,struct.pack('<HBHH',bid,5,im.width,im.height)+zlib.compress(argb.tobytes(),9)))
  shape=bytearray(bitmap_shape(sid,bid,im.width,im.height));rect_size=(5+4*(shape[2]>>3)+7)//8
  shape[2+rect_size+1]=0x43 # Non-smoothed, clipped bitmap fill.
  definitions.append((32,bytes(shape)));pictures[frame]=sid
  asset_records.append({'sourceFrame':frame,'file':str(target.relative_to(ROOT)),'size':list(im.size),'sha256':hashlib.sha256(target.read_bytes()).hexdigest()})
 mapping={pid:pictures[frame] for pid,frame in zip(pose_ids,keys)}
 replacements={};actions=[]
 for name,sid in before.symbols.items():
  if not name.startswith('EM_') or before.defs.get(sid,(0,))[0]!=39:continue
  body=before.defs[sid][1];original=list(tags(body[4:]))
  if not any(is_art(c,b) and struct.unpack_from('<H',b,3)[0] in mapping for c,b in original):continue
  parts=[];previous=None;frame=1;timeline=[]
  for code,data in original:
   if is_art(code,data):
    old=struct.unpack_from('<H',data,3)[0]
    if old in mapping:
     data=placement(mapping[old],first=True,tx=bounds['xMin'],ty=bounds['yMin'])
    else:
     # A composite-to-bitmap switch can also retain the old picture in Ruffle.
     data=bytes([data[0]&~1])+data[1:]
    if data!=previous:
     if previous is not None:parts.append((28,struct.pack('<H',400)))
     parts.append((26,data));previous=data
    timeline.append({'frame':frame,'shape':struct.unpack_from('<H',data,3)[0]})
   else:parts.append((code,data))
   if code==1:frame+=1
  assert [(c,b) for c,b in parts if not is_art(c,b) and c!=28]==[(c,b) for c,b in original if not is_art(c,b)]
  replacements[sid]=body[:4]+b''.join(tag(c,b) for c,b in parts)
  actions.append({'name':name,'frames':frame-1,'pictureKeys':len([1 for c,b in parts if is_art(c,b)]),'timeline':timeline})
 assert len(actions)==10,actions
 changed_root=0;output=[]
 for code,body in before.tags:
  if code==39:
   sid=struct.unpack_from('<H',body)[0]
   if sid in replacements:body=replacements[sid]
  if code==82 and body[4:body.index(b'\0',4)].decode().endswith('/ArmorRoot.as'):
   # Same-length UTF-8 version constant only; retain all gameplay bytecode.
   assert body.count(b'0.128.0')==1
   body=body.replace(b'0.128.0',VERSION.encode());changed_root+=1
  output.append((code,body))
 assert changed_root==1
 # New resources precede any timeline that instantiates them.
 insert=next(i for i,(c,b) in enumerate(output) if c in DEFINITIONS)
 before.tags=output[:insert]+definitions+output[insert:];before.save(OUT)
 original,after=SWF(BASE),SWF(OUT)
 changed=[sid for sid in original.defs if original.defs[sid]!=after.defs[sid]]
 assert set(changed)==set(replacements)
 abc=lambda s:{b[4:b.index(b'\0',4)].decode():b for c,b in s.tags if c==82}
 aa,bb=abc(original),abc(after);changed_abc=[n for n in aa if aa[n]!=bb[n]]
 assert len(changed_abc)==1 and changed_abc[0].endswith('/ArmorRoot.as')
 assert aa[changed_abc[0]].replace(b'0.128.0',VERSION.encode())==bb[changed_abc[0]]
 provenance={'sourceSwf':str(BASE.relative_to(ROOT)),'sourceSha256':hashlib.sha256(BASE.read_bytes()).hexdigest(),'sourceSymbol':'EM_sk_p1','boundsTwips':bounds,'sourceFrameSequence':keys,'sampling':'native 1x raster; non-smoothed clipped bitmap; no tween','frames':asset_records}
 (ART/'manifest.json').write_text(json.dumps(provenance,ensure_ascii=False,indent=2)+'\n')
 result={'version':VERSION,'sha256':hashlib.sha256(OUT.read_bytes()).hexdigest(),'actions':actions,'changedABC':changed_abc,'gameplayBytecodeUnchanged':True,'otherSpritesSoundsWalkAndCampaignPreserved':True,'assets':provenance}
 (QA/'integrity.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n')
 print(json.dumps({'version':VERSION,'updatedActions':[r['name'] for r in actions],'bitmapFrames':len(pictures),'gameplayBytecodeUnchanged':True,'sha256':result['sha256']}))

if __name__=='__main__':main()
