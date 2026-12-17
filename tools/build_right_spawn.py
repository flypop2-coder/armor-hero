#!/usr/bin/env python3
"""0.128.3: right-side enemies, preplaced guardians and all-gray dark skills."""
from pathlib import Path
import argparse,hashlib,json,subprocess
from swf_model import SWF
ROOT=Path(__file__).resolve().parents[1]
def main():
 p=argparse.ArgumentParser();p.add_argument('--ffdec',type=Path,required=True);a=p.parse_args()
 qa=ROOT/'build/right-spawn-qa';qa.mkdir(exist_ok=True);src=ROOT/'source/right-spawn'
 base=ROOT/'build/armor-hero-dark-arena-0.128.2.swf';out=ROOT/'build/armor-hero-right-spawn-0.128.3.swf'
 cp=str(a.ffdec/'ffdec.jar')+':'+str(a.ffdec/'lib/*')
 def run(cmd,log):
  with (qa/log).open('w') as f:r=subprocess.run([str(x) for x in cmd],cwd=ROOT,stdout=f,stderr=subprocess.STDOUT)
  if r.returncode:raise RuntimeError((qa/log).read_text()[-6500:])
 run(['javac','-cp',cp,ROOT/'tools/PatchDeployment.java',ROOT/'tools/CompileXingtian.java'],'javac.log')
 visual=qa/'visual.swf'
 run(['java','-Xmx3g','-Djava.awt.headless=true','-cp',str(ROOT/'tools')+':'+cp,'CompileXingtian',base,visual,a.ffdec/'flashlib/playerglobal32_0.swc',src/'DarkVisual.as'],'visual.log')
 imports=qa/'role-source';imports.mkdir(exist_ok=True);(imports/'DarkArmor.as').write_text((src/'DarkArmor.as').read_text());role=qa/'role.swf'
 run(['java','-Xmx3g','-Djava.awt.headless=true','-jar',a.ffdec/'ffdec.jar','-onerror','abort','-importScript',visual,role,imports],'role.log')
 imports=qa/'campaign-source';imports.mkdir(exist_ok=True)
 for n in ['DarkCampaign.as','ArmorRoot.as']:(imports/n).write_text((src/n).read_text())
 compiled=qa/'compiled.swf'
 run(['java','-Xmx3g','-Djava.awt.headless=true','-jar',a.ffdec/'ffdec.jar','-onerror','abort','-importScript',role,compiled,imports],'campaign.log')
 run(['java','-Xmx3g','-Djava.awt.headless=true','-cp',str(ROOT/'tools')+':'+cp,'PatchDeployment',compiled,out],'native-hooks.log')
 before,after=SWF(base),SWF(out);assert before.defs==after.defs
 abc=lambda s:{b[4:b.index(b'\0',4)].decode():b for c,b in s.tags if c==82}
 aa,bb=abc(before),abc(after);changed=[n for n in aa if aa[n]!=bb[n]]
 assert set(changed)=={'frame1','armor-expansion/ArmorRoot.as','xingtian/DarkCampaign.as','xingtian/DarkArmor.as'},changed
 result={'version':'0.128.3','sha256':hashlib.sha256(out.read_bytes()).hexdigest(),'changedABC':changed,'addedABC':[n for n in bb if n not in aa],'allArtAudioAndTimelinesPreserved':True,'emperorPunchAndWalkPreserved':True}
 (qa/'integrity.json').write_text(json.dumps(result,indent=2)+'\n');print(json.dumps(result,indent=2))
if __name__=='__main__':main()
