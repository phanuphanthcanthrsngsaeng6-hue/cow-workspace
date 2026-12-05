#!/usr/bin/env bash
# MEGA setup helper — run once per account
# Usage: mega-setup.sh <remote-name> <email> <password>
set -euo pipefail
RCLONE="$HOME/.local/bin/rclone"
NAME="${1:-mega}"; EMAIL="${2:?email required}"; PASS="${3:?password required}"
# rclone obscures the password
OBSCURED=$("$RCLONE" obscure "$PASS")
"$RCLONE" config create "$NAME" mega user "$EMAIL" pass "$OBSCURED" --non-interactive --config "$HOME/.config/rclone/rclone.conf"
echo "== created remote: $NAME =="
"$RCLONE" lsd "$NAME": --config "$HOME/.config/rclone/rclone.conf"
echo "== about (quota) =="
"$RCLONE" about "$NAME": --config "$HOME/.config/rclone/rclone.conf"
