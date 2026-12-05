# CowAgent — โครงสร้างการติดตั้ง & พอร์ต (เครื่องนี้)

> บันทึกจาการสำรวจเครื่อง sandbox นี้ (CowAgent v2.3.0, install_kind = managed, docker)
> วันที่: 2026-12-05

## ที่ตั้งไฟล์หลัก

| ส่วน | Path | หมายเหตุ |
|---|---|---|
| ตัวโปรแกรม (code) | `/app` | git checkout @ `7e7f68e8`, รันโดย PID 9 (`python app.py`), cwd=/app, เขียนได้ |
| Workspace (agent data) | `/home/agent/cow` | env `AGENT_WORKSPACE`; AGENT.md, memory/, skills/, knowledge/, websites/ |
| Data root (config) | `/home/agent/.cow` | env `COW_DATA_DIR`; config.json, device/, run.log |
| Entrypoint | `/entrypoint.sh` | รัน app.py ด้วย `python app.py` (0 args → ไม่มี `--port` flag) |
| Storage ถาวร | `/home/agent` (NFS PVC 80G) | รอดข้าม container rebuild |

## พอร์ตที่ใช้อยู่ (ใครเปิด)

| พอร์ต | บริการ | process |
|---|---|---|
| **9899** | **Web Console ของ CowAgent** (แชท+API) | `python app.py` (PID 9) |
| 8080 | หน้า index "Remote Access" + static `websites/` สาธารณะ | (ตัวเสิร์ฟไม่ชัด แต่เนื้อหามาจาก `~/cow/websites`) |
| 5900 | x11vnc (VNC, localhost) | `~/cow/remote/bin/x11vnc` |
| 6080 | noVNC (websockify) | `websockify` |
| 8443 | code-server (VS Code) | code-server node |
| 8742 | puter-api (OpenAI-compatible) | `node src/server.js` |

Public: `https://mkij4ocdoonj.cowagent.page` (→ 8080, เวิร์ก), `https://mkij4ocdoonj-chat.cowagent.page` (→ 9899, **404 ทุก path** ในตอนนี้)

## กลไก Config (สำคัญ)

- `config.json` อยู่ที่ `COW_DATA_DIR` = `/home/agent/.cow/config.json`
- **env override มีอำนาจสูงกว่า**: ตอน boot มีการ inject
  - `WEB_PUBLIC_URL=https://mkij4ocdoonj-chat.cowagent.page` → override `web_public_url`
  - `WEBSITES_BASE_URL=https://mkij4ocdoonj.cowagent.page` → override `websites_base_url`
  - `WEB_PORT=9899` → override `web_port`
  - (มาจาก `config.py` loop: env ชื่อ lowercase = key ใน available_setting)
- แก้ค่าใน config.json ได้ แต่ **env จะทับตอน start** ถ้าจะให้มีผลจริงต้องแก้ env (ระดับ platform) หรือ start app เองพร้อม env ที่ตั้ง

## ความหมายของ 2 URL

- `web_public_url` — ใช้ใน API examples, share links, embed code (ที่อยู่ที่ผู้ใช้เห็น)
- `websites_base_url` — public URL prefix ที่ static server โชว์ `websites/` dir (ใช้ทำ published file links)
- Console API `GET /api/file?path=<abs>` เสิร์ฟไฟล์ได้ auth-gated → ใช้เป็น static server ผ่านพอร์ต 9899 ได้

## คำสั่ง/เครื่องมือที่ใช้สำรวจ (ในเครื่องนี้)
- ไม่มี `ss`/`netstat`/`ps` → map พอร์ตด้วยการอ่าน `/proc/net/tcp` + `/proc/*/fd`
- ไม่มี `pgrep`/`pkill` → ใช้ `~/cow/remote/bin/proc.py`
- `ls /proc/*/cmdline` ใช้ glob ไม่ได้ (ต้อง `ls /proc | grep`)

## อ้างอิง
- `docs/channels/web.mdx` — อธิบาย web_public_url
- `/app/config.py` — available_setting + env override loop (บรรทัด ~670)
