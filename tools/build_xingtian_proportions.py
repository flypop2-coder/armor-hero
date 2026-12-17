"""Import recorded suit frames and fit existing XT combat silhouettes to the live-action proportions."""
import json
import struct
import zlib
from pathlib import Path
from tempfile import TemporaryDirectory

import numpy as np
from PIL import Image

from build_xingtian_combo import abc_name
from swf_model import SWF, bitmap_shape, matrix, tag, tags

ROOT = Path(__file__).resolve().parents[1]
ART = ROOT/'assets/xingtian-proportions'
JOBS = [
    ('build/armor-hero-web-0.135.8.swf','build/armor-hero-web-0.135.9.swf','0.135.8','0.135.9'),
    ('手机版/web/assets/armor-mobile-web-0.1.9.swf','手机版/web/assets/armor-mobile-web-0.1.10.swf','mobile-0.1.9','mobile-0.1.10')
]


def u16(data, pos=0):
    return struct.unpack_from('<H',data,pos)[0]


def place(shape, x, y):
    return bytes([6])+struct.pack('<HH',400,shape)+matrix(x*20,y*20)


def shape_bitmap(movie, shape):
    code,data=movie.defs[shape]
    end=2+(5+4*(data[2]>>3)+7)//8
    assert code==32 and data[end:end+2]==b'\x01\x43'
    return u16(data,end+2)


def decode(body):
    bid,fmt,w,h=struct.unpack_from('<HBHH',body)
    assert fmt==5
    pixels=np.frombuffer(zlib.decompress(body[7:]),dtype=np.uint8).reshape(h,w,4)
    return pixels


def fit_legacy(pixels, kind):
    """Map existing pixels to a higher belt line and narrower limb sections, keeping foot and joint centers."""
    h,w,_=pixels.shape
    ys,xs=np.nonzero(pixels[:,:,0]>=105)
    if not len(ys): return pixels
    top,bottom=ys.min(),ys.max()
    left,right=xs.min(),xs.max()
    # A fallen body lies on its side; apply the lengthwise fit in its own local axis.
    if kind=='fallen':
        return np.rot90(fit_legacy(np.rot90(pixels), 'standing'),-1)
    height=bottom-top+1
    low=kind in ('low','air')
    old_belt=.54 if low else .51
    new_belt=old_belt-(.027 if low else .058)
    pos=(np.arange(h)-top)/height
    old_y=np.interp(pos,[0,.17,new_belt,.76,1],[0,.18,old_belt,.77,1])*height+top
    old_y=np.where((pos<0)|(pos>1),np.arange(h),old_y).round().astype(int).clip(0,h-1)
    data=pixels[old_y].copy()
    scaled=np.zeros_like(data)
    x=np.arange(w)
    for y,row in enumerate(data):
        span=np.flatnonzero(row[:,0]>15)
        if not len(span): continue
        cuts=np.where(np.diff(span)>2)[0]+1
        for run in np.split(span,cuts):
            lo,hi=run[0],run[-1]
            middle=(hi+lo)/2
            t=pos[y]
            # In profile a horizontal kick and a sword can have long spans. Keep their reach.
            if t<new_belt or kind=='weapon' and t<.65:
                width=.96 if kind=='weapon' else .94
            elif hi-lo>height*.42:
                width=.98
            else:
                width=np.interp(t,[new_belt,.61,.76,.90,1],[.94,.83,.80,.85,.91])
            source=np.rint((x[lo:hi+1]-middle)/width+middle).astype(int)
            inside=(source>=lo)&(source<=hi)
            scaled[y,lo:hi+1][inside]=row[source[inside]]
    if kind in ('kick','kick-low','kick-high'):
        # Raised leg extends sideways. Thin perpendicular to the leg, away from torso and support foot.
        rel=(np.arange(w)-left)/max(1,right-left)
        for col in np.where(rel>.65)[0]:
            runs=np.flatnonzero(scaled[:,col,0]>32)
            if not len(runs):continue
            parts=np.split(runs,np.where(np.diff(runs)>2)[0]+1)
            for r in parts:
                if len(r)<3 or len(r)>height*.27 or r.mean()<top+height*.29:continue
                pivot=(r[0]+r[-1])/2
                scale=1-.16*min(1,(rel[col]-.65)/.16)
                src=np.rint((r-pivot)/scale+pivot).astype(int)
                old=scaled[:,col].copy()
                scaled[r,col]=0
                keep=(src>=r[0])&(src<=r[-1])
                scaled[r[keep],col]=old[src[keep]]
    return scaled


def film_art(meta, first, sheet_path=ART/'video-poses.png'):
    sheet=Image.open(sheet_path).convert('RGBA')
    definitions=[];draws=[]
    w,h=meta['cell'];cx,cy=meta['pivot']
    for i in range(meta['poseCount']):
        x=i%meta['columns']*w;y=i//meta['columns']*h
        im=sheet.crop((x,y,x+w,y+h))
        box=im.getchannel('A').getbbox();crop=im.crop(box)
        arr=np.array(crop)
        assert set(np.unique(arr[:,:,3]))=={0,255}
        arr[arr[:,:,3]==0]=0
        bid=first+2*i
        definitions.append((36,struct.pack('<HBHH',bid,5,*crop.size)+zlib.compress(arr[:,:,[3,0,1,2]].tobytes(),9)))
        shape=bytearray(bitmap_shape(bid+1,bid,*crop.size));end=2+(5+4*(shape[2]>>3)+7)//8
        shape[end+1]=0x43
        definitions.append((32,bytes(shape)));draws.append(place(bid+1,box[0]-cx,box[1]-cy))
    return definitions,draws


def is_body(c,b):
    return c==26 and u16(b,1)==400 or c==70 and u16(b,2)==400 or c==28 and u16(b)==400


def replace_art(body, sequence, draws):
    count=u16(body,2)
    assert len(sequence)==count
    parts=[];frame=0;last=None
    for c,b in tags(body[4:]):
        if is_body(c,b):continue
        if c==1:
            current=sequence[frame]
            if current!=last:
                if last is not None:parts.append((28,struct.pack('<H',400)))
                parts.append((26,draws[current]));last=current
            frame+=1
        parts.append((c,b))
    assert frame==count
    return body[:4]+b''.join(tag(c,b) for c,b in parts)


def build(job,meta,work):
    base,dest,old,new=job
    movie=SWF(ROOT/base)
    definitions,draws=film_art(meta,max(movie.defs)+1)
    original_first=movie.symbols['XTLobbyPortrait']
    first_shape=u16(next(b for c,b in tags(movie.defs[original_first][1][4:]) if c==26),3)
    assert first_shape==7298
    legacy={}
    for name,sid in movie.symbols.items():
        if not name.startswith('XT_') or movie.defs[sid][0]!=39:continue
        for c,b in tags(movie.defs[sid][1][4:]):
            if c!=26 or not is_body(c,b) or not (b[0]&2):continue
            shape=u16(b,3)
            legacy[shape_bitmap(movie,shape)]=shape
    kinds={}
    for k in (5,20,23):
        kinds[first_shape+2*k]={5:'low',20:'air',23:'fallen'}[k]
    combat=json.loads((ROOT/'assets/xingtian-motion-v2/manifest.json').read_text())['imports']
    for r in combat:
        if r['role']=='XT':
            n=r['pose']
            if 12<=n<=17 or n>=20:kinds[r['shape']]='weapon'
            elif n==6:kinds[r['shape']]='low'
            elif n in (7,8,9,10):kinds[r['shape']]='kick'
    combo=json.loads((ROOT/'assets/xingtian-combo/actions.json').read_text())
    first_combo=u16(next(b for c,b in tags(movie.defs[movie.symbols['XT_sk_p1']][1][4:]) if c==26),3)
    for a in combo['actions']:
        if a['key'].startswith('k'):
            for n in a['poses']:
                kinds[first_combo+2*n]='kick'
    bodies={}
    for bid,shape in legacy.items():
        code,b=movie.defs[bid]
        assert code==36
        data=fit_legacy(decode(b),kinds.get(shape,'standing'))
        bodies[bid]=b[:7]+zlib.compress(data.tobytes(),9)

    targets={}
    sequences={
        'stand':[8]*32,
        'walk_f':np.repeat(np.arange(8),3),
        'walk_b':np.repeat([0,7,6,5,4,3,2,1],3),
    }
    # Original contact, queue and recovery ticks still belong to the combat controller.
    punches = [
        [9,13,14,16,16,16,17,15,14,9,9,9,9],
        [9,14,18,19,19,19,18,14,13,9,9,9,9,9],
        [9,20,20,22,21,21,21,22,21,20,20,9,9,9,9],
        [9,14,21,23,24,24,24,23,22,21,20,9,9,9,9,9],
        [9,25,25,26,27,27,27,27,26,26,25,25,9,9,9,9,9,9]
    ]
    for index,sequence in enumerate(punches,1):
        sequences['sk_p'+str(index)] = sequence
        sequences['sk_step_p'+('' if index==1 else str(index))] = sequence
    squat_frames=u16(movie.defs[movie.symbols['XT_squat']][1],2)
    sequences['squat']=[11 if f<squat_frames//2 else 12 for f in range(squat_frames)]
    for name,seq in sequences.items():
        sid=movie.symbols['XT_'+name]
        targets[sid]=replace_art(movie.defs[sid][1],seq,draws)
    old_art={first_shape:8,first_shape+2*5:11}
    # Replace shared rest and crouch drawings in landing, turn, hurt, and skill recovery too.
    # Replace only the native character's art placements; leave movement control sprites intact.
    for name,sid in movie.symbols.items():
        if not name.startswith('XT_') or sid in targets or movie.defs[sid][0]!=39:continue
        src=movie.defs[sid][1];parts=[];updated=False
        for c,b in tags(src[4:]):
            if c==26 and is_body(c,b) and b[0]&2 and (shape:=u16(b,3)) in old_art:
                b=bytes([b[0]])+draws[old_art[shape]][1:];updated=True
            parts.append((c,b))
        if updated:targets[sid]=src[:4]+b''.join(tag(c,b) for c,b in parts)
    # The lobby shape is placed with its upper left at (0,0), unlike the in-battle foot pivot.
    sid=movie.symbols['XTLobbyPortrait']
    portrait=draws[10];sheet=Image.open(ART/'video-poses.png')
    box=sheet.crop((2*192,160,3*192,320)).getchannel('A').getbbox()
    p=bytes([6])+struct.pack('<HH',1,u16(portrait,3))+matrix((box[0]-88+72)*20,(box[1]-147+136)*20)
    targets[sid]=struct.pack('<HH',sid,1)+tag(26,p)+tag(1,b'')+tag(0,b'')
    rebuilt=[];inserted=False;versions=0
    for c,b in movie.tags:
        # Definitions must precede all first uses, including the lobby portrait.
        if not inserted and c==32 and u16(b)==first_shape:
            rebuilt.extend(definitions);inserted=True
        if c==36:b=bodies.get(u16(b),b)
        elif c==39:b=targets.get(u16(b),b)
        elif c==82 and abc_name(b)=='ArmorRoot.as':
            oldstr,newstr=old.encode(),new.encode()
            a,b2=bytes([len(oldstr)])+oldstr,bytes([len(newstr)])+newstr
            assert b.count(a)==1
            b=b.replace(a,b2);versions+=1
        rebuilt.append((c,b))
    assert inserted and versions==1
    body=movie.header[8:]+b''.join(tag(c,b) for c,b in rebuilt)
    out=work/Path(dest).name
    out.write_bytes(b'FWS'+movie.header[3:4]+struct.pack('<I',len(body)+8)+body)
    result=SWF(out)
    for sid in targets:
        if sid==movie.symbols['XTLobbyPortrait']:continue
        keep=lambda swf:[(c,b) for c,b in tags(swf.defs[sid][1][4:]) if not is_body(c,b)]
        assert keep(movie)==keep(result)
    for sid,value in movie.defs.items():
        if sid not in targets and sid not in bodies:assert result.defs[sid]==value
    return out,ROOT/dest


if __name__=='__main__':
    spec=json.loads((ART/'video-sources.json').read_text())
    with TemporaryDirectory(dir=ROOT/'build') as temp:
        files=[build(job,spec,Path(temp)) for job in JOBS]
        for src,dst in files:
            src.replace(dst)
            print(dst)
