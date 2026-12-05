# Kali Linux vs Parrot Security OS — เลือกตัวไหนดี

> Source: โพสต์โซเชียลมีเดีย (Reels/IG) เรื่อง Kali vs Parrot สำหรับ Ethical Hacking — เนื้อหาโพสต์ค่อนข้างสั้น จึงเสริมข้อมูลจริงจากประสบการณ์/ข้อเท็จจริงของทั้งสองดิสโทร

## สรุปสั้น

ทั้งคู่เป็น Debian-based distro ที่ยกเครื่องมือ pentest มาให้ครบ แต่ปรัชญาต่างกัน:
**Kali = มาตรฐานอุตสาหกรรม / เครื่องมือครบที่สุด**, **Parrot = เบา เร็ว เป็นส่วนตัวกว่า**

## Kali Linux 🐉

| ด้าน | รายละเอียด |
|---|---|
| Base | Debian (rolling) — พัฒนาโดย Offensive Security |
| จุดแข็ง | เครื่องมือ 600+ ตัว, อัปเดตไวกว่า, เอกสาร/คอร์ส OSCP ผูกกับ Kali, ชุมชนใหญ่ที่สุด |
| เหมาะกับ | สอบ cert (OSCP/OSWE), งาน pentest มืออาชีพ, คนที่อยากได้ "มาตรฐาน" ที่ทุกคนรู้จัก |
| ข้อสังเกต | ค่า default รันเป็น root (มี `kali-undercover` ช่วยพรางตัว), ค่อนข้างหนักเมื่อเทียบ Parrot |

## Parrot Security OS 🦜

| ด้าน | รายละเอียด |
|---|---|
| Base | Debian (rolling) — พัฒนาโดย ParrotSec team |
| จุดแข็ง | เบา กิน RAM น้อย, มีรุ่น Home/Studio/Security, เน้น privacy (มี Tor, AnonSurf, MAC changer), มีเครื่องมือ forensics/development เพิ่ม |
| เหมาะกับ | เครื่องสเปกต่ำ/VM, สาย privacy & forensics, คนที่อยากได้ระบบที่ใช้ทำงานประจำได้ด้วย |
| ข้อสังเกต | ชุมชนเล็กกว่า, บางเครื่องมือ/คู่มืออ้างอิง Kali ยังไม่ครบ |

## เกณฑ์ตัดสินใจ (ของจริง)

- **อยากสอบ cert / ทำงานสายPentest องค์กร** → Kali
- **เครื่องสเปกต่ำ / สาย forensic & anon / ใช้เป็น daily driver** → Parrot
- **อยากเรียนรู้จริง ๆ** → ไม่สำคัญเท่าเครื่องมือที่ใช้คล่อง: Nmap, Burp, Metasploit, Wireshark ใช้ได้ทั้งคู่
- ทั้งคู่รันใน VM/Docker/WSL ได้ → ติดตั้งคู่กันได้ ไม่ต้องเลือก

## Key Points

- คำตอบ "ตัวไหนดีกว่า" ไม่มีจริง — ขึ้นกับงานและสเปกเครื่อง
- Kali ได้เปรียบเรื่อง ecosystem/เอกสาร; Parrot ได้เปรียบเรื่องน้ำหนักและ privacy
- เครื่องมือแกนกลางเหมือนกัน (Nmap, Metasploit, Burp Suite, Wireshark, Aircrack-ng)
- ใช้บน VM หรือ live USB จะปลอดภัยกว่า dual-boot สำหรับมือใหม่

## Related

- [CowAgent — โครงสร้างการติดตั้ง & พอร์ต](../concepts/cowagent-install-layout.md) — บริบทเครื่องที่รันงานนี้ (ไม่เกี่ยวกับ pentest โดยตรง แต่เป็นสภาพแวดล้อมที่ใช้ทดลอง)

## ผลติดตั้งจริง (2026-12-05, sandbox Debian 11 ไม่มี root)

ติดตั้งทั้งคู่แบบ **proot rootfs** สำเร็จ:

| | Kali Rolling | Parrot 7.5 (echo) |
|---|---|---|
| Image | LXC images.linuxcontainers.org | Docker Hub `parrotsec/core:7.5` |
| ขนาดบนดิสก์ | 497 MB (183 pkgs) | 644 MB (213 pkgs) |
| Startup | ~33 ms | ~32 ms |
| APT | kali-rolling ✓ | deb.parrot.sh echo ✓ |
| nmap | 7.991 (kali1) | 7.95 |
| metasploit | 6.5.9-0kali1 | 6.5.8-0parrot1 |

- เข้าใช้: `~/.proot/stepkali`, `~/.proot/step-parrot` (สคริปต์ proot เดียวกับ [proot-userspace-root](../concepts/proot-userspace-root.md))
- ทดสอบ `nmap -sT scanme.nmap.org` ได้ผลเหมือนกันทั้งคู่
- ⚠️ raw socket (`-sS`) ใช้ไม่ได้: container ไม่มี CAP_NET_RAW → ต้องใช้ connect scan
- ⚠️ ไม่มี systemd ใน proot → service (เช่น postgresql ของ msf) start มือ
- Docker layer extraction: ต้องขอ token จาก auth.docker.io แล้วดึง blob จาก registry-1.docker.io/v2/parrotsec/core/blobs/<digest>
- หน้าเว็บสรุป: https://mkij4ocdoonj.cowagent.page/kali-vs-parrot/index.html
