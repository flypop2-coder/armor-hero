"""Install the extracted Xing Tian animation frames and matching attack windows in both web builds."""
import argparse
import json
from pathlib import Path
import re
import struct
import subprocess
from tempfile import TemporaryDirectory
import zlib

import numpy as np
from PIL import Image

from swf_model import SWF, bitmap_shape, placement, tag, tags

ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / 'assets/xingtian-combo'
JOBS = [
    ('build/armor-hero-web-0.135.7.swf', 'build/armor-hero-web-0.135.8.swf', '0.135.7', '0.135.8'),
    ('手机版/web/assets/armor-mobile-web-0.1.8.swf', '手机版/web/assets/armor-mobile-web-0.1.9.swf', 'mobile-0.1.8', 'mobile-0.1.9'),
]


def abc_name(body):
    return body[4:body.index(b'\0',4)].decode().split('/')[-1]


def encode_poses(meta, first_id):
    sheet = Image.open(ART/'frames.png').convert('RGBA')
    width,height = meta['cell']
    pivot_x,pivot_y = meta['pivot']
    definitions,placements = [],[]
    for index in range(meta['poseCount']):
        x,y = index%meta['columns']*width,index//meta['columns']*height
        cell = sheet.crop((x,y,x+width,y+height))
        box = cell.getchannel('A').getbbox()
        crop = cell.crop(box)
        pixels = np.asarray(crop)
        # Binary alpha: stored RGB is already premultiplied on transparent pixels.
        assert set(np.unique(pixels[:,:,3])) == {0,255} and not np.any(pixels[pixels[:,:,3]==0])
        argb = pixels[:,:,[3,0,1,2]].tobytes()
        bid = first_id+index*2
        definitions.append((36,struct.pack('<HBHH',bid,5,*crop.size)+zlib.compress(argb,9)))
        shape = bytearray(bitmap_shape(bid+1,bid,*crop.size))
        end_rect = 2+(5+4*(shape[2]>>3)+7)//8
        assert shape[end_rect+1]==0x41
        shape[end_rect+1] = 0x43  # non-smoothed clipped bitmap fill
        definitions.append((32,bytes(shape)))
        placements.append(placement(bid+1,first=True,tx=(box[0]-pivot_x)*20,ty=(box[1]-pivot_y)*20))
    return definitions,placements


def compile_profiles(ffdec, original, actions, work):
    scripts = work/'scripts'
    scripts.mkdir()
    for name,action in actions.items():
        source = (ROOT/'source/xingtian/generated'/(name+'.as')).read_text()
        match = re.search(r'super\((\{.*?\})\)',source)
        profile = json.loads(match[1])
        assert profile['hit']==7 and profile['frames']==17+profile['combo']
        profile.update(name=action['name'],frames=action['length'],hit=action['hit'])
        if 'chain' in action:
            profile.update(chain=action['chain'], recovery=action['length']-2)
        (scripts/(name+'.as')).write_text(source[:match.start(1)] + json.dumps(profile,ensure_ascii=False) + source[match.end(1):])
    compiled = work/'compiled.swf'
    subprocess.run(['java','-Xmx2g','-Djava.awt.headless=true','-jar',str(ffdec),'-onerror','abort',
                    '-importScript',str(original),str(compiled),str(scripts)],check=True,stdout=subprocess.DEVNULL)
    movie = SWF(compiled)
    return {abc_name(b):b for c,b in movie.tags if c==82 and abc_name(b)[:-3] in actions}


def build_movie(job, baseline, profiles, actions, meta, work):
    src,dest,old_version,new_version = job
    movie = SWF(ROOT/src)
    assert movie.header[-4:-2]==struct.pack('<H',meta['fps']*256)
    definitions,placements = encode_poses(meta,max(movie.defs)+1)
    changed = {}
    for name,action in actions.items():
        sid = movie.symbols[name]
        old = movie.defs[sid][1]
        # All controller logic lives in ArmorMeleeClip. Only replace pure art timelines.
        for code,body in tags(old[4:]):
            assert (code==26 and body[:3]==b'\x06\x90\x01' or code==28 and body==b'\x90\x01'
                    or code in (0,1) and not body)
        timeline = []
        last = None
        for pose in action['poses']:
            if pose != last:
                if last is not None:
                    timeline.append(tag(28,b'\x90\x01'))
                timeline.append(tag(26,placements[pose]))
                last=pose
            timeline.append(tag(1,b''))
        changed[sid] = struct.pack('<HH',sid,len(action['poses']))+b''.join(timeline)+tag(0,b'')
    new_tags = []
    inserted = False
    scripts = set()
    for c,b in movie.tags:
        if c==39 and (sid:=struct.unpack_from('<H',b)[0]) in changed:
            if not inserted:
                new_tags.extend(definitions)
                inserted = True
            b=changed[sid]
        elif c==82:
            name=abc_name(b)
            if name in profiles:
                assert b==baseline[name] and b!=profiles[name]
                b=profiles[name]
                scripts.add(name)
            elif name=='ArmorRoot.as':
                assert b.count(old_version.encode())==1 and len(old_version)==len(new_version)
                b=b.replace(old_version.encode(),new_version.encode())
                scripts.add(name)
        new_tags.append((c,b))
    assert inserted and scripts==set(profiles)|{'ArmorRoot.as'} and len(profiles)==len(actions)
    body=movie.header[8:]+b''.join(tag(c,b) for c,b in new_tags)
    tmp=work/Path(dest).name
    tmp.write_bytes(b'FWS'+movie.header[3:4]+struct.pack('<I',len(body)+8)+body)
    result=SWF(tmp)
    assert all(result.defs[k]==v for k,v in movie.defs.items() if k not in changed)
    return tmp, ROOT/dest


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--ffdec',type=Path,required=True,help='path to ffdec.jar')
    ffdec=parser.parse_args().ffdec.resolve()
    meta=json.loads((ART/'actions.json').read_text())
    actions={}
    for action in meta['actions']:
        key=action['key']
        actions['XT_sk_'+key]=action
        actions['XT_sk_step_'+(key[0] if key.endswith('1') else key)]=action
    base=ROOT/JOBS[0][0]
    baseline={abc_name(b):b for c,b in SWF(base).tags if c==82}
    with TemporaryDirectory(dir=ROOT/'build') as tmp:
        work=Path(tmp)
        profiles=compile_profiles(ffdec,base,actions,work)
        built=[build_movie(job,baseline,profiles,actions,meta,work) for job in JOBS]
        for source,dest in built:
            source.replace(dest)
            print(dest)


if __name__=='__main__':
    main()
