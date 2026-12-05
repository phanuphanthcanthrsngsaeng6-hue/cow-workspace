#!/bin/bash
# ── Remote desktop for the bot: Xvfb + a WM-free desktop + x11vnc + noVNC ──
# The agent (me) and humans share the SAME live screen.
set -u
PORT_X=${PORT_X:-99}
PORT_VNC=${PORT_VNC:-5900}
PORT_WEB=${PORT_WEB:-6080}
PASS=${VNC_PASS:-botpass}
BASE="$HOME/cow/remote"

mkdir -p "$BASE/logs"

# 1) virtual display
if ! (xdpyinfo -display ":$PORT_X" >/dev/null 2>&1); then
  Xvfb ":$PORT_X" -screen 0 1440x900x24 -ac -nolisten tcp >"$BASE/logs/xvfb.log" 2>&1 &
  sleep 2
fi
export DISPLAY=":$PORT_X"

# 2) friendly background wallpaper (so the screen isn't black)
if [ -f "$BASE/wallpaper.png" ]; then
  ( command -v feh >/dev/null && feh --bg-fill "$BASE/wallpaper.png" ) \
  || ( command -v xsetroot >/dev/null && xsetroot -solid '#1e1e2e' ) || true
fi

# 3) VNC server
pkill -f "x11vnc -display :$PORT_X" 2>/dev/null
LD_LIBRARY_PATH="$BASE/lib" nohup "$BASE/bin/x11vnc" \
  -display ":$PORT_X" -rfbport "$PORT_VNC" -localhost -forever -shared -nopw \
  -noxdamage -repeat -cursor most -allow 127.0.0.1 \
  >"$BASE/logs/x11vnc.log" 2>&1 &
sleep 1

# 4) web bridge (noVNC lives in ~/cow/websites/vnc)
pkill -f "websockify.*$PORT_WEB" 2>/dev/null
PYTHONPATH="$HOME/.local/remote" nohup python3 -m websockify \
  --web "$HOME/cow/websites/vnc" "$PORT_WEB" "127.0.0.1:$PORT_VNC" \
  >"$BASE/logs/websockify.log" 2>&1 &
sleep 2

echo "display=:$PORT_X  vnc=127.0.0.1:$PORT_VNC  web=http://127.0.0.1:$PORT_WEB/vnc.html"
