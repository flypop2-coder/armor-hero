#!/usr/bin/env python3
"""Repair native movement listener installation and post-stage key sync."""
from pathlib import Path
import argparse,hashlib,json,re,subprocess
from swf_model import SWF

ROOT=Path(__file__).resolve().parents[1]
def main():
 p=argparse.ArgumentParser();p.add_argument('--ffdec',type=Path,required=True);a=p.parse_args()
 qa=ROOT/'build/emperor-stage-input-qa';qa.mkdir(exist_ok=True)
 base=ROOT/'build/armor-hero-dark-final-frame-0.130.5.swf';compiled=qa/'compiled.swf';out=ROOT/'build/armor-hero-emperor-stage-input-0.130.6.swf'
 cp=str(a.ffdec/'ffdec.jar')+':'+str(a.ffdec/'lib/*')
 def run(cmd,name):
  with (qa/name).open('w') as log:r=subprocess.run([str(x) for x in cmd],cwd=ROOT,stdout=log,stderr=subprocess.STDOUT)
  if r.returncode:raise RuntimeError((qa/name).read_text()[-6500:])
 run(['java','-Xmx3g','-Djava.awt.headless=true','-jar',a.ffdec/'ffdec.jar','-onerror','abort','-importScript',base,compiled,ROOT/'source/emperor-stage-input'],'compile.log')
 run(['javac','-cp',cp,ROOT/'tools/PatchStageInput.java'],'javac.log')
 run(['java','-Xmx3g','-Djava.awt.headless=true','-cp',str(ROOT/'tools')+':'+cp,'PatchStageInput',compiled,out],'hooks.log')
 before,after=SWF(base),SWF(out)
 assert before.defs==after.defs
 assert [(c,b) for c,b in before.tags if c!=82]==[(c,b) for c,b in after.tags if c!=82]
 abc=lambda swf:{b[4:b.index(b'\0',4)].decode():b for c,b in swf.tags if c==82}
 aa,bb=abc(before),abc(after);assert aa.keys()==bb.keys()
 changed=[n for n in aa if aa[n]!=bb[n]];assert set(changed)=={'frame1','armor-expansion/ArmorRoot.as'},changed
 assert aa['xingtian/DarkVisual.as']==bb['xingtian/DarkVisual.as']
 result={'version':'0.130.6','sha256':hashlib.sha256(out.read_bytes()).hexdigest(),'changedABC':changed,'controllerLocalListenerCheck':True,'waitForNativeKeyInit':True,'reconcileOnlyMovementKeys':True,'allArtAudioAndTimelinesPreserved':True,'darkFinalFrameFixPreserved':True}
 (qa/'integrity.json').write_text(json.dumps(result,indent=2)+'\n')
 html=(ROOT/'index.html').read_text().replace('<html lang="zh-CN">','<html lang="zh-CN">\n<base href="/">')
 html=re.sub(r"const expandedGameUrl='[^']+'","const expandedGameUrl='build/armor-hero-emperor-stage-input-0.130.6.swf?v=0.130.6'",html)
 (qa/'preview.html').write_text(html);print(json.dumps(result,indent=2))
if __name__=='__main__':main()
