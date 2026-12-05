# SSH เข้าเครื่องผ่าน Cloudflare Tunnel (Dropbear + quick tunnel + ProxyCommand)

## สรุปสิ่งที่ทำได้ (พิสูจน์แล้ว 2026-12-05)
เข้าถึง shell ของเครื่อง (user `agent`) จากเครื่องบอสผ่าน `ssh ... agent@<host>` ได้จริง
โดย **ไม่ต้องมี public IP** และ **ไม่ต้องเปิด port** — ใช้ Cloudflare quick tunnel

## สถาปัตยกรรม
```
[เครื่องบอส] ssh agent@<host>:443
   └─ ProxyCommand: cloudflared access ssh --hostname <host>   (local client ใช้ cloudflared)
        └─ Cloudflare edge (trycloudflare.com)
             └─ cloudflared tunnel --url tcp://127.0.0.1:2222   (ฝั่งเครื่องเรา)
                  └─ dropbear -p 127.0.0.1:2222 -s -g -w        (SSH server user-space)
                       └─ login เป็น user agent
```

## ทำไมต้อง Dropbear
- แซนด์บ็อกซ์ไม่มี root → ติดตั้ง `openssh-server` ไม่ได้
- **dropbear** = SSH server ขนาดเล็ก compile แล้ว extract .deb (userspace) → รันเป็น user ปกติได้
  - binary: `~/.local/dropbear/usr/sbin/dropbear` + libs `usr/lib/x86_64-linux-gnu` (libtomcrypt/libtommath)
  - ใช้ `LD_LIBRARY_PATH`, ไม่ต้อง root
- ตั้ง `-s` (ปิด password login ทั้งหมด → **publickey เท่านั้น**) + `-w` (ไม่ให้ root login) → ปลอดภัย
  - `-g` = ปิด password login เฉพาะ root (เสริมความปลอดภัยอีกชั้น)

## กุญแจ (สำคัญ)
- Dropbear ใช้กุญแจ format ตัวเอง → ต้องแปลงเป็น OpenSSH ก่อนส่งให้ client:
  ```bash
  dropbearconvert dropbear openssh ~/.ssh_dropbear/boss_id_ed25519  out_openssh
  ```
  ถ้าใช้กุญแจ dropbear ตรงๆ กับ OpenSSH → **`error in libcrypto`** (ฟอร์แมตไม่ตรง)
- authorized key ฝั่ง server: `~/.ssh_dropbear/authorized_keys` (จาก `dropbearconvert` ของกุญแจเดียวกัน)

## กับดักที่เจอจริง
| อาการ | สาเหตุ | แก้ |
|---|---|---|
| `cloudflared: not found` บน Termux | client ยังไม่ติดตั้ง | สคริปต์ `cow-ssh.sh` โหลด static binary ให้ |
| `Exited: String too long` (dbclient ต่อ proxy) | กุญแจฟอร์แมตผิด + proxy handshake | ใช้กุญแจ openssh + ให้ `cloudflared access ssh --url local` แล้วต่อที่ localhost |
| `Load key: error in libcrypto` | ใช้กุญแจ dropbear บน OpenSSH | `dropbearconvert` เป็น openssh ก่อน |
| `Permission denied (publickey)` | authorized_keys ไม่ตรง / path ผิด | ทดสอบด้วย `dbclient -y -y -p 2222 127.0.0.1 -i userkey` (ภายในเครื่องก่อน) |
| tunnel หลุด | quick tunnel ไม่เสถียร | `ssh-watch.sh` + scheduler keepalive ทุก 5 นาที |

## สคริปต์ที่วางไว้
| ไฟล์ | หน้าที่ |
|---|---|
| `remote/ssh/ssh-server.sh` | ฝั่งเครื่องเรา: `start/stop/restart/status/url/config/log` จัดการ dropbear + tunnel + publish URL/คีย์ |
| `remote/ssh/ssh-watch.sh` | keepalive loop 30 วิ |
| `websites/files/cow-ssh.sh` | ฝั่งบอส: ติดตั้ง cloudflared+key อัตโนมัติ (mac/linux/termux) แล้วต่อ SSH |
| `websites/files/ssh_url.txt` | host ปัจจุบัน (client ดึงไปใช้) |
| `websites/files/boss_id_ed25519_ssh.openssh` | private key (format openssh) ให้ดาวน์โหลด |
| `websites/ssh/index.html` | landing page แสดงวิธีใช้ |

## ⚠️ ความปลอดภัย
- quick tunnel host เป็นแบบสุ่มและ **ใครมีลิงก์ก็ต่อได้** → กันด้วย publickey เท่านั้น (ปิด password แล้ว)
- private key ถูก publish บนเว็บสาธารณะ → ถ้าไม่อยากให้รั่ว ควรเปลี่ยนเป็น host key/port-forward แบบลับ
- แนะนำสั้นๆ: เก็บ key อย่างดี, อย่าแชร์ URL กว้าง และ rotate key เป็นระยะ

## ทางเลือกอื่น (ถ้าต้องการเสถียร/ปลอดภัยกว่า)
- Cloudflare Named Tunnel + Access (service token) — host คงที่ ไม่สุ่ม
- `localhost.run` / `serveo` (SSH remote forward): `ssh -R 80:localhost:2222 localhost.run` (ต้องมี ssh client)
- VPS มี root จริง → ดู [migration plan](../analysis/cowagent-migration-plan.md)

## วิธีทดสอบภายในเครื่อง (ไม่ผ่าน tunnel)
```bash
LD_LIBRARY_PATH=~/.local/dropbear/usr/lib/x86_64-linux-gnu \
  ~/.local/dropbear/usr/bin/dbclient -y -y -p 2222 127.0.0.1 \
  -i ~/.ssh_dropbear/boss_id_ed25519 'echo OK:$(id -un)'
```

## 🔴 เหตุการณ์ความปลอดภัย 2026-12-05: private key หลุดผ่าน public dir

**อาการ**: `~/cow/websites/files/` (เปิด public ที่ `https://mkij4ocdoonj.cowagent.page/files/...`)
มี `boss_id_ed25519_ssh`, `boss_id_ed25519_ssh.openssh`, `ssh_url.txt` → ใครมีลิงก์โหลดได้ (HTTP 200 ยืนยันแล้ว)
และ fingerprint ของกุญแจตรงกับที่อยู่ใน `~/.ssh/authorized_keys` → **= เข้าเครื่องได้เลย**

**การแก้ (ทำแล้ว)**:
1. `mkdir -p ~/.cow_secrets && chmod 700` → ย้าย key ไปเก็บเป็น `*.LEAKED.<ts>` (chmod 600)
2. `cow-ssh.sh`: เปลี่ยน `KEY_URL` เป็นว่าง (ไม่ดึงจาก public URL) — ผู้ใช้ต้องวางกุญแจเองที่ `$WORKDIR/boss_id_ed25519`
3. สร้างกุญแจใหม่ `~/.cow_secrets/boss_id_ed25519_new` (ed25519, comment `cow-rotated-YYYYMMDD`)
   → เขียนทับ `~/.ssh/authorized_keys` (backup เก็บที่ `~/.cow_secrets/authorized_keys.backup.<ts>`)
4. ลบ `ssh_url.txt`, ยืนยัน URL เก่า = 404

**บทเรียน / กฎใหม่**:
- ❗ **ห้ามวางไฟล์ `.pem`, `id_*`, `*_rsa`, `*_ed25519`, `users.json`, `.env`, token ใด ๆ ใต้ `~/cow/websites/`** — โฟลเดอร์นี้คืออินเทอร์เน็ต
- ไฟล์ความลับ → `~/.cow_secrets/` (700) หรือ `~/cow/remote/` (ไม่อยู่ใต้ static root)
- ก่อนแชร์ลิงก์ ให้ `curl -o /dev/null -w '%{http_code}'` ทดสอบว่าไม่ใช่ 200

## ช่องทางที่เปิดอยู่จริง (audit 2026-12-05)
| ช่องทาง | bind | สาธารณะ | สถานะ |
|---|---|---|---|
| cloudflared → 6080 (noVNC) | 127.0.0.1 | ✅ trycloudflare | 🔴 VNC **ไม่มีรหัส** (`-nopw`) — ต้องแก้ |
| cloudflared → 8443 (code-server) | 127.0.0.1 | ✅ trycloudflare | 🟡 มีรหัส (plaintext ใน urls.env) |
| 8080 static | **0.0.0.0** | ✅ cowagent.page | 🟡 ต้องคัดไฟล์ก่อนวาง |
| 9899 CowAgent Console | **0.0.0.0** | LAN/container | 🟠 ควร bind 127.0.0.1 |
| 6080 websockify | **0.0.0.0** | ผ่าน tunnel | 🟠 |
| 8742 puter-api | 127.0.0.1 | ❌ | 🟢 |

## ✅ แก้ VNC ให้มีรหัส (ทำแล้ว 2026-12-05)

เดิม: `x11vnc ... -nopw` → tunnel public = ใครมีลิงก์ก็ควบคุมหน้าจอได้

```bash
# 1) สร้างรหัส + ไฟล์ rfbauth (เก็บนอก public dir)
VNC_PASS=$(head -c 18 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c 12)
echo "$VNC_PASS" > ~/.cow_secrets/vnc.pass && chmod 600 ~/.cow_secrets/vnc.pass
LD_LIBRARY_PATH=~/cow/remote/lib ~/cow/remote/bin/x11vnc -storepasswd "$VNC_PASS" ~/.cow_secrets/vnc.rfbauth
chmod 600 ~/.cow_secrets/vnc.rfbauth

# 2) แก้ remote/up.sh: แทน -nopw ด้วย
#    -rfbauth "$HOME/.cow_secrets/vnc.rfbauth"
```
- ที่เก็บ: `~/.cow_secrets/vnc.pass` (รหัสอ่านได้) + `vnc.rfbauth` (8 bytes DES) + สำเนาใน `remote/logs/urls.env` (`VNC_PASS=`)
- noVNC (`websites/vnc/vnc.html`) มีช่องกรอกรหัสอยู่แล้ว — เปิดหน้าเว็บแล้วใส่รหัส
- **ทดสอบด้วย handshake จริง**: ต่อ :5900 → auth type `[2]` (VNC Auth) → ส่ง challenge ที่เข้ารหัสด้วยรหัสผิด = `✗ REJECTED 00000001`, รหัสถูก = `✓ ACCEPTED`
- ⚠️ `websites/index.html` **เปิด public** → อย่าใส่รหัส VNC ลงไปในหน้านั้น (ใส่ได้แค่ใน urls.env)
