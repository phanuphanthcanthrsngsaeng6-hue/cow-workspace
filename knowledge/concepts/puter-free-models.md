# Puter — โมเดลฟรี & Kimi K3.1 Pro

> Source: การทดสอบกับ `~/.puter_token` (2026-12-05) ผ่าน bridge `http://127.0.0.1:8742/v1`

## วิธีหาโมเดลฟรี (ย่อ)
1. `curl -s https://api.puter.com/puterai/chat/models/details -H "Authorization: Bearer <token>"`
2. เลือก entry ที่ทุก field ตัวเลขใน `costs` (ยกเว้น `tokens`) = `0`
3. ระวัง: `catalogPricing.prices: []` **ไม่ใช่** สัญญาณฟรี — ดูรายละเอียดที่ [puter-model-catalog-pricing.md](puter-model-catalog-pricing.md)

## 🆓 รายชื่อฟรีจริง (22 ตัว ณ 2026-12-05)
**Infron (มี 1M context)**
- `infron:moonshotai/kimi-k3.1-pro:free` — alias: `kimi-k3.1-pro:free`
- `infron:z-ai/glm-5.3:free` — alias: `z-ai/glm-5.3:free`
- `infron:qwen/qwen3.8-27b:free` — Qwen3.8 27B uncensored

**OpenRouter**
- `openrouter:openrouter/free` — **Free Models Router** (สุ่มโมเดลฟรีให้เอง)
- `openrouter:nvidia/nemotron-3-ultra-550b-a55b:free` — ใหญ่สุด (550B)
- `openrouter:nvidia/nemotron-3-nano-omni-30b-a3b-reasoning:free`
- `openrouter:nvidia/nemotron-3.5-lightning:free`, `openrouter:nvidia/nemotron-3.5-super-vl:free`
- `openrouter:recursive/flint-v1.1:free`, `openrouter:~recursive/flint-latest:free`
- `openrouter:baidu/ernie-5.5-flash-preview:free`
- `openrouter:google/gemma-4-26b-a4b-it:free`, `openrouter:google/gemma-4-31b-it:free`
- `openrouter:liquid/lfm-3-1.7b:free`, `openrouter:particle-ai/particle-1:free`
- `openrouter:scaledown/toolcall:free`, `openrouter:stealth/tinsel-alpha`

**อื่น ๆ**
- `gemma-4-26b-a4b-it`, `gemma-4-31b-it` (provider: gemini แต่ราคา 0)
- `togetherai:prism-ml/ternary-bonsai-27b`

## 🧪 ผลทดสอบ `kimi-k3.1-pro:free`
| เทสต์ | ผล |
|---|---|
| chat สั้น ("Say hi") | ✅ บางรอบได้ "Hi! I'm Kimi. How can I help?" |
| **ยาว 11,271 tokens** ถามนับคำ | ✅ ตอบถูกเป๊ะ ("1,000 times") |
| loop 3 ครั้ง prompt สั้นเดิม | ⚠️ ~1/3 คืน content ว่าง (`completion_tokens: 0`) |
| streaming (`stream:true`) | ⚠️ คืน chunk ว่าง มีแต่ role + `[DONE]` |

**สรุปการใช้งาน**
- ใช้ **`stream:false`** เท่านั้น
- ใส่ **retry** (แนะนำ 2-3 ครั้ง) เพราะ occasionally ว่าง
- จุดขาย: context 1M tokens ฟรี — เหมาะงาน RAG / อ่านเอกสารยาวที่ไม่อยากเสีย credit

## Related
- [Puter — Model Catalog & Pricing API](puter-model-catalog-pricing.md) — วิธีดึงราคา + ข้อจำกัด bridge
