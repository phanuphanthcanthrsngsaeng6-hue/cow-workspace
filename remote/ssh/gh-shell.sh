#!/usr/bin/env bash
# ============================================================
#  gh-shell.sh — "shell ใน GitHub" (ถาวร)
#  รันคำสั่งบน GitHub Actions runner แล้วคืนผลลัพธ์
#
#  ใช้:  gh-shell.sh "uname -a"
#        gh-shell.sh -w "sleep 30; echo done"    # รอนานสุด ~10 นาที
# ============================================================
set -u
TOK=$(cat "${GH_TOKEN_FILE:-$HOME/.cow_gh_token}" | tr -d '\n\r ')
OWNER="${GH_OWNER:-phanuphanthcanthrsngsaeng6-hue}"
REPO="${GH_REPO:-cow-shell-bridge}"
API="https://api.github.com/repos/$OWNER/$REPO"
H=(-H "Authorization: token $TOK" -H "User-Agent: cow-shell" -H "Accept: application/vnd.github+json")

MAXWAIT=150; [ "${1:-}" = "-w" ] && { MAXWAIT=600; shift; }
CMD="${1:?usage: gh-shell.sh [-w] \"command\"}"
REQ="$(date +%s)-$RANDOM"

# 1) dispatch
curl -sf --max-time 25 -X POST "${H[@]}" \
  "$API/actions/workflows/shell.yml/dispatches" \
  -d "$(printf '{"ref":"main","inputs":{"cmd":%s,"req_id":"%s"}}' \
        "$(python3 -c 'import json,sys;print(json.dumps(sys.argv[1]))' "$CMD")" "$REQ")" \
  || { echo "✗ dispatch ล้มเหลว (token/repo?)" >&2; exit 1; }

# 2) poll แบบถ่างขึ้น (ประหยัด)
t=0; delay=6
while [ "$t" -lt "$MAXWAIT" ]; do
  sleep "$delay"; t=$((t+delay))
  S=$(curl -sf --max-time 20 "${H[@]}" "$API/actions/workflows/shell.yml/runs?per_page=1" \
        | python3 -c 'import json,sys;r=json.load(sys.stdin)["workflow_runs"][0];print(r["status"],r["conclusion"] or "")' 2>/dev/null)
  case "$S" in
    "completed success") break ;;
    "completed "*) echo "✗ run จบแบบ: $S" >&2; break ;;
  esac
  delay=10
done

# 3) ดึงผล
R=$(curl -sf --max-time 25 "${H[@]}" "$API/contents/out/$REQ.txt" \
      | python3 -c 'import json,sys,base64;print(base64.b64decode(json.load(sys.stdin)["content"]).decode())' 2>/dev/null)
if [ -n "$R" ]; then
  printf '%s\n' "$R"
else
  echo "… ยังไม่มีผล (รันอาจช้า) ตรวจ: https://github.com/$OWNER/$REPO/actions" >&2
fi
