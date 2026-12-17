"""Compile render/lifecycle fixes without changing game media or combat data."""
import os
from pathlib import Path
import hashlib,json,subprocess
from swf_model import SWF
ROOT=Path(__file__).resolve().parents[1]
QA=ROOT/'build/performance-qa';QA.mkdir(exist_ok=True)
BASE=ROOT/'build/armor-hero-giant-skills-0.135.0.swf'
OUT=ROOT/'build/armor-hero-performance-0.135.3.swf'
FFDEC=Path(os.environ.get('FFDEC_JAR', ROOT/'tools/ffdec/ffdec.jar'))
with (QA/'compile.log').open('w') as log:
 result=subprocess.run(['java','-Xmx3g','-Djava.awt.headless=true','-jar',str(FFDEC),'-onerror','abort','-importScript',str(BASE),str(OUT),str(ROOT/'source/performance')],stdout=log,stderr=subprocess.STDOUT)
assert result.returncode==0,(QA/'compile.log').read_text()[-6000:]
a,b=SWF(BASE),SWF(OUT)
assert a.defs==b.defs
assert [(c,v) for c,v in a.tags if c!=82]==[(c,v) for c,v in b.tags if c!=82]
abc=lambda swf:{v[4:v.index(b'\0',4)].decode():v for c,v in swf.tags if c==82}
aa,bb=abc(a),abc(b);assert aa.keys()==bb.keys()
changed=[n for n in aa if aa[n]!=bb[n]]
assert {Path(n).name for n in changed}=={'ArmorBackdrop.as','ArmorRoot.as','DarkVisual.as','DarkCampaign.as','ArmorAnimationAudit.as'},changed
report={'version':'0.135.3','sha256':hashlib.sha256(OUT.read_bytes()).hexdigest(),'changedABC':changed,'allArtAudioTimelinesAndCombatDataPreserved':True}
(QA/'integrity.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report))
