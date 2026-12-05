#!/bin/bash
# watch-copilot.sh [port] — idempotent keepalive for copilot-api
PORT="${1:-4141}"
if curl -s -m 3 "http://127.0.0.1:$PORT/v1/models" >/dev/null 2>&1; then exit 0; fi
# dead -> restart (kill stale first)
ls /proc | grep -E '^[0-9]+$' > /tmp/_cpk.txt
while read p; do c=$(tr '\0' ' ' < "/proc/$p/cmdline" 2>/dev/null); case "$c" in *copilot-api*start*) kill "$p" 2>/dev/null;; esac; done < /tmp/_cpk.txt
sleep 1
(setsid nohup "$HOME/cow/tmp/run-copilot.sh" "$PORT" > "$HOME/cow/tmp/copilot/server.log" 2>&1 &)
sleep 8
curl -s -m 5 "http://127.0.0.1:$PORT/v1/models" >/dev/null 2>&1 && echo "restarted ok" || echo "restart failed"
