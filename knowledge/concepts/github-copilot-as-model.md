# GitHub Copilot เป็นโมเดลใน CowAgent — สถานะ & วิธีทำ

> อัปเดต 2026-12-05 — **ใช้งานได้แล้ว ✅**

## สรุป
ใช้ **copilot-api** เป็น gateway แปลง GitHub Copilot → OpenAI-compatible แล้วให้ CowAgent ต่อผ่าน provider `custom`

## สถานะปัจจุบัน (ใช้งานจริง)
| รายการ | ค่า |
|---|---|
| Gateway | `copilot-api` v0.7.0 ที่ `~/.npm-global/bin/copilot-api` |
| พอร์ต | **4141** (`http://127.0.0.1:4141/v1`) |
| Token | `ghu_...` (Copilot OAuth) เก็บใน `~/.local/share/copilot-api/github_token` + `~/cow/tmp/copilot/.token` (chmod 600) |
| บัญชี | `phanuphanthcanthrsngsaeng6-hue` (plan: individual / free_limited_copilot) |
| Coin | chat quota 200 credits (ใช้ไป ~8), completions 2000, premium 0 |
| Scripts | `~/cow/tmp/run-copilot.sh [port]` (starter), `~/cow/tmp/watch-copilot.sh [port]` (keepalive) |

## โมเดลที่ใช้ได้จริง (ทดสอบตอบ PONG)
- ✅ `gpt-4o`, `gpt-4.1`
- ❌ โมเดลพรีเมียม (`claude-*`, `gpt-6*`, `gpt-5.6-*`) → `model_not_supported` (ต้องอัป plan)
- `/v1/models` คืน 50 รายการ แต่หลายตัวใช้ไม่ได้บน free plan — **เชื่อผลทดสอบจริง ไม่ใช่รายการ**

## วิธี auth (สำคัญ!)
**PAT (`ghp_...`) ใช้ไม่ได้** — Copilot API ปฏิเสธ (`Personal Access Tokens are not supported`).
ต้องใช้ **GitHub OAuth Device Flow**:
```bash
copilot-api auth     # เปิด https://github.com/login/device ใส่ code
# เขียน token ลง ~/.local/share/copilot-api/github_token (ขึ้นต้น ghu_)
```
จากนั้น `~/cow/tmp/run-copilot.sh 4141`

## ต่อเข้า CowAgent
ใน `~/.cow/config.json` (หรือหน้า Settings):
```json
{
  "bot_type": "custom",
  "custom_api_base": "http://127.0.0.1:4141/v1",
  "custom_api_key": "copilot",
  "model": "gpt-4o"
}
```
หรือเพิ่มใน `custom_providers`:
```json
{"id":"copilot","name":"GitHub Copilot","api_key":"copilot",
 "api_base":"http://127.0.0.1:4141/v1","model":"gpt-4o"}
```

## ข้อควรระวัง
- copilot-api ฟังแบบ all interfaces (0.0.0.0:4141) → อย่าเปิด public; ถ้าจะ expose ต้องผ่าน tunnel + auth
- token อยู่ในไฟล์ chmod 600 — อย่า commit/publish
- ถ้า token หมดอายุ → รัน `copilot-api auth` ใหม่

## อ้างอิง
- https://github.com/ericc-ch/copilot-api
- Device flow: https://github.com/login/device
- Token exchange: `https://api.github.com/copilot_internal/v2/token` (รับเฉพาะ OAuth token)
