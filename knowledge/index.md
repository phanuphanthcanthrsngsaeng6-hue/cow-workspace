# Knowledge index

## sources
- [cloud-is-free — Project 3: Database and Containers](sources/cloud-is-free-project-3.md) — AWS Free Tier 零成本实操：ECS(EC2)+RDS+EFS 跑 phpMyAdmin & Metabase 并出图
- [LabEx — Your First Linux Lab](sources/labex-your-first-linux-lab.md) — บทแรกสาย Linux: echo / whoami / id + สรุปความต่าง whoami vs id
- [Google Cloud AI — ภาพรวมแพลตฟอร์มองค์กร](sources/google-cloud-ai-overview.md) — Gemini Enterprise / Model Garden 200+ โมเดล + แนวคิด smart routing/sub-agent + ส่วนที่ฟรีจริง
- [Kali Linux vs Parrot Security OS](sources/kali-vs-parrot.md) — เทียบ Kali/Parrot + **ผลติดตั้งจริงแบบ proot rootfs** (stepkali / step-parrot) บนเครื่องไม่มี root

## guides
- [Free Cloud 2026 — คู่มือรวมของฟรีจริง](guides/free-cloud-tiers-2026.md) — Compute/PaaS/DB/Storage/LLM ฟรี + กับดักที่ต้องระวัง (Oracle, Cloudflare, Fly.io)
- [GCP e2-micro — สมัคร + ตั้งค่าเป็นฐานใหม่](guides/gcp-free-e2-micro-setup.md) — กับดัก IPv4 $3.65/ด. + disk Standard + swap 1GB RAM + bootstrap script
- [GitHub private repo เป็น backup + วิธี restore](guides/github-private-repo-backup-restore.md) — repo cow-workspace, 3 ชั้นตรวจก่อน push + กับดัก clone (`cow` มีอยู่แล้ว / npm ที่ $HOME / คนละ workspace)

## analysis
- [หาฐานใหม่แทนแซนด์บ็อกซ์เดิม](analysis/replace-sandbox-base.md) — วิเคราะห์ข้อจำกัดฐานเดิม (ไม่มี root/glibc 2.31) + เทียบ Oracle/Contabo/Hetzner/Netcup/RackNerd
- [CowAgent — แผนย้ายขึ้นฐานใหม่ (migrate)](analysis/cowagent-migration-plan.md) — สคริปต์ migrate-cow.sh export/import + สิ่งที่ต้องปรับหลังย้าย

## concepts
- [CowAgent — โครงสร้างการติดตั้ง & พอร์ต](concepts/cowagent-install-layout.md) — ที่ตั้ง /app, workspace, config root + พอร์ตต่างๆ (9899 console, 8080 websites) + กลไก env override
- [Cloudflare R2 + Workers — การผูก binding](concepts/cloudflare-r2-worker-binding.md) — วิธีเพิ่ม r2_buckets + ใช้ env.<BINDING> (jsonc/toml, remote, jurisdiction, ASSETS สงวน)
- [GitHub Copilot เป็นโมเดลใน CowAgent](concepts/github-copilot-as-model.md) — copilot-api gateway + ข้อจำกัด: PAT แลก Copilot token ไม่ได้ (ต้อง OAuth device flow)
- [Groq เป็น provider ฟรี (OpenAI-compatible)](concepts/groq-as-model-provider.md) — base URL ที่ถูกคือ api.groq.com/openai/v1, ไม่มี GPT-4, โมเดล gpt-oss/qwen + วิธีทดสอบ models & chat
- [puter-api bridge :8742 — รัน/รีสตาร์ทที่ทนทาน](concepts/puter-api-bridge.md) — start-puter.sh (setsid) แทน run_in_background, กับดัก SIGTERM, ทดสอบ chat
- [Puter — Storage & โควตาจริง](concepts/puter-storage-and-quota.md) — ฟรีแค่ 200MB/บัญชี, /df + /metering/usage, ไม่มี API สมัคร, anti multi-account + ทางเลือกเก็บไฟล์เกิน 200MB
- [Puter — Model Catalog & Pricing API](concepts/puter-model-catalog-pricing.md) — endpoint ลับ /puterai/chat/models/details ให้ราคาครบ + กฎ "ฟรีจริง vs ไม่ตั้งราคา"
- [Puter — โมเดลฟรี & Kimi K3.1 Pro](concepts/puter-free-models.md) — 22 โมเดลฟรีจริง + ผลทดสอบ kimi-k3.1-pro:free (1M ctx, ไม่รองรับ stream)
- [proot + Debian rootfs — "root ปลอม"](concepts/proot-userspace-root.md) — ติดตั้ง proot user-space + apt install ได้จริงบน sandbox ที่ไม่มี sudo (กับดัก resolv.conf)
- [SSH เข้าเครื่องผ่าน Cloudflare Tunnel (Dropbear)](concepts/ssh-tunnel-dropbear.md) — dropbear userspace + quick tunnel + ProxyCommand + กับดักกุญแจ dropbear↔openssh
- [GitHub Actions เป็น "shell ถาวร" (3 ทอด)](concepts/github-actions-as-shell.md) — repo+workflow_dispatch เป็นเชลล์ถาวรเรียกได้ทุกเมื่อ + กับดัก token copilot (ghu_) สร้าง repo ไม่ได้
- [Antigravity CLI (agy) — ติดตั้ง/login/โมเดล](concepts/antigravity-cli-agy.md) — install.sh + sha512, Google OAuth ผ่าน pty, มีแค่ gemini-4-hydrogen 4 ระดับ + ตั้ง default low
