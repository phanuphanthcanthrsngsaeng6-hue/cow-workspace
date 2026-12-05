#!/bin/sh
# start-tunnel.sh <name> <port> -- fully detached cloudflare quick tunnel
name=$1; port=$2
LOG=/home/agent/cow/remote/logs
mkdir -p "$LOG"
pkill -f "cloudflared tunnel --url http://127.0.0.1:$port" 2>/dev/null
sleep 1
setsid nohup "$HOME/.local/bin/cloudflared" tunnel --url "http://127.0.0.1:$port" --no-autoupdate \
  > "$LOG/$name-tunnel.log" 2>&1 < /dev/null &
disown 2>/dev/null
sleep 16
grep -oE "https://[a-z0-9-]+\.trycloudflare\.com" "$LOG/$name-tunnel.log" | head -1
