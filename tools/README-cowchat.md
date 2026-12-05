# cowchat — CLI แบบ agy เรียกใน cow

Backend = **Antigravity CLI (`agy`)** → Gemini 4 Hydrogen (ไม่เกี่ยวกับ puter)

## ใช้
```bash
cowchat "คำถาม"              # ถามเดียวจบ — default gemini-4-hydrogen-low (ประหยัดสุด)
cowchat -c "คำถาม"           # คุยต่อ (agy --continue)
cowchat -i "คำถาม"           # interactive
COW_MODEL=gemini-4-hydrogen-medium cowchat "..."   # เปลี่ยนโมเดลชั่วคราว
```

โมเดล: `gemini-4-hydrogen-low|medium|high|xhigh` (โควตา Gemini weekly)

## ไฟล์
- `~/cow/tools/cowchat` — wrapper
- backend `agy` ที่ `~/.local/bin/agy` (login Google แล้ว)
