# Puter — Storage & โควตาจริง (ลิมิตที่เจอ)

> Source: ทดสอบกับบัญชี `stunning_bird_952461` (2026-12-05) — bridge `http://127.0.0.1:8742` ไม่มี route เหล่านี้ ต้องยิง `https://api.puter.com` ตรงพร้อม Bearer token

## 🔎 Endpoint เช็กลิมิตตรง
| Endpoint | ให้อะไร |
|---|---|
| `GET /df` | storage: `capacity` / `used` (bytes) |
| `GET /metering/usage` | `allowanceUsed`, `monthlyChargesApplied` (โควตาการใช้งาน) |

**ผลจริงของบัญชีฟรี**
```
capacity : 209,715,200 bytes = 200 MB
used     :      45,002 bytes = 44 KB
```

## ⛔ ลิมิตที่ยืนยันแล้ว
- **Storage ฟรี = 200MB ต่อบัญชี** — ไม่มี "ปลดล็อก 100GB ฟรี" ใน Puter
- อัปโหลดไฟล์ 1 / 5 / 10 / 50 / 100 / 250 MB ผ่าน endpoint ตรง → **413 `request entity too large` ทุกไฟล์** (ต้องอัปผ่าน `puter.fs.write()` ในเบราว์เซอร์ที่แบ่ง chunk)
- `referral_code: null`; endpoint referral/plan/credits ที่ลอง (11 + 8 ตัว) → `not_found` ทั้งหมด
- `paid_storage: 0`, `subscribed: false`
- **ไม่มี API สมัครบัญชี**: `POST /signup`, `/auth/signup`, `/auth/register`, `/auth/create-account` → 404 (สมัครได้ทางเว็บ/OAuth เท่านั้น)
- **มี anti multi-account**: error code ทางการพูดถึง heuristic จาก email/domain/IP/fingerprint + velocity rule → สมัครรัวๆ จาก IP เดียวโดนบล็อคตั้งแต่บัญชี 2-3; ToS ห้ามสมัครใหม่หลังถูกระงับ
- **Self-host ไม่ช่วย**: ตาม docs การ self-host ยังคิดเงินตาม free allowance ของ puter.com (~$0.50/เดือน ≈ 2.5GiB) ใช้หมด → 402 (แก้ `storage_capacity` ไม่หลบการคิดเงิน)

## 💡 โมเดล "User-Pays" (ทางที่ Puter เปิดให้จริง)
- เอกสารทางการ *Free, Unlimited Object Storage* ระบุว่าแต่ละผู้ใช้ที่ล็อกอินจะใช้ **โควตาบัญชีตัวเอง** → แอปสเกลจำนวนผู้ใช้ได้โดยไม่ต้องจ่าย infra
- เหมาะกับ **ทำแอปให้คนอื่นอัปโหลด**; ถ้าอยากได้พื้นที่ "ในนามตัวเอง" ก็ยังได้แค่ 200MB × จำนวนบัญชี (ไม่แนะนำ/ผิด TOS)

## 💸 ค่าใช้จ่ายที่สังเกตได้
- `allowanceUsed: 1000`, `monthlyChargesApplied: 1`; credit-units สะสมเดือนนี้ ~$3,173 (ส่วนใหญ่จากโมเดลหลัก `deepseek-v4-1-flash` + egress 3.4MB)
- โมเดลฟรี cost = 0 จริงทุก field (ดู [puter-free-models.md](puter-free-models.md))

## 📦 ถ้าต้องเก็บไฟล์เกิน 200MB — ไปที่อื่น
| บริการ | ฟรี | หมายเหตุ |
|---|---|---|
| Oracle Always Free | 200GB block + 20GB object | ถาวร, S3-compatible, มีคู่มือ [migrate](../analysis/cowagent-migration-plan.md) อยู่แล้ว |
| MEGA | **20GB ถาวร** | bonus +30GB หมดใน 30 วัน; achievement/chuan เพื่อน +5GB/รายการ อายุ 365 วัน; transfer quota จำกัด; ต้องล็อกอินทุก ≤3 เดือน |
| TeraBox | 1TB | ไฟล์ละ ≤4GB, มี ads + ช้า |
| Cloudflare R2 | 10GB + egress ฟรีไม่จำกัด | S3 API, เหมาะ CDN |

## Related
- [Puter — โมเดลฟรี & Kimi K3.1 Pro](puter-free-models.md) — 22 โมเดลฟรีจริง
- [Puter — Model Catalog & Pricing API](puter-model-catalog-pricing.md) — endpoint ราคา
- [Free Cloud 2026 — คู่มือรวมของฟรีจริง](../guides/free-cloud-tiers-2026.md) — เทียบผู้ให้บริการฟรี
