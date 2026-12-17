#!/usr/bin/env python3
"""Add music controls without modifying any sounds, art or combat timelines."""
from pathlib import Path
import argparse, hashlib, json, subprocess
from swf_model import SWF

ROOT=Path(__file__).resolve().parents[1]
VERSION='0.127.0'

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--ffdec',type=Path,required=True)
    args=parser.parse_args()
    qa=ROOT/'build/music-qa';qa.mkdir(parents=True,exist_ok=True)
    base=ROOT/'build/armor-hero-xingtian-0.126.1.swf'
    output=ROOT/f'build/armor-hero-xingtian-{VERSION}.swf'
    with (qa/'compile.log').open('w') as log:
        result=subprocess.run(['java','-Xmx3g','-Djava.awt.headless=true','-jar',str(args.ffdec/'ffdec.jar'),'-onerror','abort','-importScript',str(base),str(output),str(ROOT/'source/music')],stdout=log,stderr=subprocess.STDOUT)
    if result.returncode:raise RuntimeError((qa/'compile.log').read_text()[-6000:])
    before,after=SWF(base),SWF(output)
    assert before.defs==after.defs, 'A sound, drawing or timeline changed'
    abc=lambda swf:{b[4:b.index(b'\0',4)].decode():b for c,b in swf.tags if c==82}
    aa,bb=abc(before),abc(after)
    changed=[name for name in aa if aa[name]!=bb[name]]
    assert set(aa)==set(bb)
    assert {name.rsplit('/',1)[-1] for name in changed}=={'ArmorRoot.as','ArmorAudio.as','ArmorTestPanel.as'},changed
    assert [(c,b) for c,b in before.tags if c!=82]==[(c,b) for c,b in after.tags if c!=82]
    report={'version':VERSION,'sha256':hashlib.sha256(output.read_bytes()).hexdigest(),'changedABC':changed,'allAudioArtAndTimelinesUnchanged':True,'commercialMusicBundled':False}
    (qa/'integrity.json').write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps(report,indent=2))

if __name__=='__main__':main()
