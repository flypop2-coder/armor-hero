"""Patch only Emperor sound definitions/routing onto the current campaign build."""
from pathlib import Path
import argparse,hashlib,json,re,struct,subprocess,wave
from swf_model import SWF
ROOT=Path(__file__).resolve().parents[1];VERSION='0.134.0'
BASE=ROOT/'build/armor-hero-auto-campaign-0.133.0.swf';OUT=ROOT/'build/armor-hero-emperor-audio-0.134.0.swf';QA=ROOT/'build/emperor-audio-v5-qa'
def main():
 p=argparse.ArgumentParser();p.add_argument('--ffdec',type=Path,required=True);args=p.parse_args()
 before=SWF(BASE);m=json.loads((ROOT/'audio-assets/emperor-v5/manifest.json').read_text());replacements={}
 for clip in m['clips']:
  assert clip['key'].startswith('EM_audio_');sid=before.symbols[clip['key']]
  with wave.open(str(ROOT/clip['file']),'rb') as f:
   assert (f.getframerate(),f.getnchannels(),f.getsampwidth())==(44100,1,2)
   replacements[sid]=struct.pack('<HBI',sid,0x3e,f.getnframes())+f.readframes(f.getnframes())
 patched=[];roots=0
 for code,body in before.tags:
  if code==14:body=replacements.get(struct.unpack_from('<H',body)[0],body)
  if code==82 and body[4:body.index(b'\0',4)].decode().endswith('/ArmorRoot.as'):
   assert body.count(b'0.133.0')==1;body=body.replace(b'0.133.0',VERSION.encode());roots+=1
  patched.append((code,body))
 assert roots==1;before.tags=patched;assets=QA/'assets.swf';before.save(assets)
 with (QA/'compile.log').open('w') as log:
  r=subprocess.run(['java','-Xmx3g','-Djava.awt.headless=true','-jar',str(args.ffdec/'ffdec.jar'),'-onerror','abort','-importScript',str(assets),str(OUT),str(ROOT/'source/emperor-audio-v5')],stdout=log,stderr=subprocess.STDOUT)
 assert r.returncode==0,(QA/'compile.log').read_text()[-5000:]
 a,b=SWF(BASE),SWF(OUT)
 assert set(a.defs)==set(b.defs) and a.symbols==b.symbols
 changed=[sid for sid in a.defs if a.defs[sid]!=b.defs[sid]];assert set(changed)==set(replacements)
 abc=lambda s:{v[4:v.index(b'\0',4)].decode():v for c,v in s.tags if c==82}
 aa,bb=abc(a),abc(b);changed_abc=[n for n in aa if aa[n]!=bb[n]]
 assert aa.keys()==bb.keys() and {n.rsplit('/',1)[-1] for n in changed_abc}=={'ArmorRoot.as','ArmorAudio.as'}
 assert [(c,v) for c,v in a.tags if c not in [14,82]]==[(c,v) for c,v in b.tags if c not in [14,82]]
 report={'version':VERSION,'sha256':hashlib.sha256(OUT.read_bytes()).hexdigest(),'sourceSha256':hashlib.sha256(BASE.read_bytes()).hexdigest(),'emperorSoundsReplaced':len(changed),'changedABC':changed_abc,'otherNineArmorsAudioUnchanged':True,'musicUnchanged':True,'allSpritesImagesAndTimelinesUnchanged':True,'allSkillDamageAndInputCodeUnchanged':True,'autoCampaignAnd24StagesPreserved':True,'oldUnrelatedDialogueDefinitionsReplaced':True,'emperorOtherDialogueUnchanged':True}
 (QA/'integrity.json').write_text(json.dumps(report,indent=2)+'\n')
 html=(ROOT/'index.html').read_text().replace('<html lang="zh-CN">','<html lang="zh-CN">\n<base href="/">')
 html=re.sub(r"const expandedGameUrl='[^']+'",f"const expandedGameUrl='build/{OUT.name}?v={VERSION}'",html)
 (QA/'preview.html').write_text(html);print(json.dumps(report))
if __name__=='__main__':main()
