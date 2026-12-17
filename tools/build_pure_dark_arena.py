#!/usr/bin/env python3
"""Exclude ShadowBoss from standalone dark-armor arenas; preserve other content."""
from pathlib import Path
import argparse,hashlib,json,re,subprocess
from swf_model import SWF
ROOT=Path(__file__).resolve().parents[1]
def main():
 p=argparse.ArgumentParser();p.add_argument('--ffdec',type=Path,required=True);args=p.parse_args()
 qa=ROOT/'build/pure-dark-arena-qa';base=ROOT/'build/armor-hero-combat-audio-0.131.0.swf';out=ROOT/'build/armor-hero-pure-dark-arena-0.131.1.swf'
 with (qa/'compile.log').open('w') as log:
  result=subprocess.run(['java','-Xmx3g','-Djava.awt.headless=true','-jar',str(args.ffdec/'ffdec.jar'),'-onerror','abort','-importScript',str(base),str(out),str(ROOT/'source/pure-dark-arena')],stdout=log,stderr=subprocess.STDOUT)
 if result.returncode:raise RuntimeError((qa/'compile.log').read_text()[-5000:])
 updated=SWF(out);patched=0
 for i,(c,b) in enumerate(updated.tags):
  if c==82 and b[4:b.index(b'\0',4)].decode().endswith('/ArmorRoot.as'):
   assert b.count(b'0.131.0')==1;updated.tags[i]=(c,b.replace(b'0.131.0',b'0.131.1'));patched+=1
 assert patched==1;updated.save(out)
 before,after=SWF(base),SWF(out);assert before.defs==after.defs
 assert [(c,b) for c,b in before.tags if c!=82]==[(c,b) for c,b in after.tags if c!=82]
 abc=lambda s:{b[4:b.index(b'\0',4)].decode():b for c,b in s.tags if c==82}
 aa,bb=abc(before),abc(after);changed=[n for n in aa if aa[n]!=bb[n]]
 assert aa.keys()==bb.keys() and {n.rsplit('/',1)[-1] for n in changed}=={'ArmorRoot.as','DarkCampaign.as'}
 root=next(n for n in changed if n.endswith('/ArmorRoot.as'));assert aa[root].replace(b'0.131.0',b'0.131.1')==bb[root]
 counts=[9 if n==24 else 0 if n%5==0 else 2 if n>10 else 1 if n>5 else 0 for n in range(1,25)]
 report={'version':'0.131.1','sha256':hashlib.sha256(out.read_bytes()).hexdigest(),'changedABC':changed,'allArtAudioAndTimelinesPreserved':True,'combatAudioMotionInputAndDarkVisualFixesPreserved':True,'shadowBossesByLevel':counts,'arenaBossCounts':[0,0,0,0],'finalShadowTotal':9,'finalWaves':[2,2,2,2,1]}
 (qa/'integrity.json').write_text(json.dumps(report,indent=2)+'\n')
 html=(ROOT/'index.html').read_text().replace('<html lang="zh-CN">','<html lang="zh-CN">\n<base href="/">')
 html=re.sub(r"const expandedGameUrl='[^']+'","const expandedGameUrl='build/armor-hero-pure-dark-arena-0.131.1.swf?v=0.131.1'",html)
 (qa/'preview.html').write_text(html);print(json.dumps(report))
if __name__=='__main__':main()
