#!/usr/bin/env bash
# Runs the example Huawei script through the SMS image's runner against a
# fake router, the way the Control Plane does (JSON on stdin, as nobody).
# Usage: sms/testdata/check.sh IMAGE   (ENGINE=podman|docker, default docker)
set -euo pipefail
image="${1:?obraz, np. localhost/adminaxis-sms:ci}"
engine="${ENGINE:-docker}"
here="$(cd "$(dirname "$0")/.." && pwd)"

run() { # run LOGIN PASSWORD PHONE...
	python3 - "$here/huawei-b593/send_sms.py" "$@" <<'PY' |
import base64, json, sys
script, login, pw, *phones = sys.argv[1:]
print(json.dumps({"script": base64.b64encode(open(script, "rb").read()).decode(), "address": "127.0.0.1",
                  "login": login, "password": pw, "message": "-Test: zażółć 123456", "phones": phones, "timeout": 60}))
PY
	"$engine" run --rm -i --user 0 -v "$here/testdata:/t:ro" "$image" sh -c \
		'python3 /t/fake_b593.py 80 /tmp/sent.log & sleep 1; su nobody -s /bin/sh -c "python3 /opt/adminaxis/run-sms.py"' |
		python3 -c 'import json, sys; print(json.load(sys.stdin)["stdout"], end="")'
}

expect() { # expect GOT WANT
	if [[ "$1" != "$2" ]]; then
		printf 'BŁĄD\n  jest:      %q\n  oczekiwano: %q\n' "$1" "$2" >&2
		exit 1
	fi
	echo "ok: ${2//$'\n'/ | }"
}

expect "$(run admin haslo +48500100200 +48500100000)" $'OK +48500100200\nFAIL +48500100000 router nie wysłał wiadomości (errcode=3)'
expect "$(run zly haslo +48500100200)" 'FAIL +48500100200 router odrzucił logowanie (sprawdź login i hasło)'
expect "$(run admin '' +48500100200)" 'FAIL +48500100200 brak hasła panelu routera (zmienna SMS_PASSWORD)'
