"""Fetch publicly available video audio after the user's authorization confirmation."""
import concurrent.futures,json,subprocess,hashlib
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; QA=ROOT/'build/music-qa'; OUT=ROOT/'audio-assets/music/bundled'; OUT.mkdir(exist_ok=True)

def fetch(url,path,referer=None):
 args=['curl','-fsSL','--retry','1','--connect-timeout','10','--max-time','90','-A','Mozilla/5.0']
 if referer:args+=['-e',referer]
 subprocess.run(args+[url,'-o',str(path)],check=True,stdout=subprocess.DEVNULL,stderr=subprocess.PIPE)

def download(job):
 bv,page,identifier=job; source=f'https://www.bilibili.com/video/{bv}/?p={page["page"]}'; info=QA/f'{identifier}-play.json'; target=OUT/f'{identifier}.m4a'
 if not target.exists():
  fetch(f'https://api.bilibili.com/x/player/playurl?bvid={bv}&cid={page["cid"]}&qn=64&fnval=16&fourk=0',info)
  data=json.loads(info.read_text());assert data['code']==0,data
  streams=sorted(data['data']['dash']['audio'],key=lambda s:s['bandwidth'],reverse=True)
  raw=QA/f'{identifier}.m4s';success=False
  for stream in streams:
   urls=[stream['baseUrl']]+stream.get('backupUrl',[])
   urls.sort(key=lambda u:':8082' in u)
   for url in urls:
    try:fetch(url,raw,source);success=True;break
    except Exception:pass
   if success:break
  if not success:raise RuntimeError('All audio URLs failed: '+identifier)
  subprocess.run(['ffmpeg','-v','error','-y','-i',str(raw),'-vn','-c:a','copy',str(target)],check=True)
  raw.unlink()
 probe=json.loads(subprocess.check_output(['ffprobe','-v','error','-show_entries','format=duration:stream=codec_name','-of','json',str(target)]))
 duration=float(probe['format']['duration']);assert abs(duration-page['duration'])<5,(duration,page['duration'])
 record={'id':identifier,'title':page['part'],'source':source,'cid':page['cid'],'duration':duration,'bytes':target.stat().st_size,'sha256':hashlib.sha256(target.read_bytes()).hexdigest(),'file':str(target.relative_to(ROOT)),'format':'AAC audio, copied from video without re-encoding'}
 print(identifier,round(duration,1),flush=True);return record
if __name__=='__main__':
 data=json.loads((QA/'bilibili-info.json').read_text())['data'];em=json.loads((QA/'emperor-info.json').read_text())['data']
 jobs=[('BV1QK4y1Y7am',p,'xt-video-'+str(p['page']).zfill(2)) for p in data['pages']]+[('BV14J411e7es',em['pages'][0],'em-victory')]
 with concurrent.futures.ThreadPoolExecutor(max_workers=3) as pool:records=list(pool.map(download,jobs))
 (OUT/'sources.json').write_text(json.dumps({'authorization':'User confirmed authorization in this conversation on 2026-11-15.','scope':'26 videos from a community XT collection, plus Emperor battle theme. Includes excerpts and remastered variants; not verified official complete OST.','tracks':records},ensure_ascii=False,indent=2)+'\n')
 print('Downloaded',len(records),'tracks')
