#!/usr/bin/env python3
"""Replace only eight armors' nonverbal sounds and install their cue routing."""
from pathlib import Path
import argparse,hashlib,json,re,struct,subprocess,wave
from swf_model import SWF

ROOT=Path(__file__).resolve().parents[1];VERSION='0.132.0'
BASE=ROOT/'build/armor-hero-shura-refinement-0.131.2.swf'
OUT=ROOT/'build/armor-hero-impact-audio-0.132.0.swf'
QA=ROOT/'build/combat-v4-qa';SOURCE=ROOT/'source/combat-audio-v4'
def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def run(args,log):
 with log.open('w') as out:p=subprocess.run([str(x) for x in args],stdout=out,stderr=subprocess.STDOUT)
 if p.returncode:raise RuntimeError(log.read_text()[-6500:])
def main():
 parser=argparse.ArgumentParser();parser.add_argument('--ffdec',type=Path,required=True);args=parser.parse_args()
 m=json.loads((ROOT/'audio-assets/combat-v4/manifest.json').read_text());before=SWF(BASE);replacements={};added=[];new_symbols={};ids=before.symbols.copy();next_id=max(before.defs)+1;sources=[]
 generated=QA/'new-sounds';generated.mkdir(exist_ok=True)
 for clip in m['clips']:
  name=clip['key'];role=name.split('_')[0];assert role in m['profiles'] and '_voice_' not in name and '_effort_' not in name
  with wave.open(str(ROOT/clip['file']),'rb') as f:
   assert (f.getframerate(),f.getnchannels(),f.getsampwidth())==(44100,1,2)
   count=f.getnframes();pcm=f.readframes(count)
  sid=ids.get(name)
  if sid is None:
   sid=next_id;next_id+=1;new_symbols[name]=sid;ids[name]=sid
   p=generated/(name+'.as');p.write_text('package { import flash.media.Sound; public class '+name+' extends Sound { public function '+name+'(){super();} } }\n');sources.append(p)
  body=struct.pack('<HBI',sid,0x3e,count)+pcm
  if sid in before.defs:assert before.defs[sid][0]==14;replacements[sid]=body
  else:added.append((14,body))
 output=[];inserted=False;roots=0
 for c,b in before.tags:
  if c==14 and struct.unpack_from('<H',b)[0] in replacements:b=replacements[struct.unpack_from('<H',b)[0]]
  if c==82 and b[4:b.index(b'\0',4)].decode().endswith('/ArmorRoot.as'):
   assert b.count(b'0.131.2')==1;b=b.replace(b'0.131.2',VERSION.encode());roots+=1
  if c==1 and not inserted:
   output.extend(added)
   if new_symbols:output.append((76,struct.pack('<H',len(new_symbols))+b''.join(struct.pack('<H',sid)+name.encode()+b'\0' for name,sid in new_symbols.items())))
   inserted=True
  output.append((c,b))
 assert roots==1 and inserted
 before.tags=output;assets=QA/'assets.swf';before.save(assets)
 clips={n:True for n,sid in ids.items() if '_audio_' in n and (sid in new_symbols.values() or before.defs[sid][0]==14)}
 (SOURCE/'ArmorAudioData.as').write_text('package { public class ArmorAudioData { public static const count:int='+str(len(clips))+'; public static var clips:Object='+json.dumps(clips)+'; } }\n')
 compiled=QA/'classes.swf';cp=str(ROOT/'tools')+':'+str(args.ffdec/'ffdec.jar')+':'+str(args.ffdec/'lib/*')
 run(['java','-Xmx3g','-Djava.awt.headless=true','-cp',cp,'CompileXingtian',assets,compiled,args.ffdec/'flashlib/playerglobal32_0.swc',*sources],QA/'new-classes.log')
 run(['java','-Xmx3g','-Djava.awt.headless=true','-jar',args.ffdec/'ffdec.jar','-onerror','abort','-importScript',compiled,OUT,SOURCE],QA/'compile.log')
 a,b=SWF(BASE),SWF(OUT);changed=[sid for sid in a.defs if a.defs[sid]!=b.defs[sid]];assert set(changed)==set(replacements)
 assert all(a.defs[sid]==b.defs[sid] for sid,(c,_) in a.defs.items() if c!=14)
 preserved=[n for n,sid in a.symbols.items() if a.defs.get(sid,(0,None))[0]==14 and not (n.split('_')[0] in m['profiles'] and n in {c['key'] for c in m['clips']})]
 assert all(a.defs[a.symbols[n]]==b.defs[b.symbols[n]] for n in preserved)
 abc=lambda s:{v[4:v.index(b'\0',4)].decode():v for c,v in s.tags if c==82}
 aa,bb=abc(a),abc(b);changed_abc=[n for n in aa if aa[n]!=bb[n]]
 assert {n.rsplit('/',1)[-1] for n in changed_abc}=={'ArmorRoot.as','ArmorAudio.as','ArmorAudioData.as','ArmorHitbox.as','XingtianSkill.as'},changed_abc
 assert aa['frame1']==bb['frame1'] and aa['xingtian/DarkVisual.as']==bb['xingtian/DarkVisual.as'] and aa['xingtian/DarkCampaign.as']==bb['xingtian/DarkCampaign.as']
 # The latest Shura choreography, combat clock and all VFX remain intact.
 old=(ROOT/'source/shura-refinement/XingtianSkill.as').read_text();new=(SOURCE/'XingtianSkill.as').read_text()
 assert new.replace('new ArmorHitbox(role,Number(b.damage),Boolean(b.heavy),"",0,ArmorAudio.skillContact(role,slot,String(b.mode),strikes.length))','new ArmorHitbox(role,Number(b.damage),Boolean(b.heavy))')==old
 # Hitbox changes only capture the originating sound style for delayed shots.
 original=(QA/'decompiled/scripts/ArmorHitbox.as').read_text();patched=(SOURCE/'ArmorHitbox.as').read_text()
 patched=patched.replace('      private var audioStyle:String = "";\n','').replace(', soundStyle:String = ""','').replace('         audioStyle = soundStyle.length > 0 ? soundStyle : ArmorAudio.contactStyle(r,audioKind);\n','').replace('ArmorAudio.impact(role,audioKind,audioStyle)','ArmorAudio.impact(role,audioKind)')
 assert patched==original
 report=dict(version=VERSION,sha256=sha(OUT),sourceSha256=sha(BASE),audioClips=len(m['clips']),replacedSounds=len(replacements),newSoundClasses=len(sources),protectedSoundDefinitions=len(preserved),flameDragonAndWindEagleAudioPreserved=True,allSpeechMusicAndOtherNativeSoundsPreserved=True,allSpritesBitmapsShapesFrameScriptsAndGameplayClassesPreserved=True,priorMotionInputDarkVisualAndNineBossFixesPreserved=True,shuraRefinementPreserved=True,changedABC=changed_abc,allNonAudioSkillCodePreserved=True)
 (QA/'integrity.json').write_text(json.dumps(report,indent=2)+'\n')
 html=(ROOT/'index.html').read_text().replace('<html lang="zh-CN">','<html lang="zh-CN">\n<base href="/">')
 html=re.sub(r"const expandedGameUrl='[^']+'",f"const expandedGameUrl='build/{OUT.name}?v={VERSION}'",html)
 (QA/'preview.html').write_text(html);print(json.dumps(report))
if __name__=='__main__':main()
