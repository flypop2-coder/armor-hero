#!/usr/bin/env python3
"""Import the palette/physique edit without rescaling the smaller helmets back up."""
from pathlib import Path
import hashlib,json,struct,zlib
import numpy as np
from PIL import Image,ImageDraw
from swf_model import SWF,tags,tag,bitmap_shape,placement,DEFINITIONS
from build_emperor_punch_v2 import is_art,art_control

ROOT=Path(__file__).resolve().parents[1]
BASE=ROOT/'build/armor-hero-tiger-palm-0.130.2.swf'
OUT=ROOT/'build/armor-hero-emperor-consistency-0.130.3.swf'
QA=ROOT/'build/emperor-consistency-qa'
ART=ROOT/'assets/emperor-punch-v3'
PREVIOUS=ROOT/'assets/emperor-punch-v2'
VERSION='0.130.3'
SIZE=(180,144)
AXIS=(80,140)
SOLE=(114,138)

def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()

def color_metrics(im):
 a=np.asarray(im.convert('RGBA'));rgb=a[:,:,:3].astype(float);core=a[:,:,3]>128
 gold=core&(rgb[:,:,0]>80)&(rgb[:,:,0]>rgb[:,:,2]*1.3)&(rgb[:,:,1]>rgb[:,:,2]*1.18)
 silver=core&(rgb.min(2)>150)&((rgb.max(2)-rgb.min(2))<40)
 return dict(goldMedian=np.median(rgb[gold],axis=0).tolist(),brightNeutralFraction=float(silver.sum()/core.sum()),opaquePixels=int(core.sum()))

def main():
 QA.mkdir(parents=True,exist_ok=True);(ART/'frames').mkdir(parents=True,exist_ok=True)
 old_manifest=json.loads((PREVIOUS/'manifest.json').read_text())
 atlas=Image.open(ART/'punch-atlas-original.png').convert('RGBA')
 old_atlas=Image.open(PREVIOUS/'punch-atlas-original.png').convert('RGBA')
 assert atlas.size==old_atlas.size,(atlas.size,old_atlas.size)
 before=SWF(BASE);next_id=max(before.defs)+1;definitions=[];pictures={};records=[]
 for old in old_manifest['frames']:
  # The edited atlas preserves the original coordinate system. Never fit
  # each figure to its new top-of-head bbox: that would enlarge its torso
  # again and undo the requested helmet reduction.
  tile=atlas.crop(old['cell']);core=np.asarray(tile.getchannel('A'))>128;yy,xx=np.where(core)
  box=(int(xx.min()),int(yy.min()),int(xx.max()+1),int(yy.max()+1));bottom=box[3]
  feet=np.where(core[max(0,bottom-8):bottom])[1];feet=feet[feet>(box[0]+box[2])/2]
  foot=((float(feet.min())+float(feet.max()))/2,bottom)
  crop=(max(0,box[0]-3),max(0,box[1]-3),min(tile.width,box[2]+3),min(tile.height,box[3]+3))
  cut=tile.crop(crop);scale=old['wholeFigureScale']
  small=cut.resize((round(cut.width*scale),round(cut.height*scale)),Image.Resampling.NEAREST)
  offset=(round(SOLE[0]-(foot[0]-crop[0])*scale),round(SOLE[1]-(foot[1]-crop[1])*scale))
  assert min(offset)>=0 and offset[0]+small.width<=SIZE[0] and offset[1]+small.height<=SIZE[1]
  im=Image.new('RGBA',SIZE);im.alpha_composite(small,offset)
  name=f"p{old['combo']}-{old['pose']}.png";file=ART/'frames'/name;im.save(file)
  rgba=np.asarray(im);alpha=rgba[:,:,3].astype(np.uint16);argb=np.empty_like(rgba);argb[:,:,0]=rgba[:,:,3]
  argb[:,:,1:]=((rgba[:,:,:3].astype(np.uint16)*alpha[:,:,None]+127)//255).astype(np.uint8)
  bid,sid=next_id,next_id+1;next_id+=2
  definitions.append((36,struct.pack('<HBHH',bid,5,*SIZE)+zlib.compress(argb.tobytes(),9)))
  shape=bytearray(bitmap_shape(sid,bid,*SIZE));rs=(5+4*(shape[2]>>3)+7)//8;shape[2+rs+1]=0x43
  definitions.append((32,bytes(shape)));pictures[(old['combo'],old['pose'])]=sid
  records.append(dict(combo=old['combo'],pose=old['pose'],file=str(file.relative_to(ROOT)),sha256=sha(file),size=SIZE,sourceCell=old['cell'],crop=crop,sourceFrontSole=foot,wholeFigureScale=scale,offset=offset))
 replacements={};actions=[];poses={1:1,3:2,4:3,6:4,7:5}
 for advancing in [False,True]:
  for combo in range(1,6):
   name='EM_sk_step_p'+('' if combo==1 else str(combo)) if advancing else 'EM_sk_p'+str(combo)
   sid=before.symbols[name];body=before.defs[sid][1];original=list(tags(body[4:]));parts=[];frame=1;last=None;timeline=[]
   idle=next(b for c,b in original if is_art(c,b) and struct.unpack_from('<H',b,3)[0]==5897)
   for code,data in original:
    if art_control(code,data):continue
    if code==1:
     drawing=placement(pictures[(combo,poses[frame])],first=True,tx=-AXIS[0]*20,ty=-AXIS[1]*20) if frame in poses else idle if frame==10 else None
     if drawing is not None:
      if last is not None:parts.append((28,struct.pack('<H',400)))
      parts.append((26,drawing));last=drawing;timeline.append(dict(frame=frame,pose=poses.get(frame,'original idle'),shape=struct.unpack_from('<H',drawing,3)[0]))
     frame+=1
    parts.append((code,data))
   assert [(c,b) for c,b in parts if not art_control(c,b)]==[(c,b) for c,b in original if not art_control(c,b)]
   replacements[sid]=body[:4]+b''.join(tag(c,b) for c,b in parts)
   actions.append(dict(name=name,frames=frame-1,combo=combo,advancing=advancing,timeline=timeline))
 output=[];roots=0
 for code,body in before.tags:
  if code==39 and struct.unpack_from('<H',body)[0] in replacements:body=replacements[struct.unpack_from('<H',body)[0]]
  if code==82 and body[4:body.index(b'\0',4)].decode().endswith('/ArmorRoot.as'):
   assert body.count(b'0.130.2')==1;body=body.replace(b'0.130.2',VERSION.encode());roots+=1
  output.append((code,body))
 assert roots==1;insert=next(i for i,(c,b) in enumerate(output) if c in DEFINITIONS)
 before.tags=output[:insert]+definitions+output[insert:];before.save(OUT)
 original,after=SWF(BASE),SWF(OUT)
 changed=[i for i in original.defs if original.defs[i]!=after.defs[i]];assert set(changed)==set(replacements)
 abc=lambda s:{b[4:b.index(b'\0',4)].decode():b for c,b in s.tags if c==82}
 aa,bb=abc(original),abc(after);changed_abc=[n for n in aa if aa[n]!=bb[n]]
 assert set(aa)==set(bb) and len(changed_abc)==1 and changed_abc[0].endswith('/ArmorRoot.as')
 assert aa[changed_abc[0]].replace(b'0.130.2',VERSION.encode())==bb[changed_abc[0]]
 colors={name:color_metrics(im) for name,im in [('previous',old_atlas),('updated',atlas),('idle',Image.open(ART/'idle-reference.png')),('walk',Image.open(ART/'walk-reference.png'))]}
 target=np.mean([colors[n]['goldMedian'] for n in ['idle','walk']],axis=0)
 for n in ['previous','updated']:colors[n]['goldDistanceToReferences']=float(np.linalg.norm(np.array(colors[n]['goldMedian'])-target))
 assert colors['updated']['goldDistanceToReferences']<colors['previous']['goldDistanceToReferences']
 manifest=dict(version=VERSION,sourceSwf=str(BASE.relative_to(ROOT)),sourceSha256=sha(BASE),generatedWith='built-in image_gen',sourceAtlas='assets/emperor-punch-v3/punch-atlas-original.png',sourceAtlasSha256=sha(ART/'punch-atlas-original.png'),prompt='assets/emperor-punch-v3/prompt.txt',referenceFiles=['assets/emperor-punch-v3/idle-reference.png','assets/emperor-punch-v3/walk-reference.png'],sampling='original fixed scale; whole-figure nearest-neighbor; front sole registration; no bounding-height normalization',axis=AXIS,frontSole=SOLE,frames=records,actions=actions,colorAudit=colors)
 (ART/'manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n')
 integrity=dict(version=VERSION,sha256=sha(OUT),frames=25,changedSprites=10,gameplayBytecodeUnchanged=True,otherArtAndTimelinesPreserved=True,unchangedTigers=['DT_canon_2','DT_canon_3'],unchangedEmperorIdleAndWalk=True,changedABC=changed_abc)
 (QA/'integrity.json').write_text(json.dumps(integrity,ensure_ascii=False,indent=2)+'\n')
 (QA/'color-audit.json').write_text(json.dumps(colors,ensure_ascii=False,indent=2)+'\n')
 preview=(ROOT/'index.html').read_text().replace('armor-hero-tiger-palm-0.130.2.swf?v=0.130.2','armor-hero-emperor-consistency-0.130.3.swf?v=0.130.3').replace('<html lang="zh-CN">','<html lang="zh-CN">\n<base href="/">')
 (QA/'preview.html').write_text(preview)
 sheet=Image.new('RGB',(180*7,168*5),'#1b2938');d=ImageDraw.Draw(sheet)
 for row in range(5):
  y=row*168;ref=Image.open(ART/('idle-reference.png' if row%2==0 else 'walk-reference.png'))
  sheet.paste(ref,(45,y+21),ref);d.text((12,y+4),'Original idle' if row%2==0 else 'Original walk',fill='white')
  old=Image.open(PREVIOUS/'frames'/f'p{row+1}-3.png');sheet.paste(old,(180,y+20),old);d.text((192,y+4),'Previous contact',fill='white')
  for col in range(5):
   frame=Image.open(ART/'frames'/f'p{row+1}-{col+1}.png');x=(col+2)*180;sheet.paste(frame,(x,y+20),frame);d.text((x+12,y+4),f'P{row+1} / {col+1}',fill='white')
 sheet.save(QA/'consistency-review.png')
 print(json.dumps(dict(**integrity,colorAudit=colors)))

if __name__=='__main__':main()
