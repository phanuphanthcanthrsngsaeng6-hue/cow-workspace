#!/usr/bin/env bash
# ══════════════════════════════════════════════════════════════════════════
# migrate-cow.sh — ย้ายสแตก CowAgent จากแซนด์บ็อกซ์เดิม ไปฐานใหม่ (root + Docker)
#
# ใช้: 1) บนฐานเดิม:  bash migrate-cow.sh export   # สร้าง tarball
#      2) ย้าย tarball ขึ้นฐานใหม่ (scp/rsync)
#      3) บนฐานใหม่:  bash migrate-cow.sh import   # กู้คืน + ติดตั้ง
#
# หมายเหตุ: ไฟล์นี้ "ไม่เก็บความลับ" — token/คีย์จะถูกคัดลอกจาก
#           ~/.puter_token, ~/.npm-global ของเดิมผ่าน tarball แยก (secrets.tgz)
#           ตอน import จะ restore เฉพาะที่จำเป็น
# ══════════════════════════════════════════════════════════════════════════
set -euo pipefail

ACTION="${1:-help}"
COW_HOME="${COW_HOME:-$HOME/cow}"
STAGE="${STAGE:-$HOME/migrate-cow-stage}"
TARBALL="${TARBALL:-$HOME/cow-migrate.tar.gz}"
SECRETS="${SECRETS:-$HOME/cow-migrate-secrets.tar.gz}"

log() { printf "\033[1;36m[%s]\033[0m %s\n" "$(date +%T)" "$*"; }
warn(){ printf "\033[1;33m[!]\033[0m %s\n" "$*"; }

# คัดลอกแบบ tar (ไม่ต้องพึ่ง rsync ซึ่งไม่มีในแซนด์บ็อกซ์) — รักษาโครงสร้าง/สิทธิ์
copy_tree() { # src dst [exclude...]
  src=$1; dst=$2; shift 2
  ex=""
  for p in "$@"; do ex="$ex --exclude=$p"; done
  mkdir -p "$dst"
  ( cd "$src" && tar -cf - $ex . ) | ( cd "$dst" && tar -xf - )
}

# ────────────────────────────────────────────────────────────────────────
# EXPORT (รันบนฐานเดิม)
# ────────────────────────────────────────────────────────────────────────
do_export() {
  log "EXPORT: จาก $COW_HOME → $STAGE"

  # 1) workspace ทั้งก้อน ยกเว้น node_modules (สร้างใหม่ได้) และ logs
  rm -rf "$STAGE"; mkdir -p "$STAGE/workspace"

  log "คัดลอก workspace (ตัด node_modules/logs/cache)..."
  copy_tree "$COW_HOME" "$STAGE/workspace" \
    'node_modules' 'remote/logs' '__pycache__' '.git' \
    'tmp/*.log' 'tmp/bak' 'tmp/copilot/*.log' 'tmp/copilot/codex-*'

  # 2) config ของ CowAgent (app config ไม่ใช่ความลับอย่างเดียว แต่ protect ไว้)
  mkdir -p "$STAGE/config"
  cp -a "$HOME/.cow/config.json" "$STAGE/config/cow-config.json" 2>/dev/null || warn "ไม่พบ ~/.cow/config.json"

  # 3) บันทึก manifest (เวอร์ชัน/สแตก) ไว้เทียบฐานใหม่
  {
    echo "# CowAgent migration manifest"
    echo "exported_at=$(date -Is)"
    echo "source_host=$(hostname 2>/dev/null || echo unknown)"
    echo "source_os=$(grep PRETTY_NAME /etc/os-release | cut -d= -f2-)"
    echo "source_glibc=$(ldd --version | head -1)"
    echo "node=$(node -v 2>/dev/null || echo none)"
    echo "python=$(python3 -V 2>&1)"
    echo "--- packages installed in ~/.npm-global ---"
    ls "$HOME/.npm-global/lib/node_modules" 2>/dev/null || true
    echo "--- local userland apps (userspace, needs root-install instead) ---"
    ls -d "$HOME/.local/code-server-app" 2>/dev/null || true
    ls "$HOME/.local/bin" 2>/dev/null || true
    echo "--- listening ports ---"
    for p in 8742 9899 8443 4141 6080 8080 5900; do
      (exec 3<>/dev/tcp/127.0.0.1/$p) >/dev/null 2>&1 && echo "$p=UP" && exec 3<&- || echo "$p=down"
    done
    echo "--- scheduler tasks ---"
    cat "$COW_HOME/scheduler/tasks.json" 2>/dev/null | head -50
  } > "$STAGE/MANIFEST.txt" 2>/dev/null || true

  # 4) tarball workspace (ไม่มีความลับ)
  log "สร้าง $TARBALL ..."
  tar -czf "$TARBALL" -C "$STAGE" workspace config MANIFEST.txt

  # 5) tarball ความลับ (แยกไฟล์ warn ผู้ใช้)
  log "สร้าง $SECRETS (ความลับ — chmod 600) ..."
  tmp_sec=$(mktemp -d)
  cp -a "$HOME/.puter_token" "$tmp_sec/puter_token" 2>/dev/null || warn "ไม่พบ ~/.puter_token"
  mkdir -p "$tmp_sec/npm-global"
  # เก็บเฉพาะ config ของ puter-api (โค้ดติดตั้งใหม่ได้)
  cp -a "$HOME/.npm-global/lib/node_modules/@npcoder/puter-api/src/server.js" \
        "$tmp_sec/npm-global/puter-server.js" 2>/dev/null || true
  # copilot auth (ถ้ามี)
  cp -a "$HOME/cow/tmp/copilot"/auth*.json "$tmp_sec/" 2>/dev/null || true
  tar -czf "$SECRETS" -C "$tmp_sec" .
  rm -rf "$tmp_sec"
  chmod 600 "$SECRETS"

  log "เสร็จ ✅"
  echo
  echo "──────────────────────────────────────────────"
  echo "ไฟล์ที่ได้:"
  echo "  ข้อมูล : $TARBALL   ($(du -h "$TARBALL" | cut -f1))"
  echo "  ความลับ: $SECRETS   ($(du -h "$SECRETS" | cut -f1))"
  echo
  echo "ขั้นถัดไป — ย้ายขึ้นฐานใหม่:"
  echo "  scp $TARBALL $SECRETS user@NEW_HOST:~/"
  echo
  echo "บนฐานใหม่รัน:"
  echo "  bash migrate-cow.sh import"
  echo "──────────────────────────────────────────────"
}

# ────────────────────────────────────────────────────────────────────────
# IMPORT (รันบนฐานใหม่ — ต้องมี root/sudo)
# ────────────────────────────────────────────────────────────────────────
do_import() {
  log "IMPORT: ฐานใหม่ $(grep PRETTY_NAME /etc/os-release | cut -d= -f2-)"

  # --- ตรวจสิทธิ์ ---
  SUDO=""
  if [ "$(id -u)" != "0" ]; then
    if command -v sudo >/dev/null; then SUDO="sudo"; else
      warn "ไม่มี root/sudo — จะติดตั้งได้แค่ส่วน userspace"; SUDO=""; fi
  fi

  # --- 1. กู้คืน workspace ---
  log "กู้คืน workspace → $COW_HOME"
  mkdir -p "$COW_HOME"
  tmp=$(mktemp -d); tar -xzf "$TARBALL" -C "$tmp"
  copy_tree "$tmp/workspace" "$COW_HOME"
  rm -rf "$tmp"
  # กู้ config
  mkdir -p "$HOME/.cow"
  [ -f "$COW_HOME/config/cow-config.json" ] && \
    cp -a "$COW_HOME/config/cow-config.json" "$HOME/.cow/config.json"
  # ลบสำเนา config ที่ไม่ควรอยู่ใน workspace
  rm -rf "$COW_HOME/config"

  # --- 2. กู้ความลับ ---
  if [ -f "$SECRETS" ]; then
    log "กู้ความลับ..."
    tmp=$(mktemp -d); tar -xzf "$SECRETS" -C "$tmp"
    [ -f "$tmp/puter_token" ] && install -m 600 "$tmp/puter_token" "$HOME/.puter_token"
    rm -rf "$tmp"
  else
    warn "ไม่พบ $SECRETS — ต้องตั้ง ~/.puter_token เองทีหลัง"
  fi

  # --- 3. ติดตั้งด้วย root (ทางที่ง่ายกว่าฐานเดิมมาก) ---
  if [ -n "$SUDO" ] || [ "$(id -u)" = "0" ]; then
    log "ติดตั้ง system packages..."
    $SUDO apt-get update -qq
    $SUDO apt-get install -y --no-install-recommends \
      python3 python3-pip python3-venv git curl ca-certificates \
      rsync ffmpeg xvfb x11vnc novnc websockify \
      unzip jq socat tini
    # Docker (ตาม docs: docker compose up -d)
    if ! command -v docker >/dev/null; then
      log "ติดตั้ง Docker..."
      curl -fsSL https://get.docker.com | $SUDO sh
      $SUDO usermod -aG docker "$USER" || true
    fi
    # Node 20+ (สำหรับ puter-api)
    if ! command -v node >/dev/null || [ "$(node -v | sed 's/v\([0-9]*\).*/\1/')" -lt 20 ]; then
      log "ติดตั้ง Node.js 22..."
      curl -fsSL https://deb.nodesource.com/setup_22.x | $SUDO -E bash -
      $SUDO apt-get install -y nodejs
    fi
  else
    warn "ข้ามการติดตั้ง system packages (ไม่มี root) — ต้องใช้วิธี userspace เอง"
  fi

  # --- 4. ติดตั้ง Python deps + puter-api ---
  log "ติดตั้ง Python deps (CowAgent)..."
  pip3 install --break-system-packages --quiet click requests 2>/dev/null || \
    pip3 install --user --quiet click requests 2>/dev/null || warn "pip ล้มเหลว"

  log "ติดตั้ง puter-api (npm)..."
  npm install -g @npcoder/puter-api 2>/dev/null || warn "npm install puter-api ล้มเหลว"

  # --- 5. patch server.js (headless token fix) ---
  SRV="$(npm root -g)/@npcoder/puter-api/src/server.js"
  if [ -f "$SRV" ]; then
    if grep -q "getAuthToken()" "$SRV" && ! grep -q "PUTER_API_TOKEN ||" "$SRV"; then
      log "patch server.js ให้ใช้ PUTER_API_TOKEN..."
      cp "$SRV" "$SRV.bak"
      sed -i 's|await getAuthToken()|process.env.PUTER_API_TOKEN \|\| await getAuthToken()|' "$SRV"
    fi
  fi

  # --- 6. สร้าง systemd units (ฐานใหม่มี systemd) ---
  if command -v systemctl >/dev/null && { [ -n "$SUDO" ] || [ "$(id -u)" = "0" ]; }; then
    log "สร้าง systemd services..."
    cat > /tmp/puter-api.service <<EOF
[Unit]
Description=puter-api (OpenAI-compatible bridge)
After=network.target

[Service]
Type=simple
User=$USER
Environment=PUTER_API_PORT=8742
Environment=PUTER_API_HOST=127.0.0.1
EnvironmentFile=%h/.puter_token.env
WorkingDirectory=$(npm root -g)/@npcoder/puter-api
ExecStart=$(command -v node) src/server.js
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF
    # env file ที่เก็บ token
    printf "PUTER_API_TOKEN=%s\n" "$(cat "$HOME/.puter_token" 2>/dev/null)" > "$HOME/.puter_token.env"
    chmod 600 "$HOME/.puter_token.env"
    $SUDO mv /tmp/puter-api.service /etc/systemd/system/puter-api.service
    $SUDO systemctl daemon-reload
    $SUDO systemctl enable --now puter-api
    log "บริการ puter-api: $($SUDO systemctl is-active puter-api)"
  fi

  log "เสร็จ ✅"
  echo
  echo "──────────────────────────────────────────────"
  echo "ตรวจสอบ:"
  echo "  curl -s localhost:8742/health        # {\"status\":\"ok\"}"
  echo "  curl -s localhost:8742/v1/models | jq '.data|length'"
  echo
  echo "คู่มือ/สแตกทั้งหมดอยู่ใน $COW_HOME (remote/, tmp/, knowledge/)"
  echo "──────────────────────────────────────────────"
}

case "$ACTION" in
  export) do_export ;;
  import) do_import ;;
  *) cat <<EOF
migrate-cow.sh — ย้ายสแตก CowAgent ไปฐานใหม่

  bash $0 export    # (บนฐานเดิม) สร้าง tarball + secrets
  bash $0 import    # (บนฐานใหม่) กู้คืน + ติดตั้ง (ใช้ root ถ้ามี)

env ปรับได้: COW_HOME, STAGE, TARBALL, SECRETS
EOF
  ;;
esac
