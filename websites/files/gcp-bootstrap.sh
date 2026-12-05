#!/usr/bin/env bash
# ══════════════════════════════════════════════════════════════════════════
# gcp-bootstrap.sh — ตั้งค่า GCP e2-micro ให้พร้อมเป็นฐาน CowAgent
# ใช้:  curl -fsSL <URL> | bash    (หรือ bash gcp-bootstrap.sh)
# เหมาะกับ: Ubuntu 22.04/24.04 LTS, RAM 1GB → ต้องมี swap
# ══════════════════════════════════════════════════════════════════════════
set -euo pipefail

log()  { printf "\033[1;36m[%s]\033[0m %s\n" "$(date +%T)" "$*"; }
warn() { printf "\033[1;33m[!]\033[0m %s\n" "$*"; }

# --- root check ---
if [ "$(id -u)" != "0" ]; then
  if command -v sudo >/dev/null; then SUDO="sudo"; else
    echo "ต้องรันด้วย root/sudo"; exit 1; fi
else SUDO=""; fi

# --- 1. RAM check + swap ---
RAM_MB=$(awk '/MemTotal/{print int($2/1024)}' /proc/meminfo)
log "RAM: ${RAM_MB} MB"
if [ "$RAM_MB" -lt 2000 ]; then
  if ! swapon --show 2>/dev/null | grep -q .; then
    log "RAM < 2GB → สร้าง swap 2GB..."
    $SUDO fallocate -l 2G /swapfile || $SUDO dd if=/dev/zero of=/swapfile bs=1M count=2048
    $SUDO chmod 600 /swapfile
    $SUDO mkswap /swapfile
    $SUDO swapon /swapfile
    grep -q '/swapfile' /etc/fstab || echo '/swapfile none swap sw 0 0' | $SUDO tee -a /etc/fstab >/dev/null
    # ลด tendency สลับบ่อยเกิน
    $SUDO sysctl -w vm.swappiness=10
    grep -q 'vm.swappiness' /etc/sysctl.conf || echo 'vm.swappiness=10' | $SUDO tee -a /etc/sysctl.conf >/dev/null
    log "swap พร้อม: $(free -h | awk '/Swap/{print $2}')"
  else
    log "มี swap อยู่แล้ว"
  fi
else
  log "RAM ≥ 2GB — ข้าม swap"
fi

# --- 2. อัปเดต + แพ็กเกจพื้นฐาน ---
log "อัปเดตระบบ + ติดตั้งพื้นฐาน..."
export DEBIAN_FRONTEND=noninteractive
$SUDO apt-get update -qq
$SUDO apt-get upgrade -y -qq
$SUDO apt-get install -y --no-install-recommends \
  ca-certificates curl gnupg git jq unzip rsync \
  python3 python3-pip python3-venv \
  ufw ffmpeg
# เครื่องมือ remote desktop (ถ้าต้องการ VNC เหมือนเดิม)
$SUDO apt-get install -y --no-install-recommends xvfb x11vnc novnc websockify 2>/dev/null || \
  warn "ข้าม remote-desktop packages"

# --- 3. Docker ---
if ! command -v docker >/dev/null; then
  log "ติดตั้ง Docker..."
  curl -fsSL https://get.docker.com | $SUDO sh
  $SUDO usermod -aG docker "${SUDO_USER:-$USER}" 2>/dev/null || true
else log "Docker มีอยู่แล้ว"; fi

# --- 4. Node 22 ---
if ! command -v node >/dev/null || [ "$(node -v | sed 's/v\([0-9]*\).*/\1/')" -lt 20 ]; then
  log "ติดตั้ง Node.js 22..."
  curl -fsSL https://deb.nodesource.com/setup_22.x | $SUDO -E bash - >/dev/null
  $SUDO apt-get install -y nodejs
else log "Node: $(node -v)"; fi

# --- 5. cloudflared (tunnel ฟรี ไม่ต้องมี inbound IP) ---
if ! command -v cloudflared >/dev/null; then
  log "ติดตั้ง cloudflared..."
  ARCH=$(dpkg --print-architecture)
  curl -fsSL -o /tmp/cloudflared.deb \
    "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-${ARCH}.deb"
  $SUDO dpkg -i /tmp/cloudflared.deb && rm -f /tmp/cloudflared.deb
else log "cloudflared มีอยู่แล้ว"; fi

# --- 6. Firewall (ufw) ---
log "ตั้ง firewall..."
$SUDO ufw allow 22/tcp >/dev/null 2>&1 || true
$SUDO ufw allow 80/tcp >/dev/null 2>&1 || true
$SUDO ufw allow 443/tcp >/dev/null 2>&1 || true
yes | $SUDO ufw enable >/dev/null 2>&1 || true

# --- 7. puter-api (ถ้าต้องใช้) ---
log "ติดตั้ง puter-api..."
$SUDO npm install -g @npcoder/puter-api 2>/dev/null || warn "puter-api ติดตั้งไม่สำเร็จ (ต้องมี node)"

log "เสร็จ ✅ ฐานพร้อมสำหรับ 'bash migrate-cow.sh import'"
echo
echo "──────────────────────────────────────────────"
echo "สรุปสภาพเครื่อง:"
free -h | head -3
echo
echo "ต่อไป: ย้ายสแตกขึ้นมา"
echo "  scp cow-migrate.tar.gz cow-migrate-secrets.tar.gz ubuntu@<IP>:~/"
echo "  bash migrate-cow.sh import"
echo
echo "หรือถ้าไม่ใช้ External IP — เปิด tunnel ได้เลย:"
echo "  cloudflared tunnel --url http://127.0.0.1:8742"
echo "──────────────────────────────────────────────"
