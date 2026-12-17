"""Scale Emperor combat visuals with the live giant form; preserve embedded media."""
from pathlib import Path
import argparse, hashlib, json, re, subprocess
from swf_model import SWF

ROOT = Path(__file__).resolve().parents[1]
BASE = ROOT / 'build/armor-hero-visible-saints-0.134.2.swf'
OUT = ROOT / 'build/armor-hero-giant-skills-0.135.0.swf'
QA = ROOT / 'build/giant-skills-qa'

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--ffdec', type=Path, required=True)
    args = parser.parse_args()
    QA.mkdir(exist_ok=True)
    with (QA / 'compile.log').open('w') as log:
        result = subprocess.run([
            'java', '-Xmx3g', '-Djava.awt.headless=true', '-jar', str(args.ffdec / 'ffdec.jar'),
            '-onerror', 'abort', '-importScript', str(BASE), str(OUT),
            str(ROOT / 'source/emperor-giant-skills'),
        ], stdout=log, stderr=subprocess.STDOUT)
    assert result.returncode == 0, (QA / 'compile.log').read_text()[-6000:]
    before, after = SWF(BASE), SWF(OUT)
    assert before.defs == after.defs
    assert [(c, v) for c, v in before.tags if c != 82] == [(c, v) for c, v in after.tags if c != 82]
    def abc(swf):
        return {v[4:v.index(b'\0', 4)].decode(): v for c, v in swf.tags if c == 82}
    a, b = abc(before), abc(after)
    assert a.keys() == b.keys()
    changed = [name for name in a if a[name] != b[name]]
    expected = {'ArmorRoot.as', 'ArmorCinematic.as', 'EmperorFinisher.as', 'EmperorPulse.as', 'ArmorMeleeClip.as'}
    assert {Path(name).name for name in changed} == expected, changed
    report = {
        'version': '0.135.0', 'sha256': hashlib.sha256(OUT.read_bytes()).hexdigest(),
        'sourceSha256': hashlib.sha256(BASE.read_bytes()).hexdigest(), 'changedABC': changed,
        'allImagesSoundAndTimelinesPreserved': True,
    }
    (QA / 'integrity.json').write_text(json.dumps(report, indent=2) + '\n')
    html = (ROOT / 'desktop.html').read_text().replace('<html lang="zh-CN">', '<html lang="zh-CN">\n<base href="/">')
    html = re.sub(r"const expandedGameUrl='[^']+'", f"const expandedGameUrl='build/{OUT.name}?v=0.135.0'", html)
    (QA / 'preview.html').write_text(html)
    print(json.dumps(report))

if __name__ == '__main__':
    main()
