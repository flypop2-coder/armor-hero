#!/usr/bin/env python3
from pathlib import Path
import argparse,hashlib,json,subprocess
from swf_model import SWF
ROOT=Path(__file__).resolve().parents[1]
def main():
 p=argparse.ArgumentParser();p.add_argument('--ffdec',type=Path,required=True);a=p.parse_args()
 qa=ROOT/'build/campaign-qa';qa.mkdir(exist_ok=True);src=ROOT/'source/campaign';base=ROOT/'build/armor-hero-xingtian-0.127.0.swf';out=ROOT/'build/armor-hero-campaign-0.128.0.swf'
 cp=str(a.ffdec/'ffdec.jar')+':'+str(a.ffdec/'lib/*')
 def run(cmd,log):
  with (qa/log).open('w') as f:r=subprocess.run([str(x) for x in cmd],cwd=ROOT,stdout=f,stderr=subprocess.STDOUT)
  if r.returncode:raise RuntimeError((qa/log).read_text()[-5000:])
 run(['javac','-cp',cp,ROOT/'tools/PatchCampaign.java',ROOT/'tools/CompileXingtian.java'],'javac.log')
 classes=qa/'classes.swf'
 run(['java','-Xmx3g','-Djava.awt.headless=true','-cp',str(ROOT/'tools')+':'+cp,'CompileXingtian',base,classes,a.ffdec/'flashlib/playerglobal32_0.swc']+[src/n for n in ['DarkArmor.as','DarkYL.as','DarkFY.as','DarkCampaign.as']],'classes.log')
 imports=qa/'root-source';imports.mkdir(exist_ok=True);(imports/'ArmorRoot.as').write_text((src/'ArmorRoot.as').read_text())
 compiled=qa/'root.swf'
 run(['java','-Xmx3g','-Djava.awt.headless=true','-jar',a.ffdec/'ffdec.jar','-onerror','abort','-importScript',classes,compiled,imports],'root.log')
 run(['java','-Xmx3g','-Djava.awt.headless=true','-cp',str(ROOT/'tools')+':'+cp,'PatchCampaign',compiled,out],'guards.log')
 before,after=SWF(base),SWF(out);assert before.defs==after.defs
 abc=lambda swf:{b[4:b.index(b'\0',4)].decode():b for c,b in swf.tags if c==82}
 aa,bb=abc(before),abc(after);changed=[n for n in aa if aa[n]!=bb[n]]
 assert len(changed)==2 and any(n.endswith('/ArmorRoot.as') for n in changed),changed
 result={'version':'0.128.0','sha256':hashlib.sha256(out.read_bytes()).hexdigest(),'changedABC':changed,'addedABC':[n for n in bb if n not in aa],'originalArtSoundsAndTimelinesPreserved':True}
 (qa/'integrity.json').write_text(json.dumps(result,indent=2)+'\n');print(json.dumps(result,indent=2))
if __name__=='__main__':main()
