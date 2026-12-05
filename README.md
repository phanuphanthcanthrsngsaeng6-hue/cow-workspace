# cow-workspace

CowAgent workspace — soul, memory, knowledge base, tools และชุดตั้งค่า remote
(สำรองอัตโนมัติจากเครื่อง sandbox)

## โครงสร้าง

```
AGENT.md      # soul / persona ของ agent
USER.md       # ข้อมูลผู้ใช้ (static)
RULE.md       # กติกาการทำงานใน workspace
MEMORY.md     # long-term memory index
memory/       # บันทึกรายวัน
knowledge/    # knowledge base (index.md = สารบัญ)
skills/       # skills ที่ใช้งาน
tools/        # cowchat, agy wrapper ฯลฯ
remote/       # สคริปต์ remote desktop / tunnel / ssh bridge
websites/     # หน้าเว็บที่แชร์ผ่าน public URL
```

## โคลนลงเครื่องใหม่

```bash
git clone https://github.com/phanuphanthcanthrsngsaeng6-hue/cow-workspace.git cow
cd cow
```

> repo เป็น **private** — ต้องล็อกอินด้วยบัญชี `phanuphanthcanthrsngsaeng6-hue`
> (หรือใช้ PAT: `git clone https://<TOKEN>@github.com/phanuphanthcanthrsngsaeng6-hue/cow-workspace.git`)

## สิ่งที่ **ไม่** อยู่ใน repo (by design)

ไฟล์เหล่านี้ถูกกันด้วย `.gitignore` เพราะเป็นความลับ/ข้อมูลรันไทม์:

| ไม่มีใน repo | อยู่ที่ไหน | วิธีเอากลับ |
|---|---|---|
| `~/.puter_token` | นอก workspace | สร้างใหม่ด้วย `puter-api` login flow |
| `~/.cow_gh_token` | นอก workspace | GitHub device flow |
| `remote/secrets/` (mega.env, ssh key) | เครื่องเดิม | คัดลอกมือ |
| `config/providers.env` | เครื่องเดิม | ใส่ API key ใหม่ |
| `node_modules/`, `tmp/`, `logs/`, `*.db` | – | ติดตั้ง/สร้างใหม่ |

## หลังโคลน: กู้คืนสภาพแวดล้อม

```bash
npm install                                  # dependencies ของ workspace
mkdir -p ~/.cow_secrets && chmod 700 ~/.cow_secrets   # ที่เก็บความลับ
sh remote/migrate-cow.sh import               # (ถ้ามี tarball สำรอง)
```

## หมายเหตุความปลอดภัย

- ❌ ห้ามวางไฟล์ `.pem`, `id_*`, `*_ed25519`, `users.json`, `.env`, token ใด ๆ ใต้ `websites/`
  เพราะโฟลเดอร์นั้นถูกเสิร์ฟเป็น public บนอินเทอร์เน็ต
- ไฟล์ความลับ → `~/.cow_secrets/` (chmod 700) หรือ `remote/secrets/` (ถูก gitignore แล้ว)
