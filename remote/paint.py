#!/usr/bin/env python3
"""Paint a PNG full-screen onto the X root window (Xvfb :99), then exit.

Usage:
    DISPLAY=:99 PYTHONPATH=/home/agent/.local/remote \
        python3 /home/agent/cow/remote/paint.py /home/agent/cow/remote/wallpaper.png

Why raw PutImage over os.write()?
---------------------------------
python-xlib's high-level PutImage wrapper chokes on the `data` Binary field
(and needs a Display kwarg), so we build the request bytes ourselves with
the request *struct definition* from Xlib itself
(Xlib.protocol.request.PutImage._request.to_binary) and write them straight
to the X socket.  This guarantees the exact X11 wire layout:

  1  byte  opcode   = 72 (PutImage)
  1  byte  format   = 2  (ZPixmap)
  2  bytes length    (total request size in 4-byte units, header included)
  4  bytes drawable  (root window id)
  4  bytes gc        (graphics context id)
  2  bytes width
  2  bytes height
  2  bytes dst-x
  2  bytes dst-y
  1  byte  left-pad
  1  byte  depth     = 24
  2  bytes pad
  ...  pixel data (ZPixmap, depth 24 -> BGRx, one 32-bit word per pixel)

= 24-byte header, then width*height*4 bytes of data.

Important: because we bypass Display.send_request(), Xlib's own request
sequence counter must be advanced by one per raw request, otherwise the
next Display.sync() mis-parses replies ("Can't happen!").
"""

import os
import sys

from Xlib import X, display
from Xlib.protocol import request as xreq
from PIL import Image


def paint(path):
    d = display.Display(os.environ.get("DISPLAY", ":99"))
    root = d.screen().root
    geo = root.get_geometry()
    W, H, DEPTH = geo.width, geo.height, geo.depth

    im = Image.open(path).convert("RGB").resize((W, H), Image.LANCZOS)

    # Create a GC on the root window and flush so it exists server-side
    # (a stale GC id causes BadGC on the PutImage).
    gc = root.create_gc()
    d.sync()

    # Xvfb only emits frames while at least one window is mapped, so map a
    # tiny 1x1 anchor window belonging to this process (does not disturb
    # anyone else's windows) and keep the display alive during the paint.
    anchor = root.create_window(0, 0, 1, 1, 0, DEPTH, X.InputOutput,
                                X.CopyFromParent, background_pixel=0x000000)
    anchor.map()
    d.sync()

    fd = d.fileno()
    disp = d.display
    rid, gcid = root.id, gc.id

    for y in range(H):
        # One row -> RGB bytes -> BGRx (little-endian 32-bit, depth 24).
        row = im.crop((0, y, W, y + 1)).tobytes()
        px = bytearray(W * 4)
        px[0::4] = row[2::3]  # B
        px[1::4] = row[1::3]  # G
        px[2::4] = row[0::3]  # R
        # px[3::4] stays 0 (unused padding byte for depth 24)

        pkt = xreq.PutImage._request.to_binary(
            format=X.ZPixmap,
            drawable=rid,
            gc=gcid,
            width=W,
            height=1,
            dst_x=0,
            dst_y=y,
            left_pad=0,
            depth=DEPTH,
            data=bytes(px),
        )
        os.write(fd, pkt)
        # Keep Xlib's request sequence number in sync with what we sent.
        disp.request_serial = (disp.request_serial + 1) % 65536

    d.sync()  # flush any buffered I/O and drain replies

    # Leave the anchor mapped briefly so a same-run x11grab sees the result,
    # then unmap it cleanly (root keeps the painted pixels).
    d.sync()
    anchor.unmap()
    d.sync()
    d.close()
    print("wallpaper painted %dx%d depth=%d from %s" % (W, H, DEPTH, path),
          flush=True)


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit("usage: paint.py <image.png>")
    paint(sys.argv[1])
