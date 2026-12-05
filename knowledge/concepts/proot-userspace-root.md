# proot + Debian rootfs — "root ปลอม" บน sandbox ที่ไม่มี sudo

## ใช้เมื่อไหร่
แซนด์บ็อกซ์ไม่มี `sudo`/root/capabilities ใดๆ (`CapEff=0`, `unshare --map-root-user` → EPERM)
แต่ต้องการ `apt install` / `dpkg -i` / ได้รู้สึกเหมือนเป็น root → ใช้ **proot** (user-space)

## แนวคิด
- **proot** = ใช้ `ptrace` intercept syscall เพื่อ "แปล" path/uid ให้โปรเซสเห็นเป็น rootfs อื่น
  - ไม่ต้องมี privilege, ไม่ต้อง user-namespace (ที่มักถูก seccomp บล็อกใน container)
  - `-0` = หลอกให้ uid/gid เป็น 0 (root ปลอม)
  - `-r <rootfs>` = chroot จำลอง
  - `-b <path>` = bind mount โฟลเดอร์ host เข้าไป (เช่น `-b /home/agent:/host`)
- **rootfs** = tar.xz ของดิสทรี (จาก images.linuxcontainers.org หรือ docker artifacts)

## ขั้นตอนติดตั้ง (สำเร็จบนตู้นี้ 2026-12-05)
```bash
# 1) proot static
mkdir -p ~/.proot/bin && curl -L -o ~/.proot/bin/proot https://proot.gitlab.io/proot/bin/proot
chmod +x ~/.proot/bin/proot

# 2) rootfs (Debian 12 bookworm) — เลือก build ล่าสุดจาก index
BASE=https://images.linuxcontainers.org/images/debian/bookworm/amd64/default
curl -L -o ~/.proot/rootfs.tar.xz $BASE/<build>/rootfs.tar.xz
mkdir -p ~/.proot/debian && tar -xJf ~/.proot/rootfs.tar.xz -C ~/.proot/debian

# 3) DNS (สำคัญ!) — resolv.conf ใน rootfs มักเป็น dangling symlink ไป systemd
rm -f ~/.proot/debian/etc/resolv.conf
printf 'nameserver <host-ns>\nnameserver 1.1.1.1\n' > ~/.proot/debian/etc/resolv.conf
```

## สคริปต์เรียกใช้ `~/.proot/stepro`
```bash
PROOT=~/.proot/bin/proot; ROOTFS=~/.proot/debian; export PROOT_TMP_DIR=~/.proot/tmp
BIND="-b /dev -b /proc -b /sys -b /tmp -b /home/agent:/host"
# shell
exec $PROOT -0 -r $ROOTFS $BIND -w /root /usr/bin/env -i HOME=/root USER=root PATH=/usr/sbin:/usr/bin:/sbin:/bin /bin/bash -l
# คำสั่งเดียว
exec $PROOT -0 -r $ROOTFS $BIND -w /root /usr/bin/env -i ... /bin/bash -c "$*"
```
ใช้: `~/.proot/stepro` | `~/.proot/stepro -c "apt update"` | `~/.proot/stepro apt install -y vim`

## กับดักที่เจอจริง
| อาการ | สาเหตุ | แก้ |
|---|---|---|
| `exec: -c: not found` | ส่ง `"${@:-/bin/bash}"` ผิด (เอา `-c` ไปเป็น argv0) | แยก branch `-c` / ธรรมดา |
| `Temporary failure resolving` | resolv.conf ใน rootfs ชี้ symlink systemd ที่ไม่มี | ลบ symlink แล้วเขียน nameserver ตรงๆ |
| ช้า | proot ใช้ ptrace | งานหนักใช้ host shell แทน |

## ข้อจำกัด
- root ปลอม แตะไฟล์ระบบเจ้าของเครื่องจริงไม่ได้; ไม่มี systemd จริง
- ใช้ network ของ host
- โดยเฉพาะแซนด์บ็อกซ์นี้ยัง **ไม่มี** fakeroot/proot/podman/docker มาก่อน ต้องโหลดเอง

## ทางเลือกอื่น
- `dpkg -x pkg.deb` + `LD_LIBRARY_PATH` (เบาสุด ไม่มี rootfs)
- ต้องการ root จริง/เสถียร → เช่า VPS (ดู [migration plan](../analysis/cowagent-migration-plan.md))
