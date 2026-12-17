"""Run the same CommonJS mini-game modules with a browser implementation of tt."""
from pathlib import Path
import json
M=Path(__file__).resolve().parents[1]
modules={}
for p in (M/'douyin').rglob('*.js'):
    name=p.relative_to(M/'douyin').as_posix()[:-3]
    modules[name]=p.read_text()
out='(function(){\nconst modules={\n'+',\n'.join(json.dumps(k)+':function(module,exports,require){\n'+v+'\n}' for k,v in modules.items())+'\n};\n'
out+='const cache={};function load(name){if(cache[name])return cache[name].exports;const module={exports:{}};cache[name]=module;modules[name](module,module.exports,p=>{const parts=(name.split("/").slice(0,-1).join("/")+"/"+p).split("/");const path=[];for(const part of parts){if(part===".."){path.pop();}else if(part&&part!==".")path.push(part);}return load(path.join("/").replace(/\\.js$/, ""));});return module.exports;}window.startArmorMobile=load("game").start;})();\n'
(M/'web/mobile.bundle.js').write_text(out)
print('Browser bundle written')
