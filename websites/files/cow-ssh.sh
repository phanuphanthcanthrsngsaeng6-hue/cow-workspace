#!/usr/bin/env bash
# ============================================================
#  cow-ssh.sh — เชื่อมต่อ SSH เข้าเครื่องของบอสจากเครื่องตัวเอง
#  ใช้ได้บน macOS / Linux / Termux (Android) — ติดตั้ง cloudflared ให้อัตโนมัติ
#
#  ใช้:  bash cow-ssh.sh              # เชื่อมต่อ shell
#        bash cow-ssh.sh "uptime"     # รันคำสั่งเดียว
#        bash cow-ssh.sh --setup      # เตรียมอย่างเดียว (โหลด cloudflared + key)
#        bash cow-ssh.sh --config     # พิมพ์ ~/.ssh/config
# ============================================================
set -u

# --- ตั้งค่า (แก้ได้) ---
KEY_URL="${COW_KEY_URL:-}"   # ไม่มี public URL แล้ว — วางกุญแจไว้ที่ $WORKDIR/boss_id_ed25519 เอง
URL_FILE="${COW_URL_FILE:-}"      # ถ้ารู้ host ตรง ๆ ใส่ได้ เช่น cow.xyz.trycloudflare.com
WORKDIR="${COW_SSH_DIR:-$HOME/.cow-ssh}"
KEYFILE="$WORKDIR/boss_id_ed25519"
CF="$WORKDIR/cloudflared"

c_green() { printf '\033[32m%s\033[0m\n' "$*"; }
c_red()   { printf '\033[31m%s\033[0m\n' "$*"; }
c_dim()   { printf '\033[2m%s\033[0m\n' "$*"; }

# --- ตรวจชนิดเครื่อง ---
detect_platform() {
  OS=$(uname -s)
  ARCH=$(uname -m)
  case "$OS" in
    Linux)
      if [ -n "${TERMUX_VERSION:-}" ] || [ -d /data/data/com.termux ]; then
        PLATFORM=termux
      else
        PLATFORM=linux
      fi ;;
    Darwin) PLATFORM=darwin ;;
    *) PLATFORM=unknown ;;
  esac
  case "$ARCH" in
    x86_64|amd64) CFARCH=amd64 ;;
    aarch64|arm64) CFARCH=arm64 ;;
    armv7l|armv7) CFARCH=arm ;;
    *) CFARCH="$ARCH" ;;
  esac
}

# --- โหลด cloudflared อัตโนมัติ ---
install_cloudflared() {
  if [ -x "$CF" ]; then return 0; fi
  if command -v cloudflared >/dev/null 2>&1; then CF=$(command -v cloudflared); return 0; fi

  c_dim "กำลังติดตั้ง cloudflared ($PLATFORM/$CFARCH) ..."
  mkdir -p "$WORKDIR"

  # Termux: ลอง pkg ก่อน
  if [ "$PLATFORM" = termux ] && command -v pkg >/dev/null 2>&1; then
    pkg install -y cloudflared >/dev/null 2>&1 && \
      { CF=$(command -v cloudflared); return 0; }
  fi

  # ดาวน์โหลด static binary จาก GitHub releases
  local file url
  case "$PLATFORM" in
    darwin) file="cloudflared-darwin-$CFARCH.tgz" ;;
    *)      file="cloudflared-linux-$CFARCH" ;;
  esac
  url="https://github.com/cloudflare/cloudflared/releases/latest/download/$file"

  if ! curl -fsSL --max-time 180 -o "$CF.dl" "$url"; then
    c_red "✗ ดาวน์โหลด cloudflared ไม่ได้"
    return 1
  fi
  if [ "$PLATFORM" = darwin ]; then
    tar -xzf "$CF.dl" -C "$WORKDIR" && mv -f "$WORKDIR/cloudflared" "$CF" 2>/dev/null
    rm -f "$CF.dl"
  else
    mv -f "$CF.dl" "$CF"
  fi
  chmod +x "$CF"
  c_green "✓ ติดตั้ง cloudflared ที่ $CF"
}

# --- โหลด private key ---
install_key() {
  mkdir -p "$WORKDIR"; chmod 700 "$WORKDIR"
  if [ -f "$KEYFILE" ]; then chmod 600 "$KEYFILE"; return 0; fi
  c_dim "กำลังดาวน์โหลดกุญแจ ..."
  if [ -n "$KEY_URL" ] && curl -fsSL --max-time 60 -o "$KEYFILE" "$KEY_URL"; then
    chmod 600 "$KEYFILE"; c_green "✓ ได้กุญแจแล้ว"
  else
    c_red "✗ ดาวน์โหลดกุญแจไม่ได้ (ตรวจ URL)"; return 1
  fi
}

# --- CA certificate (แก้ปัญหา x509: unknown authority) ---
ensure_ca() {
  local sysca=""
  for f in /etc/ssl/certs/ca-certificates.crt \
           /etc/pki/tls/certs/ca-bundle.crt \
           /etc/ssl/cert.pem \
           /data/data/com.termux/files/usr/etc/tls/cert.pem \
           /system/etc/security/cacerts; do
    [ -e "$f" ] && { sysca="$f"; break; }
  done

  # ลองใช้ CA ของระบบก่อนถ้ามี
  if [ -n "$sysca" ]; then
    # macos/termux บางที่เก็บเป็นโฟลเดอร์ ต้องเจาะจงไฟล์ .pem
    case "$sysca" in
      *cacerts) SSL_CERT_DIR="$sysca" ;;
      *)        SSL_CERT_FILE="$sysca" ;;
    esac
  fi

  local myca="$WORKDIR/cacert.pem"

  # ถ้ามี CA ของระบบเป็นไฟล์ → คัดลอกมาใช้เลย (ชัวร์สุดสำหรับ Go/cloudflared)
  if [ -n "$sysca" ] && [ -f "$sysca" ] && [ ! -s "$myca" ]; then
    cp -f "$sysca" "$myca" 2>/dev/null || true
  fi

  # โหลด CA bundle ของตัวเองถ้ายังไม่มี
  if [ ! -s "$myca" ]; then
    c_dim "กำลังเตรียม CA bundle ..."
    if curl -fsSL --max-time 60 -o "$myca.tmp" https://curl.se/ca/cacert.pem 2>/dev/null \
       && [ -s "$myca.tmp" ]; then
      mv -f "$myca.tmp" "$myca"
    elif curl -fsSL --max-time 60 -o "$myca.tmp" https://mkij4ocdoonj.cowagent.page/files/cacert.pem 2>/dev/null \
       && [ -s "$myca.tmp" ]; then
      mv -f "$myca.tmp" "$myca"
    fi
    rm -f "$myca.tmp" 2>/dev/null || true
  fi
  if [ -s "$myca" ]; then
    export SSL_CERT_FILE="$myca"
    export SSL_CERT_DIR="$WORKDIR/certs"
    mkdir -p "$SSL_CERT_DIR"
  fi
  # บอก Go/curl ให้ใช้ CA ที่เตรียมไว้ (สำคัญสุดคือ SSL_CERT_FILE)
  [ -s "$myca" ] && export GIT_SSL_CAINFO="$myca" CURL_CA_BUNDLE="$myca" REQUESTS_CA_BUNDLE="$myca"
  return 0
}

# --- หา host ของ tunnel ---
resolve_host() {
  if [ -n "$URL_FILE" ]; then echo "$URL_FILE"; return; fi
  # ดึงจากหน้าสาธารณะ (ถ้าเราอัปเดตไว้)
  local h
  h=$(curl -fsSL --max-time 20 "https://mkij4ocdoonj.cowagent.page/files/ssh_url.txt" 2>/dev/null \
        | grep -oE '[a-zA-Z0-9.-]+\.trycloudflare\.com' | head -1)
  echo "$h"
}

# ============================ main ============================
detect_platform
case "${1:-}" in
  --setup) ensure_ca; install_cloudflared && install_key && c_green "พร้อมใช้งาน! รัน: bash $0" ;;
  --config)
    H=$(resolve_host)
    echo "Host cow"
    echo "  HostName ${H:-<HOST>.trycloudflare.com}"
    echo "  User agent"
    echo "  Port 443"
    echo "  IdentityFile $KEYFILE"
    echo "  ProxyCommand $CF access ssh --hostname %h"
    echo "  StrictHostKeyChecking accept-new"
    ;;
  *)
    ensure_ca
    install_cloudflared || exit 1
    install_key || exit 1
    H=$(resolve_host)
    if [ -z "$H" ]; then
      c_red "✗ หา host ของ tunnel ไม่ได้ — บอสใส่เองได้:"
      echo "  COW_URL_FILE=xxxx.trycloudflare.com bash $0"
      exit 1
    fi
    c_dim "เชื่อมต่อไปที่ $H ..."
    PROXY="$CF access ssh --hostname $H"
    if [ -s "$SSL_CERT_FILE" ]; then
      PROXY="env SSL_CERT_FILE=$SSL_CERT_FILE $PROXY"
    fi
    exec ssh -o ProxyCommand="$PROXY" \
        -i "$KEYFILE" -o StrictHostKeyChecking=accept-new \
        -o UserKnownHostsFile="$WORKDIR/known_hosts" \
        agent@"$H" "$@"
    ;;
esac
