#!/bin/bash
# watch.sh - ปลุก supervisor ถ้าตาย (pidfile-based, idempotent)
BASE="$HOME/cow/remote"
. "$BASE/lib.sh"
if pidof_file serve >/dev/null; then
  echo "ok"
else
  echo "[$(date +%F' '%T)] supervisor dead -> restarting" >> "$LOG/watch.log"
  setsid nohup bash "$BASE/serve.sh" >>"$LOG/serve.log" 2>&1 < /dev/null &
  sleep 40
  echo "[$(date +%F' '%T)] restarted cloudflared=$(python3 "$BASE/bin/proc.py" count cloudflared)" >> "$LOG/watch.log"
fi
