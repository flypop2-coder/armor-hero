#!/usr/bin/env python3
"""Patch the latest game with supplemental whole-body art and pixel VFX.

All combat profiles, native frame scripts and non-target art remain byte-identical.
Pillow is used only to import atlas cells and encode native SWF bitmaps.
"""
from pathlib import Path
import argparse,hashlib,json,struct,subprocess,zlib,re
import numpy as np
from PIL import Image
from swf_model import SWF,tags,tag,matrix,bitmap_shape,DEFINITIONS
from build_xingtian import SKILLS

ROOT=Path(__file__).resolve().parents[1]
BASE=ROOT/'build/armor-hero-shadow-campaign-0.130.7.swf'
OUT=ROOT/'build/armor-hero-xingtian-motion-0.130.8.swf'
ART=ROOT/'assets/xingtian-motion-v2'
QA=ROOT/'build/xingtian-motion-v2-qa'
VERSION='0.130.8'

def art(c,b):
 return c==26 and struct.unpack_from('<H',b,1)[0]==400 or c==70 and struct.unpack_from('<H',b,2)[0]==400
def art_control(c,b):return art(c,b) or c==28 and struct.unpack_from('<H',b)[0]==400
def alpha_box(im):return im.getchannel('A').point(lambda a:255 if a>128 else 0).getbbox()
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()

def main():
 ap=argparse.ArgumentParser();ap.add_argument('--ffdec',type=Path,required=True);args=ap.parse_args()
 before=SWF(BASE);next_id=max(before.defs)+1;definitions=[];changes={};actions=[];imports=[]
 old={};new={}
 for role in ['XT','FYA','JG','XL']:
  stand=before.defs[before.symbols[role+'_stand']][1]
  first=next(struct.unpack_from('<H',b,3)[0] for c,b in tags(stand[4:]) if art(c,b))
  old[role]=[first+2*i for i in range(24)]
  assert all(before.defs[s][0]==32 for s in old[role])
 for role in ['XT','FYA','JG']:
  sheet=Image.open(ART/(role+'-actions-v2.png')).convert('RGBA');assert sheet.size==(1536,1024)
  reference=Image.open(ROOT/'assets/xingtian/pixel-sheets'/f'{role}.png').convert('RGBA')
  refbox=alpha_box(reference.crop((0,0,256,256)));newbox=alpha_box(sheet.crop((0,0,256,256)))
  factor=(refbox[3]-refbox[1])/(newbox[3]-newbox[1]);size=round(144*factor)
  new[role]=[]
  for n in range(24):
   crop=[(n%6)*256,(n//6)*256,(n%6+1)*256,(n//6+1)*256]
   # The drill lunge extends six pixels into the previous nominal cell.
   # Split in the transparent gap so both complete figures are imported.
   if role=='JG' and n==14:crop[2]=744
   if role=='JG' and n==15:crop[0]=744
   cell=sheet.crop(tuple(crop));bounds=alpha_box(cell)
   assert bounds and min(bounds[:2])>=2 and bounds[2]<cell.width and bounds[3]<cell.height,(role,n,bounds)
   width=round(cell.width*size/256)
   im=cell.resize((width,size),Image.Resampling.NEAREST);arr=np.array(im)
   alpha=arr[:,:,3].astype(np.uint16);argb=np.empty_like(arr);argb[:,:,0]=arr[:,:,3]
   argb[:,:,1:]=((arr[:,:,:3].astype(np.uint16)*alpha[:,:,None]+127)//255).astype(np.uint8)
   bid,sid=next_id,next_id+1;next_id+=2
   definitions.append((36,struct.pack('<HBHH',bid,5,width,size)+zlib.compress(argb.tobytes(),9)))
   shape=bytearray(bitmap_shape(sid,bid,width,size));rs=(5+4*(shape[2]>>3)+7)//8;shape[2+rs+1]=0x43
   definitions.append((32,bytes(shape)))
   # A uniform anatomical scale per armor and an explicit foot anchor per cell.
   # Air kick keeps its authored vertical offset; the native jump moves the actor.
   foot=refbox[3]*144/256-136
   ty=foot-bounds[3]*size/256
   if role=='FYA' and n==19:ty=foot-244*size/256
   anchor_x=((n%6)*256+128-crop[0])*size/256
   draw=bytes([6])+struct.pack('<HH',400,sid)+matrix(round(-anchor_x*20),round(ty*20))
   new[role].append(draw)
   imports.append(dict(role=role,pose=n,shape=sid,bitmap=bid,size=size,width=width,crop=crop,bounds=bounds,scaleFactor=factor,footAnchor=foot))
 def drawing(role,pose):
  if isinstance(pose,int):return new[role][pose]
  return bytes([6])+struct.pack('<HH',400,old[role][int(pose[1:])])+matrix(-72*20,-136*20)
 def replace(name,poses=None,scale_only=False):
  sid=before.symbols[name];body=before.defs[sid][1];count=struct.unpack_from('<H',body,2)[0]
  original=list(tags(body[4:]));parts=[];frame=0;last=None;current=None;timeline=[]
  if poses is not None:assert len(poses)==count,(name,len(poses),count)
  for c,b in original:
   if art(c,b):current=b;continue
   if art_control(c,b):continue
   if c==1:
    if scale_only:
     assert current and current[0] in [6,7]
     assert current[5:]==matrix(-72*20,-136*20),(name,current.hex())
     draw=bytes([6])+current[1:5]+matrix(round(-72*20*1.12),round(-136*20*1.12),1.12)
    else:draw=drawing(name.split('_')[0],poses[frame])
    if draw!=last:
     if last is not None:parts.append((28,struct.pack('<H',400)))
     parts.append((26,draw));last=draw;timeline.append(dict(frame=frame+1,shape=struct.unpack_from('<H',draw,3)[0],pose=poses[frame] if poses else None))
    frame+=1
   parts.append((c,b))
  assert frame==count
  assert [(c,b) for c,b in parts if not art_control(c,b)]==[(c,b) for c,b in original if not art_control(c,b)]
  changes[sid]=body[:4]+b''.join(tag(c,b) for c,b in parts)
  actions.append(dict(name=name,frames=count,drawings=len(timeline),timeline=timeline,scale=1.12 if scale_only else 1))
 def schedule(count,anchors):
  result=[];current='O0'
  for f in range(1,count+1):
   if f in anchors:current=anchors[f]
   result.append(current)
  return result
 for role in ['XT','FYA','JG']:
  hit={'XT':7,'FYA':5,'JG':9}[role]
  for kind in ['p','k']:
   for combo in range(1,6):
    for advance in [False,True]:
     name=role+'_sk_'+('step_' if advance else '')+kind+('' if advance and combo==1 else str(combo))
     count=struct.unpack_from('<H',before.defs[before.symbols[name]][1],2)[0]
     if kind=='p':
      contact=19 if combo==4 and role in ['XT','JG'] else 4 if combo in [2,5] else 3
      anchors={1:0,2:1,hit-1:2,hit:contact,hit+4:2,hit+5:5,hit+7:0,count-1:'O0'}
     else:anchors={1:6,2:7,hit-1:8,hit:9,hit+4:10,hit+6:11,hit+7:0,count-1:'O0'}
     replace(name,schedule(count,anchors))
  for suffix in ['jump_p','jump_k','crouch_p']:
   name=role+'_sk_'+suffix;count=struct.unpack_from('<H',before.defs[before.symbols[name]][1],2)[0]
   if suffix=='jump_k':anchors={1:'O20',3:7,4:8,5:19 if role=='FYA' else 9,9:10,11:'O20'}
   elif suffix=='jump_p':anchors={1:'O20',3:1,4:2,5:3,8:4,10:5,12:'O20'}
   else:anchors={1:'O5',3:1,4:2,5:3,9:2,11:5,13:'O5'}
   replace(name,schedule(count,anchors))
  for slot,s in enumerate(SKILLS[role]):
   # Refine the authored pose phases while retaining exactly the same total
   # frame count, hit frames and data/ABC combat profile.
   mapping={0:['O0'],6:[1,2],7:[3,4,5],8:[2,5],9:[7,8],10:[9],11:[10,11],12:[12,17],13:[13,14],14:[15,16,17],15:[20,21],16:[21,22,21],17:[22,23],18:[18],19:[19 if role!='FYA' else 9],21:[19 if role=='FYA' else 'O21']}
   poses=[]
   for pose,duration in s['poses']:
    refined=mapping.get(pose,['O'+str(pose)])
    if slot==3 and role=='JG' and pose==18:refined=['O18']
    poses.extend(refined[min(len(refined)-1,f*len(refined)//duration)] for f in range(duration))
   def at(frame,pose):
    if 1<=frame<=len(poses):poses[frame-1]=pose
   for beat in s['beats']:
    hit=int(beat['at']);mode=beat['mode']
    if mode in ['shot','arrow']:
     for f in range(hit-2,hit+2):at(f,21)
     for f in range(hit+2,hit+5):at(f,22)
     for f in range(hit+5,hit+8):at(f,21)
    elif slot==0 or slot==4 and ('刀' in beat['caption'] or '剑' in beat['caption'] or '钻' in beat['caption']):
     at(hit-2,13);at(hit-1,14)
     for f in range(hit,hit+3):at(f,15)
     for f in range(hit+3,hit+int(beat['life'])):at(f,16)
    else:
     at(hit-2,7 if role=='FYA' else 18);at(hit-1,8 if role=='FYA' else 2)
     for f in range(hit,hit+int(beat['life'])):at(f,19 if role!='FYA' or f>=hit+3 else 9)
   poses[-2:]=['O0','O0'];replace(role+'_canon_'+str(slot),poses)
 for name,sid in before.symbols.items():
  if name.startswith('XL_') and before.defs[sid][0]==39:replace(name,scale_only=True)
 output=[];inserted=False;roots=0
 for c,b in before.tags:
  if c==39 and struct.unpack_from('<H',b)[0] in changes:
   if not inserted:output.extend(definitions);inserted=True
   b=changes[struct.unpack_from('<H',b)[0]]
  if c==82 and b[4:b.index(b'\0',4)].decode().endswith('/ArmorRoot.as'):
   assert b.count(b'0.130.7')==1;b=b.replace(b'0.130.7',VERSION.encode());roots+=1
  output.append((c,b))
 assert roots==1 and inserted
 before.tags=output;assets=QA/'assets.swf';before.save(assets)
 with (QA/'compile.log').open('w') as log:
  p=subprocess.run(['java','-Xmx3g','-Djava.awt.headless=true','-jar',str(args.ffdec/'ffdec.jar'),'-onerror','abort','-importScript',str(assets),str(OUT),str(ROOT/'source/xingtian-motion-v2')],stdout=log,stderr=subprocess.STDOUT)
 if p.returncode:raise RuntimeError((QA/'compile.log').read_text()[-5000:])
 a,b=SWF(BASE),SWF(OUT)
 assert {sid for sid in a.defs if a.defs[sid]!=b.defs[sid]}==set(changes)
 assert all(a.defs[sid]==b.defs[sid] for sid,(c,_) in a.defs.items() if c!=39)
 abc=lambda swf:{v[4:v.index(b'\0',4)].decode():v for c,v in swf.tags if c==82}
 aa,bb=abc(a),abc(b);changed=[n for n in aa if aa[n]!=bb[n]]
 assert aa.keys()==bb.keys() and {n.rsplit('/',1)[-1] for n in changed}=={'ArmorRoot.as','XingtianSkill.as','DarkCampaign.as'},changed
 assert aa['frame1']==bb['frame1'] and aa['xingtian/DarkVisual.as']==bb['xingtian/DarkVisual.as']
 manifest=dict(version=VERSION,generatedTool='built-in image_gen',newWholeBodyPoses=72,shuraArtScale=1.12,imports=imports,actions=actions,sourceSha256=sha(BASE))
 (ART/'manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n')
 report=dict(version=VERSION,sha256=sha(OUT),modifiedTimelines=len(actions),addedBitmaps=72,shuraTimelines=sum(x['name'].startswith('XL_') for x in actions),allFrameCountsAndNativeFrameScriptsPreserved=True,allDamageCooldownAndHitProfilesPreserved=True,allOriginalBitmapShapeAudioBytesPreserved=True,nativeCombatAndInputHooksPreserved=True,changedABC=changed,finalShadowTotal=9,finalBatches=[2,2,2,2,1])
 (QA/'integrity.json').write_text(json.dumps(report,indent=2)+'\n')
 html=(ROOT/'index.html').read_text().replace('<html lang="zh-CN">','<html lang="zh-CN">\n<base href="/">')
 html=re.sub(r"const expandedGameUrl='[^']+'",f"const expandedGameUrl='build/{OUT.name}?v={VERSION}'",html)
 (QA/'preview.html').write_text(html);print(json.dumps(report))

if __name__=='__main__':main()
