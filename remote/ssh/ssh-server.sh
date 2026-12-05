#!/usr/bin/env bash
# ============================================================
#  ssh-server.sh — จัดการ Dropbear SSH + Cloudflare tunnel (ฝั่งเครื่องเรา)
#  ใช้:  ssh-server.sh {start|stop|restart|status|url|config|log}
# ============================================================
set -u
HOME_DIR=/home/agent
COW=$HOME_DIR/cow
export DIR=$HOME_DIR/.local/dropbear
export DBMULTI=$DIR/usr/sbin/dropbear
export DBLIB=$DIR/usr/lib/x86_64-linux-gnu
export DBKEY=$DIR/usr/bin/dropbearkey
HOSTKEY=$HOME_DIR/.ssh_dropbear/host_ed25519
USERKEY=$HOME_DIR/.ssh_dropbear/boss_id_ed25519
PUBKEY=$HOME_DIR/.ssh_dropbear/authorized_keys
LOGDIR=$COW/tmp
PIDFILE=$LOGDIR/ssh.pid                 # dropbear pid
CFPIDFILE=$LOGDIR/ssh_tunnel.pid        # cloudflared pid
CFLOG=$LOGDIR/ssh_tunnel.log
URLFILE=$LOGDIR/ssh_url.env
CF=$HOME_DIR/.local/bin/cloudflared
PORT=${SSH_PORT_LOCAL:-2222}
PUBLIC_HOST_URL=$COW/websites/files/boss_id_ed25519_ssh

mkdir -p "$LOGDIR"

# ---- generate keys on first run ----
gen_keys() {
  mkdir -p "$HOME_DIR/.ssh_dropbear"; chmod 700 "$HOME_DIR/.ssh_dropbear"
  [ -f "$HOSTKEY" ] || LD_LIBRARY_PATH=$DBLIB "$DBKEY" -t ed25519 -f "$HOSTKEY" >/dev/null
  [ -f "$USERKEY" ] || LD_LIBRARY_PATH=$DBLIB "$DBKEY" -t ed25519 -f "$USERKEY" >/dev/null
  chmod 600 "$HOSTKEY" "$USERKEY"
  LD_LIBRARY_PATH=$DBLIB "$DIR/usr/bin/dropbearconvert" dropbear openssh \
      "$USERKEY" "$PUBKEY" >/dev/null 2>&1
  chmod 600 "$PUBKEY"
}

pid_alive() { [ -n "${1:-}" ] && kill -0 "$1" 2>/dev/null; }

start_ssh() {
  if [ -f "$PIDFILE" ] && pid_alive "$(cat "$PIDFILE")"; then return 0; fi
  gen_keys
  setsid bash -c "exec env LD_LIBRARY_PATH=$DBLIB $DBMULTI -E -F \
      -p 127.0.0.1:$PORT -r $HOSTKEY -s -g -w" \
      >>"$LOGDIR/ssh_server.log" 2>&1 </dev/null &
  echo $! >"$PIDFILE"
}

start_tunnel() {
  if [ -f "$CFPIDFILE" ] && pid_alive "$(cat "$CFPIDFILE")"; then return 0; fi
  : >"$CFLOG"
  setsid bash -c "exec $CF tunnel --no-autoupdate --url tcp://127.0.0.1:$PORT" \
      >>"$CFLOG" 2>&1 </dev/null &
  echo $! >"$CFPIDFILE"
}

tunnel_host() { grep -oE '[a-zA-Z0-9.-]+\.trycloudflare\.com' "$CFLOG" 2>/dev/null | head -1; }

write_url() {
  local u; u=$(tunnel_host)
  [ -z "$u" ] && return 1
  cat >"$URLFILE" <<EOF
SSH_HOST=$u
SSH_PORT=443
SSH_USER=agent
KEY=~/cow/remote/secrets/ssh/boss_id_ed25519_openssh
UPDATED=$(date '+%F %T')
EOF
  # copy public key + publish host for the client script
  mkdir -p "$(dirname "$PUBLIC_HOST_URL")"
  cp -f "$PUBKEY" "$PUBLIC_HOST_URL.openssh" 2>/dev/null || true
  chmod 644 "$PUBLIC_HOST_URL.openssh" 2>/dev/null || true
  echo "$u" >"$COW/websites/files/ssh_url.txt"
  chmod 644 "$COW/websites/files/ssh_url.txt" 2>/dev/null || true
  cp -f "$COW/websites/files/cow-ssh.sh" "$COW/websites/files/cow-ssh.sh" 2>/dev/null || true
}

case "${1:-status}" in
  start)
    start_ssh; start_tunnel
    for _ in $(seq 1 60); do write_url && break; sleep 2; done
    echo "== SSH พร้อม =="; cat "$URLFILE"
    ;;
  stop)
    for f in "$CFPIDFILE" "$PIDFILE"; do
      [ -f "$f" ] && kill "$(cat "$f")" 2>/dev/null && echo "stopped $(basename "$f")"
      rm -f "$f"
    done
    ;;
  restart) "$0" stop; sleep 1; "$0" start ;;
  status)
    printf 'dropbear : '; pid_alive "$(cat "$PIDFILE" 2>/dev/null)" && echo "alive ($(cat "$PIDFILE"))" || echo "down"
    printf 'tunnel   : '; pid_alive "$(cat "$CFPIDFILE" 2>/dev/null)" && echo "alive ($(cat "$CFPIDFILE"))" || echo "down"
    printf 'local    : '; LD_LIBRARY_PATH=$DBLIB timeout 5 "$DIR/usr/bin/dbclient" -y -y -p "$PORT" 127.0.0.1 -i "$USERKEY" 'echo OK:'"$(id -un)" 2>/dev/null | tail -1 || echo "UNREACHABLE"
    ;;
  url) cat "$URLFILE" 2>/dev/null ;;
  config)
    write_url >/dev/null 2>&1
    u=$(tunnel_host)
    echo "--- ~/.ssh/config (ฝั่งเครื่องบอส) ---"
    echo "Host cow"
    echo "  HostName $u"
    echo "  User agent"
    echo "  Port 443"
    echo "  IdentityFile ~/.ssh/boss_id_ed25519"
    echo "  ProxyCommand cloudflared access ssh --hostname %h"
    echo "  StrictHostKeyChecking accept-new"
    echo "--- หรือคำสั่งเดียว ---"
    echo "ssh -o ProxyCommand=\"cloudflared access ssh --hostname $u\" -i boss_id_ed25519 agent@$u"
    ;;
  log) tail -30 "$CFLOG" ;;
  *) echo "usage: $0 {start|stop|restart|status|url|config|log}"; exit 1 ;;
esac
