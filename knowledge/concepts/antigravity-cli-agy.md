# Antigravity CLI (agy) — ติดตั้ง + login + โมเดลประหยัดสุด

Google Antigravity CLI — coding agent แบบ CLI (เหมือน Claude Code/Gemini CLI) แจกฟรีผ่าน Google account

## ติดตั้ง
```bash
curl -fsSL https://antigravity.google/cli/install.sh | bash
# หรือกำหนด dir เอง
curl -fsSL https://antigravity.google/cli/install.sh | bash -s -- --dir ~/bin
```
- ตัวติดตั้ง: ตรวจ OS/arch (linux_amd64 / arm64 / musl / darwin / android) → ดึง manifest จาก
  `https://antigravity-cli-auto-updater-974169037036.us-central1.run.app/manifests/<platform>.json`
  → download + verify **sha512** → แตกไฟล์เป็น `antigravity` → copy เป็น `~/.local/bin/agy` → รัน `agy install`
- ขนาด ~304MB (native binary, Go)
- **ทำงานได้บน Debian 11 / glibc 2.31** (ไม่ต้อง root, userspace ทั้งหมด)
- `agy install` แค่เติม PATH ใน shell profile; ถ้า PATH ไม่มีจะเตือนแต่ไม่ fail

## Login (headless / ไม่มี GUI)
- รัน `agy` เปล่าจะเปิด TUI: เลือก `1. Google OAuth` หรือ `2. Use a Google Cloud project`
- เลือก OAuth → แสดง **authorization URL** (PKCE: `code_challenge` + `state`, redirect `https://antigravity.google/oauth-callback`)
- เปิด URL ในเบราว์เซอร์ → allow → ได้ `code` (หน้าจะขอ "paste the authorization code")
- วาง code กลับใน TUI → onboarding (UI theme → TOS/data-use checkbox → Done)
- credential เก็บที่ `~/.config/antigravity/credential-user-scope` (ไฟล์สั้นๆ, ยังไม่ใช่ token จริงในรอบแรก)
- **บนเครื่องไม่มี GUI**: ขับ TUI ผ่าน pty + fifo (ดู `~/cow/tmp/agy-login-driver.py`): pty.fork + `BROWSER=true` + อ่าน log, ส่ง keystroke ผ่าน fifo

## โมเดล
`agy models` → มีแค่ 4 ตัว (Gemini 4 Hydrogen ตามระดับ effort):
```
gemini-4-hydrogen-xhigh
gemini-4-hydrogen-high      (ค่าเริ่มต้น)
gemini-4-hydrogen-medium
gemini-4-hydrogen-low       ← ประหยัดสุด
```
- **ไม่มีโมเดลค่ายอื่น** (Claude/GPT/Qwen ไม่มี) — ต่างจาก puter-api
- โควตา: `agy usage` → "Gemini Models / Weekly Limit Remaining" (weekly window)
- โมเดลฟรีหลายค่าย → ใช้ [puter-api](puter-free-models.md) แทน

## ตั้ง default = ประหยัดสุด
`~/.config/antigravity/settings.json`
```json
{ "model": "gemini-4-hydrogen-low" }
```
⚠️ `effort` **ไม่ใช่** key ของ settings.json (ใส่แล้ว `unknown setting "effort"`) → ใช้ flag `--effort low|medium|high|xhigh|max` ต่อคำสั่ง
⚠️ `--settings '{"model":"bogus"}'` ไม่ error (ไม่ validate ชื่อโมเดล) แต่ `--settings '{"bogusKey":1}'` error → ใช้ตรวจชื่อ key ได้

## การใช้งาน
```bash
agy -p "คำถาม"                      # print mode (non-interactive)
agy -p "..." --model gemini-4-hydrogen-low --effort low
agy -i "..."                        # prompt-interactive
agy -p "..." --mode accept-edits --dangerously-skip-permissions   # agent แก้ไฟล์เอง
agy -p "..." --output-format stream-json --input-format stream-json  # NDJSON หลาย turn
agy models | agy usage | agy changelog | agy update
agy mcp add|remove|list              # MCP servers
agy plugin install|list              # plugins
agy acp                              # Agent Client Protocol (stdio) ใช้ต่อกับ editor
agy remote-control start|status|stop # เชื่อม web/mobile
agy conversations list|clean|compact
```
- flag ที่มีประโยชน์: `--sandbox` (จำกัด terminal), `--add-dir` (เพิ่ม workspace dir, ซ้ำได้), `--json-schema` (บังคับ structured output), `--project` / `--new-project`

## ในเครื่องนี้
- binary: `~/.local/bin/agy` v1.5.25 ; PATH อยู่ใน `~/.bashrc`
- wrapper: `bash ~/cow/tools/agy-low.sh -p "..."` (บังคับ `--model gemini-4-hydrogen-low`)
- doc: `~/cow/tools/README-agy.md`

## เกี่ยวข้อง
- [Puter — โมเดลฟรี](puter-free-models.md) — ทางเลือกโมเดลฟรีหลายค่าย
- [Groq เป็น provider ฟรี](groq-as-model-provider.md)
