#!/usr/bin/env python3
"""Drive agy login in a pty: log output to file, accept keys/strings via fifo."""
import os, pty, sys, select, time, fcntl, termios, struct, signal

LOG = os.path.expanduser("~/cow/tmp/agy-login.log")
FIFO = os.path.expanduser("~/cow/tmp/agy-login.fifo")
PIDF = os.path.expanduser("~/cow/tmp/agy-login.pid")

for p in (LOG,):
    open(p, "wb").close()
if os.path.exists(FIFO):
    os.remove(FIFO)
os.mkfifo(FIFO)

pid, fd = pty.fork()
if pid == 0:
    env = dict(os.environ)
    env["PATH"] = os.path.expanduser("~/.local/bin") + ":" + env.get("PATH", "")
    env["BROWSER"] = "true"
    env["TERM"] = "xterm-256color"
    os.chdir(os.path.expanduser("~/cow/tmp"))
    os.execvpe("agy", ["agy"], env)

with open(PIDF, "w") as f:
    f.write(str(pid))

fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack("HHHH", 40, 120, 0, 0))

logf = open(LOG, "ab", buffering=0)
fifo_fd = os.open(FIFO, os.O_RDONLY | os.O_NONBLOCK)

while True:
    r, _, _ = select.select([fd, fifo_fd], [], [], 0.5)
    if fd in r:
        try:
            data = os.read(fd, 65536)
        except OSError:
            break
        if not data:
            break
        logf.write(data)
    if fifo_fd in r:
        try:
            cmd = os.read(fifo_fd, 65536)
        except OSError:
            cmd = b""
        if cmd:
            os.write(fd, cmd)
    # reap
    try:
        wpid, status = os.waitpid(pid, os.WNOHANG)
        if wpid:
            break
    except ChildProcessError:
        break
logf.close()
