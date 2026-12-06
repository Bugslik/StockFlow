"""Opens the ready web build (docs/) at http://localhost:8080.

Usage, from the project folder:
    python scripts/serve.py          (port 8080)
    python scripts/serve.py 9000     (another port)

Why not plain `python -m http.server`: on Windows it can send .js files as
"text/plain", and the browser then refuses to run Flutter's renderer
(the page hangs on "Загрузка…"). Here the file types are set explicitly.
"""
import functools
import http.server
import os
import sys

PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 8080
DOCS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "docs")


class Handler(http.server.SimpleHTTPRequestHandler):
    extensions_map = {
        **http.server.SimpleHTTPRequestHandler.extensions_map,
        ".js": "text/javascript",
        ".mjs": "text/javascript",
        ".wasm": "application/wasm",
        ".json": "application/json",
    }


handler = functools.partial(Handler, directory=DOCS)
print(f"StockFlow: http://localhost:{PORT}   (Ctrl+C - stop)")
http.server.ThreadingHTTPServer(("", PORT), handler).serve_forever()
