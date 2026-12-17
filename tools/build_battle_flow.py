"""Rebuild the two web games from their ad-enabled predecessors, preserving all media."""
import argparse
import os
import runpy
import shutil
import subprocess
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from tempfile import TemporaryDirectory

from swf_model import SWF

ROOT = Path(__file__).resolve().parents[1]
JOBS = [
    ('source/performance/ArmorRoot.as', 'build/armor-hero-web-0.135.3-tap-ads.swf', 'build/armor-hero-web-0.135.7.swf'),
    ('手机版/source/ArmorRoot.as', '手机版/web/assets/armor-mobile-web-0.1.4-tap-ads.swf', '手机版/web/assets/armor-mobile-web-0.1.8.swf'),
]


def check_movie(before, after):
    def scripts(movie):
        return {data[4:data.index(b'\0', 4)].decode(): data for tag, data in movie.tags if tag == 82}

    old, new = scripts(before), scripts(after)
    changed = {Path(name).name for name in old if old[name] != new.get(name)}
    assert old.keys() == new.keys()
    assert changed == {'frame1', 'Role_EM.as', 'ArmorRoot.as', 'ArmorAutoCombat.as', 'DarkCampaign.as'}, changed
    assert [(tag, data) for tag, data in before.tags if tag != 82] == [
        (tag, data) for tag, data in after.tags if tag != 82
    ]


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--ffdec', type=Path, required=True, help='Path to ffdec.jar')
    jar = parser.parse_args().ffdec.resolve()
    mobile = runpy.run_path(str(ROOT / '手机版/tools/build_mobile.py'))
    mobile['prepare_root']()
    mobile['prepare_campaign']()
    with TemporaryDirectory() as directory:
        work = Path(directory)
        cp = os.pathsep.join(map(str, [work, jar, jar.parent / 'lib/*']))
        subprocess.run(['javac', '-cp', cp, '-d', work, ROOT / 'tools/PatchBattleEnd.java'], check=True)

        def build(job):
            source, base, target = [ROOT / name for name in job]
            folder = work / target.stem
            scripts = folder / 'scripts'
            scripts.mkdir(parents=True)
            shutil.copy(source, scripts)
            shutil.copy(source.with_name('DarkCampaign.as'), scripts)
            shutil.copy(ROOT / 'source/auto-campaign/ArmorAutoCombat.as', scripts)
            compiled, patched = folder / 'compiled.swf', folder / 'patched.swf'
            java = ['java', '-Xmx2g', '-Djava.awt.headless=true']
            subprocess.run(java + ['-jar', jar, '-onerror', 'abort', '-importScript', base, compiled, scripts], check=True)
            subprocess.run(java + ['-cp', cp, 'PatchBattleEnd', compiled, patched], check=True)
            check_movie(SWF(base), SWF(patched))
            return patched, target

        with ThreadPoolExecutor(max_workers=2) as executor:
            outputs = list(executor.map(build, JOBS))
        for patched, target in outputs:
            shutil.copyfile(patched, target)
            print(target)


if __name__ == '__main__':
    main()
