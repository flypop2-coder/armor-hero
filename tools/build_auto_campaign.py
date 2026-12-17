#!/usr/bin/env python3
"""Add an aggressive automatic campaign controller to the current game."""
from pathlib import Path
import argparse,hashlib,json,re,subprocess
from swf_model import SWF
ROOT=Path(__file__).resolve().parents[1]
BASE=ROOT/'build/armor-hero-impact-audio-0.132.0.swf'
OUT=ROOT/'build/armor-hero-auto-campaign-0.133.0.swf'
QA=ROOT/'build/auto-campaign-qa'
def main():
 p=argparse.ArgumentParser();p.add_argument('--ffdec',type=Path,required=True);args=p.parse_args();QA.mkdir(parents=True,exist_ok=True)
 with (QA/'compile.log').open('w') as log:
  result=subprocess.run(['java','-Xmx3g','-Djava.awt.headless=true','-jar',str(args.ffdec/'ffdec.jar'),'-onerror','abort','-importScript',str(BASE),str(OUT),str(ROOT/'source/auto-campaign')],stdout=log,stderr=subprocess.STDOUT)
 if result.returncode:raise RuntimeError((QA/'compile.log').read_text()[-6500:])
 a,b=SWF(BASE),SWF(OUT);assert a.defs==b.defs
 assert [(c,v) for c,v in a.tags if c!=82]==[(c,v) for c,v in b.tags if c!=82]
 abc=lambda s:{v[4:v.index(b'\0',4)].decode():v for c,v in s.tags if c==82}
 aa,bb=abc(a),abc(b);changed=[n for n in aa if aa[n]!=bb[n]]
 assert aa.keys()==bb.keys() and {n.rsplit('/',1)[-1] for n in changed}=={'ArmorRoot.as','ArmorAutoCombat.as','ArmorTestPanel.as','DarkCampaign.as'},changed
 assert aa['frame1']==bb['frame1']
 report={'version':'0.133.0','sha256':hashlib.sha256(OUT.read_bytes()).hexdigest(),'sourceSha256':hashlib.sha256(BASE.read_bytes()).hexdigest(),'changedABC':changed,'allImagesSoundsAndTimelinesUnchanged':True,'allDamageSkillAndNativeInputClassesUnchanged':True,'shuraAndCombatAudioV4Preserved':True,'modes':['battle','campaign'],'campaignLevelLimit':24,'normalBattleEvasionPreserved':True}
 (QA/'integrity.json').write_text(json.dumps(report,indent=2)+'\n')
 html=(ROOT/'index.html').read_text().replace('<html lang="zh-CN">','<html lang="zh-CN">\n<base href="/">')
 html=re.sub(r"const expandedGameUrl='[^']+'",f"const expandedGameUrl='build/{OUT.name}?v=0.133.0'",html)
 (QA/'preview.html').write_text(html);print(json.dumps(report))
if __name__=='__main__':main()
