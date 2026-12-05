#!/usr/bin/env bash
# run-agy-api.sh [port] — start agy-api (OpenAI-compatible wrapper around agy CLI)
set -uo pipefail
PORT="${1:-8743}"
DIR="$HOME/cow/tools/agy-api"
LOG="$DIR/agy-api.log"
PIDF="$DIR/agy-api.pid"

if [ -f "$PIDF" ]; then
  OLD=$(cat "$PIDF" 2>/dev/null || true)
  if [ -n "$OLD" ] && [ -d "/proc/$OLD" ]; then
    echo "already running pid=$OLD"
    exit 0
  fi
fi

cd "$DIR" || exit 1
setsid nohup python3 server.py "$PORT" >>"$LOG" 2>&1 &
echo $! >"$PIDF"
sleep 1
echo "started pid=$(cat "$PIDF") port=$PORT"
