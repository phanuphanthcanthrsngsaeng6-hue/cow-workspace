#!/usr/bin/env bash
# gen-index.sh — สร้าง ~/cow/websites/index.html จาก urls.env (เรียกได้ทุกครั้งหลัง tunnel เปลี่ยน)
set -euo pipefail
ENV="$HOME/cow/remote/logs/urls.env"
OUT="$HOME/cow/websites/index.html"
CODE_URL=$(grep -oP '(?<=^CODE_URL=).*' "$ENV" || true)
VNC_URL=$(grep -oP '(?<=^VNC_URL=).*' "$ENV" || true)
CODE_PASS=$(grep -oP '(?<=^CODE_PASS=).*' "$ENV" || true)

python3 - "$OUT" "$CODE_URL" "$VNC_URL" "$CODE_PASS" <<'PY'
import sys
out, code_url, vnc_url, code_pass = sys.argv[1:5]
html = f'''<!doctype html><html lang="th"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Remote Access — cow</title>
<style>
*{{box-sizing:border-box}}
body{{font-family:system-ui,-apple-system,"Segoe UI",sans-serif;background:#0d1117;color:#e6edf3;margin:0;padding:40px 20px}}
.wrap{{max-width:780px;margin:auto}}
h1{{font-size:26px;margin:0 0 6px}}
p.sub{{color:#8b949e;margin:0 0 26px;font-size:14px}}
.card{{display:block;background:#161b22;border:1px solid #30363d;border-radius:12px;padding:20px;margin-bottom:14px;text-decoration:none;color:inherit;transition:.15s}}
.card:hover{{border-color:#58a6ff;transform:translateY(-2px)}}
.card h2{{margin:0 0 6px;font-size:17px;color:#58a6ff}}
.card .u{{font-family:ui-monospace,monospace;font-size:12px;color:#8b949e;word-break:break-all}}
.tag{{display:inline-block;font-size:11px;padding:2px 8px;border-radius:20px;background:#1f6feb33;color:#79c0ff;margin-left:8px;vertical-align:middle}}
.pass{{background:#161b22;border:1px solid #30363d;border-radius:12px;padding:16px;margin-top:8px}}
.pass code{{background:#0d1117;padding:6px 10px;border-radius:6px;font-size:15px;color:#7ee787;user-select:all}}
.warn{{margin-top:22px;font-size:12.5px;color:#8b949e;line-height:1.7;border-top:1px solid #21262d;padding-top:16px}}
h3.sec{{font-size:15px;margin:30px 0 12px;color:#c9d1d9;border-left:3px solid #58a6ff;padding-left:10px}}
table{{width:100%;border-collapse:collapse;font-size:13px;background:#161b22;border:1px solid #30363d;border-radius:12px;overflow:hidden}}
th,td{{padding:11px 13px;text-align:left;border-bottom:1px solid #21262d;vertical-align:top}}
th{{background:#1c2128;color:#8b949e;font-weight:600;font-size:12px}}
tr:last-child td{{border-bottom:none}}
td code{{font-family:ui-monospace,monospace;font-size:11.5px;color:#79c0ff;background:#0d1117;padding:2px 6px;border-radius:4px}}
.ok{{color:#7ee787}}
.badge{{display:inline-block;font-size:10.5px;padding:2px 7px;border-radius:20px;background:#23863633;color:#7ee787;margin-left:6px}}
.badge.b{{background:#1f6feb33;color:#79c0ff}}
</style></head><body><div class="wrap">
<h1>🖥️ Remote Access</h1>
<p class="sub">ลิงก์ชั่วคราวผ่าน Cloudflare — เปิดจากมือถือ/คอมได้เลย</p>
<a class="card" href="{code_url}" target="_blank"><h2>VS Code <span class="tag">แนะนำ</span></h2><div class="u">{code_url}</div></a>
<a class="card" href="{vnc_url}/vnc.html" target="_blank"><h2>หน้าจอ Remote (VNC)</h2><div class="u">{vnc_url}/vnc.html</div></a>
<div class="pass"><div style="color:#8b949e;font-size:13px;margin-bottom:8px">🔑 รหัสเข้า VS Code</div><code>{code_pass}</code></div>

<h3 class="sec">🧩 AI Extensions ใน VS Code (ติดตั้งไว้แล้ว — รอ login)</h3>
<table>
<tr><th>Extension</th><th>เวอร์ชัน</th><th>สถานะ</th><th>วิธี login</th></tr>
<tr><td><b>Claude Code</b><br><code>anthropic.claude-code</code></td><td>2.1.337</td><td class="ok">ติดตั้งแล้ว ✓</td><td>เปิด sidebar Claude → <b>Sign in with Anthropic</b></td></tr>
<tr><td><b>Gemini Code Assist</b><br><code>google.geminicodeassist</code></td><td>2.111.0</td><td class="ok">ติดตั้งแล้ว ✓</td><td>กด <b>Sign in with Google</b></td></tr>
<tr><td><b>Continue</b><br><code>continue.continue</code></td><td>2.0.0</td><td class="ok">ติดตั้งแล้ว ✓</td><td>เปิด Continue panel → เลือก provider + ใส่ API key</td></tr>
</table>
<p class="sub" style="margin-top:10px;font-size:12.5px">เปิด Extensions ด้วย <code style="background:#161b22;padding:2px 6px;border-radius:4px">Ctrl+Shift+X</code> แล้วคลิกแต่ละตัวเพื่อ login</p>

<h3 class="sec">🤖 CLI ที่ติดตั้งบนเครื่อง</h3>
<table>
<tr><th>CLI</th><th>สถานะ</th><th>วิธีเรียก</th></tr>
<tr><td><b>Antigravity CLI</b><br><code>agy</code> v1.5.25</td><td class="ok">login แล้ว ✓ <span class="badge">Gemini weekly 99%</span></td><td><code>agy -p "..."</code> — default = <code>gemini-4-hydrogen-low</code></td></tr>
<tr><td><b>puter-api</b><br>OpenAI-compatible :8742</td><td class="ok">รันอยู่ ✓ <span class="badge b">961 models</span></td><td><code>curl localhost:8742/v1/models</code></td></tr>
</table>

<div class="warn">⚠️ ลิงก์นี้เปลี่ยนทุกครั้งที่รีสตาร์ท — ถ้าเข้าไม่ได้ บอกบอทเพื่อขอลิงก์ใหม่<br>หน้าจอ VNC เป็นจอเสมือนของบอท (ดู/ควบคุมได้)</div>
</div></body></html>
'''
open(out, "w", encoding="utf-8").write(html)
print("wrote", out)
PY
