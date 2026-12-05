#!/usr/bin/env python3
"""Minimal X11 desktop for the shared VNC screen.
Paints a wallpaper and keeps one tiny window mapped so Xvfb keeps producing
frames (x11vnc / ffmpeg only see output when a window is mapped)."""
import os, time, struct
from Xlib import X, display
from Xlib.protocol import request as xreq

DISP = os.environ.get("DISPLAY", ":99")
d = display.Display(DISP)
root = d.screen().root
W, H = root.get_geometry().width, root.get_geometry().height
DEPTH = root.get_geometry().depth

def wallpaper():
    p = os.path.join(os.path.dirname(os.path.abspath(__file__)), "wallpaper.png")
    try:
        from PIL import Image
        im = Image.open(p).convert("RGB").resize((W, H))
        gc = root.create_gc()
        d.sync()                      # make sure the GC really exists server-side
        gcid = gc.id
        rid = root.id
        for y in range(H):
            row = im.crop((0, y, W, y + 1)).tobytes()
            px = bytearray(W * 4)                       # BGRx little-endian
            px[0::4] = row[2::3]
            px[1::4] = row[1::3]
            px[2::4] = row[0::3]
            # raw PutImage: Xlib's wrapper re-encodes `data` and chokes here,
            # so build the packet ourselves (one row = 5.7KB, well under limits)
            hdr = struct.pack("<BBHIIHHhhBBBB", 72, DEPTH, 2 + len(px) // 4,
                              rid, gcid, W, 1, 0, y, 0, DEPTH, 0, 0)
            os.write(d.fileno(), hdr + bytes(px))
        d.sync()
        print("wallpaper painted", flush=True)
        return True
    except Exception as e:
        print("wallpaper fail:", repr(e), flush=True)
        return False

wallpaper()

# tiny anchor window: keeps the framebuffer "live"
anchor = root.create_window(W // 2, H - 2, 1, 1, 0, DEPTH, X.InputOutput,
                            X.CopyFromParent, background_pixel=0x000000)
anchor.map()
d.sync()
print(f"desktop up {W}x{H} on {DISP}", flush=True)

while True:
    time.sleep(30)
