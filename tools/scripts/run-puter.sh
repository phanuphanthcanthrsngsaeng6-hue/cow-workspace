#!/bin/sh
# Launch puter-api in foreground with a pre-obtained token (stored outside repo, chmod 600)
TOKEN=$(cat "$HOME/.puter_token")
export PUTER_API_TOKEN="$TOKEN"
export PUTER_API_PORT="${1:-8742}"
export PUTER_API_HOST="127.0.0.1"
cd "$HOME/.npm-global/lib/node_modules/@npcoder/puter-api" || exit 1
exec node src/server.js
