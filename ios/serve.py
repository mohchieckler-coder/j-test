import os
from urllib.parse import unquote
from http.server import ThreadingHTTPServer, SimpleHTTPRequestHandler

class Handler(SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass
    def do_GET(self):
        if self.path.startswith("/event/"):
            print(unquote(self.path[7:])[:200].replace("\n"," "))
            self.send_response(204)
            self.end_headers()
        else:
            super().do_GET()

os.chdir("static")
ThreadingHTTPServer(("127.0.0.1", 8765), Handler).serve_forever()
