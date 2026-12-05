# puter-api bridge (:8742) — การรัน/รีสตาร์ทที่ทนทาน

## ที่ตั้ง
- ตัวโปรแกรม: `~/.npm-global/lib/node_modules/@npcoder/puter-api/src/server.js`
- token: `~/.puter_token` (chmod 600)
- log: `~/cow/tmp/puter-8742.log`

## สคริปต์ 3 ตัว (เรียงลำดับความทนทาน)
| ไฟล์ | ใช้เมื่อ |
|---|---|
| `~/cow/tmp/run-puter.sh [port]` | รัน foreground (exec node) — ใช้กับ supervisor/setsid |
| `~/cow/tmp/start-puter.sh [port]` | **แนะนำ** ปลุกแบบ `setsid nohup ... < /dev/null &` → รอดข้าม tool call |
| `~/cow/tmp/watch-puter.sh [port]` | idempotent keepalive (no-op ถ้า healthy) — เรียกจาก scheduler ทุก 5 นาที |

## กับดักสำคัญ (เจอซ้ำ 2 ครั้ง)
- ❌ `bash(run_in_background=true)` ของ tool: process ถูก SIGTERM ตอนจบ turn → log มี `Received SIGTERM, shutting down`
- ✅ ใช้ `~/cow/tmp/start-puter.sh` (setsid + nohup + stdin จาก /dev/null) แทน
- ตรวจสุขภาพ: `curl -s http://127.0.0.1:8742/health` → `{"status":"ok"}`; exit 7 = ไม่มีอะไรฟังพอร์ต

## ทดสอบ chat
```bash
curl -s -X POST http://127.0.0.1:8742/v1/chat/completions -H 'Content-Type: application/json' \
  -d '{"model":"infron:moonshotai/kimi-k3.1-pro:free","messages":[{"role":"user","content":"Reply with exactly: pong"}],"max_tokens":50}'
```
- `max_tokens:10` อาจได้ content `""` (ตัดก่อนตอบ) — ใช้ 50 ขึ้นไป
- 8742 ไม่มี auth (`API key required: no`) และ bind 127.0.0.1 เท่านั้น

## Related
- [Puter — โมเดลฟรี & Kimi K3.1 Pro](puter-free-models.md)
- [Puter — Model Catalog & Pricing API](puter-model-catalog-pricing.md)
