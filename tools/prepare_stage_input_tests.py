#!/usr/bin/env python3
"""Compile baseline/fixed QA probes without adding them to the release."""
from pathlib import Path
import argparse,re,subprocess

ROOT=Path(__file__).resolve().parents[1]
def main():
 p=argparse.ArgumentParser();p.add_argument('--ffdec',type=Path,required=True);args=p.parse_args()
 qa=ROOT/'build/emperor-stage-input-qa';probe=(ROOT/'tests/stage-input-probes.as.inc').read_text()
 for revision,source,swf in [('before','source/arena-reinforcements/ArmorRoot.as','build/armor-hero-dark-final-frame-0.130.5.swf'),('after','source/emperor-stage-input/ArmorRoot.as','build/armor-hero-emperor-stage-input-0.130.6.swf')]:
  text=(ROOT/source).read_text().replace('version:"0.129.2"','version:"0.130.5"')
  anchor='     ExternalInterface.addCallback("armorRuntimeAudit",runtimeAudit);'
  assert text.count(anchor)==1;text=text.replace(anchor,anchor+'\n'+probe)
  folder=qa/('probe-'+revision+'-source');folder.mkdir(exist_ok=True);(folder/'ArmorRoot.as').write_text(text)
  with (qa/('probe-'+revision+'-compile.log')).open('w') as log:
   r=subprocess.run(['java','-Xmx3g','-Djava.awt.headless=true','-jar',str(args.ffdec/'ffdec.jar'),'-onerror','abort','-importScript',str(ROOT/swf),str(qa/('probe-'+revision+'.swf')),str(folder)],stdout=log,stderr=subprocess.STDOUT)
  if r.returncode:raise RuntimeError((qa/('probe-'+revision+'-compile.log')).read_text()[-4000:])
  html=(ROOT/'index.html').read_text().replace('<html lang="zh-CN">','<html lang="zh-CN">\n<base href="/">')
  html=re.sub(r"const expandedGameUrl='[^']+'",f"const expandedGameUrl='build/emperor-stage-input-qa/probe-{revision}.swf?v={revision}'",html)
  (qa/('probe-'+revision+'.html')).write_text(html);print('Prepared '+revision+' input probes')
if __name__=='__main__':main()
