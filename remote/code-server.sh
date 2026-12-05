#!/bin/bash
# จัดการ code-server (VS Code เว็บ) — ใช้: code-server.sh start|stop|status
set -u
BASE="$HOME/cow/remote"
. "$BASE/lib.sh"
CS="$HOME/.local/code-server-app/bin/code-server"
case "${1:-status}" in
  start)
    if curl -s -m 3 -o /dev/null http://127.0.0.1:8443/; then echo "already running"; exit 0; fi
    start_bg code "$CS" --disable-telemetry --disable-update-check "$HOME/cow"
    sleep 5
    curl -s -m 5 -o /dev/null -L -w "started HTTP:%{http_code}\n" http://127.0.0.1:8443/ ;;
  stop)
    stop_bg code; echo stopped ;;
  status)
    curl -s -m 3 -o /dev/null -L -w "HTTP:%{http_code}\n" http://127.0.0.1:8443/ || echo "down" ;;
esac
