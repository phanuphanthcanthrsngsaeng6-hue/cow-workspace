# Antigravity CLI (agy) — ตั้งค่าประหยัดสุด

## ติดตั้ง (ทำแล้ว)
```bash
curl -fsSL https://antigravity.google/cli/install.sh | bash
```
- binary: `~/.local/bin/agy` v1.5.25 (304MB, native, รันได้บน Debian 11 / glibc 2.31)
- `~/.local/bin` อยู่ใน `~/.bashrc` แล้ว

## Login (ทำแล้ว)
- Google OAuth, credential เก็บที่ `~/.config/antigravity/credential-user-scope`
- โควตา: Gemini Models weekly limit (ตอน login เหลือ 99%)

## โมเดลที่รองรับ (มีแค่ 4 ตัว — Gemini 4 Hydrogen)
`gemini-4-hydrogen-xhigh` / `high` / `medium` / `low`

เลือกตัวประหยัดสุด = `gemini-4-hydrogen-low`

## ค่าเริ่มต้น (ตั้งไว้แล้ว)
`~/.config/antigravity/settings.json`
```json
{ "model": "gemini-4-hydrogen-low" }
```
> หมายเหตุ: key `effort` ไม่ใช่ setting ของ settings.json (ใส่แล้ว error)
> ใช้ flag `--effort low` ต่อคำสั่งแทน

## วิธีเรียก
```bash
# ผ่าน wrapper ใน cow
bash ~/cow/tools/agy-low.sh -p "คำถาม"

# ตรงๆ
agy -p "คำถาม" --model gemini-4-hydrogen-low --effort low
agy -i "..."                      # interactive
agy models | agy usage | agy changelog
agy -p "งานยาว" --mode accept-edits --dangerously-skip-permissions   # agent แก้ไฟล์เอง
```

## ข้อจำกัด
- ไม่รองรับโมเดลค่ายอื่น (Claude/GPT/Qwen) — ล็อกกับ Gemini 4 Hydrogen
- โมเดลฟรีหลายค่าย → ใช้ puter-api แทน (961 models / 22 ฟรีจริง)
