"""Animate a two-view XT suit in a fixed camera, then sample the lossless movie for Flash."""
from pathlib import Path
import hashlib
import json
import math
import subprocess

import numpy as np
from PIL import Image, ImageDraw, ImageChops
from scipy.ndimage import label, find_objects

ROOT = Path(__file__).resolve().parents[1]
ART = ROOT/'assets/xingtian-arcade'
CELL = (200, 164)
PIVOT = (82, 149)
SCALE = .435
FPS = 32
V = np.array
NATIVE = Image.Resampling.NEAREST

# Boundaries in each 300-pixel-high painting. Plate ends overlap the joint below.
FRONT = {
    'head': [(44,0),(101,0),(99,48),(83,57),(64,53),(49,45)],
    'body': [(48,53),(62,47),(82,55),(93,59),(101,73),(100,90),(94,107),(96,126),(103,150),(76,153),(66,160),(50,153),(48,128),(52,110),(47,99),(40,85),(39,70)],
    'cap': [(16,42),(40,40),(40,59),(52,58),(58,68),(58,80),(48,83),(38,83),(22,86),(16,82)],
    'upper': [(24,78),(49,74),(44,89),(36,102),(23,121),(12,114),(18,99)],
    'lower': [(7,103),(17,103),(31,114),(27,124),(18,142),(20,147),(3,146),(4,130)],
    'hand': [(4,139),(21,138),(27,149),(26,164),(0,164),(0,151)],
    'thigh': [(52,122),(67,125),(74,142),(70,162),(53,191),(47,205),(31,202),(34,184),(35,164),(41,145)],
    'shin': [(32,190),(53,191),(48,212),(40,224),(31,244),(24,272),(9,271),(12,249),(14,224),(24,213)],
    'boot': [(9,261),(26,262),(27,275),(21,300),(0,300),(0,289)],
    'farcap': [(92,57),(99,61),(101,45),(114,54),(116,86),(108,88),(98,81)],
    'farupper': [(96,79),(113,80),(112,95),(122,111),(114,124),(99,111),(95,97)],
    'farlower': [(111,108),(123,109),(129,127),(135,143),(118,147),(108,128),(102,119)],
    'farhand': [(118,138),(131,137),(139,151),(138,164),(117,162),(114,149)],
    'farthigh': [(77,125),(95,125),(102,149),(109,162),(110,201),(91,205),(83,181),(75,158)],
    'farshin': [(92,190),(112,190),(115,213),(121,235),(120,261),(125,270),(103,274),(98,248),(89,233)],
    'farboot': [(99,264),(120,261),(128,278),(144,286),(144,300),(98,300)]
}
SIDE = {
    'head':[(0,0),(53,0),(50,54),(35,55),(11,49),(4,38)],
    'body':[(13,51),(29,51),(42,61),(52,74),(53,90),(42,105),(42,130),(37,153),(19,164),(9,147),(9,110),(6,81)],
    'cap':[(3,49),(14,50),(24,53),(32,60),(31,77),(25,83),(8,88),(0,83)],
    'upper':[(1,78),(27,77),(24,97),(19,121),(4,119),(6,102)],
    'lower':[(0,109),(12,108),(23,116),(23,130),(22,153),(6,153),(5,137)],
    'hand':[(6,144),(25,144),(29,157),(25,171),(8,170),(5,159)],
    'thigh':[(15,125),(40,124),(40,150),(38,198),(31,207),(12,204),(9,171),(8,148)],
    'shin':[(12,190),(38,190),(37,208),(29,225),(29,247),(29,271),(9,273),(8,250),(1,235),(3,220)],
    'boot':[(7,263),(29,262),(31,276),(42,282),(54,287),(54,300),(5,300)]
}
JOINTS = {
    'front':dict(root=(72,143), head=(72,54), shoulder=(36,76), elbow=(17,113), wrist=(13,143), knuckle=(13,157),
                 hip=(59,140),knee=(43,201),ankle=(18,270),toe=(11,290),
                 farshoulder=(101,77),farelbow=(113,117),farwrist=(125,143),farknuckle=(126,157),
                 farhip=(86,140),farknee=(102,201),farankle=(111,270),fartoe=(132,289)),
    'side':dict(root=(24,143), head=(26,52), shoulder=(15,75),elbow=(13,118),wrist=(16,148),knuckle=(18,162),
                hip=(25,141),knee=(25,201),ankle=(19,270),toe=(43,291))
}

def poly_mask(im, pts):
    mask=Image.new('L', im.size)
    ImageDraw.Draw(mask).polygon(pts,fill=255)
    cut=im.copy()
    cut.putalpha(ImageChops.multiply(im.getchannel('A'),mask))
    return cut

def shade(im, factors):
    arr=np.array(im)
    arr[:,:,:3]=np.minimum(255,arr[:,:,:3]*V(factors))
    return Image.fromarray(arr)

def model_views():
    src=Image.open(ART/'model.png').convert('RGBA')
    ids,_=label(np.asarray(src)[:,:,3]>128)
    ranked=np.argsort(np.bincount(ids.ravel())[1:])[-2:]+1
    boxes=find_objects(ids)
    rigs={}
    for k,view in zip(sorted(ranked,key=lambda k:boxes[k-1][1].start),['front','side']):
        y,x=boxes[k-1]; im=src.crop((x.start,y.start,x.stop,y.stop))
        im=im.resize((round(im.width*300/im.height),300),Image.Resampling.LANCZOS)
        # The television suit has crossing crimson breast plates and a small gold clasp.
        # Repaint the central plate in both views; keep the blue on the visor only.
        d=ImageDraw.Draw(im)
        if view=='front':
            d.polygon([(71,62),(87,67),(96,76),(95,86),(83,97),(75,93),(69,81)],fill='#50172b')
            d.polygon([(69,62),(79,64),(94,75),(94,81),(88,84),(72,71)],fill='#e12433')
            d.polygon([(72,64),(80,66),(93,75),(91,76)],fill='#ff745d')
            d.polygon([(72,76),(83,85),(92,82),(87,90),(80,93),(73,87)],fill='#ae182a')
            d.polygon([(87,85),(93,82),(97,85),(95,90),(89,91)],fill='#543027')
            d.polygon([(88,85),(93,84),(95,86),(93,89),(89,89)],fill='#e8a43e')
            d.point((90,85),fill='#fff2ae')
        else:
            d.polygon([(43,72),(49,75),(50,82),(49,86),(45,86),(43,81)],fill='#9a2331')
            d.line([(44,73),(49,77),(49,81)],fill='#f0554a',width=2)
            d.ellipse((45,82,49,86),fill='#e5af4c')
        cuts={name:poly_mask(im,pts) for name,pts in (FRONT if view=='front' else SIDE).items()}
        if view=='side':
            # Replace the hidden far side of the waist/upper thigh under the resting arm.
            for name in ['body','thigh']:
                lay=cuts[name]
                d=ImageDraw.Draw(lay)
                if name=='body':
                    d.polygon([(10,84),(25,82),(25,108),(23,128),(29,139),(24,150),(13,150),(9,132)],fill='#302b36')
                    d.polygon([(13,87),(21,88),(20,105),(14,111)],fill='#551c2b')
                    d.polygon([(10,116),(29,115),(30,125),(10,127)],fill='#54414b')
                    d.line([(12,116),(28,116)],fill='#b0a1a0',width=2)
                else:
                    d.polygon([(12,131),(28,129),(33,141),(28,163),(23,178),(13,181),(11,158)],fill='#262432')
                    d.polygon([(14,130),(27,129),(26,146),(21,156),(15,161)],fill='#af2031')
                    d.line([(15,132),(24,130),(24,136),(15,138)],fill='#d9cdd1',width=3)
        rigs[view]=cuts
    return rigs

def rotate(v, angle):
    a=math.radians(angle);c,s=math.cos(a),math.sin(a)
    x,y=v
    return V((c*x-s*y,s*x+c*y))

def ik(base, end, a, b, bend):
    vec=end-base; dist=max(.01,np.linalg.norm(vec)); unit=vec/dist
    d=np.clip(dist,abs(a-b)+.1,a+b-.08)
    proj=(a*a-b*b+d*d)/(2*d)
    perp=V((-unit[1],unit[0]))*bend
    return base+unit*proj+perp*math.sqrt(max(0,a*a-proj*proj))

class Figure:
    def __init__(self, rigs, view):
        self.skins=rigs[view];self.joints=JOINTS[view];self.view=view
        self.frame=Image.new('RGBA',CELL)
        self.joints={k:V(v,dtype=float) for k,v in self.joints.items()}

    def bone(self, name, a, b, start, end, far=False):
        farname='far'+name
        if far and farname in self.skins:
            name=farname
            a='far'+a if 'far'+a in self.joints else a
            b='far'+b if 'far'+b in self.joints else b
        texture=self.skins[name]
        if far and self.view=='side': texture=shade(texture,(.66,.67,.74))
        va=self.joints[a];v=self.joints[b]-va
        w=end-start
        # Independent length/width maintains plate thickness throughout bends and turns.
        vl=np.linalg.norm(v);wl=max(np.linalg.norm(w),.1)
        src=v/vl;dst=w/wl
        m=(np.outer(dst,src)*(wl/vl)+np.outer(V((-dst[1],dst[0])),V((-src[1],src[0]))))*SCALE
        offset=V(PIVOT)+start*SCALE-m@va
        inv=np.linalg.inv(m);off=-inv@offset
        layer=texture.transform(CELL,Image.Transform.AFFINE,tuple(np.c_[inv,off].ravel()),resample=Image.Resampling.BILINEAR)
        self.frame.alpha_composite(layer)

    def leg(self,hip,ankle,tilt,far):
        knee=ik(hip,ankle,64,70,-1)
        toe=ankle+rotate(V((22,19)) if self.view=='side' or far else V((-7,20)),tilt)
        self.bone('thigh','hip','knee',hip,knee,far)
        self.bone('shin','knee','ankle',knee,ankle,far)
        self.bone('boot','ankle','toe',ankle,toe,far)

    def arm(self, shoulder, fist, far, elbow=None, palm=False):
        if elbow is None: elbow=ik(shoulder,fist,45,48,1)
        delta=fist-elbow
        wrist=fist-delta*(13/max(1,np.linalg.norm(delta)))
        self.bone('upper','shoulder','elbow',shoulder,elbow,far)
        self.bone('lower','elbow','wrist',elbow,wrist,far)
        self.bone('hand','wrist','knuckle',wrist,fist,far)
        if palm:
            # Extend a spread, silver-edged black glove from the wrist on the thrust.
            x,y=V(PIVOT)+fist*SCALE
            d=ImageDraw.Draw(self.frame)
            x,y=round(x),round(y)
            d.polygon([(x-4,y+3),(x,y+4),(x+3,y+1),(x+2,y-3),(x+1,y-7),(x-1,y-7),(x-1,y-4),(x-3,y-6),(x-4,y-5)],fill='#24232b')
            d.line([(x+1,y-6),(x+2,y-1)],fill='#c6bdd0')
            d.point((x-2,y-5),fill='#dce1df')

    def render(self,pose):
        hx,hy,lean,headangle,nearfoot,farfoot,nearhand,farhand,neartilt,fartilt=pose[:10]
        root=V((hx,hy))
        def attach(name):
            return root+rotate(self.joints[name]-self.joints['root'],lean)
        side=self.view=='side'
        nearhip=attach('hip');farhip=nearhip+V((3,-1)) if side else attach('farhip')
        ns=attach('shoulder');fs=ns+V((6,-2)) if side else attach('farshoulder')
        neck=attach('head')
        alternate=len(pose)>12 and pose[12]
        elbow=pose[10] if len(pose)>10 else None
        palm=len(pose)>11 and pose[11]
        if alternate:
            # Blend between the guard hand positions and the cross-body shoulder turn.
            # Otherwise entering an opposite-hand strike would pop on its first frame.
            cross=pose[13]
            nearhand,farhand=lerp(nearhand,farhand,cross),lerp(farhand,nearhand,cross)
        self.leg(farhip,V(farfoot),fartilt,True)
        self.arm(fs,fs+V(farhand),True,fs+V(elbow) if alternate and elbow is not None else None,palm)
        self.leg(nearhip,V(nearfoot),neartilt,False)
        self.bone('body','root','head',root,neck)
        self.bone('head','head','root',neck,neck+rotate(self.joints['root']-self.joints['head'],headangle))
        if not side:
            self.bone('cap','shoulder','root',fs,root,True)
        actual_elbow=ns+V(elbow) if not alternate and elbow is not None else None
        self.arm(ns,ns+V(nearhand),False,actual_elbow,palm)
        self.bone('cap','shoulder','root',ns,root)
        return self.frame

def lerp(a,b,t):return V(a)*(1-t)+V(b)*t

def walking(t, dash=False):
    # Each foot moves steadily backward during stance, then clears the ground and overtakes.
    def sole(phase):
        phase%=1
        if phase<.5:
            s=phase*2
            return (49-98*s,-19),-3+8*s
        s=(phase-.5)*2
        return (-49+98*(s-math.sin(2*math.pi*s)/(2*math.pi)),-19-30*math.sin(math.pi*s)),12*math.sin(2*math.pi*s)
    n,nt=sole(t);f,ft=sole(t+.5)
    c=math.cos(2*math.pi*t);b=math.cos(4*math.pi*t)
    return (2,-142-4*(1-b),13 if dash else 5,5 if dash else 1,n,f,(5-33*c,78-2*c),(5+33*c,78+2*c),nt,ft)

# Six controls per fighting key. Stable footprint gives the torso room to wind up and strike.
# (hip x, hip y, trunk tilt, head tilt, near fist relative to shoulder, far fist relative to shoulder)
GUARD=(0,-145,5,1,(36,7),(42,-5))
WIND=(-7,-140,-5,-3,(8,32),(47,-13))
STRIKES={
 'p1':((12,-146,15,5,(89,-10),(21,12)),(0,-144,5,0,(47,0),(41,-6))),
 'p2':((14,-120,22,8,(77,36),(27,-17)),(-4,-130,0,1,(37,24),(42,-14))),
 'p3':((16,-139,24,6,(24,-16),(50,-11)),(-2,-145,0,2,(18,-22),(40,6))),
 'p4':((10,-158,13,-4,(57,-69),(20,10)),(-4,-128,-6,1,(18,37),(40,-8))),
 'p5':((26,-136,22,6,(89,-3),(68,8)),(-12,-140,-8,-3,(16,12),(24,1)))
}

def blend(a,b,t):
    return tuple(lerp(u,v,t) if isinstance(u,(list,tuple,np.ndarray)) else u+(v-u)*t for u,v in zip(a,b))

def phased(keys,t):
    for (i,a),(j,b) in zip(keys,keys[1:]):
        if t<=j:
            f=min(1,max(0,(t-i)/(j-i)))
            return blend(a,b,f*f*(3-2*f))
    return keys[-1][1]

def combat(name,frame,n):
    t=frame/max(1,n-1)
    nearfoot=V((-55.,-20));farfoot=V((54.,-20));nt=ft=0
    elbow=None;palm=False;envelope=0
    if name in STRIKES:
        hit=[3,3,4,3,4][int(name[1])-1];peak,wind=STRIKES[name]
        pose=phased([(0,GUARD),(1,wind),(hit,peak),(hit+1,peak),(hit+3,blend(peak,GUARD,.22)),(n-3,GUARD),(n-1,GUARD)], frame)
        envelope=phased([(0,(0,)),(1,(0,)),(hit,(1,)),(hit+1,(1,)),(n-3,(0,))],frame)[0]
        if name=='p3':
            # The folded hand stays near the visor while the point of the elbow leads the hit.
            h=V(pose[4]);default=ik(V((0.,0.)),h,45,48,1)
            elbow=lerp(default,(56,-2),envelope) if envelope>.1 else None
        if name=='p5':
            farfoot+=V((12*envelope,0));palm=envelope>.72
    elif name.startswith('k'):
        hit=6;level=int(name[1]);strike_y={1:-93,2:-85,3:-144,4:-198,5:-163}[level]
        peak=(-4,-145,-13,-2,(42,-13),(21,24))
        pose=phased([(0,GUARD),(3,(-9,-141,-8,0,(29,-17),(27,1))),(hit,peak),(8,peak),(n-4,GUARD),(n-1,GUARD)],frame)
        # Far leg is the bright forward boot in the original three-quarter view.
        farfoot=phased([(0,farfoot),(3,(37,-85)),(5,(57,-108)),(hit,(119 if level!=4 else 111,strike_y)),(8,(119 if level!=4 else 111,strike_y)),(n-6,(45,-88)),(n-3,(54,-20))],frame)
        ft=phased([(0,(0,)),(hit,(-28 if level>=3 else -16,)),(8,(-28 if level>=3 else -16,)),(n-4,(0,))],frame)[0]
    elif name in ('jump','jump_p','jump_k','crouch_p','hurt','dodge','fallen'):
        air=(2,-143,13,2,(38,-16),(47,7))
        low=(-7,-94,22,3,(46,-10),(40,-20))
        if name=='jump':
            pose=phased([(0,GUARD),(.16,low),(.32,air),(.66,air),(1,GUARD)],t)
            lift=phased([(0,(0,)),(.19,(0,)),(.36,(1,)),(.66,(1,)),(1,(.45,))],t)[0]
            nearfoot=lerp(nearfoot,(-23,-77),lift);farfoot=lerp(farfoot,(64,-100),lift)
            nt=10*lift;ft=-12*lift
        elif name=='dodge':
            pose=phased([(0,GUARD),(.18,low),(.48,(24,-119,31,15,(-16,45),(80,8))),(.8,low),(1,GUARD)],t)
        elif name=='hurt' or name=='fallen':
            recoil=(-13,-127,-26,-28,(21,-42),(40,-34))
            pose=phased([(0,GUARD),(.25,recoil),(.49,recoil),(1,GUARD)],t) if name=='hurt' else recoil
            if name=='fallen':
                nearfoot=V((-59,-43));farfoot=V((39,-52))
        else:
            base=low if name=='crouch_p' else air
            target=(8,base[1],19,6,(28,-14),(87,-4))
            if name=='jump_p' or name=='jump_k':
                nearfoot=V((-23.,-77));farfoot=V((64.,-100))
                nt=10;ft=-12
            if name=='jump_k':
                target=(-6,-148,-15,-8,(38,-12),(28,-7))
                farfoot=phased([(0,farfoot),(2,(46.,-111)),(4,(110.,-169)),(7,(110.,-169)),(12,(60.,-101)),(n-1,farfoot)],frame)
                ft=-24
            pose=phased([(0,base),(2,base),(4,target),(7,target),(n-3,base),(n-1,base)],frame)
    elif name=='squat':
        pose=blend(GUARD,(-7,-94,22,3,(46,-10),(40,-20)),.62+.38*t)
    else:
        breathe=(1-math.cos(t*2*math.pi))/2
        pose=blend(GUARD,(1,-148,4,-1,(39,3),(43,-8)),breathe)
    return (*pose[:4],nearfoot,farfoot,*pose[4:],nt,ft,elbow,palm,name in ('p1','p3','p4'),envelope)

def palette_from(frames):
    sample=Image.new('RGB',(CELL[0]*8,CELL[1]*math.ceil(len(frames)/8)))
    for i,im in enumerate(frames):
        sample.paste(im,(i%8*CELL[0],i//8*CELL[1]),im)
    return sample.quantize(colors=112,method=Image.Quantize.MEDIANCUT)

def finish(im, palette):
    alpha=im.getchannel('A').point(lambda v:255 if v>=125 else 0)
    rgb=im.convert('RGB').quantize(palette=palette,dither=Image.Dither.NONE).convert('RGBA')
    out=Image.new('RGBA',CELL)
    out.paste(rgb,mask=alpha)
    return out

def video(args,data=None):
    return subprocess.run(['ffmpeg','-v','error','-y',*args],input=data,stdout=subprocess.PIPE,check=True).stdout

def main():
    rigs=model_views()
    lengths={'stand':32,'walk_f':24,'dash_f':24,'squat':4}
    lengths.update({f'p{i}':n for i,n in enumerate([13,14,15,16,18],1)})
    lengths.update({'jump':20,'jump_p':14,'jump_k':16,'crouch_p':17,'hurt':12,'dodge':16,'fallen':12})
    lengths.update({f'k{i}':n for i,n in enumerate([18,19,20,21,22],1)})
    frames=[];offsets={}
    for name,n in lengths.items():
        offsets[name]=len(frames)
        for f in range(n):
            side=name in ('walk_f','dash_f')
            pose=walking(f/n,name=='dash_f') if side else combat(name,f,n)
            frame=Figure(rigs,'side' if side else 'front').render(pose)
            if name=='fallen':
                # Pivot the bent body around its hips, keep the lowest plate at floor height.
                p=frame.crop(frame.getbbox()).rotate(85*min(1,f/(n-3)),resample=Image.Resampling.BICUBIC,expand=True)
                p=p.crop(p.getbbox())
                frame=Image.new('RGBA',CELL)
                frame.paste(p,(PIVOT[0]-p.width//2,PIVOT[1]-p.height))
            frames.append(frame)
    palette=palette_from(frames)
    raw=b''.join(finish(im,palette).tobytes() for im in frames)
    master=ART/'motion.mkv'
    video(['-f','rawvideo','-pix_fmt','rgba','-s','200x164','-r',str(FPS),'-i','pipe:0','-c:v','ffv1','-pix_fmt','bgra','-threads','1',str(master)],raw)
    decoded=video(['-i',str(master),'-f','rawvideo','-pix_fmt','rgba','pipe:1'])
    assert raw==decoded
    size=CELL[0]*CELL[1]*4
    sprites=[];lookup={};sequences={};samples={}
    for name,n in lengths.items():
        seq=[];ticks=[]
        for f in range(n):
            # Step the long loops on twos/fours like the game's original limited animation.
            step=4 if name=='stand' else 2 if name in ('walk_f','dash_f') else 1
            at=offsets[name]+(f//step)*step;ticks.append(at)
            patch=decoded[at*size:(at+1)*size]
            if patch not in lookup:
                lookup[patch]=len(sprites);sprites.append(Image.frombytes('RGBA',CELL,patch))
            seq.append(lookup[patch])
        sequences[name]=seq;samples[name]=ticks
    sheet=Image.new('RGBA',(CELL[0]*8,CELL[1]*math.ceil(len(sprites)/8)))
    for i,im in enumerate(sprites):sheet.paste(im,(i%8*CELL[0],i//8*CELL[1]))
    sheet.save(ART/'video-poses.png',optimize=True)
    record={'source':'motion.mkv','fps':FPS,'videoFrames':len(frames),'cell':CELL,'pivot':PIVOT,'columns':8,'poseCount':len(sprites),'movieSha256':hashlib.sha256(master.read_bytes()).hexdigest(),'sampleFrame':samples,'sequences':sequences}
    (ART/'frames.json').write_text(json.dumps(record,indent=2)+'\n')
    print(f'{len(frames)} verified movie frames, {len(sprites)} distinct gameplay poses')

if __name__=='__main__':
    main()
