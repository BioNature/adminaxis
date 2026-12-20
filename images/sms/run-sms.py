#!/usr/bin/env python3
"""Runs one SMS script for the AdminAxis Control Plane.

The Control Plane calls it through "kubectl exec -i" and sends one JSON
object on stdin (so that neither the password nor the script appear in any
command line):

    {"script": "<base64 of the .py file>", "address": "...", "login": "...",
     "password": "...", "message": "...", "phones": ["+48..."], "timeout": 120}

The script is run by the AdminAxis SMS script standard (sms/README.md):

    python3 script.py --address ADDRESS --message TEXT --phone N [N ...]
    environment: SMS_LOGIN, SMS_PASSWORD

and the answer is one JSON object on stdout:

    {"exit_code": 0, "timed_out": false, "stdout": "...", "stderr": "..."}

Reading the "OK <number>" / "FAIL <number> <reason>" lines is the Control
Plane's job.
"""

import base64
import json
import os
import subprocess
import sys
import tempfile

LIMIT = 64 * 1024  # bytes kept of each output stream


def text(b: bytes) -> str:
    if len(b) > LIMIT:
        b = b[-LIMIT:]
    return b.decode("utf-8", errors="replace")


def main() -> int:
    req = json.load(sys.stdin)
    script = base64.b64decode(req["script"])
    phones = [str(p) for p in req["phones"]]
    timeout = int(req.get("timeout") or 120)
    env = {
        "PATH": "/usr/local/bin:/usr/bin:/bin",
        "HOME": "/tmp",
        "LANG": "C.UTF-8",
        "PYTHONDONTWRITEBYTECODE": "1",
        "PYTHONIOENCODING": "utf-8",
        "SMS_LOGIN": str(req.get("login") or ""),
        "SMS_PASSWORD": str(req.get("password") or ""),
    }
    with tempfile.TemporaryDirectory(prefix="sms-", dir="/tmp") as work:
        path = os.path.join(work, "script.py")
        with open(path, "wb") as f:
            f.write(script)
        # "--message=TEXT": a message starting with "-" is not an option.
        args = [sys.executable, path, "--address", str(req["address"]),
                "--message=" + str(req["message"]), "--phone", *phones]
        out = {"exit_code": -1, "timed_out": False, "stdout": "", "stderr": ""}
        try:
            p = subprocess.run(args, cwd=work, env=env, stdin=subprocess.DEVNULL,
                               capture_output=True, timeout=timeout)
            out.update(exit_code=p.returncode, stdout=text(p.stdout), stderr=text(p.stderr))
        except subprocess.TimeoutExpired as e:
            out.update(timed_out=True, stdout=text(e.stdout or b""), stderr=text(e.stderr or b""))
    json.dump(out, sys.stdout)
    return 0


if __name__ == "__main__":
    sys.exit(main())
