#!/usr/bin/env bash
# Dropbear SSH server + Cloudflare quick-tunnel supervisor for SSH access
# Run via run_in_background=true
set -u
HOME_DIR=/home/agent
COW=$HOME_DIR/cow
DBMULTI=$COW/tmp/dropbear_ext/usr/sbin/dropbear
DBLIB=$COW/tmp/dropbear_ext/usr/lib/x86_64-linux-gnu
HOSTKEY=$HOME_DIR/.ssh_dropbear/host_ed25519
LOGDIR=$COW/tmp
mkdir -p "$LOGDIR"
PIDFILE=$LOGDIR/ssh.pid
LOG=$LOGDIR/ssh.log
CFLOG=$LOGDIR/ssh_tunnel.log
CFPIDFILE=$LOGDIR/ssh_tunnel.pid
URLFILE=$LOGDIR/ssh_url.env
CF=$HOME_DIR/.local/bin/cloudflared
PORT=2222

start_ssh() {
  if [ -f "$PIDFILE" ] && kill -0 "$(cat $PIDFILE)" 2>/dev/null; then return; fi
  setsid bash -c "LD_LIBRARY_PATH=$DBLIB $DBMULTI -E -F -p 127.0.0.1:$PORT -r $HOSTKEY -s -g -w" >>$LOG 2>&1 </dev/null &
  echo $! > $PIDFILE
  echo "started:ssh:$!"
}

start_tunnel() {
  if [ -f "$CFPIDFILE" ] && kill -0 "$(cat $CFPIDFILE)" 2>/dev/null; then return; fi
  : > $CFLOG
  setsid bash -c "exec $CF tunnel --no-autoupdate --url tcp://127.0.0.1:$PORT" >>$CFLOG 2>&1 </dev/null &
  echo $! > $CFPIDFILE
  echo "started:ssh-tunnel:$!"
}

tcpurl() { grep -oE '[a-zA-Z0-9.-]+\.trycloudflare\.com' $CFLOG 2>/dev/null | head -1 || true; }

: > $URLFILE
start_ssh
start_tunnel
for i in $(seq 1 90); do
  u=$(tcpurl)
  if [ -n "$u" ]; then
    {
      echo "SSH_HOST=$u"
      echo "SSH_PORT=443"
      echo "SSH_USER=agent"
      echo "KEY=~/cow/remote/secrets/ssh/boss_id_ed25519_openssh"
      echo "UPDATED=$(date '+%F %T')"
    } > $URLFILE
    echo "SSH ready: $(head -2 $URLFILE | tr '\n' ' ')"
    break
  fi
  sleep 2
done
cat $URLFILE
# keep alive
while :; do
  start_ssh; start_tunnel; sleep 30
done
