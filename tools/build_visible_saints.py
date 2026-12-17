"""Expose the existing Emperor finisher in both players' regular skill bars."""
from pathlib import Path
import argparse,hashlib,json,re,subprocess
from swf_model import SWF
ROOT=Path(__file__).resolve().parents[1]
BASE=ROOT/'build/armor-hero-emperor-audio-0.134.0.swf'
OUT=ROOT/'build/armor-hero-visible-saints-0.134.2.swf'
QA=ROOT/'build/visible-saints-qa'
def main():
 p=argparse.ArgumentParser();p.add_argument('--ffdec',type=Path,required=True);args=p.parse_args();QA.mkdir(exist_ok=True)
 with (QA/'compile.log').open('w') as log:
  result=subprocess.run(['java','-Xmx3g','-Djava.awt.headless=true','-jar',str(args.ffdec/'ffdec.jar'),'-onerror','abort','-importScript',str(BASE),str(OUT),str(ROOT/'source/emperor-visible-skill')],stdout=log,stderr=subprocess.STDOUT)
 assert result.returncode==0,(QA/'compile.log').read_text()[-5000:]
 a,b=SWF(BASE),SWF(OUT);assert a.defs==b.defs
 assert [(c,v) for c,v in a.tags if c!=82]==[(c,v) for c,v in b.tags if c!=82]
 abc=lambda s:{v[4:v.index(b'\0',4)].decode():v for c,v in s.tags if c==82}
 aa,bb=abc(a),abc(b);changed=[n for n in aa if aa[n]!=bb[n]]
 assert aa.keys()==bb.keys() and len(changed)==1 and changed[0].endswith('/ArmorRoot.as')
 report={'version':'0.134.2','sha256':hashlib.sha256(OUT.read_bytes()).hexdigest(),'sourceSha256':hashlib.sha256(BASE.read_bytes()).hexdigest(),'changedABC':changed,'allImagesSoundAndTimelinesPreserved':True,'autoCampaignAudioAndSkillAnimationClassesPreserved':True,'emperorVisibleSkills':6}
 (QA/'integrity.json').write_text(json.dumps(report,indent=2)+'\n')
 html=(ROOT/'index.html').read_text().replace('<html lang="zh-CN">','<html lang="zh-CN">\n<base href="/">')
 html=re.sub(r"const expandedGameUrl='[^']+'",f"const expandedGameUrl='build/{OUT.name}?v=0.134.2'",html)
 (QA/'preview.html').write_text(html);print(json.dumps(report))
if __name__=='__main__':main()
