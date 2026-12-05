import asyncio, subprocess, time
from playwright.async_api import async_playwright
def sh(cmd):
    return subprocess.run(["bash","-lc",cmd],capture_output=True,text=True).stdout.strip()
async def main():
    async with async_playwright() as p:
        b = await p.chromium.launch(headless=False, executable_path="/app/ms-playwright/chromium_headless_shell-1169/chrome-linux/headless_shell")
        pg = await b.new_page()
        await pg.goto("data:text/html,<h1>hi</h1>")
        await asyncio.sleep(3)
        print("WIN:", sh("cd ~/cow/remote && DISPLAY=:99 LD_LIBRARY_PATH=$PWD/lib ./bin/xwininfo -root -children -display :99 2>&1 | grep -c '0x'"), flush=True)
        print("PROC:", sh("cd ~/cow/remote && python3 bin/proc.py pids headless_shell | head -3"), flush=True)
        print("CMDLINE:", sh("for p in $(cd ~/cow/remote && python3 bin/proc.py pids headless_shell | head -1); do tr '\\0' ' ' < /proc/$p/cmdline; echo; done"), flush=True)
        await b.close()
asyncio.run(main())
