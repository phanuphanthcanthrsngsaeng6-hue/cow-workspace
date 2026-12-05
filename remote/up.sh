#!/bin/bash
# up.sh - เปิด remote desktop: Xvfb + wallpaper + anchor + x11vnc + websockify
set -u
BASE="$HOME/cow/remote"
. "$BASE/lib.sh"
XPORT=${XPORT:-99}; VNC=${VNC:-5900}; WEB=${WEB:-6080}
PP="$HOME/.local/remote"          # extra python path (websockify, Xlib live here)
export DISPLAY=":$XPORT"

# 1) จอเสมือน (adopt existing display if it answers)
if DISPLAY=":$XPORT" LD_LIBRARY_PATH="$BASE/lib" "$BASE/bin/xdpyinfo" >/dev/null 2>&1; then
  if ! pidof_file xvfb >/dev/null; then
    p=$(python3 "$BASE/bin/proc.py" pids "Xvfb :$XPORT -screen" | head -1)
    [ -n "$p" ] && echo "$p" > "$BASE/run/xvfb.pid"
  fi
else
  start_bg xvfb Xvfb ":$XPORT" -screen 0 1440x900x24 -ac -nolisten tcp
  sleep 2
fi

# 2) วอลเปเปอร์
PYTHONPATH="$PP" python3 "$BASE/paint.py" "$BASE/wallpaper.png" >>"$LOG/paint.log" 2>&1

# 3) anchor + VNC
pidof_file desktop >/dev/null || start_bg desktop env PYTHONPATH="$PP" python3 "$BASE/desktop.py"
pidof_file x11vnc  >/dev/null || start_bg x11vnc env LD_LIBRARY_PATH="$BASE/lib" \
    "$BASE/bin/x11vnc" -display ":$XPORT" -rfbport "$VNC" \
    -localhost -forever -shared -rfbauth "$HOME/.cow_secrets/vnc.rfbauth" -noxdamage -repeat -cursor most -allow 127.0.0.1
pidof_file socks >/dev/null || start_bg socks env PYTHONPATH="$PP" python3 -m websockify \
    --web "$HOME/cow/websites/vnc" "$WEB" "127.0.0.1:$VNC"
sleep 2
echo "OK display=:$XPORT vnc=127.0.0.1:$VNC web=http://127.0.0.1:$WEB/vnc.html"
