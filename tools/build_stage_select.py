#!/usr/bin/env python3
"""24 campaign stages, in-game level selection, and escalating elite waves."""
from pathlib import Path
import argparse,hashlib,json,subprocess
from swf_model import SWF
ROOT=Path(__file__).resolve().parents[1]
def main():
 p=argparse.ArgumentParser();p.add_argument('--ffdec',type=Path,required=True);a=p.parse_args()
 qa=ROOT/'build/stage-select-qa';qa.mkdir(exist_ok=True)
 base=ROOT/'build/armor-hero-right-spawn-0.128.3.swf';out=ROOT/'build/armor-hero-stage-select-0.129.0.swf'
 with (qa/'compile.log').open('w') as log:
  r=subprocess.run(['java','-Xmx3g','-Djava.awt.headless=true','-jar',str(a.ffdec/'ffdec.jar'),'-onerror','abort','-importScript',str(base),str(out),str(ROOT/'source/stage-select')],stdout=log,stderr=subprocess.STDOUT)
 if r.returncode:raise RuntimeError((qa/'compile.log').read_text()[-6500:])
 before,after=SWF(base),SWF(out);assert before.defs==after.defs
 abc=lambda s:{b[4:b.index(b'\0',4)].decode():b for c,b in s.tags if c==82}
 aa,bb=abc(before),abc(after);changed=[n for n in aa if aa[n]!=bb[n]]
 assert set(aa)==set(bb)
 assert {n.rsplit('/',1)[-1] for n in changed}=={'ArmorRoot.as','DarkCampaign.as','ArmorTestPanel.as'},changed
 assert [(c,b) for c,b in before.tags if c!=82]==[(c,b) for c,b in after.tags if c!=82]
 report={'version':'0.129.0','sha256':hashlib.sha256(out.read_bytes()).hexdigest(),'changedABC':changed,'allNativeHooksArtAudioAndTimelinesPreserved':True,'levels':24,'extraArenaAfter':[5,10,15,20]}
 (qa/'integrity.json').write_text(json.dumps(report,indent=2)+'\n')
 preview=(ROOT/'index.html').read_text().replace('armor-hero-right-spawn-0.128.3.swf?v=0.128.3','armor-hero-stage-select-0.129.0.swf?v=0.129.0').replace('<html lang="zh-CN">','<html lang="zh-CN">\n<base href="/">')
 (qa/'preview.html').write_text(preview)
 print(json.dumps(report,indent=2))
if __name__=='__main__':main()
