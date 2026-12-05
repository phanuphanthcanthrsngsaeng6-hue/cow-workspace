# หาฐานใหม่แทนแซนด์บ็อกซ์เดิม (2026-12)

> Source: วิเคราะห์สเปกฐานปัจจุบัน + ค้นราคา VPS 2026 (usefulhq.com/vps, creacosas.com, Oracle OCI guide, Hetzner/Contabo/Netcup pricing)

## 1. ฐานเดิมมีอะไร / ติดอะไร

**สเปก (แรงมาก)**: 8 vCPU AMD EPYC 9754 (Zen4c, มี AVX512), RAM 32GB, Debian 11 bullseye, **glibc 2.31**

**ข้อจำกัดที่เป็นปัญหาจริง**:
| ปัญหา | ผลกระทบ |
|---|---|
| ❌ ไม่มี root/sudo | ติดตั้งได้แค่ userspace (tar/dpkg -x + LD_LIBRARY_PATH) — เปราะ |
| ❌ ไม่มี Docker | รัน compose / DB / Coolify ไม่ได้ |
| ❌ glibc 2.31 (Debian 11) | ไบนารีใหม่ๆ รันไม่ได้ (VS Code, chromium ต้องแพตช์) |
| ❌ rootfs เป็น overlay ชั่วคราว | rebuild แล้วหายทั้งหมด ยกเว้น /home/agent (80G PVC) |
| ❌ ไม่มี backend API (8000/5000/3000) | ต้อง self-host ทุกอย่างเป็น process แยก |
| ❌ process ตายเมื่อจบ tool call | ต้องมี supervisor/pidfile ทุกตัว |

→ **แกนของปัญหา = "ไม่มี root + Debian เก่า + ไม่ persistent"** ไม่ใช่เรื่องแรงไม่พอ

## 2. โจทย์ของฐานใหม่
ควรมี: **root**, **Docker ได้**, OS ใหม่ (glibc ≥ 2.35), **disk persistent**, RAM ≥ 8GB (โค้ดเดิมใช้ 32GB + รัน code-server/chromium/VNC/tunnels), และราคาถูก/ฟรี

## 3. ตัวเลือก (เรียงตามความคุ้ม)

### 🥇 ฟรีจริง
| เจ้า | สเปก | หมายเหตุ |
|---|---|---|
| **Oracle Cloud Always Free** | ARM Ampere **2 OCPU / 12GB** (ถูกตัดจาก 4/24 เมื่อ 15 มิ.ย. 2026) + block 200GB + egress 10TB/ด. + root เต็ม | คุ้มสุดในตลาด แต่: ARM มัก out-of-capacity, ล็อก home region, สมัครอาจถูกปฏิเสธ, และ **เคยตัดสิทธิ์เงียบๆ** |

### 💵 ถูกสุด (จ่ายรายเดือน)
| เจ้า | สเปก | ราคา | จุดเด่น / กับดัก |
|---|---|---|---|
| **Contabo Cloud VPS 10** | 8GB / 3 vCPU / 75GB NVMe / 32TB | **$4.95/ด.** | RAM ต่อเงินดีสุด, **ไม่ขึ้นราคาตอนต่ออายุ** / disk I/O ช้า, เครื่อง oversold |
| **Hetzner CX23** | 4GB / 2 vCPU / 40GB NVMe / 20TB | €5.49 (+VAT +IPv4 €0.50) | เร็ว เชื่อถือได้ API ดี / ไม่ใช่ถูกสุด |
| **Hetzner CAX11 (ARM)** | 4GB / 2 Ampere / 40GB NVMe | €5.99 | performance/ราคาดีสุดถ้าสแตกเป็น ARM |
| **Netcup RS 1000 G12** | 8GB DDR5 ECC / **4 core dedicated EPYC** / 256GB NVMe | from €8.74 | **core ไม่แชร์** (ไม่มี noisy neighbor) — คุ้มหลัง Hetzner ขึ้นราคา CCX 3 เท่า |
| **RackNerd** | 1GB / 1 vCPU / 24GB | **$11.29/ปี** | ถูกสุดสำหรับกล่องเทสต์ / ราคาล็อกตลอดชีพ |

> หมายเหตุ 2026: Hetzner ขึ้นราคา 15 มิ.ย. (CX23 3.99→5.49, CCX13 15.99→42.99 !)

## 4. ข้อเสนอแนะ
- **อยากฟรี + มี root + Docker** → **Oracle Always Free** (12GB ARM) — ดีกว่าฐานเดิมเรื่อง root/persistent ชัดเจน
- **จ่ายนิดเดียว เอา RAM เยอะ** → **Contabo Cloud VPS 10** ($4.95, 8GB)
- **เอาเสถียรภาพ + NVMe เร็ว** → **Hetzner CX23 / CAX11**
- **ไม่อยากแชร์ core (งานจริงจัง)** → **Netcup RS 1000**

**สเปกที่พอดีกับงานนี้**: RAM 8–12GB, 2–4 vCPU, disk ≥ 40GB NVMe, root + Docker

## 5. ย้ายฐานง่ายแค่ไหน
โค้ดในค่ายนี้ **script ไว้หมดแล้ว** (`~/cow/remote/*.sh`, `~/cow/tmp/*.sh`, userspace tarballs) → ย้ายได้ใน 1 บ่าย เพราะ:
1. ฐานใหม่มี root → เปลี่ยนจาก "แตก tarball + LD_LIBRARY_PATH" เป็น `apt install` / `docker compose` ตรงๆ (เรียบง่ายกว่ามาก)
2. งานทั้งหมดอยู่ใน workspace (`~/cow`) → `rsync` ขึ้นไปจบ
3. DNS/tunnel (cloudflared) ย้ายได้ทันที

## Related
- [Free Cloud 2026 — คู่มือรวมของฟรีจริง](free-cloud-tiers-2026.md) — ภาพรวมผู้ให้บริการฟรีทั้งหมด
- [CowAgent — โครงสร้างการติดตั้ง & พอร์ต](../concepts/cowagent-install-layout.md) — พอร์ต/โครงสร้างที่ต้องย้ายตาม
