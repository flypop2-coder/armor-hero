"""Build an isolated mobile SWF and extract the bundled no-SIMD Ruffle core."""
import os
from pathlib import Path
import hashlib,json,re,subprocess,sys,shutil
ROOT=Path(__file__).resolve().parents[2]
M=ROOT/'手机版'
sys.path.insert(0,str(ROOT/'tools'))
from swf_model import SWF
BASE=ROOT/'build/armor-hero-performance-0.135.3.swf'
FFDEC=Path(os.environ.get('FFDEC_JAR', ROOT/'tools/ffdec/ffdec.jar'))

def replace(s,a,b):
    assert a in s,a[:160]
    return s.replace(a,b)

def prepare_root():
    src=M/'source'
    s=(ROOT/'source/performance/ArmorRoot.as').read_text()
    s=replace(s,'trace("ARMOR:','installMobile();\n   trace("ARMOR:')
    s=replace(s,'syncPauseView(playing);','syncPauseView(playing);mobileRefresh();')
    s=replace(s,'drawBossBar();if(popupTime','mobileRefresh();drawBossBar();if(popupTime')
    s=replace(s,'version:"0.135.7"','version:"mobile-0.1.8"')
    end=s.rfind(' }\n}')
    assert end>0
    s=s[:end]+(src/'mobile-controls.as.inc').read_text()+s[end:]
    (src/'ArmorRoot.as').write_text(s)

def prepare():
    prepare_root()
    src=M/'source'
    s=(ROOT/'source/performance/ArmorBackdrop.as').read_text()
    s=replace(s,'function padding():Number {return 0;}','function padding():Number {return ArmorRoot.mobilePadding;}')
    (src/'ArmorBackdrop.as').write_text(s)
    s=(M/'qa/decompiled/scripts/ArmorArena.as').read_text()
    s=re.sub(r'globalToLocal\(new Point\((Cfg.wid|0),0\)\)',r'globalToLocal(Main.mainMc.localToGlobal(new Point(\1,0)))',s)
    (src/'ArmorArena.as').write_text(s)
    prepare_campaign()

def prepare_campaign():
    src=M/'source'
    s=(ROOT/'source/performance/DarkCampaign.as').read_text()
    s=re.sub(r'globalToLocal\(new Point\((Cfg.wid(?:[+-]\d+)?|0),0\)\)',r'globalToLocal(Main.mainMc.localToGlobal(new Point(\1,0)))',s)
    (src/'DarkCampaign.as').write_text(s)

def compile_game():
    out=M/'web/assets/armor-mobile.swf'
    with (M/'qa/compile.log').open('w') as f:
        result=subprocess.run(['java','-Xmx3g','-Djava.awt.headless=true','-jar',str(FFDEC),'-onerror','abort','-importScript',str(BASE),str(out),str(M/'source')],stdout=f,stderr=subprocess.STDOUT)
    assert result.returncode==0,(M/'qa/compile.log').read_text()[-5000:]
    a,b=SWF(BASE),SWF(out)
    assert a.defs==b.defs
    assert [(c,v) for c,v in a.tags if c!=82]==[(c,v) for c,v in b.tags if c!=82]
    (M/'qa/build.json').write_text(json.dumps({'sha256':hashlib.sha256(out.read_bytes()).hexdigest(),'originalMediaPreserved':True,'base':BASE.name},indent=2)+'\n')

if __name__=='__main__':
    prepare();compile_game();print('Mobile SWF built; desktop SWF unchanged.')
