# GCP e2-micro — คู่มือสมัคร + ตั้งค่าเป็นฐานใหม่ (2026)

> Source: รวมข้อมูล cloud.google.com/free + yangworks.dev, vpsrankings (2026), maazsiddiqui, dev.to (มี.ค. 2026) — ตัวเลขราคาอาจเปลี่ยน เช็กหน้าจริงก่อนตัดสินใจ

## ⚠️ อ่านก่อน — "ฟรี" ของ GCP มีกับดัก 3 ข้อ
| # | กับดัก | ผล |
|---|---|---|
| 1 | **External IPv4 ไม่ฟรี** — compute ฟรี แต่ IP ราคา $0.005/ชม. = **~$3.65/เดือน** (โควตาฟรีแค่ 1 ชม./เดือน) | จริงๆ จ่าย ~$3.65/ด. ถ้าจะให้เข้าถึงจากเน็ต |
| 2 | **Disk default เป็น "Balanced"** ซึ่ง**คิดเงิน** — ต้องเลือก **Standard persistent disk 30GB** เท่านั้น | เลือกผิด = โดนเก็บรายชั่วโมงทันที |
| 3 | **RAM แค่ 1GB** | รัน Docker + agent ไม่พอ → **ต้องตั้ง swap** |

**สรุป**: e2-micro = compute ฟรี + จ่าย IP ~$3.65/ด. → ไม่ได้ฟรี 100% แต่ถูกและสมัครง่ายกว่า Oracle มาก

## สเปก Always Free (โซน US เท่านั้น)
| อย่าง | ให้ |
|---|---|
| Instance | 1× **e2-micro** (2 vCPU shared, **1GB RAM**) — โซน **us-west1 / us-central1 / us-east1** |
| Disk | **30GB standard persistent disk** |
| Egress | **1GB/เดือน** จากอเมริกาเหนือ (ยกเว้นจีน/ออสเตรเลีย) — น้อยมาก |
| ครบ | เครดิต $300/90 วันสำหรับบริการอื่น |

---

## ขั้นที่ 1 — สมัคร
1. ไป https://cloud.google.com/free → **Start free** (ต้องมีบัตร/debit, มีเบอร์โทร)
2. ได้เครดิต **$300 / 90 วัน** + Always Free tier ถาวร
3. สร้าง Project (เช่น `cow-agent`)

## ขั้นที่ 2 — สร้าง VM (สำคัญ: ตัดกับดัก)
**Console → Compute Engine → Create instance**
| ฟิลด์ | ตั้งเป็น |
|---|---|
| Region/Zone | **us-west1-b** (หรือ us-central1 / us-east1) |
| Machine type | **e2-micro** ⚠️ |
| **Boot disk** | type **Standard persistent disk**, size **30 GB** (อย่าเลือก Balanced/SSD!) |
| Firewall | ✅ Allow HTTP/HTTPS (ตอนแรก) |
| External IP | Ephemeral (ยอมจ่าย ~$3.65) **หรือ** ไม่ใส่ถ้าจะใช้ tunnel ผ่าน IAP |
| OS | **Ubuntu 22.04/24.04 LTS minimal** |

> เคล็ดลับ "ประหยัด IP": ระหว่างตั้งค่าครั้งแรกให้ใส่ External IP ไว้ก่อน (ไม่งั้น apt/cloudflared ออกเน็ตไม่ได้) — ทางเลือกฟรีจริงต้องใช้ Cloud NAT ซึ่ง**แพงกว่า** IP ตรงๆ

## ขั้นที่ 3 — Bootstrap (คำสั่งเดียว)
```bash
curl -fsSL https://mkij4ocdoonj.cowagent.page/files/gcp-bootstrap.sh | bash
```
สคริปต์จะ: สร้าง **swap 2GB** → อัปเดต OS → ติดตั้ง docker, node 22, python, git, cloudflared → ตั้ง firewall (ufw)

## ขั้นที่ 4 — ย้ายสแตกขึ้นมา
```bash
# บนฐานเดิม
bash ~/cow/remote/migrate-cow.sh export
scp ~/cow-migrate.tar.gz ~/cow-migrate-secrets.tar.gz ubuntu@<VM_IP>:~/

# บน VM
bash migrate-cow.sh import
```

## ขั้นที่ 5 — ไม่ใช้ External IP ก็ได้ (ให้ $0 จริง)
ใช้ **Cloudflare Tunnel** (cloudflared ออกเน็ตขาออก ไม่ต้องมี inbound IP):
```bash
cloudflared tunnel --url http://127.0.0.1:8742   # ได้ URL ชั่วคราว
```
→ ตั้งเป็น named tunnel + DNS ให้ถาวรได้

---

## 🧮 ประมาณการต้นทุนจริง
| รายการ | /เดือน |
|---|---|
| e2-micro compute | $0 (Always Free) |
| 30GB standard disk | $0 (Always Free) |
| **External IPv4** | **~$3.65** |
| **รวม** | **~$3.65** (หรือ $0 ถ้าไม่ผูก IP + ใช้ tunnel) |

> เทียบ: Contabo $4.95 ได้ **8GB RAM** — GCP ให้แค่ 1GB → GCP ชนะเรื่อง "สมัครง่าย/อยู่ในระบบ Google" แต่แพ้เรื่อง RAM/ราคา

## ✅ เหมาะกับ / ❌ ไม่เหมาะ
- ✅ กล่องเบา: bot, cron, tunnel endpoint, agent เบาๆ ที่ไม่กิน RAM
- ❌ รันสแตกเดิมเต็มๆ (code-server + chromium + 32GB workloads) — 1GB ไม่พอ

## Related
- [Free Cloud 2026 — คู่มือรวมของฟรีจริง](free-cloud-tiers-2026.md) — เทียบกับ Oracle/ผู้ให้บริการอื่น
- [หาฐานใหม่แทนแซนด์บ็อกซ์เดิม](../analysis/replace-sandbox-base.md) — ทำไมต้องย้าย
- [CowAgent — แผนย้ายขึ้นฐานใหม่](../analysis/cowagent-migration-plan.md) — สคริปต์ย้าย
- [Google Cloud AI — ภาพรวมแพลตฟอร์มองค์กร](../sources/google-cloud-ai-overview.md) — ฝั่ง enterprise ของ GCP
