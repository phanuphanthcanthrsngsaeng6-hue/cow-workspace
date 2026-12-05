# LabEx — Your First Linux Lab (Quick Start with Linux)

- **URL**: https://labex.io/labs/linux-your-first-linux-lab-270253?course=quick-start-with-linux&skilltree=linux
- **แพลตฟอร์ม**: LabEx (Guided Lab — มี VM ในเบราว์เซอร์ + คำสั่งทีละขั้น, session 60 นาที, Pro ต่อเวลาได้ +1 ชม.)
- **Course / Skill tree**: Quick Start with Linux → Linux
- **ระดับ**: Beginner / บทแรกของสาย Linux
- **วันที่บันทึก**: 2026-12-05

## เนื้อหา lab (ตามที่หน้าเว็บเปิดเผย)
บทนำกล่าวว่า lab นี้เป็น "getting feet wet" กับ Linux ครอบคลุม:
1. โปรแกรมคลาสสิก **"Hello, World!"** → คำสั่ง `echo`
2. คำสั่งพื้นฐานเพื่อดูตัวตนผู้ใช้ → `whoami`, `id`

รูปแบบการสอน: กด **Continue** หรือไอคอน VM ทางซ้ายเพื่อเริ่ม lab แล้วทำตามขั้นตอนทีละสเต็ปใน terminal ของ VM

> หมายเหตุ: เนื้อหาสเต็ปที่เหลือถูกล็อกด้วย login ("🔒 Please log in to continue your hands-on learning journey") — หน้าเว็บสาธารณะเห็นแค่ Introduction

## คำสั่งที่ต้องรู้ (สรุปเชิงความรู้)
| คำสั่ง | หน้าที่ | ตัวอย่างผลลัพธ์ |
|---|---|---|
| `echo` | พิมพ์ข้อความ/ค่าตัวแปรออก stdout | `echo "Hello, World!"` → `Hello, World!` |
| `whoami` | แสดงชื่อผู้ใช้ปัจจุบัน (effective user) | `agent` |
| `id` | แสดง uid/gid + groups ทั้งหมด | `uid=999(agent) gid=999(agent) groups=999(agent)` |

### จุดสังเกต
- `whoami` = แค่ชื่อ, `id` = ข้อมูลครบ (uid, gid, supplementary groups) → ใช้ `id` เมื่อต้องตรวจสิทธิ์จริง
- `echo` ใน shell เป็นทั้ง builtin และมี `/bin/echo`; ใช้ `$?`, `$USER`, `$HOME` ร่วมได้
- ทดสอบบนเครื่อง agent เอง (Debian 11, non-root) ให้ผลตรงตามคาด

## ประโยชน์ / การนำไปใช้
- เป็น baseline ของทุกหลักสูตร Linux: ยืนยันว่า shell ทำงาน + รู้ว่าตัวเองเป็น user ไหน มีสิทธิ์แค่ไหน (สำคัญมากใน container/sandbox ที่ส่วนใหญ่เป็น non-root)
- ต่อยอดไปบทถัดไปของ course: navigation (`ls`, `cd`, `pwd`), file ops (`cp`, `mv`, `rm`), permissions (`chmod`, `chown`)

## ลิงก์ที่เกี่ยวข้อง
- [CowAgent — โครงสร้างการติดตั้ง & พอร์ต](../concepts/cowagent-install-layout.md)
