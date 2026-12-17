#!/usr/bin/env python3
"""Normalize Earth Tiger's six whole-body projectile poses to its idle scale.

The generated alpha and complete poses are preserved. Importing only crops
cells, scales each whole figure by the same amount, and registers the soles.
"""
from pathlib import Path
import hashlib,json,struct,zlib
import numpy as np
from PIL import Image,ImageDraw
from swf_model import SWF,tags,tag,bitmap_shape,placement,DEFINITIONS

ROOT=Path(__file__).resolve().parents[1]
BASE=ROOT/'build/armor-hero-emperor-combo-0.130.0.swf'
OUT=ROOT/'build/armor-hero-tiger-proportions-0.130.1.swf'
ART=ROOT/'assets/tiger-projectile'
QA=ROOT/'build/tiger-pulse-qa'
VERSION='0.130.1'
SIZE=(144,144)
AXIS=(60,140)
FRONT_SOLE=(90,140)
SCALE=130/381 # Same 130 native pixels as the existing DT standing silhouette.
KEYS=[1,3,5,7,11,15]

def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def art(c,b):return c==26 and struct.unpack_from('<H',b,1)[0]==400
def art_control(c,b):return art(c,b) or c==28 and struct.unpack_from('<H',b)[0]==400

def main():
 QA.mkdir(parents=True,exist_ok=True);(ART/'frames').mkdir(parents=True,exist_ok=True)
 atlas=Image.open(ART/'projectile-atlas-original.png').convert('RGBA')
 assert atlas.size==(1536,1024)
 source=SWF(BASE);sid=source.symbols['DT_canon_3'];body=source.defs[sid][1]
 original=list(tags(body[4:]));next_id=max(source.defs)+1;definitions=[];pictures={};records=[]
 for n,key in enumerate(KEYS):
  cell=(n%3*512,n//3*512,(n%3+1)*512,(n//3+1)*512)
  tile=atlas.crop(cell);core=np.asarray(tile.getchannel('A'))>128
  yy,xx=np.where(core);box=(int(xx.min()),int(yy.min()),int(xx.max()+1),int(yy.max()+1))
  foot_x=np.where(core[box[3]-10:box[3]])[1];foot_x=foot_x[foot_x>270]
  sole=((float(foot_x.min())+float(foot_x.max()))/2,box[3])
  crop=(max(0,box[0]-3),max(0,box[1]-3),min(512,box[2]+3),min(512,box[3]+3))
  cut=tile.crop(crop);im=cut.resize((round(cut.width*SCALE),round(cut.height*SCALE)),Image.Resampling.NEAREST)
  offset=(round(FRONT_SOLE[0]-(sole[0]-crop[0])*SCALE),round(FRONT_SOLE[1]-(sole[1]-crop[1])*SCALE))
  assert min(offset)>=0 and offset[0]+im.width<=SIZE[0] and offset[1]+im.height<=SIZE[1]
  frame=Image.new('RGBA',SIZE);frame.alpha_composite(im,offset)
  file=ART/'frames'/f'{n+1:02}.png';frame.save(file)
  rgba=np.asarray(frame);a=rgba[:,:,3].astype(np.uint16);argb=np.empty_like(rgba);argb[:,:,0]=rgba[:,:,3]
  argb[:,:,1:]=((rgba[:,:,:3].astype(np.uint16)*a[:,:,None]+127)//255).astype(np.uint8)
  bid,shape_id=next_id,next_id+1;next_id+=2
  definitions.append((36,struct.pack('<HBHH',bid,5,*SIZE)+zlib.compress(argb.tobytes(),9)))
  shape=bytearray(bitmap_shape(shape_id,bid,*SIZE));rs=(5+4*(shape[2]>>3)+7)//8;shape[2+rs+1]=0x43
  definitions.append((32,bytes(shape)));pictures[key]=shape_id
  records.append(dict(pose=n+1,timelineFrame=key,file=str(file.relative_to(ROOT)),sha256=sha(file),sourceCell=cell,crop=crop,sourceSole=sole,wholeFigureScale=SCALE,offset=offset,size=SIZE))
 frame=1;parts=[];last=None;timeline=[]
 for c,b in original:
  if art_control(c,b):continue
  if c==1:
   if frame in pictures:
    if last is not None:parts.append((28,struct.pack('<H',400)))
    draw=placement(pictures[frame],first=True,tx=-AXIS[0]*20,ty=-AXIS[1]*20)
    parts.append((26,draw));last=draw;timeline.append(dict(frame=frame,shape=pictures[frame]))
   frame+=1
  parts.append((c,b))
 assert frame-1==18
 assert [(c,b) for c,b in parts if not art_control(c,b)]==[(c,b) for c,b in original if not art_control(c,b)]
 replacement=body[:4]+b''.join(tag(c,b) for c,b in parts)
 result=[];roots=0
 for c,b in source.tags:
  if c==39 and struct.unpack_from('<H',b)[0]==sid:b=replacement
  if c==82 and b[4:b.index(b'\0',4)].decode().endswith('/ArmorRoot.as'):
   assert b.count(b'0.130.0')==1;b=b.replace(b'0.130.0',VERSION.encode());roots+=1
  result.append((c,b))
 assert roots==1
 insert=next(i for i,(c,b) in enumerate(result) if c in DEFINITIONS)
 source.tags=result[:insert]+definitions+result[insert:];source.save(OUT)
 before,after=SWF(BASE),SWF(OUT)
 changed=[i for i in before.defs if before.defs[i]!=after.defs[i]];assert changed==[sid]
 abc=lambda s:{b[4:b.index(b'\0',4)].decode():b for c,b in s.tags if c==82}
 aa,bb=abc(before),abc(after);changed_abc=[n for n in aa if aa[n]!=bb[n]]
 assert set(aa)==set(bb) and len(changed_abc)==1 and changed_abc[0].endswith('/ArmorRoot.as')
 assert aa[changed_abc[0]].replace(b'0.130.0',VERSION.encode())==bb[changed_abc[0]]
 manifest=dict(version=VERSION,sourceSwf=str(BASE.relative_to(ROOT)),sourceSha256=sha(BASE),sourceSymbol='DT_canon_3',generatedWith='built-in image_gen',sourceAtlas='assets/tiger-projectile/projectile-atlas-original.png',sourceAtlasSha256=sha(ART/'projectile-atlas-original.png'),standingReference='assets/tiger-projectile/standing-reference.png',prompt='assets/tiger-projectile/prompt.txt',sampling='whole-frame nearest-neighbor; same 130-pixel native standing height; fixed front sole; no tween',axis=AXIS,frontSole=FRONT_SOLE,frames=records,timeline=timeline)
 (ART/'manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n')
 integrity=dict(version=VERSION,sha256=sha(OUT),changedSprite='DT_canon_3',frames=6,timelineFrames=18,releaseFrame=7,gameplayBytecodeUnchanged=True,projectileCodeAndOtherSpritesUnchanged=True,changedABC=changed_abc)
 (QA/'integrity.json').write_text(json.dumps(integrity,ensure_ascii=False,indent=2)+'\n')
 preview=(ROOT/'index.html').read_text().replace('armor-hero-emperor-combo-0.130.0.swf?v=0.130.0','armor-hero-tiger-proportions-0.130.1.swf?v=0.130.1').replace('<html lang="zh-CN">','<html lang="zh-CN">\n<base href="/">')
 (QA/'preview.html').write_text(preview)
 sheet=Image.new('RGB',(1008,180),'#192634');d=ImageDraw.Draw(sheet)
 standing=Image.open(ART/'standing-reference.png');sheet.paste(standing,(30,32),standing);d.text((25,8),'Existing idle',fill='white')
 for n,r in enumerate(records):
  im=Image.open(ROOT/r['file']);x=(n+1)*144;sheet.paste(im,(x,25),im);d.text((x+20,8),f'Pose {n+1} / F{KEYS[n]}',fill='white')
 sheet.save(QA/'proportions-review.png');print(json.dumps(integrity))

if __name__=='__main__':main()
