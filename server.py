#!/usr/bin/env python3
"""このフォルダの中身を http://127.0.0.1:<port>/ で配るだけの小さなサーバー（perl が無い場合の予備）"""
import http.server, os, sys

class Handler(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Cache-Control", "no-cache")
        super().end_headers()
    def log_message(self, *args):
        pass

port = int(sys.argv[1]) if len(sys.argv) > 1 else 8765
os.chdir(os.path.dirname(os.path.abspath(__file__)))
print(f"http://127.0.0.1:{port}/ で待機中（終了するにはこのウィンドウを閉じる）")
http.server.ThreadingHTTPServer(("127.0.0.1", port), Handler).serve_forever()
