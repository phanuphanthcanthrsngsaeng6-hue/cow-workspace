#!/bin/sh
# ปลุก puter-api แบบ setsid detach ให้รอดข้าม tool call
PORT="${1:-8742}"
if curl -s -m 4 "http://127.0.0.1:$PORT/health" | grep -q '"status":"ok"'; then
  echo "already healthy on $PORT"; exit 0
fi
setsid nohup sh "$HOME/cow/tmp/run-puter.sh" "$PORT" >> "$HOME/cow/tmp/puter-$PORT.log" 2>&1 < /dev/null &
echo "spawned pid $!"
