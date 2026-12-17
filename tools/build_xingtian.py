#!/usr/bin/env python3
"""Add four native SWF roles to the preserved 0.124.9 build. Python: pillow, numpy."""
from pathlib import Path
import argparse, hashlib, json, struct, subprocess, zlib
from PIL import Image
import numpy as np
from swf_model import SWF, tags, tag, bitmap_shape, matrix

ROOT=Path(__file__).resolve().parents[1]
SRC=ROOT/'source/xingtian'
GEN=SRC/'generated'
QA=ROOT/'build/xingtian-qa'
VERSION='0.126.0'
BASE=ROOT/'build/armor-hero-proportions-0.124.9.swf'
OUTPUT=ROOT/f'build/armor-hero-xingtian-{VERSION}.swf'
ROLES=['XT','FYA','JG','XL']
NAMES=['刑天铠甲','飞影铠甲','金刚铠甲','修罗铠甲']
COLORS=[0xf05b42,0x55b9f4,0xf4be4d,0xca9afa]

def beat(at,damage,caption,mode='arc',reach=170,life=5,heavy=False,speed=14):
    return dict(at=at,damage=damage,caption=caption,mode=mode,reach=reach,life=life,heavy=heavy,speed=speed)
def skill(name,label,cost,cool,frames,poses,beats):
    assert sum(n for _,n in poses)==frames,(name,poses,frames)
    return dict(name=name,label=label,cost=cost,cool=cool,frames=frames,poses=poses,beats=beats,damage=sum(b['damage'] for b in beats))
SKILLS={
 'XT':[
  skill('火刑剑 · 火光剑法','火刑剑',100,70,30,[(12,5),(13,5),(14,5),(12,3),(14,5),(12,7)],[beat(10,90,'火光剑法'),beat(18,80,'火刑剑连斩')]),
  skill('火刑快枪 · 刑天光爆弹','火刑快枪',100,64,28,[(15,8),(16,6),(17,5),(15,9)],[beat(9,135,'刑天光爆弹','shot',life=28)]),
  skill('乾坤收魔掌','乾坤收魔掌',160,110,34,[(18,10),(19,10),(8,6),(0,8)],[beat(11,200,'乾坤收魔掌','punch',140,7,True)]),
  skill('移形换影','移形换影',60,64,18,[(0,3),(18,4),(0,11)],[]),
  skill('天地无极之刑天必杀术','刑天必杀术',600,480,110,[(18,15),(19,18),(12,7),(13,10),(14,17),(15,8),(16,15),(17,10),(0,10)],[beat(18,130,'乾坤收魔掌','punch',300,6),beat(50,210,'火光剑法','arc',310,8),beat(78,380,'刑天光爆弹','shot',life=28,heavy=True)])
 ],
 'FYA':[
  skill('疾影刀 · 疾影斩','疾影刀',90,58,26,[(12,4),(13,4),(14,5),(12,3),(14,4),(12,6)],[beat(8,70,'疾影斩',reach=170),beat(16,70,'幻影刀法',reach=175)]),
  skill('疾影枪 · 飞影疾影箭','疾影枪',100,64,27,[(15,7),(16,7),(17,6),(15,7)],[beat(8,130,'飞影疾影箭','arrow',life=25,speed=18)]),
  skill('电光切风腿','电光切风腿',140,96,32,[(9,5),(18,4),(19,7),(21,6),(11,4),(0,6)],[beat(10,85,'电光切风腿','arc',175,4),beat(17,115,'电光切风腿 · 连踢','arc',190,5,True)]),
  skill('疾如风 · 快速闪避','疾如风',50,48,18,[(0,2),(4,10),(0,6)],[]),
  skill('风林火山之飞影必杀术','飞影必杀术',600,480,104,[(18,14),(19,10),(21,10),(12,6),(13,7),(14,15),(15,8),(16,12),(17,12),(0,10)],[beat(17,140,'旋风伏魔腿','arc',300,7),beat(47,190,'幻影刀法','arc',310,7),beat(73,360,'飞影疾影箭','arrow',life=26,heavy=True,speed=18)])
 ],
 'JG':[
  skill('爆雷钻 · 混元钻法','爆雷钻',110,80,36,[(12,7),(13,5),(14,6),(13,5),(14,6),(12,7)],[beat(12,100,'混元钻法','punch',160,6),beat(23,100,'爆雷钻连刺','punch',165,6)]),
  skill('爆雷炮 · 金刚混沌波','爆雷炮',120,86,34,[(15,10),(16,9),(17,7),(15,8)],[beat(11,165,'金刚混沌波','shot',life=26,speed=12)]),
  skill('金刚山海拳','金刚山海拳',180,130,40,[(6,12),(19,10),(7,8),(0,10)],[beat(13,255,'金刚山海拳','punch',150,8,True)]),
  skill('金刚防御','金刚防御',80,160,64,[(18,56),(0,8)],[]),
  skill('山海巨力之金刚必杀术','金刚必杀术',600,480,120,[(0,12),(6,8),(7,16),(12,7),(13,9),(14,16),(15,10),(21,18),(17,14),(0,10)],[beat(22,170,'罗汉碎魔拳','punch',300,6),beat(52,230,'混元钻法','punch',310,7),beat(82,420,'金刚混沌波','shot',life=28,heavy=True,speed=13)])
 ],
 'XL':[
  skill('修罗炼狱刀','炼狱刀',140,84,40,[(12,5),(13,6),(14,6),(13,4),(14,6),(13,4),(14,5),(12,4)],[beat(11,90,'修罗炼狱刀 · 第一斩',reach=190),beat(21,90,'修罗炼狱刀 · 第二斩',reach=195),beat(31,120,'修罗炼狱刀 · 第三斩','cleave',210,7,True)]),
  skill('修罗魔匕','修罗魔匕',90,56,26,[(15,6),(16,8),(17,6),(15,6)],[beat(7,175,'修罗魔匕 · 突刺','arc',145,6)]),
  skill('修罗百破击','修罗百破击',220,140,44,[(6,7),(7,7),(9,5),(10,7),(18,6),(7,6),(0,6)],[beat(8,90,'修罗百破击 · 拳','punch',175),beat(20,105,'修罗百破击 · 腿','arc',190),beat(33,135,'修罗百破击 · 掌','punch',200,6,True)]),
  skill('移形换景','移形换景',160,150,28,[(0,5),(18,9),(0,14)],[]),
  skill('修罗炼狱戟 · 神魔灭绝劈','神魔灭绝劈',750,560,110,[(18,30),(19,38),(21,28),(0,14)],[beat(69,1050,'神魔灭绝劈','cleave',350,15,True)])
 ]}

def run(args,log):
    with log.open('w') as f:
        result=subprocess.run([str(a) for a in args],cwd=ROOT,stdout=f,stderr=subprocess.STDOUT)
    if result.returncode:
        print(log.read_text()[-5000:]);raise RuntimeError(f'Build failed: {log}')

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--ffdec',type=Path,required=True,help='Directory containing ffdec.jar, lib and flashlib')
    ap.add_argument('--reuse-classes',action='store_true',help='Only refresh art and recompile ArmorRoot after an art-only revision')
    args=ap.parse_args();GEN.mkdir(parents=True,exist_ok=True);QA.mkdir(parents=True,exist_ok=True)
    base=SWF(BASE);next_id=max(base.defs)+1;defs=[];symbols={};sources=[];audit=[]
    def alloc():
        nonlocal next_id
        n=next_id;next_id+=1;assert n<65535;return n
    def source(name,text):
        p=GEN/(name+'.as');p.parent.mkdir(parents=True,exist_ok=True);p.write_text(text);sources.append(p)
    def sprite(name,frames,parts):
        sid=alloc();defs.append((39,struct.pack('<HH',sid,frames)+b''.join(tag(c,b) for c,b in parts)+tag(0,b'')));symbols[name]=sid
    def pose_place(shape,first=False):
        return bytes([6 if first else 7])+struct.pack('<HH',400,shape)+matrix(-72*20,-136*20)
    def sequence(name,poses,shapes,parent,profile=None):
        parts=[];frame=0
        for pose,duration in poses:
            parts.append((26,pose_place(shapes[pose],frame==0)));parts.extend([(1,b'')]*duration);frame+=duration
        sprite(name,frame,parts)
        arg=json.dumps(profile,ensure_ascii=False) if profile else ''
        source(name,'package { public dynamic class '+name+' extends '+parent+' { public function '+name+'(){super('+arg+');} } }')
        audit.append(dict(name=name,frames=frame,poses=poses))

    data={}
    for r,role in enumerate(ROLES):
        sheet=Image.open(ROOT/f'assets/xingtian/pixel-sheets/{role}.png').convert('RGBA')
        assert sheet.size==(1536,1024)
        shapes=[]
        for n in range(24):
            im=sheet.crop(((n%6)*256,(n//6)*256,(n%6+1)*256,(n//6+1)*256))
            # Native-sized pixel sprites; nearest-neighbor retains hard edges.
            im=im.resize((144,144),Image.Resampling.NEAREST)
            a=np.array(im);assert (a[:,:,3]>200).sum()>800,(role,n)
            # Preserve generated RGBA, premultiply only for the SWF encoding.
            alpha=a[:,:,3].astype(np.uint16);argb=np.empty_like(a);argb[:,:,0]=a[:,:,3]
            argb[:,:,1:]=((a[:,:,:3].astype(np.uint16)*alpha[:,:,None]+127)//255).astype(np.uint8)
            bid,sid=alloc(),alloc();defs.append((36,struct.pack('<HBHH',bid,5,144,144)+zlib.compress(argb.tobytes(),9)))
            shape=bytearray(bitmap_shape(sid,bid,144,144));rect_size=(5+4*(shape[2]>>3)+7)//8
            shape[2+rect_size+1]=0x43 # Non-smoothed clipped bitmap fill.
            defs.append((32,bytes(shape)));shapes.append(sid)
        # Crop the actual helmet for the native HUD, which expects a head icon.
        helmet=sheet.crop((91,0,172,91)).resize((43,48),Image.Resampling.NEAREST)
        aa=np.array(helmet);al=aa[:,:,3].astype(np.uint16);argb=np.empty_like(aa);argb[:,:,0]=aa[:,:,3];argb[:,:,1:]=((aa[:,:,:3].astype(np.uint16)*al[:,:,None]+127)//255).astype(np.uint8)
        bid,headshape=alloc(),alloc();defs.append((36,struct.pack('<HBHH',bid,5,43,48)+zlib.compress(argb.tobytes(),9)))
        shape=bytearray(bitmap_shape(headshape,bid,43,48));rs=(5+4*(shape[2]>>3)+7)//8;shape[2+rs+1]=0x43;defs.append((32,bytes(shape)))
        sprite(role+'Head',1,[(26,bytes([6])+struct.pack('<HH',1,headshape)+matrix()),(1,b'')])
        source(role+'Head','package { import flash.display.MovieClip; public class '+role+'Head extends MovieClip { public function '+role+'Head(){super();} } }')
        sprite(role+'LobbyPortrait',1,[(26,bytes([6])+struct.pack('<HH',1,shapes[0])+matrix()),(1,b'')])
        source(role+'LobbyPortrait','package { import flash.display.MovieClip; public class '+role+'LobbyPortrait extends MovieClip { public function '+role+'LobbyPortrait(){super();} } }')
        sequence(role+'_stand',[(0,32)],shapes,'ArmorIdleClip')
        # Clone native movement/reaction components and frame scripts. Replace
        # only the old figure at depth 400; collisions and landing still work.
        native_actions=[n[3:] for n in base.symbols if n.startswith('DT_') and base.defs[base.symbols[n]][0]==39 and not any(k in n for k in ['effect','canon','sk_','skObj','stand'])]
        for action in native_actions:
            _,body=base.defs[base.symbols['DT_'+action]];count=struct.unpack_from('<H',body,2)[0]
            if action.startswith('walk'):poses=[1,2,3,2]
            elif action=='dash_f':poses=[4,1,4,3]
            elif action.startswith('jump'):poses=[5,20,20,20]
            elif action.startswith('die') or action.startswith('down'):poses=[22,23,23,23]
            elif action.startswith('getup'):poses=[23,5,5,0]
            elif action.startswith('hurt'):poses=[22,22,22,0]
            elif action=='squat':poses=[5]*4
            elif action=='dodge_f':poses=[5,4,4,0]
            elif action.startswith('land'):poses=[5,5,0,0]
            else:poses=[0]*4
            parts=[];frame=0
            for c,b in tags(body[4:]):
                if c==0:continue
                if c in (26,70) and struct.unpack_from('<H',b,2 if c==70 else 1)[0]==400:continue
                if c==28 and struct.unpack_from('<H',b)[0]==400:continue
                if c==1:
                    pose=poses[min(3,frame*4//count)]
                    parts.append((26,pose_place(shapes[pose],frame==0)));frame+=1
                parts.append((c,b))
            assert frame==count
            sprite(role+'_'+action,count,parts)
            source(role+'_'+action,'package { public dynamic class '+role+'_'+action+' extends DT_'+action+' { public function '+role+'_'+action+'(){super();} } }')
            audit.append(dict(name=role+'_'+action,frames=count,poses=poses))
        for kind in ['p','k']:
            for combo in range(1,6):
                for advance in [False,True]:
                    action='sk_'+('step_' if advance else '')+kind+('' if advance and combo==1 else str(combo))
                    damage=([28,24,37,42][r] if kind=='p' else [33,38,32,44][r])+combo*3
                    frames=[17,14,21,18][r]+combo;hit=[7,5,9,7][r]
                    poses=[(0,2),(6 if kind=='p' else 9,hit-3),((19 if combo>=4 and role in ('XT','JG') else 7) if kind=='p' else (19 if combo%2==0 else 10),4),(8 if kind=='p' else 11,4),(0,frames-hit-7)]
                    profile=dict(name=('刑天掌' if role=='XT' else '金刚拳' if role=='JG' else '修罗拳' if role=='XL' else '飞影拳') if kind=='p' else '飞影腿' if role=='FYA' else '踢击',frames=frames,hit=hit,activeFrames=4,damage=damage,reach=112 if kind=='p' else 138,step=4,advanceStep=27 if role=='FYA' else 18,combo=combo,heavy=combo==5,chain=frames-5,recovery=frames-3,hitStop=2 if role=='FYA' else 3)
                    sequence(role+'_'+action,poses,shapes,'ArmorMeleeClip',profile)
        for action,poses,damage in [('sk_jump_p',[(20,4),(7,5),(20,5)],40),('sk_jump_k',[(20,4),(21 if role!='XL' else 10,6),(20,6)],50),('sk_crouch_p',[(5,4),(7,6),(5,7)],42)]:
            frames=sum(n for _,n in poses);sequence(role+'_'+action,poses,shapes,'ArmorMeleeClip',dict(name=action,frames=frames,hit=5,activeFrames=4,damage=damage,reach=130,step=0,advanceStep=0,combo=1,heavy=False,chain=frames,recovery=frames,hitStop=2))
        for n,s in enumerate(SKILLS[role]):sequence(role+'_canon_'+str(n),s['poses'],shapes,'ArmorActionClip')
        # Native engine factories use a role data class and a role class.
        speed=[1.22,1.62,.94,1.32][r];jump=[25,29,22,26][r]
        source('roleData/Data_'+role,'package roleData { public class Data_'+role+' extends Data_DT { public function Data_'+role+'(){super();} override public function init():void {super.init();moveData.jump_y='+str(jump)+'; for(var i:int=0;i<5;i++)actList["canon_"+i]={name:"canon_"+i,intro:"铠甲技能",state:["attack"],actAllow:[],level:40,powerDec:0,powerIncRate:0}; mcLink.land2="land";mcLink.land3="land";mcLink.die2="die";mcLink.die3="die";} } }')
        source('roleExt/'+role+'/Role_'+role,'package roleExt.'+role+' { import roleData.Data_'+role+'; import roleExt.DT.ActionFunc; public class Role_'+role+' extends XingtianRole { public function Role_'+role+'(){super();isHero=true;scale=1.2;preName="'+role+'";class_RoleData=Data_'+role+';class_ActionFunc=ActionFunc;damageRate=1;vRate_x='+str(speed)+';vRate_y=1.3;} } }')
        # Reuse only nonverbal effects, never another hero's spoken move names.
        pack=['DT','DT','HX','EM'][r]
        for name,sid in base.symbols.items():
            if not name.startswith(pack+'_audio_') or any(x in name for x in ['voice','effort']):continue
            c,b=base.defs[sid]
            if c!=14:continue
            newname=role+name[len(pack):];newid=alloc();defs.append((14,struct.pack('<H',newid)+b[2:]));symbols[newname]=newid
            source(newname,'package { import flash.media.Sound; public class '+newname+' extends Sound { public function '+newname+'(){super();} } }')
        data[role]=dict(name=NAMES[r],color=COLORS[r],skills=SKILLS[role])
    source('XingtianData','package { public class XingtianData { public static var roles:Object='+json.dumps(data,ensure_ascii=False)+'; public static var sounds:Array='+json.dumps([n for n in symbols if '_audio_' in n])+'; public static function skill(id:String,slot:int):Object{return roles[id].skills[slot];} public static function color(id:String):uint{return uint(roles[id].color);} } }')
    # New definitions are appended before the first frame. All old resources,
    # including the six heroes and voices, retain their original bytes.
    extra_symbols=struct.pack('<H',len(symbols))+b''.join(struct.pack('<H',v)+k.encode()+b'\0' for k,v in symbols.items())
    result=[];inserted=False
    for c,b in base.tags:
        if c==1 and not inserted:result.extend(defs);result.append((76,extra_symbols));inserted=True
        result.append((c,b))
    base.tags=result;assets=QA/'assets.swf';base.save(assets)
    cp=str(args.ffdec/'ffdec.jar')+':'+str(args.ffdec/'lib/*')
    run(['javac','-cp',cp,ROOT/'tools/CompileXingtian.java'],QA/'javac.log')
    # Compile data before the effect controller and role base before concrete roles.
    ordered=[GEN/'XingtianData.as',SRC/'XingtianRole.as',SRC/'XingtianSkill.as']+[p for p in sources if p.name!='XingtianData.as']
    compiled=QA/'classes.swf'
    source_hash=hashlib.sha256(b''.join(p.read_bytes() for p in ordered)).hexdigest()
    cache=QA/'class-source.sha256'
    if args.reuse_classes and compiled.exists() and cache.exists() and cache.read_text()==source_hash:
        existing=SWF(compiled);added=[(c,b) for c,b in existing.tags if c==82 and b[4:b.index(b'\0',4)].startswith(b'xingtian/')]
        refreshed=SWF(assets);position=next(i for i,(c,b) in enumerate(refreshed.tags) if c==76);refreshed.tags[position:position]=added;refreshed.save(compiled)
    else:
        run(['java','-Xmx3g','-Djava.awt.headless=true','-cp',str(ROOT/'tools')+':'+cp,'CompileXingtian',assets,compiled,args.ffdec/'flashlib/playerglobal32_0.swc',*ordered],QA/'compile.log')
        cache.write_text(source_hash)
    patchdir=QA/'root-source';patchdir.mkdir(exist_ok=True);(patchdir/'ArmorRoot.as').write_text((SRC/'ArmorRoot.as').read_text())
    run(['java','-Xmx3g','-Djava.awt.headless=true','-jar',args.ffdec/'ffdec.jar','-onerror','abort','-importScript',compiled,OUTPUT,patchdir],QA/'root-compile.log')
    old=SWF(BASE);new=SWF(OUTPUT)
    for sid,definition in old.defs.items():assert new.defs[sid]==definition,('original resource changed',sid)
    abc=lambda s:{b[4:b.index(b'\0',4)].decode():b for c,b in s.tags if c==82}
    a,b=abc(old),abc(new)
    for name,code in a.items():
        if name.endswith('/ArmorRoot.as'):continue
        assert b[name]==code,('old bytecode changed',name)
    report=dict(version=VERSION,sourceSha256=hashlib.sha256(BASE.read_bytes()).hexdigest(),sha256=hashlib.sha256(OUTPUT.read_bytes()).hexdigest(),newSymbols=len(symbols),newActions=len(audit),originalDefinitionsPreserved=len(old.defs),originalCombatBytecodePreserved=True,roles=data,actions=audit)
    (QA/'integrity.json').write_text(json.dumps(report,ensure_ascii=False,indent=2))
    print(json.dumps({k:v for k,v in report.items() if k not in ['roles','actions']},ensure_ascii=False))

if __name__=='__main__':main()
