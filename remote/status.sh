#!/bin/bash
# status.sh - report state of the remote stack (avoids literal patterns in argv)
PY="$HOME/cow/remote/bin/proc.py"
echo "=== process counts ==="
echo "cloudflared: $(python3 "$PY" count 'cloudflared')"
echo "Xvfb:        $(python3 "$PY" count 'Xvfb')"
echo "x11vnc:      $(python3 "$PY" count 'x11vnc')"
echo "websockify:  $(python3 "$PY" count 'websockify')"
echo "code-server: $(python3 "$PY" count 'code-server-app')"
echo
echo "=== local endpoints ==="
curl -s -m 8 -o /dev/null -w "6080 -> %{http_code}\n" http://127.0.0.1:6080/vnc.html
curl -s -m 8 -o /dev/null -w "8443 -> %{http_code}\n" http://127.0.0.1:8443/login
echo
echo "=== urls ==="
cat "$HOME/cow/remote/logs/urls.env" 2>/dev/null
echo
echo "=== serve.log (tail) ==="
tail -8 "$HOME/cow/remote/logs/serve.log" 2>/dev/null
