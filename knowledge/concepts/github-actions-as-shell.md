# GitHub Actions เป็น "shell ถาวร" (3 ทอด)

## แนวคิด
แซนด์บ็อกซ์นี้ไม่ stable และไม่ควรใช้เชลล์ตัวเองเป็นสมองหลัก →
ใช้ **GitHub Actions runner** เป็นเชลล์ถาวรที่เรียกใช้ได้ทุกเมื่อ (มีที่อยู่ถาวร ไม่ต้องมี URL สุ่ม)

## 3 ทอด
```
ทอด 1  boss terminal (browser / ssh)
  │
ทอด 2  Cloudflare tunnel → code-server  (ต้องแก้ CA: SSL_CERT_FILE)
  │
ทอด 3  GitHub Actions runner = shell ถาวร
       private repo + workflow_dispatch → รันคำสั่ง → commit ผลลัพธ์กลับ
```

## องค์ประกอบ (สร้างจริง 2026-12-05)
| ส่วน | ค่า |
|---|---|
| Token | `~/.cow_gh_token` (chmod 600, scope `repo workflow gist read:user`) — GitHub **device flow** |
| Repo | `phanuphanthcanthrsngsaeng6-hue/cow-shell-bridge` (private) |
| Workflow | `.github/workflows/shell.yml` (workflow_dispatch: inputs cmd, req_id) |
| เรียกใช้ | `~/cow/remote/ssh/gh-shell.sh "cmd"` (มี `-w` รอนาน 10 นาที) |
| ผลลัพธ์ | commit ไปที่ `out/<req_id>.txt` (rc, runner, output) |

## วิธีเรียก
```bash
bash ~/cow/remote/ssh/gh-shell.sh "uname -a; python3 --version"
bash ~/cow/remote/ssh/gh-shell.sh -w "sleep 30; echo done"
```

## กับดัก
- **Token ของ copilot-api (`ghu_`) ใช้ไม่ได้** — scope ว่าง → อ่านได้แต่สร้าง repo/gist = 403 `Resource not accessible by integration`
- ต้อง authorize ผ่าน device flow (client_id ของ GitHub CLI `178c6fc778ccc68e1d6a`) ให้ scope `repo workflow gist`
- Actions dispatch ต้องมี workflow อยู่บน `main` ก่อน (`PUT /contents/.github/workflows/...`)
- ผลลัพธ์คืนผ่าน git commit ในตัว repo (ไม่ต้องเปิด public) → ดึงด้วย Contents API + base64 decode
- **อย่า poll ถี่** — ถ่างเป็น 10 วิ (run ใช้ ~40-90 วิ) ประหยัด token/เวลา

## ใช้ทำอะไรได้
- shell ถาวรที่รันได้แม้แซนด์บ็อกซ์ตาย/ย้าย
- build/test/compile บน x86_64 จริง (2 vCPU, Ubuntu, Python 3.14, root ได้)
- cron ผ่าน `schedule:` ถ้าต้องการ periodic

## ข้อจำกัด
- ฟรี 2,000 นาที/เดือน (private repo) — public = ไม่จำกัด
- 1 run ≈ 40-90 วิ (cold start) → ไม่เหมาะงาน interactive เร็ว ๆ
- ไม่มี network กลับเข้าแซนด์บ็อกซ์ (เป็น one-way call ออก)

## เกี่ยวข้อง
- [SSH ผ่าน Cloudflare Tunnel](ssh-tunnel-dropbear.md) — ทอด 2
- [CowAgent migration plan](../analysis/cowagent-migration-plan.md)
