# GitHub private repo เป็น backup ของ workspace + วิธี restore ที่ถูกต้อง

อัปเดต 2026-12-05 — บทเรียนจากการที่บอสพยายาม `git clone` ลงเครื่องจริง (Termux) แล้วพลาด

## Repo
- `phanuphanthcanthrsngsaeng6-hue/cow-workspace` (**private**) ~330 ไฟล์ / ~3 MB
- credential helper: `store --file=~/.cow_secrets/git-credentials` (chmod 600); remote URL ไม่มี token ฝัง
- `.gitignore` กัน: token/pass/rfbauth/`_ed25519`/`*.pem`/`.env`/`providers.env`/`users.json`/`node_modules`/`tmp`/`logs`/`*.db`/`guests`/`memory/long-term`/`remote/secrets`
- ⚠️ `websites/` ถูก push ด้วย (เป็นหน้า public อยู่แล้ว) — **ห้ามวางความลับใต้ `websites/`**
- ⚠️ `MEMBER.md`/`MEMORY.md` มีข้อมูลช่องทางที่เปิดอยู่ → ถ้าจะเปลี่ยน repo เป็น public ต้องลบก่อน

## ก่อน push: 3 ชั้นตรวจ
1. `grep` ความลับใน staged files
2. GitHub Trees API สแกนชื่อไฟล์ (`_ed25519`, `.pem`, `.env`, `users.json`, token)
3. ยิง URL ตรง ๆ ต้องได้ 404 (เช่น `websites/login-system/users.json`)

## กับดักตอน restore (เจอจริง)
| อาการ | สาเหตุ | แก้ |
|---|---|---|
| `fatal: destination path 'cow' already exists and is not an empty directory` | มี `~/cow` เดิมอยู่ | โคลนเป็นโฟลเดอร์อื่น (`cow-repo`) หรือ `git init` + `checkout -f origin/main -- .` (backup ก่อน) |
| `npm error ... Could not read package.json` | รัน `npm install` ที่ `$HOME` ไม่ใช่ใน repo | `cd` เข้าโฟลเดอร์ที่มี `package.json` ก่อน |
| `cannot open remote/migrate-cow.sh` | workspace เดิม (คนละชุด) ไม่มี `remote/` | ชี้ให้ชัดว่าเป็น workspace คนละชุด; ใช้ repo ที่โคลนมา |

## คำสั่งที่ถูก (แนะนำ)
```bash
cd ~
git clone https://<PAT>@github.com/phanuphanthcanthrsngsaeng6-hue/cow-workspace.git cow-repo
cd ~/cow-repo && npm install
```
ทางเลือก: merge เข้า `~/cow` เดิม (backup ก่อน)
```bash
cp -a ~/cow ~/cow.bak.$(date +%s)
cd ~/cow && git init && git remote add origin <url> && git fetch origin
git checkout -f origin/main -- .   # ทับไฟล์ชื่อซ้ำ
npm install
```
หลังโคลน: `mkdir -p ~/.cow_secrets && chmod 700 ~/.cow_secrets` แล้ววาง token/secret เอง (ไม่อยู่ใน repo)

## เกี่ยวข้อง
- [GitHub Actions เป็น shell ถาวร](../concepts/github-actions-as-shell.md)
- [แผนย้ายขึ้นฐานใหม่ (migrate)](../analysis/cowagent-migration-plan.md)
