"""Restore both names of the original promotional video without replacing local edits."""
import hashlib
import os
from pathlib import Path
import shutil
import tempfile

ROOT = Path(__file__).resolve().parents[1] / '推广视频素材剪辑'
SHA256 = '7e043f7341fe804719e8e014e706c6fa5a82658ecb22b02813c0e230b2409b41'
NAMES = ['铠甲勇士激斗传-完整解说版.mp4', '铠甲勇士激斗传-男声解说版.mp4']


def verify(path):
    digest = hashlib.sha256()
    with path.open('rb') as source:
        for data in iter(lambda: source.read(1024 * 1024), b''):
            digest.update(data)
    if digest.hexdigest() != SHA256:
        raise SystemExit(f'校验失败，未覆盖现有文件：{path}')


def main():
    targets = [ROOT / name for name in NAMES]
    for path in targets:
        if path.exists():
            verify(path)
    with tempfile.TemporaryDirectory(dir=ROOT) as folder:
        video = Path(folder) / 'restored.mp4'
        with video.open('wb') as out:
            for index in range(1, 9):
                with (ROOT / f'解说版.mp4.part{index:02}').open('rb') as part:
                    shutil.copyfileobj(part, out)
        verify(video)
        for path in targets:
            if not path.exists():
                try:
                    os.link(video, path)
                except FileExistsError:
                    raise
                except OSError:
                    with video.open('rb') as source, path.open('xb') as out:
                        shutil.copyfileobj(source, out)
                verify(path)
            print('SHA-256 OK', path.name)


if __name__ == '__main__':
    main()
