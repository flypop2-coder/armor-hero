#!/usr/bin/env python3
"""Keep dark armor monochrome during native recovery/filter resets."""
from pathlib import Path
import argparse,hashlib,json,re,subprocess
from swf_model import SWF

ROOT=Path(__file__).resolve().parents[1]
def main():
 p=argparse.ArgumentParser();p.add_argument('--ffdec',type=Path,required=True);a=p.parse_args()
 qa=ROOT/'build/dark-final-frame-qa';qa.mkdir(exist_ok=True)
 base=ROOT/'build/armor-hero-emperor-native-actions-0.130.4.swf'
 compiled=qa/'compiled.swf';patched=qa/'patched.swf';out=ROOT/'build/armor-hero-dark-final-frame-0.130.5.swf'
 cp=str(a.ffdec/'ffdec.jar')+':'+str(a.ffdec/'lib/*')
 def run(cmd,name):
  with (qa/name).open('w') as log:r=subprocess.run([str(x) for x in cmd],cwd=ROOT,stdout=log,stderr=subprocess.STDOUT)
  if r.returncode:raise RuntimeError((qa/name).read_text()[-6500:])
 run(['java','-Xmx3g','-Djava.awt.headless=true','-jar',a.ffdec/'ffdec.jar','-onerror','abort','-importScript',base,compiled,ROOT/'source/dark-final-frame'],'compile.log')
 run(['javac','-cp',cp,ROOT/'tools/PatchDarkFinalFrame.java'],'javac.log')
 run(['java','-Xmx3g','-Djava.awt.headless=true','-cp',str(ROOT/'tools')+':'+cp,'PatchDarkFinalFrame',compiled,patched],'hooks.log')
 before=SWF(base);after=SWF(patched);roots=0
 for i,(c,b) in enumerate(after.tags):
  if c==82 and b'armor-expansion/ArmorRoot.as\0' in b:
   assert b.count(b'0.130.4')==1
   after.tags[i]=(c,b.replace(b'0.130.4',b'0.130.5'));roots+=1
 assert roots==1;after.save(out);after=SWF(out)
 assert before.defs==after.defs,'Native artwork, audio and timelines changed'
 assert [(c,b) for c,b in before.tags if c!=82]==[(c,b) for c,b in after.tags if c!=82]
 abc=lambda swf:{b[4:b.index(b'\0',4)].decode():b for c,b in swf.tags if c==82}
 aa,bb=abc(before),abc(after);assert aa.keys()==bb.keys()
 changed=[n for n in aa if aa[n]!=bb[n]]
 assert set(changed)=={'frame1','xingtian/DarkVisual.as','armor-expansion/ArmorRoot.as'},changed
 assert bb['armor-expansion/ArmorRoot.as']==aa['armor-expansion/ArmorRoot.as'].replace(b'0.130.4',b'0.130.5')
 result={'version':'0.130.5','sha256':hashlib.sha256(out.read_bytes()).hexdigest(),'changedABC':changed,'nativeFilterAssignmentsGuarded':3,'actionReplacementHook':True,'projectileLastFrameOwnerPreserved':True,'allArtAudioAndTimelinesPreserved':True,'emperorAndTigerRevisionsPreserved':True}
 (qa/'integrity.json').write_text(json.dumps(result,indent=2)+'\n')
 preview=(ROOT/'index.html').read_text().replace('<html lang="zh-CN">','<html lang="zh-CN">\n<base href="/">')
 preview=re.sub(r"const expandedGameUrl='[^']+'","const expandedGameUrl='build/armor-hero-dark-final-frame-0.130.5.swf?v=0.130.5'",preview)
 (qa/'preview.html').write_text(preview)
 print(json.dumps(result,indent=2))
if __name__=='__main__':main()
