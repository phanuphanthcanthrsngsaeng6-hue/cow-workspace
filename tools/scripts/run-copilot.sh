#!/bin/bash
# run-copilot.sh [port] — start copilot-api (OpenAI-compatible GitHub Copilot gateway)
# Token file: ~/cow/tmp/copilot/.token (chmod 600), fallback $GITHUB_TOKEN
PORT="${1:-4141}"
TOKF="$HOME/cow/tmp/copilot/.token"
[ -f "$TOKF" ] || { echo "missing $TOKF"; exit 1; }
export GITHUB_TOKEN="$(cat "$TOKF")"
exec $HOME/.npm-global/bin/copilot-api start --port "$PORT" 2>&1
