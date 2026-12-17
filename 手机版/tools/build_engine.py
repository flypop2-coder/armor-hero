"""Reproduce the CommonJS, non-SIMD engine from the project's bundled source map."""
from pathlib import Path
import json,re,shutil,subprocess
M=Path(__file__).resolve().parents[1];R=M.parent
source_map=json.loads((R/'runtime/ruffle/core.ruffle.f000070ea72f8ae4fe3a.js.map').read_text())
s=next(content for name,content in zip(source_map['sources'],source_map['sourcesContent']) if name.endswith('ruffle_web-wasm_mvp.js'))
s=re.sub(r'^import .*?;\n','',s,flags=re.M)
s=re.sub(r'^export (class|function) ',r'\1 ',s,flags=re.M)
s=s.replace("new URL('ruffle_web-wasm_mvp_bg.wasm', import.meta.url)","'engine/ruffle.wasm.br'")
s=s.replace("    if (typeof module_or_path === 'string' || (typeof Request === 'function' && module_or_path instanceof Request) || (typeof URL === 'function' && module_or_path instanceof URL)) {\n        module_or_path = fetch(module_or_path);\n    }","    // TTWebAssembly takes a packaged WASM path, not a network Response.\n")
s=s.replace('export { initSync, __wbg_init as default };','return {init:__wbg_init,RuffleInstanceBuilder,RuffleHandle};\n};')
(M/'douyin/engine/core.js').write_text((M/'source/core-prefix.js.inc').read_text()+s)
shutil.copyfile(R/'runtime/ruffle/72a20ef1c0b8ceb37720.wasm',M/'web/engine/ruffle.wasm')
subprocess.run(['node','-e',"const fs=require('fs'),z=require('zlib');fs.writeFileSync(process.argv[2],z.brotliCompressSync(fs.readFileSync(process.argv[1]),{params:{[z.constants.BROTLI_PARAM_QUALITY]:9}}));",str(M/'web/engine/ruffle.wasm'),str(M/'douyin/engine/ruffle.wasm.br')],check=True)
for license in ['LICENSE_MIT','LICENSE_APACHE']:
    for target in ['douyin/engine','web/engine']:shutil.copyfile(R/'runtime/ruffle'/license,M/target/license)
total=sum(p.stat().st_size for p in (M/'douyin').rglob('*') if p.is_file())
assert total<20*1024*1024
print('Douyin code package bytes:',total)
