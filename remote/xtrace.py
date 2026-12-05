import time, subprocess
from Xlib import X, display
d=display.Display(":99"); root=d.screen().root
root.change_attributes(event_mask=X.SubstructureNotifyMask|X.StructureNotifyMask)
d.sync()
print("watching root for new windows (15s)...", flush=True)
p=subprocess.Popen(["bash","-lc","cd ~/cow/remote && DISPLAY=:99 PYTHONPATH=$HOME/.local/remote python3 -c \"import asyncio;from playwright.async_api import async_playwright;\nasync def m():\n async with async_playwright() as p:\n  b=await p.chromium.launch(headless=False,executable_path='/app/ms-playwright/chromium_headless_shell-1169/chrome-linux/headless_shell');pg=await b.new_page();await pg.goto('data:text/html,<h1>x</h1>');await asyncio.sleep(8);await b.close()\nasyncio.run(m())\""])
t0=time.time()
while time.time()-t0 < 15:
    while d.pending_events():
        e=d.next_event()
        print(time.strftime("%H:%M:%S"), type(e).__name__, getattr(e,'window',None) and hex(e.window.id), getattr(e,'x',None), getattr(e,'y',None), getattr(e,'width',None), getattr(e,'height',None), flush=True)
    time.sleep(0.2)
print("done")
