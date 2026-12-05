#!/bin/bash
# serve.sh - supervisor: เปิดทุกอย่าง + keep-alive (pidfile-based)
set -u
BASE="$HOME/cow/remote"; . "$BASE/lib.sh"
CF="$HOME/.local/bin/cloudflared"

echo "[$(date +%T)] supervisor up (pid $$)" >> "$LOG/serve.log"
echo $$ > "$BASE/run/serve.pid"

start_tunnel() { # name port
  name=$1; port=$2
  if pidof_file "$name-tunnel" >/dev/null; then return 0; fi
  rm -f "$LOG/$name-tunnel.log"
  start_bg "$name-tunnel" "$CF" tunnel --url "http://127.0.0.1:$port" --no-autoupdate
  i=0
  while [ $i -lt 40 ]; do
    grep -q "trycloudflare.com" "$LOG/$name-tunnel.log" 2>/dev/null && break
    i=$((i+1)); sleep 1
  done
}

bash "$BASE/up.sh" >>"$LOG/serve.log" 2>&1
bash "$BASE/code-server.sh" start >>"$LOG/serve.log" 2>&1
sleep 2

start_tunnel vnc 6080
start_tunnel code 8443

VNC_URL=$(grep -oE "https://[a-z0-9-]+\.trycloudflare\.com" "$LOG/vnc-tunnel.log" | head -1)
CODE_URL=$(grep -oE "https://[a-z0-9-]+\.trycloudflare\.com" "$LOG/code-tunnel.log" | head -1)
PASS=$(cat "$LOG/code-server.pass" 2>/dev/null)
[ -n "$VNC_URL" ] && [ -n "$CODE_URL" ] && \
  printf "VNC_URL=%s\nCODE_URL=%s\nCODE_PASS=%s\nUPDATED=%s\n" \
  "$VNC_URL" "$CODE_URL" "$PASS" "$(date +%F' '%T)" > "$LOG/urls.env"
echo "[$(date +%T)] VNC=$VNC_URL CODE=$CODE_URL" >> "$LOG/serve.log"
bash "$BASE/gen-index.sh" >>"$LOG/serve.log" 2>&1

while true; do
  sleep 30
  pidof_file xvfb   >/dev/null || bash "$BASE/up.sh" >>"$LOG/serve.log" 2>&1
  pidof_file x11vnc >/dev/null || bash "$BASE/up.sh" >>"$LOG/serve.log" 2>&1
  pidof_file socks  >/dev/null || bash "$BASE/up.sh" >>"$LOG/serve.log" 2>&1
  pidof_file desktop>/dev/null || bash "$BASE/up.sh" >>"$LOG/serve.log" 2>&1
  pidof_file code   >/dev/null || bash "$BASE/code-server.sh" start >>"$LOG/serve.log" 2>&1
  # tunnels: restart only if the recorded pid is dead
  if ! pidof_file vnc-tunnel >/dev/null; then
    rm -f "$LOG/vnc-tunnel.log"; start_tunnel vnc 6080
    V=$(grep -oE "https://[a-z0-9-]+\.trycloudflare\.com" "$LOG/vnc-tunnel.log" | head -1)
    sed -i "s|^VNC_URL=.*|VNC_URL=$V|" "$LOG/urls.env" 2>/dev/null
    echo "[$(date +%T)] vnc tunnel restarted: $V" >> "$LOG/serve.log"
    bash "$BASE/gen-index.sh" >>"$LOG/serve.log" 2>&1
  fi
  if ! pidof_file code-tunnel >/dev/null; then
    rm -f "$LOG/code-tunnel.log"; start_tunnel code 8443
    V=$(grep -oE "https://[a-z0-9-]+\.trycloudflare\.com" "$LOG/code-tunnel.log" | head -1)
    sed -i "s|^CODE_URL=.*|CODE_URL=$V|" "$LOG/urls.env" 2>/dev/null
    echo "[$(date +%T)] code tunnel restarted: $V" >> "$LOG/serve.log"
    bash "$BASE/gen-index.sh" >>"$LOG/serve.log" 2>&1
  fi
done
