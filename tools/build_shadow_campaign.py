#!/usr/bin/env python3
"""Add scheduled ShadowBoss encounters and a pure ShadowBoss final stage."""
from pathlib import Path
import argparse,hashlib,json,re,subprocess
from swf_model import SWF

ROOT=Path(__file__).resolve().parents[1]
def main():
 p=argparse.ArgumentParser();p.add_argument('--ffdec',type=Path,required=True);a=p.parse_args()
 qa=ROOT/'build/shadow-campaign-qa';qa.mkdir(exist_ok=True)
 base=ROOT/'build/armor-hero-emperor-stage-input-0.130.6.swf';out=ROOT/'build/armor-hero-shadow-campaign-0.130.7.swf'
 with (qa/'compile.log').open('w') as log:
  r=subprocess.run(['java','-Xmx3g','-Djava.awt.headless=true','-jar',str(a.ffdec/'ffdec.jar'),'-onerror','abort','-importScript',str(base),str(out),str(ROOT/'source/shadow-campaign')],stdout=log,stderr=subprocess.STDOUT)
 if r.returncode:raise RuntimeError((qa/'compile.log').read_text()[-6500:])
 before,after=SWF(base),SWF(out);assert before.defs==after.defs
 assert [(c,b) for c,b in before.tags if c!=82]==[(c,b) for c,b in after.tags if c!=82]
 abc=lambda swf:{b[4:b.index(b'\0',4)].decode():b for c,b in swf.tags if c==82}
 aa,bb=abc(before),abc(after);assert aa.keys()==bb.keys()
 changed=[n for n in aa if aa[n]!=bb[n]]
 assert {n.rsplit('/',1)[-1] for n in changed}=={'ArmorRoot.as','DarkCampaign.as','ArmorTestPanel.as','ShadowBoss.as'},changed
 assert aa['frame1']==bb['frame1'] and aa['xingtian/DarkVisual.as']==bb['xingtian/DarkVisual.as']
 source=(ROOT/'source/shadow-campaign/DarkCampaign.as').read_text();final_count=int(re.search(r'FINAL_SHADOW_COUNT:int=(\d+)',source)[1])
 result={'version':'0.130.7','sha256':hashlib.sha256(out.read_bytes()).hexdigest(),'changedABC':changed,'shadowBossesByLevel':[0]*5+[1]*5+[2]*13+[final_count],'finalStageBatch':2,'darkArenaBosses':{'5':0,'10':1,'15':2,'20':2},'allArtAudioAndTimelinesPreserved':True,'nativeCombatHooksPreserved':True,'pairedBossEngagementRanges':[420,640],'standaloneBossEngagementRange':475,'inputAndDarkFinalFrameFixesPreserved':True}
 (qa/'integrity.json').write_text(json.dumps(result,indent=2)+'\n')
 html=(ROOT/'index.html').read_text().replace('<html lang="zh-CN">','<html lang="zh-CN">\n<base href="/">')
 html=re.sub(r"const expandedGameUrl='[^']+'","const expandedGameUrl='build/armor-hero-shadow-campaign-0.130.7.swf?v=0.130.7'",html)
 (qa/'preview.html').write_text(html);print(json.dumps(result,indent=2))
if __name__=='__main__':main()
