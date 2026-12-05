#!/bin/sh
# Keep puter-api alive: restart if not healthy. Safe to run repeatedly (idempotent).
PORT="${1:-8742}"
if curl -s -m 5 "http://127.0.0.1:$PORT/health" | grep -q '"status":"ok"'; then
  exit 0   # already healthy
fi
# stale process on that port? kill it
pkill -f "node src/server.js" 2>/dev/null
sleep 1
nohup sh "$HOME/cow/tmp/run-puter.sh" "$PORT" >> "$HOME/cow/tmp/puter-$PORT.log" 2>&1 &
sleep 3
curl -s -m 5 "http://127.0.0.1:$PORT/health"
