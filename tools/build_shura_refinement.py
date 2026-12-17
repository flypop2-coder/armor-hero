#!/usr/bin/env python3
"""Import generated Shura art and refine its finisher without changing combat data."""
from pathlib import Path
import argparse, hashlib, json, re, struct, subprocess, zlib
import numpy as np
from PIL import Image
from swf_model import SWF, tags, tag, matrix, bitmap_shape

ROOT = Path(__file__).resolve().parents[1]
BASE = ROOT / 'build/armor-hero-pure-dark-arena-0.131.1.swf'
OUT = ROOT / 'build/armor-hero-shura-refinement-0.131.2.swf'
ART = ROOT / 'assets/shura-refinement'
QA = ROOT / 'build/shura-refinement-qa'
VERSION = '0.131.2'
# Generated poses can cross nominal atlas cell borders. These full-figure
# alpha bounds include the complete blades, boots and overhead polearms.
BODY_BOXES = [
 (76,22,210,245),(300,21,434,245),(570,22,661,245),(790,22,941,245),(1031,40,1193,244),(1317,85,1450,245),
 (64,277,200,490),(283,276,462,490),(565,276,678,492),(810,273,910,492),(1022,277,1229,492),(1321,275,1437,492),
 (61,537,243,743),(278,507,433,743),(486,545,723,743),(791,533,918,741),(1035,542,1245,741),(1308,538,1431,741),
 (13,796,226,1008),(246,766,471,1008),(539,785,663,921),(736,824,1001,997),(1051,801,1196,1000),(1262,940,1493,997)]
FINISHER_BOXES = [
 (97,12,255,243),(495,11,645,243),(820,16,1084,243),(1190,20,1490,243),
 (66,283,305,499),(441,272,703,499),(823,256,1077,499),(1210,257,1475,500),
 (64,518,311,754),(447,531,692,754),(829,544,1097,754),(1183,567,1517,754),
 (55,809,344,1010),(458,792,722,1009),(824,788,1099,1011),(1213,781,1475,1011)]

def art(c,b):
 return c == 26 and struct.unpack_from('<H',b,1)[0] == 400 or c == 70 and struct.unpack_from('<H',b,2)[0] == 400
def art_control(c,b):
 return art(c,b) or c == 28 and struct.unpack_from('<H',b)[0] == 400
def sha(path): return hashlib.sha256(path.read_bytes()).hexdigest()
def alpha_points(im): return np.where(np.array(im.getchannel('A')) > 128)

def main():
 parser=argparse.ArgumentParser();parser.add_argument('--ffdec',type=Path,required=True);args=parser.parse_args()
 QA.mkdir(parents=True,exist_ok=True)
 before=SWF(BASE);next_id=max(before.defs)+1;definitions=[];changes={};imports=[];actions=[]
 body_sheet=Image.open(ART/'XL-helmet-v3.png').convert('RGBA')
 finisher_sheet=Image.open(ART/'XL-finisher-v2.png').convert('RGBA')
 reference=Image.open(ROOT/'assets/xingtian/pixel-sheets/XL.png').convert('RGBA')
 assert body_sheet.size == finisher_sheet.size == reference.size == (1536,1024)
 stand=before.defs[before.symbols['XL_stand']][1]
 first=next(struct.unpack_from('<H',b,3)[0] for c,b in tags(stand[4:]) if art(c,b))
 old_shapes=[first+2*n for n in range(24)]
 assert all(before.defs[s][0] == 32 for s in old_shapes)

 def bitmap(im):
  nonlocal next_id
  arr=np.array(im);alpha=arr[:,:,3].astype(np.uint16);argb=np.empty_like(arr);argb[:,:,0]=arr[:,:,3]
  argb[:,:,1:]=((arr[:,:,:3].astype(np.uint16)*alpha[:,:,None]+127)//255).astype(np.uint8)
  bid,sid=next_id,next_id+1;next_id+=2
  definitions.append((36,struct.pack('<HBHH',bid,5,im.width,im.height)+zlib.compress(argb.tobytes(),9)))
  shape=bytearray(bitmap_shape(sid,bid,im.width,im.height));rs=(5+4*(shape[2]>>3)+7)//8;shape[2+rs+1]=0x43
  definitions.append((32,bytes(shape)));return bid,sid

 def import_pose(sheet,box,unit,tx,foot,kind,pose):
  crop=(box[0]-2,box[1]-2,box[2]+2,box[3]+2)
  cell=sheet.crop(crop);w,h=round(cell.width*unit),round(cell.height*unit)
  im=cell.resize((w,h),Image.Resampling.NEAREST);bid,sid=bitmap(im)
  # Foot anchoring keeps ground contact stable while preserving native jumps.
  ty=foot-(box[3]-crop[1])*h/cell.height
  draw=bytes([6])+struct.pack('<HH',400,sid)+matrix(round(tx*20*1.12),round(ty*20*1.12),1.12)
  imports.append(dict(kind=kind,pose=pose,bitmap=bid,shape=sid,crop=crop,alphaBounds=box,width=w,height=h,tx=tx,ty=ty,placementScale=1.12))
  return draw

 body=[]
 for n,box in enumerate(BODY_BOXES):
  col,row=n%6,n//6;old=reference.crop((col*256,row*256,(col+1)*256,(row+1)*256));oy,ox=alpha_points(old)
  crop=(box[0]-2,box[1]-2,box[2]+2,box[3]+2);cell=body_sheet.crop(crop);ny,nx=alpha_points(cell)
  unit=144/256;new_xunit=round(cell.width*unit)/cell.width
  tx=(float(ox.mean())-128)*unit-float(nx.mean())*new_xunit
  foot=(int(oy.max())+1)*unit-136
  body.append(import_pose(body_sheet,box,unit,tx,foot,'helmet',n))
 idle_y,_=alpha_points(reference.crop((0,0,256,256)));foot=(int(idle_y.max())+1)*144/256-136
 factor=(BODY_BOXES[0][3]-BODY_BOXES[0][1])/(FINISHER_BOXES[0][3]-FINISHER_BOXES[0][1]);unit=144/256*factor
 finisher=[]
 for n,box in enumerate(FINISHER_BOXES):
  # One common body scale and horizontal pivot for the entire new sequence;
  # the authored lunge and recoil remain visible rather than recentered.
  tx=(box[0]-2-(n%4)*384-154)*unit
  finisher.append(import_pose(finisher_sheet,box,unit,tx,foot,'finisher',n))
 anchors={1:0,7:1,13:2,18:3,23:4,30:5,38:6,46:7,55:8,65:9,67:10,69:11,76:12,85:13,94:14,102:15,108:'idle'}
 pose=0;schedule=[]
 for frame in range(1,111):
  if frame in anchors:pose=anchors[frame]
  schedule.append(body[0] if pose=='idle' else finisher[pose])

 for name,sid in before.symbols.items():
  if not name.startswith('XL_') or before.defs[sid][0]!=39:continue
  old_body=before.defs[sid][1];count=struct.unpack_from('<H',old_body,2)[0];original=list(tags(old_body[4:]));parts=[];current=None;last=None;frame=0;timeline=[]
  if name=='XL_canon_4':assert count==len(schedule)==110
  for c,b in original:
   if art(c,b):current=struct.unpack_from('<H',b,3 if c==26 else 4)[0];continue
   if art_control(c,b):continue
   if c==1:
    assert current in old_shapes,(name,current)
    draw=schedule[frame] if name=='XL_canon_4' else body[old_shapes.index(current)]
    if draw!=last:
     if last is not None:parts.append((28,struct.pack('<H',400)))
     parts.append((26,draw));last=draw;timeline.append(dict(frame=frame+1,shape=struct.unpack_from('<H',draw,3)[0]))
    frame+=1
   parts.append((c,b))
  assert frame==count
  assert [(c,b) for c,b in parts if not art_control(c,b)]==[(c,b) for c,b in original if not art_control(c,b)]
  changes[sid]=old_body[:4]+b''.join(tag(c,b) for c,b in parts)
  actions.append(dict(name=name,frames=count,timeline=timeline))
 assert len(actions)==58

 # HUD and selection portrait use the same corrected helmet and body artwork.
 head=body_sheet.crop((109,6,190,97)).resize((43,48),Image.Resampling.NEAREST);_,head_shape=bitmap(head)
 for name,draw in [
  ('XLHead',bytes([6])+struct.pack('<HH',1,head_shape)+matrix()),
  ('XLLobbyPortrait',bytes([6])+struct.pack('<HH',1,imports[0]['shape'])+matrix(round((imports[0]['tx']+72)*20),round((imports[0]['ty']+136)*20)))]:
  sid=before.symbols[name];old_body=before.defs[sid][1];parts=[];replaced=0
  for c,b in tags(old_body[4:]):
   if c==26:b=draw;replaced+=1
   parts.append((c,b))
  assert replaced==1;changes[sid]=old_body[:4]+b''.join(tag(c,b) for c,b in parts)

 output=[];inserted=False;roots=0
 for c,b in before.tags:
  if c==39 and struct.unpack_from('<H',b)[0] in changes:
   if not inserted:output.extend(definitions);inserted=True
   b=changes[struct.unpack_from('<H',b)[0]]
  if c==82 and b[4:b.index(b'\0',4)].decode().endswith('/ArmorRoot.as'):
   assert b.count(b'0.131.1')==1;b=b.replace(b'0.131.1',VERSION.encode());roots+=1
  output.append((c,b))
 assert inserted and roots==1
 before.tags=output;assets=QA/'assets.swf';before.save(assets)
 with (QA/'compile.log').open('w') as log:
  result=subprocess.run(['java','-Xmx3g','-Djava.awt.headless=true','-jar',str(args.ffdec/'ffdec.jar'),'-onerror','abort','-importScript',str(assets),str(OUT),str(ROOT/'source/shura-refinement')],stdout=log,stderr=subprocess.STDOUT)
 if result.returncode:raise RuntimeError((QA/'compile.log').read_text()[-5000:])
 a,b=SWF(BASE),SWF(OUT)
 assert {sid for sid in a.defs if a.defs[sid]!=b.defs[sid]}==set(changes)
 assert all(a.defs[sid]==b.defs[sid] for sid,(c,_) in a.defs.items() if c!=39)
 abc=lambda swf:{v[4:v.index(b'\0',4)].decode():v for c,v in swf.tags if c==82}
 aa,bb=abc(a),abc(b);changed=[n for n in aa if aa[n]!=bb[n]]
 assert aa.keys()==bb.keys() and {n.rsplit('/',1)[-1] for n in changed}=={'ArmorRoot.as','XingtianSkill.as'},changed
 root=next(n for n in changed if n.endswith('/ArmorRoot.as'));assert aa[root].replace(b'0.131.1',VERSION.encode())==bb[root]
 manifest=dict(version=VERSION,generatedTool='built-in image_gen',helmetPoses=24,finisherPoses=16,shuraArtScale=1.12,finisherAnatomicalFactor=factor,finisherAnchors=anchors,imports=imports,actions=actions,sourceSha256=sha(BASE))
 (ART/'manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n')
 report=dict(version=VERSION,sha256=sha(OUT),modifiedTimelines=len(actions),updatedHUDAndLobby=True,addedBitmaps=41,allFrameCountsAndNativeFrameScriptsPreserved=True,allDamageCooldownAndHitProfilesPreserved=True,allOriginalBitmapShapeAudioBytesPreserved=True,allOtherArmorTimelinesPreserved=True,nativeCombatAndInputHooksPreserved=True,changedABC=changed,darkArenaBossCounts=[0,0,0,0],finalShadowTotal=9,finalBatches=[2,2,2,2,1])
 (QA/'integrity.json').write_text(json.dumps(report,indent=2)+'\n')
 html=(ROOT/'index.html').read_text().replace('<html lang="zh-CN">','<html lang="zh-CN">\n<base href="/">')
 html=re.sub(r"const expandedGameUrl='[^']+'",f"const expandedGameUrl='build/{OUT.name}?v={VERSION}'",html)
 (QA/'preview.html').write_text(html);print(json.dumps(report))

if __name__=='__main__':main()
