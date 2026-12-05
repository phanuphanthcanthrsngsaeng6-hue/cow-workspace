#!/usr/bin/env bash
# agy-low.sh — เรียก Antigravity CLI ด้วยโมเดลประหยัดสุด (gemini-4-hydrogen-low)
# usage: bash ~/cow/tools/agy-low.sh "คำถาม"        (print mode)
#        bash ~/cow/tools/agy-low.sh -i "คำถาม"     (interactive ต่อ)
set -euo pipefail
export PATH="$HOME/.local/bin:$PATH"
exec agy --model gemini-4-hydrogen-low "$@"
