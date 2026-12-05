#!/usr/bin/env bash
# ssh-watch.sh — keepalive: ตรวจ SSH server + tunnel ทุก 30 วิ, ปลุกถ้าตาย
# รันเป็น background job:  setsid bash ~/cow/remote/ssh/ssh-watch.sh </dev/null &
set -u
SS=$HOME/cow/remote/ssh/ssh-server.sh
while :; do
  bash "$SS" start >/dev/null 2>&1
  sleep 30
done
