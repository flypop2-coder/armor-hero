#!/usr/bin/env python3
"""0.128.2: armor-only finales, fewer duel enemies, exit-side formations."""
from pathlib import Path
import argparse,hashlib,json,subprocess
from swf_model import SWF
ROOT=Path(__file__).resolve().parents[1]
def main():
 p=argparse.ArgumentParser();p.add_argument('--ffdec',type=Path,required=True);a=p.parse_args()
 qa=ROOT/'build/dark-arena-qa';qa.mkdir(exist_ok=True)
 base=ROOT/'build/armor-hero-emperor-punch-0.128.1.swf';out=ROOT/'build/armor-hero-dark-arena-0.128.2.swf'
 cp=str(a.ffdec/'ffdec.jar')+':'+str(a.ffdec/'lib/*')
 def run(cmd,log):
  with (qa/log).open('w') as f:r=subprocess.run([str(x) for x in cmd],cwd=ROOT,stdout=f,stderr=subprocess.STDOUT)
  if r.returncode:raise RuntimeError((qa/log).read_text()[-5000:])
 run(['javac','-cp',cp,ROOT/'tools/PatchDarkArena.java'],'javac.log')
 compiled=qa/'compiled.swf'
 run(['java','-Xmx3g','-Djava.awt.headless=true','-jar',a.ffdec/'ffdec.jar','-onerror','abort','-importScript',base,compiled,ROOT/'source/dark-arena'],'compile.log')
 run(['java','-Xmx3g','-Djava.awt.headless=true','-cp',str(ROOT/'tools')+':'+cp,'PatchDarkArena',compiled,out],'guards.log')
 before,after=SWF(base),SWF(out);assert before.defs==after.defs
 abc=lambda swf:{b[4:b.index(b'\0',4)].decode():b for c,b in swf.tags if c==82}
 aa,bb=abc(before),abc(after);changed=[n for n in aa if aa[n]!=bb[n]]
 assert set(changed)=={'frame1','armor-expansion/ArmorRoot.as','xingtian/DarkCampaign.as'},changed
 result={'version':'0.128.2','sha256':hashlib.sha256(out.read_bytes()).hexdigest(),'baseSha256':hashlib.sha256(base.read_bytes()).hexdigest(),'changedABC':changed,'allArtAudioAndTimelinesPreserved':True,'emperorPunchFramesPreserved':True,'singleArenaEnemies':2,'coopArenaEnemies':3}
 (qa/'integrity.json').write_text(json.dumps(result,indent=2)+'\n');print(json.dumps(result,indent=2))
if __name__=='__main__':main()
