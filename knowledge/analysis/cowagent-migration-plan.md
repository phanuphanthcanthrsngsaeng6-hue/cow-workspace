# CowAgent — แผนย้ายขึ้นฐานใหม่ (migrate)

> Source: จัดทำจากสแตกจริงในแซนด์บ็อกซ์ 2026-12-05 — สคริปต์ `~/cow/remote/migrate-cow.sh`

## หลักการ
สแตกปัจจุบันซับซ้อนเพราะ **ไม่มี root** ตอนย้ายไปฐานใหม่ (root + Docker + systemd) งานจะ **เรียบง่ายลง**: เปลี่ยนจาก "แตก tarball + LD_LIBRARY_PATH" → `apt install` / `docker compose` / `systemd`

**ทุกอย่างอยู่ใต้ `~/cow`** (~20MB) + ความลับแยก (`~/.puter_token`, `~/.cow/config.json`)

## 2 คำสั่ง
```bash
# 1) บนฐานเดิม
bash ~/cow/remote/migrate-cow.sh export
#   → ~/cow-migrate.tar.gz        (ข้อมูล ~3.7MB, ไม่มีความลับ)
#   → ~/cow-migrate-secrets.tar.gz (ความลับ 8KB, chmod 600)

# 2) ย้ายขึ้นฐานใหม่
scp ~/cow-migrate.tar.gz ~/cow-migrate-secrets.tar.gz user@NEW_HOST:~/

# 3) บนฐานใหม่
bash migrate-cow.sh import
```

## สิ่งที่ export เก็บ / ตัด
| เก็บ | ตัด (สร้างใหม่ได้) |
|---|---|
| workspace ทั้งหมด (AGENT/USER/RULE/MEMORY, knowledge, memory, skills, subagents, websites, scheduler, remote/*.sh, tmp/*.sh) | `node_modules/`, `__pycache__/`, `.git/` |
| `~/.cow/config.json` → `config/cow-config.json` | `remote/logs/*`, `tmp/*.log`, `tmp/bak/` |
| **MANIFEST.txt** (os, glibc, node, py, ports, npm packages, scheduler tasks) | |

**secrets.tgz** เก็บเฉพาะ: `~/.puter_token`, `server.js` (puter-api ที่แพตช์แล้ว), copilot `auth*.json`

## สิ่งที่ import ทำบนฐานใหม่
1. กู้ workspace → `~/cow`, config → `~/.cow/config.json`
2. กู้ `~/.puter_token` (chmod 600)
3. ติดตั้ง (ถ้ามี root): python3/pip/git/ffmpeg/**xvfb/x11vnc/novnc/websockify**/jq + **Docker** (get.docker.com) + **Node 22**
4. patch `server.js` ให้ใช้ `PUTER_API_TOKEN` (ข้าม browser sign-in)
5. สร้าง **systemd unit** `puter-api.service` (EnvironmentFile `~/.puter_token.env`, Restart=always) — ดีกว่า supervisor/pidfile แบบเดิม

## จุดที่ต้องปรับเองหลังย้าย (สแตกเดิมพึ่งพาเฉพาะแซนด์บ็อกซ์)
| เดิม | บนฐานใหม่ควรเป็น |
|---|---|
| userspace code-server (`~/.local/code-server-app`) | ติดตั้ง package จริง หรือ docker |
| cloudflared quick tunnel (`trycloudflare.com`) | tunnel แบบถาวร หรือ nginx + certbot |
| LD_LIBRARY_PATH hack | apt/docker ตรงๆ |
| supervisor pidfile | systemd |
| Debian 11 / glibc 2.31 | Ubuntu 22.04/24.04 หรือ Debian 12 (glibc ใหม่) |

## Related
- [หาฐานใหม่แทนแซนด์บ็อกซ์เดิม](replace-sandbox-base.md) — วิเคราะห์ข้อจำกัด + ตัวเลือกฐาน
- [CowAgent — โครงสร้างการติดตั้ง & พอร์ต](../concepts/cowagent-install-layout.md) — พอร์ต/โครงสร้าง
