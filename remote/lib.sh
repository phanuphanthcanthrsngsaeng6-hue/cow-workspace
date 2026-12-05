#!/bin/bash
# lib.sh - helpers shared by remote stack scripts (pidfile-based, no procps needed)
BASE="$HOME/cow/remote"; LOG="$BASE/logs"
mkdir -p "$LOG"
mkdir -p "$BASE/run"

# alive <pid> -> 0 if running
alive() { [ -n "${1:-}" ] && kill -0 "$1" 2>/dev/null; }

# pidof_file <name> : echo pid if the recorded process is alive
pidof_file() {
  f="$BASE/run/$1.pid"
  [ -f "$f" ] || return 1
  p=$(cat "$f" 2>/dev/null)
  if alive "$p"; then echo "$p"; return 0; else rm -f "$f"; return 1; fi
}

# start_bg <name> <cmd...> : start detached, record pid
start_bg() {
  name=$1; shift
  if pidof_file "$name" >/dev/null; then echo "already:$name"; return 0; fi
  setsid nohup "$@" >>"$LOG/$name.log" 2>&1 < /dev/null &
  echo $! > "$BASE/run/$name.pid"
  sleep 0.3
  echo "started:$name:$(cat "$BASE/run/$name.pid")"
}

# stop_bg <name>
stop_bg() {
  f="$BASE/run/$name.pid"
  [ -f "$f" ] || return 0
  p=$(cat "$f" 2>/dev/null)
  if alive "$p"; then
    kill "$p" 2>/dev/null
    i=0; while [ $i -lt 10 ] && alive "$p"; do sleep 0.3; i=$((i+1)); done
    alive "$p" && kill -9 "$p" 2>/dev/null
  fi
  rm -f "$f"
}
