#!/bin/sh
# share.sh - เปิดทุกอย่าง (จอเสมือน + VNC + VS Code) แล้วสร้าง public URL ผ่าน Cloudflare quick tunnel
# ใช้: sh ~/cow/remote/share.sh start | stop | status
LOG=/home/agent/cow/remote/logs
CF=$HOME/.local/bin/cloudflared
mkdir -p "$LOG"

start_tunnel() {
  name=$1; port=$2
  pkill -f "cloudflared tunnel --url http://127.0.0.1:$port" 2>/dev/null
  sleep 1
  nohup "$CF" tunnel --url "http://127.0.0.1:$port" --no-autoupdate > "$LOG/$name-tunnel.log" 2>&1 &
  i=0
  while [ $i -lt 30 ]; do
    url=$(grep -oE "https://[a-z0-9-]+\.trycloudflare\.com" "$LOG/$name-tunnel.log" 2>/dev/null | head -1)
    [ -n "$url" ] && { echo "$url"; return; }
    i=$((i+1)); sleep 1
  done
  echo ""
}

case "$1" in
  start)
    echo "[1/5] จอเสมือน + VNC (6080)..."
    sh "$HOME/cow/remote/up.sh" >/dev/null 2>&1
    echo "[2/5] VS Code (8443)..."
    sh "$HOME/cow/remote/code-server.sh" start >/dev/null 2>&1
    sleep 2
    echo "[3/5] tunnel: VNC..."
    VNC_URL=$(start_tunnel vnc 6080)
    echo "[4/5] tunnel: VS Code..."
    CODE_URL=$(start_tunnel code 8443)
    echo "[5/5] เขียนหน้าลิงก์..."
    PASS=$(cat "$HOME/cow/remote/logs/code-server.pass" 2>/dev/null)
    cat > "$HOME/cow/remote/logs/urls.env" <<EOF
VNC_URL=$VNC_URL
CODE_URL=$CODE_URL
CODE_PASS=$PASS
EOF
    cat > "$HOME/cow/websites/index.html" <<EOF
<!doctype html><html lang="th"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Remote Access</title>
<style>
body{font-family:system-ui,-apple-system,"Segoe UI",sans-serif;background:#0d1117;color:#e6edf3;margin:0;padding:40px 20px}
.wrap{max-width:720px;margin:auto}
h1{font-size:24px;margin:0 0 6px}
p.sub{color:#8b949e;margin:0 0 28px;font-size:14px}
.card{display:block;background:#161b22;border:1px solid #30363d;border-radius:12px;padding:20px;margin-bottom:16px;text-decoration:none;color:inherit;transition:.15s}
.card:hover{border-color:#58a6ff;transform:translateY(-2px)}
.card h2{margin:0 0 6px;font-size:17px;color:#58a6ff}
.card .u{font-family:ui-monospace,monospace;font-size:12px;color:#8b949e;word-break:break-all}
.tag{display:inline-block;font-size:11px;padding:2px 8px;border-radius:20px;background:#1f6feb33;color:#79c0ff;margin-left:8px;vertical-align:middle}
.pass{background:#161b22;border:1px solid #30363d;border-radius:12px;padding:16px;margin-top:8px}
.pass code{background:#0d1117;padding:6px 10px;border-radius:6px;font-size:15px;color:#7ee787;user-select:all}
</style></head><body><div class="wrap">
<h1>🖥️ Remote Access</h1>
<p class="sub">ลิงก์ชั่วคราว (Cloudflare quick tunnel) — จะเปลี่ยนทุกครั้งที่รีสตาร์ท</p>
<a class="card" href="$CODE_URL" target="_blank">
  <h2>VS Code <span class="tag">แนะนำ</span></h2>
  <div class="u">$CODE_URL</div>
</a>
<a class="card" href="$VNC_URL/vnc.html" target="_blank">
  <h2>หน้าจอ Remote (VNC)</h2>
  <div class="u">$VNC_URL/vnc.html</div>
</a>
<div class="pass">
  <div style="color:#8b949e;font-size:13px;margin-bottom:8px">🔑 รหัส VS Code</div>
  <code>$PASS</code>
</div>
</div></body></html>
EOF
    echo ""
    echo "=================================="
    echo " VS Code : $CODE_URL"
    echo " รหัส    : $PASS"
    echo " VNC     : $VNC_URL/vnc.html"
    echo " หน้าเว็บ  : https://mkij4ocdoonj.cowagent.page/index.html"
    echo "=================================="
    ;;
  stop)
    pkill -f "cloudflared tunnel --url" 2>/dev/null && echo "ปิด tunnel แล้ว" || echo "ไม่มี tunnel รันอยู่"
    ;;
  status)
    echo "=== tunnels ==="
    for n in vnc code; do
      u=$(grep -oE "https://[a-z0-9-]+\.trycloudflare\.com" "$LOG/$n-tunnel.log" 2>/dev/null | head -1)
      p=$(pgrep -f "cloudflared tunnel --url http://127.0.0.1:$([ $n = vnc ] && echo 6080 || echo 8443)" >/dev/null && echo รันอยู่ || echo หยุด)
      echo "$n: $p  $u"
    done
    echo "=== local services ==="
    curl -s -o /dev/null -w "VNC 6080 -> %{http_code}\n" http://127.0.0.1:6080/vnc.html
    curl -s -o /dev/null -w "Code 8443 -> %{http_code}\n" http://127.0.0.1:8443/
    ;;
  *)
    echo "ใช้: sh ~/cow/remote/share.sh start|stop|status"
    ;;
esac
