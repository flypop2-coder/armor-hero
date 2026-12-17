"""Package only the public runtime; exclude source, QA data and server credentials."""
from pathlib import Path
import shutil,json,hashlib,gzip
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'build/web-publish'
files=[ROOT/'game-cache-sw.js',ROOT/'index.html',ROOT/'desktop.html',ROOT/'build/armor-hero-web-0.135.10.swf']
files += [ROOT/'runtime'/name for name in (
 'asset-cache.js','audio-mixer.js','audio-session.js','game-shell.js',
 'music-library.css','music-library.js','taptap-ads.css','taptap-ads.js',
)]
files += [p for p in (ROOT/'runtime/ruffle').iterdir() if p.suffix in ('.js','.wasm') or p.name.startswith('LICENSE')]
files += [p for p in (ROOT/'手机版/web').rglob('*') if p.is_file() and (p.suffix!='.swf' or p.name=='armor-mobile-web-0.1.11.swf')]
files += [ROOT/'audio-assets/music/catalog.json']
catalog=json.loads((ROOT/'audio-assets/music/catalog.json').read_text())
files += [ROOT/t['file'] for t in catalog['tracks'] if t.get('file')]
if OUT.exists():shutil.rmtree(OUT)
records=[]
for p in sorted(set(files)):
 relative=p.relative_to(ROOT);dest=OUT/relative;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,dest)
 records.append({'file':relative.as_posix(),'bytes':p.stat().st_size,'sha256':hashlib.sha256(p.read_bytes()).hexdigest()})
 if p.suffix in ('.wasm','.js','.css','.json','.html','.swf'):
  compressed=gzip.compress(p.read_bytes(),compresslevel=9,mtime=0)
  if len(compressed)<p.stat().st_size:
   dest.with_name(dest.name+'.gz').write_bytes(compressed)
   records.append({'file':relative.as_posix()+'.gz','bytes':len(compressed),'sha256':hashlib.sha256(compressed).hexdigest()})
(OUT/'release-manifest.json').write_text(json.dumps({'desktopVersion':'0.135.10','mobileVersion':'mobile-0.1.11','entry':'index.html','files':records},ensure_ascii=False,indent=2)+'\n')
(ROOT/'build/web-release-qa').mkdir(parents=True, exist_ok=True)
(ROOT/'build/web-release-qa/SHA256SUMS').write_text(''.join(f"{r['sha256']}  {r['file']}\n" for r in records))
print(f'{len(records)} files, {sum(r["bytes"] for r in records)/1024/1024:.1f} MiB in {OUT}')
