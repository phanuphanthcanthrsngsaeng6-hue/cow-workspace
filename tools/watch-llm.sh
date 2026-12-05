#!/usr/bin/env bash
# watch-llm.sh — keep BOTH free LLM APIs alive (idempotent, safe to run repeatedly)
#   puter-api :8742  (Kimi/GLM ผ่าน Puter)
#   agy-api   :8743  (Gemini ผ่าน Antigravity CLI)
# ใช้: bash ~/cow/tools/watch-llm.sh      (เรียกซ้ำได้ตลอด / cron ทุก 5 นาที)
set -uo pipefail
HOMEDIR="$HOME"

check_and_start() {
  local name="$1" port="$2" starter="$3"
  if curl -s -m 5 "http://127.0.0.1:$port/health" 2>/dev/null | grep -q '"status"'; then
    return 0   # healthy
  fi
  echo "[watch] $name :$port DOWN -> starting"
  # ล้าง process ค้าง (ระวังไม่ให้ match ตัวเอง)
  python3 "$HOMEDIR/cow/remote/bin/proc.py" kill "server\.py $port" >/dev/null 2>&1
  python3 "$HOMEDIR/cow/remote/bin/proc.py" kill "node src/server\.js" >/dev/null 2>&1
  sleep 1
  nohup bash $starter "$port" >> "$HOMEDIR/cow/tmp/${name}-$port.log" 2>&1 &
  for i in $(seq 1 20); do
    sleep 1
    if curl -s -m 3 "http://127.0.0.1:$port/health" 2>/dev/null | grep -q '"status"'; then
      echo "[watch] $name :$port UP"
      return 0
    fi
  done
  echo "[watch] $name :$port STILL DOWN"
  return 1
}

check_and_start puter 8742 "$HOMEDIR/cow/tmp/watch-puter.sh"
check_and_start agy   8743 "$HOMEDIR/cow/tools/agy-api/run.sh"
