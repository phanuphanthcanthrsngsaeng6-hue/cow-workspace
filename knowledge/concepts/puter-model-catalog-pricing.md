# Puter — Model Catalog & Pricing API (ของจริงที่ bridge ไม่มี)

> Source: การทดลองกับ Puter account token ใหม่ (2026-12-05) + endpoint `https://api.puter.com/puterai/chat/models/details`

## ปัญหา: bridge เปิดไม่ครบ
`@npcoder/puter-api` (bridge ที่รันที่ `127.0.0.1:8742`) เปิดแค่ 3 route:
- `GET /` , `GET /health`
- `POST /v1/chat/completions` (+ streaming)
- `GET /v1/models` — คืนแค่ `{id, object, created, owned_by}` **ไม่มีราคา**

→ ต้องยิง **Puter API ตรง** เพื่อดูราคา/catalog เต็ม

## Endpoint ลับ (auth: `Authorization: Bearer <puter_token>`)
| Endpoint | ให้อะไร |
|---|---|
| `GET https://api.puter.com/puterai/chat/models` | รายชื่อ model id (puterId รูปแบบ `provider:model`) |
| `GET https://api.puter.com/puterai/chat/models/details` | **958 entries พร้อมราคา/spec ครบ** ⭐ |
| `POST https://api.puter.com/drivers/call` | เรียก driver (มีแค่บางตัว — ดูข้อจำกัดด้านล่าง) |

ทั้ง 2 ตัวแรกตอบ 200 ด้วย `~/.puter_token` (full_access)

## Schema ของ `/puterai/chat/models/details`
```json
{
  "id": "claude-sonnet-5",
  "puterId": "claude:claude-sonnet-5",
  "name": "Claude Sonnet 5",
  "aliases": ["claude:claude-sonnet-5", ...],
  "costs_currency": "usd-cents",
  "input_cost_key": "input_tokens",
  "output_cost_key": "output_tokens",
  "costs": { "tokens": 1000000, "input_tokens": 200, "output_tokens": 1000, ... },
  "context": 200000,
  "max_tokens": 64000,
  "provider": "claude",
  "modalities": {"input":["text","image"], "output":["text"]},
  "tool_call": true
}
```

## กฎสำคัญ: ฟรีจริง vs ไม่ได้ตั้งราคา
- `tokens: 1000000` ใน `costs` = **ฐานหาร** (หน่วยต่อ 1M tokens) ไม่ใช่ราคา
- ราคาจริงดูที่ key อื่นใน `costs`: `prompt_tokens`/`completion_tokens` (OpenAI-style), `prompt`/`completion` (OpenRouter-style), `input_tokens`/`output_tokens` (Claude-style)
- ⚠️ **`catalogPricing.prices: []` (ว่าง) ≠ ฟรี** — เป็นแค่การไม่ publish ราคาใน catalog
- ✅ **ฟรีจริง** = ทุก field ตัวเลขใน `costs` (ยกเว้น `tokens`) เป็น `0`
- `pricingOverrides` = ราคาเปลี่ยนตาม tier (เช่น minPromptTokens ≥200k สำหรับ long-context) — ตัวเลขข้างในบวกเข้าไปในการตรวจฟรีด้วย

## ราคาอ้างอิง (credit ต่อ 1M tokens)
| Model | input | output |
|---|---|---|
| gpt-4o-mini | 15 | 60 |
| deepseek-v4-1-flash-260910 | 30 | 120 |
| gemini-2.5-flash | 30 | 250 |
| claude-haiku-4-5 | 100 | 500 |
| claude-sonnet-5 | 200 | 1000 |
| openrouter:anthropic/claude-sonnet-4.5 | 300 | 1500 (≥200k ctx: 600/2250) |
| infron:anthropic/claude-opus-4.5 | 500 | 2500 |

## ข้อจำกัดของ `/drivers/call`
- ✅ `puter-kvstore` (get/set) ใช้งานได้
- ❌ `puter-auth`, `puter-fs`, `puter-usage`, `puter-subscription` → `Driver not found`
- ❌ ไม่มี endpoint ดู profile/usage/quota (ลอง `/whoami`, `/api/usage`, `/v1/me` → 404 หมด)
- → **ดูโควตา/ยอดใช้จริงได้แค่หน้าเว็บ puter.com → Settings → Usage**

## Related
- [Puter — โมเดลฟรี & Kimi K3.1 Pro](puter-free-models.md) — รายชื่อฟรี + ผลทดสอบ
- [GitHub Copilot เป็นโมเดลใน CowAgent](github-copilot-as-model.md) — อีกแนวทาง provider ทางเลือก
- [Groq เป็น provider ฟรี](groq-as-model-provider.md) — เทียบ provider ฟรีตัวอื่น
