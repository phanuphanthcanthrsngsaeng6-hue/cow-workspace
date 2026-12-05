#!/bin/bash
# reset.sh - stop everything (pidfile-based, thorough)
BASE="$HOME/cow/remote"; . "$BASE/lib.sh"
for n in serve vnc-tunnel code-tunnel code socks x11vnc desktop xvfb; do
  stop_bg "$n"
done
# belt & braces: kill any stragglers by known absolute paths
python3 "$BASE/bin/proc.py" kill "$HOME/.local/bin/cloudflared" SIGKILL >/dev/null 2>&1
python3 "$BASE/bin/proc.py" kill "websockify --web" SIGKILL >/dev/null 2>&1
python3 "$BASE/bin/proc.py" kill "$BASE/bin/x11vnc" SIGKILL >/dev/null 2>&1
python3 "$BASE/bin/proc.py" kill "code-server-app/lib/node" SIGKILL >/dev/null 2>&1
sleep 1
echo "left: $(python3 "$BASE/bin/proc.py" count 'cloudflared|x11vnc|websockify|code-server-app')"
