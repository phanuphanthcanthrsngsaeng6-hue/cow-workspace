#!/bin/bash
# Launch a VISIBLE browser on the shared desktop.
# usage: browser.sh <url> [seconds-to-stay-open]
URL="${1:-https://example.com}"
STAY="${2:-600}"
cd "$HOME/cow/remote"
DISPLAY=:99 nohup python3 - "$URL" "$STAY" > logs/browser.log 2>&1 <<'PY' &
import sys, asyncio
from playwright.async_api import async_playwright
url, stay = sys.argv[1], int(sys.argv[2])
async def main():
    async with async_playwright() as p:
        b = await p.chromium.launch(headless=False,
            executable_path="/app/ms-playwright/chromium_headless_shell-1169/chrome-linux/headless_shell")
        pg = await b.new_page(viewport={"width":1400,"height":860})
        await pg.goto(url)
        await asyncio.sleep(stay)
        await b.close()
asyncio.run(main())
PY
sleep 4; echo "opened $URL on :99"
