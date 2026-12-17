#!/usr/bin/env python3
"""Import five ImageGen whole-body punches without changing combat bytecode.

Only whole-cell cropping, one common nearest-neighbor scale, and foot
registration are applied to the generated artwork. No limb compositing,
inbetweening, stretching, or painted pixels are used by this importer.
"""
from pathlib import Path
import hashlib,json,struct,zlib
import numpy as np
from PIL import Image,ImageDraw
from swf_model import SWF,tags,tag,bitmap_shape,placement,DEFINITIONS

ROOT=Path(__file__).resolve().parents[1]
BASE=ROOT/'build/armor-hero-arena-reinforcements-0.129.2.swf'
OUT=ROOT/'build/armor-hero-emperor-combo-0.130.0.swf'
QA=ROOT/'build/emperor-combo-qa'
ART=ROOT/'assets/emperor-punch-v2'
VERSION='0.130.0'
SIZE=(180,144)
AXIS=(80,140)
SCALE=125/215  # Match the existing 125-pixel standing silhouette; do not stretch crouches.
FRONT_FOOT=(114,138)
NAMES=['lead straight','rear cross','rising uppercut','short hook','finishing straight']

def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def is_art(code,body):return code==26 and struct.unpack_from('<H',body,1)[0]==400
def art_control(code,body):return is_art(code,body) or code==28 and struct.unpack_from('<H',body)[0]==400

def import_frames():
 atlas=Image.open(ART/'punch-atlas-original.png').convert('RGBA')
 (ART/'frames').mkdir(parents=True,exist_ok=True)
 records=[]
 for row in range(5):
  for col in range(5):
   cell=(round(col*atlas.width/5),round(row*atlas.height/5),round((col+1)*atlas.width/5),round((row+1)*atlas.height/5))
   tile=atlas.crop(cell)
   alpha=np.asarray(tile.getchannel('A'))
   core=alpha>128
   ys,xs=np.where(core)
   box=(int(xs.min()),int(ys.min()),int(xs.max()+1),int(ys.max()+1))
   # Register the planted forward sole, not the changing body bounding box.
   # This preserves the authored crouch, hip rotation and rear-heel pivot.
   bottom=box[3]
   foot_y,foot_x=np.where(core[max(0,bottom-8):bottom])
   foot_x=foot_x[foot_x>(box[0]+box[2])/2]
   foot=((float(foot_x.min())+float(foot_x.max()))/2,bottom)
   crop=(max(0,box[0]-3),max(0,box[1]-3),min(tile.width,box[2]+3),min(tile.height,box[3]+3))
   cut=tile.crop(crop)
   sampled=cut.resize((round(cut.width*SCALE),round(cut.height*SCALE)),Image.Resampling.NEAREST)
   offset=(round(FRONT_FOOT[0]-(foot[0]-crop[0])*SCALE),round(FRONT_FOOT[1]-(foot[1]-crop[1])*SCALE))
   assert offset[0]>=0 and offset[1]>=0 and offset[0]+sampled.width<=SIZE[0] and offset[1]+sampled.height<=SIZE[1],(row,col,offset,sampled.size)
   frame=Image.new('RGBA',SIZE);frame.alpha_composite(sampled,offset)
   path=ART/'frames'/f'p{row+1}-{col+1}.png';frame.save(path)
   records.append(dict(combo=row+1,pose=col+1,name=NAMES[row],file=str(path.relative_to(ROOT)),sha256=sha(path),size=SIZE,cell=cell,crop=crop,sourceFrontSole=foot,wholeFigureScale=SCALE,offset=offset))
 return records

def main():
 QA.mkdir(parents=True,exist_ok=True)
 records=import_frames();before=SWF(BASE)
 next_id=max(before.defs)+1;definitions=[];pictures={}
 for r in records:
  im=Image.open(ROOT/r['file']).convert('RGBA');rgba=np.asarray(im)
  alpha=rgba[:,:,3].astype(np.uint16);argb=np.empty_like(rgba);argb[:,:,0]=rgba[:,:,3]
  argb[:,:,1:]=((rgba[:,:,:3].astype(np.uint16)*alpha[:,:,None]+127)//255).astype(np.uint8)
  bid,sid=next_id,next_id+1;next_id+=2
  definitions.append((36,struct.pack('<HBHH',bid,5,im.width,im.height)+zlib.compress(argb.tobytes(),9)))
  shape=bytearray(bitmap_shape(sid,bid,im.width,im.height));rect_size=(5+4*(shape[2]>>3)+7)//8
  shape[2+rect_size+1]=0x43 # Non-smoothed, clipped bitmap fill.
  definitions.append((32,bytes(shape)));pictures[(r['combo'],r['pose'])]=sid
 replacements={};actions=[]
 for advancing in [False,True]:
  for combo in range(1,6):
   name='EM_sk_step_p'+('' if combo==1 else str(combo)) if advancing else 'EM_sk_p'+str(combo)
   sid=before.symbols[name];body=before.defs[sid][1];original=list(tags(body[4:]))
   frame=1;parts=[];previous=None;timeline=[]
   # Two anticipation ticks, one drive tick, contact at the unchanged hit
   # frame 4 (held at 5), then recoil and a three-tick guarded recovery.
   poses={1:1,3:2,4:3,6:4,7:5}
   idle=next(b for c,b in original if is_art(c,b) and struct.unpack_from('<H',b,3)[0]==5897)
   for code,data in original:
    if art_control(code,data):continue
    if code==1:
     drawing=placement(pictures[(combo,poses[frame])],first=True,tx=-AXIS[0]*20,ty=-AXIS[1]*20) if frame in poses else idle if frame==10 else None
     if drawing is not None:
      if previous is not None:parts.append((28,struct.pack('<H',400)))
      parts.append((26,drawing));previous=drawing
      timeline.append(dict(frame=frame,pose=poses.get(frame,'original idle'),shape=struct.unpack_from('<H',drawing,3)[0]))
     frame+=1
    parts.append((code,data))
   assert [(c,b) for c,b in parts if not art_control(c,b)]==[(c,b) for c,b in original if not art_control(c,b)]
   replacements[sid]=body[:4]+b''.join(tag(c,b) for c,b in parts)
   actions.append(dict(name=name,combo=combo,advancing=advancing,frames=frame-1,contactFrame=4,contactHeldThrough=5,timeline=timeline))
 output=[];root_count=0
 for code,body in before.tags:
  if code==39 and struct.unpack_from('<H',body)[0] in replacements:body=replacements[struct.unpack_from('<H',body)[0]]
  if code==82 and body[4:body.index(b'\0',4)].decode().endswith('/ArmorRoot.as'):
   assert body.count(b'0.129.2')==1
   body=body.replace(b'0.129.2',VERSION.encode());root_count+=1
  output.append((code,body))
 assert root_count==1
 insert=next(i for i,(c,b) in enumerate(output) if c in DEFINITIONS)
 before.tags=output[:insert]+definitions+output[insert:];before.save(OUT)
 original,after=SWF(BASE),SWF(OUT)
 changed=[sid for sid in original.defs if original.defs[sid]!=after.defs[sid]]
 assert set(changed)==set(replacements)
 abc=lambda s:{b[4:b.index(b'\0',4)].decode():b for c,b in s.tags if c==82}
 aa,bb=abc(original),abc(after);changed_abc=[n for n in aa if aa[n]!=bb[n]]
 assert set(aa)==set(bb) and len(changed_abc)==1 and changed_abc[0].endswith('/ArmorRoot.as')
 assert aa[changed_abc[0]].replace(b'0.129.2',VERSION.encode())==bb[changed_abc[0]]
 manifest=dict(version=VERSION,sourceSwf=str(BASE.relative_to(ROOT)),sourceSha256=sha(BASE),generatedWith='built-in image_gen',sourceAtlas='assets/emperor-punch-v2/punch-atlas-original.png',sourceAtlasSha256=sha(ART/'punch-atlas-original.png'),prompt='assets/emperor-punch-v2/prompt.txt',sampling='whole-frame nearest-neighbor; fixed scale; planted forward sole registration; no tween',axis=AXIS,frontSole=FRONT_FOOT,frames=records,actions=actions)
 (ART/'manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n')
 result=dict(version=VERSION,sha256=sha(OUT),changedSprites=len(changed),changedABC=changed_abc,gameplayBytecodeUnchanged=True,otherSpritesSoundsWalkAndCampaignPreserved=True,actions=actions,frames=len(records))
 (QA/'integrity.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n')
 preview=(ROOT/'index.html').read_text().replace('armor-hero-arena-reinforcements-0.129.2.swf?v=0.129.2','armor-hero-emperor-combo-0.130.0.swf?v=0.130.0').replace('<html lang="zh-CN">','<html lang="zh-CN">\n<base href="/">')
 (QA/'preview.html').write_text(preview)
 # A reviewer sheet is separate from the untouched transparent game frames.
 sheet=Image.new('RGB',(SIZE[0]*5,SIZE[1]*5+100),'#182330');d=ImageDraw.Draw(sheet)
 for r in records:
  im=Image.open(ROOT/r['file']);x=(r['pose']-1)*SIZE[0];y=(r['combo']-1)*(SIZE[1]+20)
  sheet.paste(im,(x,y+20),im);d.text((x+8,y+4),f"P{r['combo']} / {r['pose']}",fill='white');d.line((x,y+20+138,x+SIZE[0],y+20+138),fill='#3a5268')
 sheet.save(QA/'contact-sheet.png')
 print(json.dumps(dict(version=VERSION,frames=len(records),actions=len(actions),sha256=sha(OUT),gameplayBytecodeUnchanged=True)))

if __name__=='__main__':main()
