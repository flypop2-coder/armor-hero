#!/usr/bin/env python3
"""Build QA-only probes; these callbacks are absent from the released SWF."""
from pathlib import Path
import argparse,subprocess

ROOT=Path(__file__).resolve().parents[1]
def main():
 p=argparse.ArgumentParser();p.add_argument('--ffdec',type=Path,required=True);args=p.parse_args()
 qa=ROOT/'build/dark-final-frame-qa';probe=(ROOT/'tests/dark-terminal-probes.as.inc').read_text()
 current=(ROOT/'source/dark-final-frame/DarkVisual.as').read_text()
 gray_helpers=current[current.index('  private static function grayFilter'):current.index('  /** Native flashing')]
 for revision,source,swf in [('before','source/right-spawn/DarkVisual.as','build/armor-hero-emperor-native-actions-0.130.4.swf'),('after','source/dark-final-frame/DarkVisual.as','build/armor-hero-dark-final-frame-0.130.5.swf')]:
  text=(ROOT/source).read_text().replace('package {','package {\n import flash.utils.getDefinitionByName;\n import _core.effLoader.EffLoader;\n import _core.mcObj.MCObj;\n import flash.external.ExternalInterface;')
  if revision=='before':text=text.replace('package {','package {\n import flash.filters.ColorMatrixFilter;').replace('  public static function configure():void {',gray_helpers+'  public static function configure():void {')
  text=text.replace('  public static function configure():void {',probe+'  public static function configure():void {\n   ExternalInterface.addCallback("armorDarkTerminalProbe",testTerminal);\n   ExternalInterface.addCallback("armorDarkTailProbe",testProjectileTail);')
  folder=qa/('probe-'+revision+'-source');folder.mkdir(exist_ok=True);(folder/'DarkVisual.as').write_text(text)
  output=qa/('probe-'+revision+'.swf')
  with (qa/('probe-'+revision+'-compile.log')).open('w') as log:
   r=subprocess.run(['java','-Xmx3g','-Djava.awt.headless=true','-jar',str(args.ffdec/'ffdec.jar'),'-onerror','abort','-importScript',str(ROOT/swf),str(output),str(folder)],stdout=log,stderr=subprocess.STDOUT)
  if r.returncode:raise RuntimeError('Probe compile failed: '+revision)
  html=(ROOT/'index.html').read_text().replace('<html lang="zh-CN">','<html lang="zh-CN">\n<base href="/">')
  import re
  html=re.sub(r"const expandedGameUrl='[^']+'",f"const expandedGameUrl='build/dark-final-frame-qa/probe-{revision}.swf?v={revision}'",html)
  (qa/('probe-'+revision+'.html')).write_text(html)
  print('Prepared '+revision+' terminal-frame probes')
if __name__=='__main__':main()
