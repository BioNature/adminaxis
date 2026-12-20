#!/usr/bin/env python3
"""Fake Huawei B593 legacy CGI for the SMS image test (sms/testdata/check.sh).
Login: user "admin", any password. Numbers ending in 0000 fail (errcode=3)."""
import sys, urllib.parse
from http.server import BaseHTTPRequestHandler, HTTPServer
SID = "abc123"
LOG = sys.argv[2] if len(sys.argv) > 2 else "/tmp/sent.log"
class H(BaseHTTPRequestHandler):
    def _send(self, body, cookie=None):
        b = body.encode()
        self.send_response(200)
        self.send_header("Content-Type", "text/html")
        if cookie: self.send_header("Set-Cookie", cookie)
        self.send_header("Content-Length", str(len(b)))
        self.end_headers(); self.wfile.write(b)
    def do_GET(self):
        if self.path.startswith("/api/sms/sms-count"):
            return self._send("<response><LocalInbox>1</LocalInbox><LocalOutbox>2</LocalOutbox></response>")
        self._send("<html>router</html>")
    def do_POST(self):
        n = int(self.headers.get("Content-Length", 0))
        form = urllib.parse.parse_qs(self.rfile.read(n).decode())
        if self.path.startswith("/index/login.cgi"):
            if form.get("Username", [""])[0] == "admin" and form.get("Password", [""])[0]:
                return self._send("location='/html/overview.asp'", f"SessionID_R3={SID}; path=/")
            return self._send("LoginError")
        if self.path.startswith("/html/sms/sendSms.cgi"):
            if SID not in self.headers.get("Cookie", ""):
                return self._send("var pageName = '/';")
            rcv = form.get("Receivers", [""])[0]
            with open(LOG, "a") as f:
                f.write(f"{rcv}\t{form.get('SmsContent', [''])[0]}\n")
            code = 3 if rcv.rstrip(";").endswith("0000") else 2
            return self._send(f"var pageName = '/html/sms/message.asp?errcode={code}';")
        self.send_response(404); self.end_headers()
    def log_message(self, *a): pass
HTTPServer(("0.0.0.0", int(sys.argv[1]) if len(sys.argv) > 1 else 80), H).serve_forever()
