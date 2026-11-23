"""tests/menus/jellyfin_standin.py — the few calls of Jellyfin's API kawa-jellyfin makes, stood in for (their
shapes from the server's own /api-docs/openapi.json, Jellyfin 12.4, read 2026-11-23), on a free port of
127.0.0.1; every request logged a line, "METHOD PATH?QUERY [the token]".

    python3 -I jellyfin_standin.py DIR      DIR/port: the port, once it listens · DIR/log: the requests
                                            DIR/password (there): the user has one, a sign-in with none fails
                                            DIR/code: the one code waiting (default 123456)
"""
import http.server
import json
import os
import re
import sys

DIR = sys.argv[1]


class H(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def reply(self, code, body=None):
        data = b"" if body is None else json.dumps(body).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def handle_one(self, method):
        n = int(self.headers.get("Content-Length") or 0)
        body = self.rfile.read(n).decode() if n else ""
        tok = re.search(r'Token="([^"]*)"', self.headers.get("Authorization", ""))
        with open(os.path.join(DIR, "log"), "a") as f:
            f.write(f"{method} {self.path}{' ' + tok.group(1) if tok else ''}\n")
        path, _, query = self.path.partition("?")
        if method == "GET" and path == "/System/Info/Public":
            return self.reply(200, {"ServerName": "fedokawaii", "Version": "12.4.0", "StartupWizardCompleted": True})
        if method == "POST" and path == "/Users/AuthenticateByName":
            if os.path.exists(os.path.join(DIR, "password")) or json.loads(body or "{}").get("Pw") != "":
                return self.reply(401)
            return self.reply(200, {"AccessToken": "tok-1", "User": {"Name": "dia", "Id": "u1"}})
        if method == "POST" and path == "/QuickConnect/Authorize":
            if not tok or tok.group(1) != "tok-1":
                return self.reply(401)
            try:
                want = open(os.path.join(DIR, "code")).read().strip()
            except OSError:
                want = "123456"
            if query == f"code={want}":
                return self.reply(200, True)
            return self.reply(404)
        if method == "POST" and path == "/Sessions/Logout":
            return self.reply(204)
        return self.reply(404)

    def do_GET(self):
        self.handle_one("GET")

    def do_POST(self):
        self.handle_one("POST")


s = http.server.HTTPServer(("127.0.0.1", 0), H)
with open(os.path.join(DIR, "port.tmp"), "w") as f:
    f.write(str(s.server_address[1]))
os.rename(os.path.join(DIR, "port.tmp"), os.path.join(DIR, "port"))
s.serve_forever()
