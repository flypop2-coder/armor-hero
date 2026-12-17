"""LAN preview server for phones on the same Wi-Fi. Does not publish to the Internet."""
from pathlib import Path
from functools import partial
from http.server import ThreadingHTTPServer,SimpleHTTPRequestHandler
import socket,webbrowser
ROOT=Path(__file__).resolve().parents[2]
class Handler(SimpleHTTPRequestHandler):
    extensions_map={**SimpleHTTPRequestHandler.extensions_map,'.wasm':'application/wasm','.swf':'application/x-shockwave-flash'}
port=61145
sock=socket.socket(socket.AF_INET,socket.SOCK_DGRAM)
try:sock.connect(('192.0.2.1',80));ip=sock.getsockname()[0]
except OSError:ip='电脑局域网IP'
finally:sock.close()
url=f'http://127.0.0.1:{port}/'
server=ThreadingHTTPServer(('0.0.0.0',port),partial(Handler,directory=str(ROOT)))
print('电脑预览：'+url+'\n同一 Wi-Fi 手机访问：http://'+ip+f':{port}/\n关闭此窗口停止预览。',flush=True)
webbrowser.open(url)
try:server.serve_forever()
except KeyboardInterrupt:pass
finally:server.server_close()
