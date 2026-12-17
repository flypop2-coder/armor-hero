"""Build the optimized web SWFs; original master assets remain untouched."""
from pathlib import Path
import subprocess,sys
ROOT=Path(__file__).resolve().parents[1]
python=ROOT/'.venv/bin/python'
subprocess.run([str(python) if python.exists() else sys.executable,str(ROOT/'tools/compact_web_game.py')],check=True)
