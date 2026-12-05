import asyncio, subprocess
from playwright.async_api import async_playwright
async def main():
    async with async_playwright() as p:
        b = await p.chromium.launch(headless=False, executable_path="/app/ms-playwright/chromium_headless_shell-1169/chrome-linux/headless_shell")
        for i in range(4):
            await asyncio.sleep(2)
            out = subprocess.run(["bash","-lc","cd ~/cow/remote && LD_LIBRARY_PATH=$PWD/lib ./bin/xwininfo -root -children -display :99 | head -12"],capture_output=True,text=True).stdout
            print(f"--- t={i*2} ---"); print(out, flush=True)
        await b.close()
asyncio.run(main())
