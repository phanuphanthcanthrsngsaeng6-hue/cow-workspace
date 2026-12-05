# Groq เป็น provider ฟรี (OpenAI-compatible) ใน CowAgent

> อัปเดต 2026-12-05 — ตั้งค่าแล้ว ✅ (ทำงานแบบ cloud API ไม่ต้องมี process ในเครื่อง)

## ข้อมูลที่ถูกต้อง (จุดที่เคยเข้าใจผิด)

| รายการ | ค่าที่ถูก | ค่าที่ผิด/อย่าใช้ |
|---|---|---|
| Base URL | `https://api.groq.com/openai/v1` | ❌ `api.groq.dev` (404 Vercel not found) |
| Key format | `gsk_...` (จาก console.groq.com/keys) | PAT/`grq_...` ไม่มีจริง |
| Console | `https://console.groq.com/keys` | `groq.dev` ไม่ใช่หน้า dev console |

**Groq เสิร์ฟเฉพาะ open-weight models** — ไม่มี `gpt-4`, `gpt-3.5-turbo`, `gpt-4o`
(ของตระกูล GPT มีแค่ `openai/gpt-oss-*`). ถ้าต้องการ GPT จริง → ใช้ Copilot หรือ API key ที่จ่ายเงิน

## โมเดลที่ใช้ได้จริง (ยืนยันจากการทดสอบ)

```
openai/gpt-oss-120b        ← ตัวใหญ่สุด ทดสอบแล้ว
openai/gpt-oss-20b
qwen/qwen3.8-27b           ← ทดสอบผ่าน (ตอบ OK) — ตั้งเป็น default
whisper-large-v3           (speech-to-text)
whisper-large-v3-turbo
allam-2-7b
```

## ตั้งใน config

`~/.cow/config.json` → `custom_providers`:
```json
{
  "id": "groq",
  "name": "Groq (Free)",
  "api_key": "gsk_...",              // เก็บในไฟล์เท่านั้น อย่าโพสต์ในแชท
  "api_base": "https://api.groq.com/openai/v1",
  "model": "qwen/qwen3.8-27b"
}
```

## ทดสอบ (2 ขั้น — ต้องเช็คทั้งคู่)

```bash
curl -s https://api.groq.com/openai/v1/models -H "Authorization: Bearer $KEY"          # ดูรายชื่อ
curl -s https://api.groq.com/openai/v1/chat/completions -H "Authorization: Bearer $KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"qwen/qwen3.8-27b","messages":[{"role":"user","content":"PONG?"}]}'      # ต้องได้ 200
```
> `/v1/models` ตอบ 200 ไม่ได้แปลว่า chat ใช้ได้ — ต้องยิง chat completions จริงเสมอ
> (บทเรียนจาก puter-api: models = 961 แต่ chat = Unauthorized)

## ข้อควรระวัง

- **Cloud API → ไม่มีปัญหา process ตาย/ค้าง** ต่างจาก gateway ในเครื่อง (copilot-api 4141, puter-api 8742) ที่ต้องมี keepalive supervisor
- Key ที่เคยหลุดในแชท/history ให้ revoke ที่ console.groq.com/keys แล้วออกใหม่
- อย่าเก็บ key ใน knowledge/memory/log ใด ๆ — เก็บเฉพาะ `~/.cow/config.json` (หรือ env)

## บทเรียน (คุณภาพคำตอบ)

ผู้ใช้ถามเรื่อง provider ฟรีหลายรอบและไม่พอใจเพราะได้ข้อมูลแต่งขึ้น:
`groq.dev`, "Groq มี gpt-4", "Jenkins AI Plugin", "Puter decision-model สำหรับ CI"
→ ก่อนแนะนำ provider/โมเดล ให้ **ยิง `/v1/models` + chat test จริงก่อน** แล้วค่อยตอบ
ถ้ายังไม่ได้ key ให้บอกตรง ๆ ว่า "ต้องมี key ก่อน" ไม่ต้องเดา endpoint

## อ้างอิง

- Console/keys: https://console.groq.com/keys
- Provider อื่นที่มีอยู่แล้ว: [GitHub Copilot เป็นโมเดลใน CowAgent](github-copilot-as-model.md)
- โครงสร้าง config/พอร์ต: [CowAgent — โครงสร้างการติดตั้ง & พอร์ต](cowagent-install-layout.md)
