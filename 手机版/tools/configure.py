"""Configure a Douyin AppID and the HTTPS address of the external game asset."""
from pathlib import Path
from urllib.parse import urlsplit
import argparse,json
ROOT=Path(__file__).resolve().parents[1]
p=argparse.ArgumentParser();p.add_argument('--appid',required=True);p.add_argument('--swf-url',required=True);a=p.parse_args()
u=urlsplit(a.swf_url)
if u.scheme!='https' or not u.netloc:p.error('--swf-url 必须是完整 HTTPS 地址')
if not a.appid.startswith('tt'):p.error('请填写抖音小游戏 tt 开头的 AppID')
project=ROOT/'douyin/project.config.json';data=json.loads(project.read_text());data['appid']=a.appid;project.write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n')
config={'swfUrl':a.swf_url,'swfVersion':'mobile-0.1.3','wasmPath':'engine/ruffle.wasm.br','testMode':False}
(ROOT/'douyin/config.js').write_text('module.exports='+json.dumps(config,ensure_ascii=False,indent=2)+';\n')
print('已配置。请在抖音后台添加资源域名，然后用开发者工具导入 手机版/douyin。')
