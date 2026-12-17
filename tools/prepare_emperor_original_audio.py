"""Archive the authorized movie's five-gates sequence as music/effect/dialog stems."""
import argparse,hashlib,json,subprocess
from fractions import Fraction
from pathlib import Path
import soundfile as sf
import torch
from demucs.htdemucs import HTDemucs
from demucs.states import load_model
from demucs.apply import apply_model

ROOT=Path(__file__).resolve().parents[1];OUT=ROOT/'audio-assets/emperor-v5/sources'
p=argparse.ArgumentParser();p.add_argument('--movie',type=Path,required=True);p.add_argument('--model',type=Path,required=True);args=p.parse_args()
assert hashlib.sha256(args.model.read_bytes()).hexdigest()=='dbb4db154df7e45a5cb72d1659c48937e757f6d6b0eef8ca4199e6e38f8d8f37'
start,end=4975,5028;wav=OUT/'gates-original.wav'
subprocess.run(['ffmpeg','-v','error','-y','-ss',str(start),'-t',str(end-start),'-i',str(args.movie),'-ar','44100','-ac','2',str(wav)],check=True)
torch.set_num_threads(4)
with torch.serialization.safe_globals([HTDemucs,Fraction]):model=load_model(args.model)
model.eval();x,sr=sf.read(wav,dtype='float32',always_2d=True)
with torch.no_grad():separated=apply_model(model,torch.from_numpy(x.T)[None],device='mps',shifts=1,split=True,overlap=.5,progress=True)[0].cpu().numpy()
for name,stem in zip(['music','effect','dialog'],separated):sf.write(OUT/('film-gates-'+name+'.wav'),stem.T,sr,subtype='PCM_24')
provenance=OUT/'provenance.json';rows=json.loads(provenance.read_text());rows=[r for r in rows if r['name']!='film-gates']
rows.append({'name':'film-gates','url':'https://www.youtube.com/watch?v=VWyBxp7Hq_E','start':start,'end':end,'stemMethod':'MVSEP CDX23 music/effect/dialog separation from original soundtrack','modelSha256':hashlib.sha256(args.model.read_bytes()).hexdigest(),'originalSha256':hashlib.sha256(args.movie.read_bytes()).hexdigest()})
provenance.write_text(json.dumps(rows,ensure_ascii=False,indent=2)+'\n');print('Five-gates original stems ready')
