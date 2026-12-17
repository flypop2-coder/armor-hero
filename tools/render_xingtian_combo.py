"""Render the project's pixel armor at the game's 32 fps, then extract frames from a lossless master."""
import json
import math
import subprocess
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy.interpolate import PchipInterpolator
from scipy.ndimage import label

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'assets/xingtian-combo'
SHEET = ROOT / 'assets/xingtian-motion-v2/XT-actions-v2.png'
FPS = 32
SIZE = (192, 160)
PIVOT = (88, 147)
# Frames are one-based to match Flash currentFrame. Contact poses last through impact.
# Each punch pose specifies upper-arm and forearm angles, shoulder x/y, hip x/y, and step.
GUARD = (70, -55, 0, 0, 0, 0, 0)
PUNCHES = [
    ('快直拳', 13, 4, 9, (96,-47,-3,3,-2,1,0), (15,-12,8,2,4,1,3),
     (-6,-3,15,1,8,1,8), (36,-34,8,3,3,2,6)),
    ('沉身腹击', 14, 4, 10, (139,-5,-7,20,-3,14,0), (55,22,7,24,3,15,7),
     (14,9,18,23,9,15,14), (60,-4,10,18,5,11,10)),
    ('护面顶肘', 15, 5, 10, (112,-82,-10,7,-4,5,0), (59,-119,6,5,2,3,5),
     (4,-143,24,6,10,5,13), (31,-115,17,5,6,4,8)),
    ('上勾拳', 16, 4, 11, (133,-2,-6,21,-3,15,0), (45,-62,9,13,4,10,6),
     (-25,-58,17,-5,9,-1,9), (11,-68,12,0,6,1,8)),
    ('踏步推掌', 18, 5, 12, (117,-57,-12,12,-6,7,0), (48,-30,11,8,4,6,11),
     (-2,-5,28,6,15,4,19), (22,-26,20,7,11,5,16)),
]
KICKS = [('低位蹬踢', 'k2', 19, 26), ('高位侧踹', 'k4', 21, -25)]


def mask_polygon(points):
    image = Image.new('L', (256, 256))
    ImageDraw.Draw(image).polygon(points, fill=255)
    return np.asarray(image)


def cut(image, points, *, inside=True):
    pixels = np.array(image)
    mask = mask_polygon(points) > 0
    pixels[:, :, 3] *= mask if inside else ~mask
    return Image.fromarray(pixels)


def rotate_layer(layer, source_joint, target_joint, angle):
    angle = math.radians(angle)
    c, s = math.cos(angle), math.sin(angle)
    x, y = target_joint
    u, v = source_joint
    transform = (c, s, u-c*x-s*y, -s, c, v+s*x-c*y)
    return layer.transform((320, 270), Image.Transform.AFFINE, transform, Image.Resampling.NEAREST)


def ease(value):
    t = np.clip(value, 0, 1)
    return t*t*(3-2*t)


class Fighter:
    def __init__(self):
        sheet = Image.open(SHEET).convert('RGBA')
        self.cells = []
        for index in range(24):
            x, y = index % 6 * 256, index // 6 * 256
            self.cells.append(sheet.crop((x, y, x+256, y+256)))
        self.body = cut(self.cells[1], [(0,48),(93,48),(103,81),(112,92),(110,102),(108,107),
                        (107,115),(111,122),(108,133),(58,135),(0,135)], inside=False)
        self.shoulder = cut(self.cells[1], [(94,79),(99,72),(97,63),(103,65),(118,69),
                            (125,76),(132,87),(130,99),(125,103),(117,100),(109,94),(101,88)])
        self.upper = cut(self.cells[3], [(112,81),(124,75),(138,73),(149,71),(159,70),
                         (169,72),(172,82),(167,91),(147,94),(126,99),(118,98),(114,92)])
        self.fist = cut(self.cells[3], [(162,73),(168,69),(176,68),(186,70),(201,69),(213,68),
                        (222,68),(229,69),(229,84),(225,90),(213,89),(201,87),(187,90),(175,92),(166,91),(163,86)])
        self.palm = cut(self.cells[19], [(145,86),(157,84),(177,84),(186,86),(192,74),(201,61),
                        (218,61),(221,95),(206,103),(189,105),(174,101),(155,104),(145,100)])
        leg = [(106,120),(114,109),(120,105),(125,103),(135,98),(152,93),(239,87),(244,130),
               (203,133),(174,132),(139,141),(113,146),(105,137)]
        self.leg = cut(self.cells[9], leg)
        self.support = cut(self.cells[9], leg, inside=False)
        y, x = np.mgrid[0:270, 0:320]
        self.x, self.y = x-20, y-12

    def punch(self, pose, palm=False):
        upper, lower, shoulder_x, shoulder_y, hip_x, hip_y, stride = pose
        # Inverse-warp the trunk and both legs. The rear boot stays planted.
        x, y = self.x, self.y
        for _ in range(4):
            hip = ease((y-83)/50)
            ankle = ease((y-134)/101)
            lead = ease((x-106)/55)
            dx = ((1-hip)*shoulder_x+hip*hip_x)*(1-ankle) + ankle*stride*lead
            dy = ((1-hip)*shoulder_y+hip*hip_y)*(1-ankle)
            x, y = self.x-dx, self.y-dy
        pixels = np.clip(np.rint(y),0,255).astype(int), np.clip(np.rint(x),0,255).astype(int)
        image = Image.fromarray(np.asarray(self.body)[pixels])
        shoulder = (131+shoulder_x, 97+shoulder_y)
        theta = math.radians(upper)
        elbow = (shoulder[0]+46.5*math.cos(theta), shoulder[1]+46.5*math.sin(theta))
        image.alpha_composite(rotate_layer(self.upper, (118,88), shoulder, upper+8.65))
        layer, joint, rest = (self.palm,(148,94),0) if palm else (self.fist,(165,81),3.95)
        image.alpha_composite(rotate_layer(layer, joint, elbow, lower+rest))
        image.alpha_composite(Image.fromarray(np.asarray(self.shoulder)[pixels]))
        return image

    def kick(self, frame, angle):
        if 6 <= frame <= 12:
            # Turn the kicking leg at the hip while the standing foot bears the weight.
            tilt = np.interp(frame, [6,7,9,11,12], [angle*.45,angle,angle,angle*.87,angle*.48])
            image = rotate_layer(self.leg, (108,126), (128,138), tilt)
            image.alpha_composite(self.support, (20,12))
            return image
        poses = {1:0, 2:6, 3:7, 4:7, 5:8, 13:8, 14:10, 15:10, 16:11}
        index = poses.get(frame, 0)
        image = Image.new('RGBA', (320,270))
        image.alpha_composite(self.cells[index], (20,12))
        return image

    @staticmethod
    def finish(image):
        pixels = np.array(image.resize((180,152), Image.Resampling.NEAREST))
        groups, _ = label(pixels[:,:,3] >= 120, np.ones((3,3), dtype=int))
        body = groups == np.bincount(groups.ravel())[1:].argmax()+1
        pixels[~body] = 0
        pixels[body,3] = 255
        result = Image.new('RGBA', SIZE)
        result.paste(Image.fromarray(pixels), (5,3))
        return result


def main():
    OUT.mkdir(exist_ok=True)
    rig = Fighter()
    actions, rendered = [], []
    for i, (name, length, hit, chain, wind, swing, strike, retract) in enumerate(PUNCHES, 1):
        times = [1,hit-2,hit-1,hit,hit+2,chain,length-2,length]
        curve = PchipInterpolator(times, [GUARD,wind,swing,strike,strike,retract,GUARD,GUARD], axis=0)
        actions.append(dict(key=f'p{i}', name=name, start=len(rendered), length=length, hit=hit, chain=chain))
        for f in range(1,length+1):
            rendered.append(rig.finish(rig.punch(curve(f), palm=i==5)))
    for name, key, length, angle in KICKS:
        actions.append(dict(key=key, name=name, start=len(rendered), length=length, hit=7))
        rendered.extend(rig.finish(rig.kick(f,angle)) for f in range(1,length+1))

    master = OUT/'刑天拳脚-透明母片.mkv'
    ffmpeg = ['ffmpeg','-nostdin','-hide_banner','-loglevel','error','-y']
    raw = b''.join(frame.tobytes() for frame in rendered)
    subprocess.run(ffmpeg+['-f','rawvideo','-pix_fmt','rgba','-s','192x160','-r',str(FPS),
                   '-i','pipe:0','-c:v','ffv1','-pix_fmt','bgra',str(master)],input=raw,check=True)
    decoded = subprocess.check_output(ffmpeg+['-i',str(master),'-f','rawvideo','-pix_fmt','rgba','pipe:1'])
    assert raw == decoded
    poses, indices = [], {}
    preview = []
    stride = SIZE[0]*SIZE[1]*4
    for action in actions:
        frames = []
        for f in range(action['start'],action['start']+action['length']):
            data = decoded[f*stride:(f+1)*stride]
            if data not in indices:
                indices[data] = len(poses)
                poses.append(Image.frombytes('RGBA',SIZE,data))
            frames.append(indices[data])
        action['poses'] = frames
        # Preview the buffered combo at its real cancel point.
        preview.extend(frames[:action.get('chain',len(frames))])
    atlas = Image.new('RGBA',(8*SIZE[0], math.ceil(len(poses)/8)*SIZE[1]))
    for i, image in enumerate(poses):
        atlas.paste(image,(i%8*SIZE[0],i//8*SIZE[1]))
    atlas.save(OUT/'frames.png',optimize=True)
    (OUT/'actions.json').write_text(json.dumps(dict(fps=FPS,cell=SIZE,pivot=PIVOT,columns=8,
                poseCount=len(poses),actions=actions),indent=2,ensure_ascii=False)+'\n')
    # Display-only stage, separate from the transparent gameplay artwork.
    w,h=480,320
    y,x=np.mgrid[0:h,0:w]
    light=np.clip(1-((x-240)/370)**2-((y-165)/225)**2,0,1)
    bg=np.array([18,27,40])+light[:,:,None]*np.array([24,30,36])
    bg[y>=292]+=3
    bg *= (1-.46*np.exp(-((x-239)/88)**2-((y-291)/4)**2))[:,:,None]
    stage=Image.fromarray(bg.astype('uint8'))
    display=[]
    for index in preview:
        frame=stage.copy()
        pose=poses[index].resize((384,320),Image.Resampling.NEAREST)
        frame.paste(pose,(57,-3),pose)
        display.append(frame)
    subprocess.run(ffmpeg+['-f','rawvideo','-pix_fmt','rgb24','-s','480x320','-r',str(FPS),
        '-i','pipe:0','-c:v','libx264','-pix_fmt','yuv420p','-movflags','+faststart',str(OUT/'刑天快拳与踢击.mp4')],
        input=b''.join(frame.tobytes() for frame in display),check=True)


if __name__ == '__main__':
    main()
