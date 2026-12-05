# Free Cloud 2026 — คู่มือรวมของฟรีจริง (Compute / PaaS / DB / Storage / LLM)

> Source: ค้นเว็บ 2026-12-05 (flaviocopes hosting-free-tiers ก.ย. 2026, Oracle OCI Free Tier Guide พ.ค. 2026, agentdeals.dev, Cloudflare docs, benchlm.ai) — ตัวเลขเปลี่ยนบ่อย ควรเช็กหน้าจริงก่อนตัดสินใจ

## กฎสำคัญ 3 ข้อ ก่อนอ่านตาราง
1. **"ฟรี" มี 3 แบบต่างกัน**: Always-free (ไม่มีวันหมดอายุ) / Trial credits (เครดิตครั้งเดียว มีวันหมดอายุ) / Renewing quota (รีเซ็ตรายวัน-เดือน) — อย่าสับสน
2. **เครดิตครั้งเดียวไม่ใช่ free tier** — หมดแล้วจบ และมักมี "หลุม" เก็บเงินต่อ
3. **ตรวจ 3 อย่าง**: ต้องใส่บัตรไหม / หยุด-หลับเมื่อ idle ไหม / ใช้เชิงพาณิชย์ได้ไหม

---

## 1. Compute / VPS (Always Free)

| เจ้า | ให้อะไร | กับดัก |
|---|---|---|
| **Oracle Cloud** ⭐ | ARM Ampere A1 สูงสุด 4 OCPU/24GB (มีรายงานลดเหลือ 2 OCPU/12GB 15 มิ.ย. 2026 แบบไม่ประกาศ — เช็กหน้าจริง), + 2× E2.1.Micro (1 OCPU/1GB x86), block 200GB, egress 10TB/ด., Autonomous DB 2× (1 OCPU/20GB), LB 1 | ต้องมีบัตร, เฉพาะ home region, ARM มัก "Out of host capacity", idle reclaim ถ้า CPU/Net/Mem <20% นาน 7 วัน |
| **Google Cloud** | Always free: 1× e2-micro (us-west1/us-central1/us-east1), 30GB disk, egress 1GB/ด.; + **$300/90 วัน**; Cloud Run always-free 2M req + 180k vCPU-s + 360k GB-s/ด. | ต้องมีบัตร, โซน US เท่านั้น, budget แค่เตือนไม่ตัดยอด |
| **AWS** | **ไม่มี 12-month free แบบเดิมแล้ว** → ให้เครดิตไม่เกิน $200 ใน 6 เดือน แล้ว Free plan ปิดเอง; always-free ที่เหลือคือ Lambda (1M req + 400k GB-s/ด.) | ต้องมีวิธีจ่ายตอนสมัคร, บัญชีปิดหลัง 6 เดือน |
| **Azure** | $200/30 วัน, บางบริการฟรี 12 เดือน, Always free: App Service F1 (60 CPU-min/ด.), Static Web Apps (100GB BW, 1M func) | F1 ห้ามใช้ prod, ต้องมีบัตร+เบอร์ |
| DigitalOcean / Hetzner / Vultr / Linode | **ไม่มี free tier** — มีแค่เครดิตสมัคร | จ่ายตั้งแต่ชั่วโมงแรก |

**สรุป**: ถ้าอยากได้ VM ฟรีจริงยาวๆ ที่แรงพอใช้งาน → **Oracle Cloud คือคำตอบเดียว** (ถ้าสมัครผ่าน + จับ ARM ได้)

---

## 2. PaaS / Serverless / Static Hosting

| เจ้า | Free tier | กับดัก |
|---|---|---|
| **Cloudflare Workers/Pages** ⭐ | static ไม่จำกัด BW/req, Worker 100k req/ด., 10ms CPU/req, Pages 500 build/ด., KV อ่าน 100k/ด. | เกินโควตา → Error 1027, code ต้องอยู่ใน 10ms |
| Vercel Hobby | 100GB transfer, 1M invocation, 4 CPU-hour/ด. | **ห้ามเชิงพาณิชย์** (personal only), เกินแล้วฟีเจอร์หยุด 30 วัน |
| Netlify Free | 300 credits/ด. (prod deploy=15, 1GB BW=20, 10k req=2) | โปรเจกต์เดียวเกิน → **ทั้งบัญชีหยุด** |
| Deno Deploy | 1M req, 20GiB egress, 10 CPU-hour, Deno KV 1GiB (1M อ่าน/5แสนเขียน) | idle ปิดใน 20-30 วิ, รัน Deno ไม่ใช่ Node |
| Render | static ฟรี, web service 512MB/750ชม./ด., Postgres 1GB | service **หลับหลัง idle 15 นาที** ตื่น ~1 นาที, Postgres **หมดอายุ 30 วัน** |
| Railway | เครดิต $5/30 วัน แล้วเหลือ $1/ด. | $1 เลี้ยง RAM ได้ ~100MB |
| Fly.io | ไม่มีบัตร: $1/7 วัน; มีบัตร: **$5/ด.** (สูงสุด 3 Machines, 3 Sprites, 5GB volume, Managed Postgres 1) | เกิน $5 → เด้งเป็น PAYG แล้ว **คิดทั้งเดือนตั้งแต่ cent แรก** |
| Heroku | ไม่มีตั้งแต่ พ.ย. 2022 | Eco $5/ด. |
| DigitalOcean App Platform | static 3 เว็บ (1GiB transfer/เว็บ) | มี process = $5/ด. ขึ้นไป |
| Laravel Cloud | เดือนแรกฟรี | แล้ว $5/ด. |

**สรุป**: static/เบา → **Cloudflare** (ใจกว้างสุด ไม่ต้องมีบัตร); อยากได้ container ที่ไม่หลับ → Fly.io (มีบัตร, คุมให้ต่ำกว่า $5)

---

## 3. Databases

| เจ้า | Free tier | หมายเหตุ |
|---|---|---|
| **Supabase** | Postgres 500MB, 2 โปรเจกต์ active | หยุดเมื่อ idle |
| **Neon** | Postgres ~0.5GB/โปรเจกต์, scale-to-zero, branching | serverless |
| Turso | SQLite 5GB, อ่าน 500M แถว/ด., เขียน 10M แถว/ด., 100 DB | ไม่ต้องมีบัตร |
| **Upstash** | Redis 256MB, 10k command/ด. | REST API ใช้จาก edge ได้ |
| MongoDB Atlas | M0 512MB shared | ไม่หมดอายุ |
| Cloudflare D1 | อ่าน 5M แถว + เขียน 100k แถว/ด., รวม 5GB | hard error เมื่อเต็ม |
| PlanetScale | **ยกเลิก free plan แล้ว** | — |

---

## 4. Object Storage / CDN

| เจ้า | Free tier | หมายเหตุ |
|---|---|---|
| **Cloudflare R2** ⭐ | 10GB-ด. + เขียน 1M + อ่าน 10M ops/ด. | **egress $0 ตลอด** — จุดขายสำคัญสุด |
| Oracle Object Storage | 20GB (10 std + 10 IA + 10 archive) + 50k API req/ด. | S3-compatible |

**R2 ต่างจากที่อื่นตรง "ไม่มีค่าส่งข้อมูลออก"** → เหมาะ host ไฟล์มีเดีย/ดาวน์โหลดสาธารณะ

---

## 5. LLM API ฟรี (renewing quota)

| เจ้า | Free tier | ต้องมีบัตร |
|---|---|---|
| **Google Gemini API** | free tier จริง (limit ตามโมเดลใน AI Studio เช่น 2.5 Flash ~5-15 RPM, 20-1,500 RPD) | ไม่ |
| **Groq** | โมเดล open-weight (gpt-oss, qwen) + Whisper; limit ระดับ org, ต้องยืนยันเบอร์ | ไม่ |
| **Mistral** | "Experiment" ~2 RPM, 500k TPM, **1B token/เดือน** | ไม่ |
| **OpenRouter** | โมเดล `:free` — 20 RPM, **50 RPD** (ซื้อเครดิตสะสม $10 → เพิ่มเป็น 1,000 RPD) | ไม่ |
| **Puter** | 22 โมเดลฟรีจริง (ดู [puter-free-models](../concepts/puter-free-models.md)) เช่น kimi-k3.1-pro:free (1M ctx) | ไม่ |

---

## ⚠️ กับดักที่เจอบ่อย
- **Oracle**: อย่าเปิด VPN ตอนสมัคร, ห้ามใช้บัตรเติมเงิน/เสมือน, อย่าใส่ Docker image ที่มี miner (แบนถาวร), 30 วันแรกอย่าสร้าง paid resource
- **Vercel Hobby**: ไซต์มีโฆษณา/งานลูกค้า = ผิดเงื่อนไข ต้อง Pro
- **Netlify**: ระบบเครดิตทำให้ "โปรเจกต์เดียวพาลทั้งบัญชีหยุด"
- **Fly.io / Render**: มี "cliff" — เกินนิดเดียวคิดเต็มเดือน / service หลับ
- **AWS**: ไม่มี free 12 เดือนแล้วสำหรับบัญชีใหม่

## Related
- [Puter — โมเดลฟรี & Kimi K3.1 Pro](../concepts/puter-free-models.md) — โมเดลฟรีบน Puter
- [Groq เป็น provider ฟรี](../concepts/groq-as-model-provider.md) — Groq ใช้งานจริงในค่ายนี้
- [cloud-is-free — AWS Free Tier 实操](../sources/cloud-is-free-project-3.md) — ตัวอย่างใช้ AWS Free Tier จริง
- [Cloudflare R2 + Workers — การผูก binding](../concepts/cloudflare-r2-worker-binding.md) — วิธีใช้ R2 ในโค้ดจริง
