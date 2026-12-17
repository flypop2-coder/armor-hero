#!/usr/bin/env python3
"""Loopback-only offline launcher; no account, Flash plugin or Internet required."""
import functools
import http.server
import os
import socket
import threading
import webbrowser
import urllib.request
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
class Handler(http.server.SimpleHTTPRequestHandler):
    def do_GET(self):
        requested = self.headers.get('Range')
        path = Path(self.translate_path(self.path)).resolve()
        if requested and path.suffix == '.m4a' and path.is_relative_to(ROOT / 'audio-assets/music/bundled') and path.is_file():
            size = path.stat().st_size
            match = re.fullmatch(r'bytes=(\d*)-(\d*)', requested)
            if not match or not any(match.groups()):
                self.send_error(416); return
            a, b = match.groups()
            start = int(a) if a else max(0, size - int(b))
            end = min(int(b), size - 1) if a and b else size - 1
            if start > end or start >= size:
                self.send_response(416); self.send_header('Content-Range', f'bytes */{size}'); self.end_headers(); return
            self.send_response(206)
            self.send_header('Content-Type', 'audio/mp4')
            self.send_header('Accept-Ranges', 'bytes')
            self.send_header('Content-Range', f'bytes {start}-{end}/{size}')
            self.send_header('Content-Length', str(end-start+1))
            self.end_headers()
            with path.open('rb') as stream:
                stream.seek(start); remaining = end-start+1
                try:
                    while remaining:
                        chunk=stream.read(min(65536,remaining))
                        if not chunk: break
                        self.wfile.write(chunk); remaining-=len(chunk)
                except (BrokenPipeError, ConnectionResetError): pass
            return
        super().do_GET()
    extensions_map = {**http.server.SimpleHTTPRequestHandler.extensions_map, '.wasm':'application/wasm', '.swf':'application/x-shockwave-flash'}
    def log_message(self, fmt, *args):
        if len(args)>1 and str(args[1]) not in ('200','304'):
            super().log_message(fmt, *args)

if __name__ == '__main__':
    handler = functools.partial(Handler, directory=str(ROOT))
    # A stable origin keeps the browser's imported music library between launches.
    try:
        server = http.server.ThreadingHTTPServer(('127.0.0.1', 61144), handler)
    except OSError:
        url = 'http://127.0.0.1:61144/'
        try:
            expected = (ROOT / 'index.html').read_bytes()
            with urllib.request.urlopen(url, timeout=2) as response:
                existing = response.read(len(expected) + 1)
            if existing != expected:
                raise RuntimeError('端口已被其他程序使用')
        except Exception:
            raise SystemExit('游戏端口 61144 已被其他程序占用，请关闭占用该端口的程序后重试。')
        print('游戏服务已在运行，正在打开 0.135.0：\n' + url, flush=True)
        webbrowser.open(url)
        raise SystemExit(0)
    url = f'http://127.0.0.1:{server.server_port}/'
    print('铠甲勇士激斗传 · 帝皇巨大化技能 0.135.0\n' + url + '\n关闭此窗口可停止游戏服务。', flush=True)
    threading.Timer(.4, lambda: webbrowser.open(url)).start()
    try: server.serve_forever()
    except KeyboardInterrupt: pass
    finally: server.server_close()
