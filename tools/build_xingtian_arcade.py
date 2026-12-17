"""Install decoded XT motion in the two native timelines. Check all non-art tags byte for byte."""
import json
import struct
import zlib
from pathlib import Path
from tempfile import TemporaryDirectory

import numpy as np
from PIL import Image

from build_xingtian_proportions import abc_name, film_art, is_body, replace_art, shape_bitmap, u16
from swf_model import SWF, matrix, tag, tags

ROOT=Path(__file__).resolve().parents[1]
ART=ROOT/'assets/xingtian-arcade'
JOBS=[
    ('build/armor-hero-web-0.135.9.swf','build/armor-hero-web-0.135.10.swf','0.135.9','0.135.10'),
    ('手机版/web/assets/armor-mobile-web-0.1.10.swf','手机版/web/assets/armor-mobile-web-0.1.11.swf','mobile-0.1.10','mobile-0.1.11'),
]

def body_shapes(sprite):
    return [u16(b,3) for c,b in tags(sprite[4:]) if c==26 and is_body(c,b) and b[0]&2]

def resample(seq, count):
    return [seq[round(i*(len(seq)-1)/max(1,count-1))] for i in range(count)]

def build(job,work):
    src,dst,old,new=job
    m=SWF(ROOT/src)
    meta=json.loads((ART/'frames.json').read_text())
    paths=meta['sequences']
    definitions,draws=film_art(meta,max(m.defs)+1,ART/'video-poses.png')
    stand=paths['stand'];squat=paths['squat'];walk=paths['walk_f'];fall=paths['fallen']
    seqs={k:paths[k] for k in ['stand','squat','jump','walk_f','dash_f']}
    seqs['walk_b']=[walk[(2*(len(walk)//2-i//2))%len(walk)] for i in range(len(walk))]
    seqs.update({name:paths['jump'] for name in ['jump_f','jump_b','jump_far']})
    seqs.update({f'sk_{name}':paths[name] for name in ['jump_p','jump_k','crouch_p']})
    seqs['dodge_f']=paths['dodge']
    for key in ['p','k']:
        for i in range(1,6):
            frames=paths[f'{key}{i}']
            seqs[f'sk_{key}{i}']=frames
            seqs['sk_step_'+key+(str(i) if i>1 else '')]=frames

    for name,sid in m.symbols.items():
        if not name.startswith('XT_'):continue
        name=name[3:]
        if name.startswith('audio'):continue
        count=u16(m.defs[sid][1],2)
        if name.startswith('hurt'):
            seqs[name]=resample(paths['hurt'],count)
        elif name.startswith(('down','die')):
            ta=max(5,round(count*.38))
            seqs[name]=resample(fall,ta)+[fall[-1]]*(count-ta)
        elif name.startswith('getup'):
            seqs[name]=resample(fall[::-1],count//2)+resample(squat[::-1]+stand[:1],count-count//2)
        elif name.startswith('land'):
            seqs[name]=resample(squat[::-1]+stand[:1],count)

    targets={m.symbols['XT_'+n]:replace_art(m.defs[m.symbols['XT_'+n]][1],seq,draws) for n,seq in seqs.items()}
    # Preserve skill-specific weapons and effects; their shared guard/crouch uses this suit.
    old_idle=body_shapes(m.defs[m.symbols['XT_stand']][1])[0]
    old_squat=body_shapes(m.defs[m.symbols['XT_squat']][1])
    shared={old_idle:stand[0],old_squat[0]:squat[0],old_squat[-1]:squat[-1]}
    for name,sid in m.symbols.items():
        if sid in targets or not name.startswith('XT_') or m.defs[sid][0]!=39:continue
        b=m.defs[sid][1];parts=[];changed=False
        for typ,payload in tags(b[4:]):
            if typ==26 and is_body(typ,payload) and payload[0]&2 and (shape:=u16(payload,3)) in shared:
                payload=payload[:1]+draws[shared[shape]][1:];changed=True
            parts.append(tag(typ,payload))
        if changed:targets[sid]=b[:4]+b''.join(parts)

    lobby=m.symbols['XTLobbyPortrait'];head=m.symbols['XTHead']
    sheet=Image.open(ART/'video-poses.png').convert('RGBA')
    idle=sheet.crop((0,0,*meta['cell']));box=idle.getbbox()
    cx,cy=meta['pivot'];sid=u16(draws[stand[0]],3)
    placement=bytes([6])+struct.pack('<HH',1,sid)+matrix((box[0]-cx+72)*20,(box[1]-cy+136)*20)
    targets[lobby]=struct.pack('<HH',lobby,1)+tag(26,placement)+tag(1,b'')+tag(0,b'')
    hud_shape=u16(next(b for c,b in tags(m.defs[head][1][4:]) if c==26),3)
    hud_bitmap=shape_bitmap(m,hud_shape)
    helmet=idle.crop((64,20,103,64)).resize((43,48),Image.Resampling.NEAREST)
    arr=np.array(helmet);arr[arr[:,:,3]==0]=0
    hud=m.defs[hud_bitmap][1][:7]+zlib.compress(arr[:,:,[3,0,1,2]].tobytes(),9)
    rebuilt=[];inserted=False;versions=0
    for typ,b in m.tags:
        if typ==39 and u16(b)==lobby and not inserted:
            rebuilt.extend(definitions);inserted=True
        if typ==36 and u16(b)==hud_bitmap:b=hud
        elif typ==39:b=targets.get(u16(b),b)
        elif typ==82 and abc_name(b)=='ArmorRoot.as':
            a,ver=old.encode(),new.encode()
            a=bytes([len(a)])+a;ver=bytes([len(ver)])+ver
            assert b.count(a)==1
            b=b.replace(a,ver);versions+=1
        rebuilt.append((typ,b))
    assert inserted and versions==1
    body=m.header[8:]+b''.join(tag(c,b) for c,b in rebuilt)
    out=work/Path(dst).name
    out.write_bytes(b'FWS'+m.header[3:4]+struct.pack('<I',len(body)+8)+body)
    result=SWF(out)
    for sid,original in m.defs.items():
        if sid==hud_bitmap or sid==lobby:continue
        if sid in targets:
            control=lambda movie:[(c,b) for c,b in tags(movie.defs[sid][1][4:]) if not is_body(c,b)]
            assert control(m)==control(result) and result.defs[sid][1][:4]==original[1][:4]
        else:
            assert result.defs[sid]==original
    for name,seq in seqs.items():
        sid=m.symbols['XT_'+name]
        expected=[u16(draws[n],3) for i,n in enumerate(seq) if i==0 or n!=seq[i-1]]
        assert body_shapes(result.defs[sid][1])==expected
    print(f'{new}: {len(seqs)} complete action timelines, {len(targets)} updated symbols')
    return out, ROOT/dst

if __name__=='__main__':
    with TemporaryDirectory(dir=ROOT/'build') as temp:
        outputs=[build(job,Path(temp)) for job in JOBS]
        for src,dst in outputs:src.replace(dst)
