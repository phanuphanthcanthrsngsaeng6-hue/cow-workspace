#!/usr/bin/env python3
"""proc.py - minimal pgrep/pkill replacement (no procps in this sandbox).
Usage:
  proc.py pids <substr>      -> print matching PIDs (one per line)
  proc.py count <substr>     -> print count
  proc.py kill <substr> [sig]-> kill matching PIDs (default SIGTERM)
"""
import os, re, signal, sys

def cmdlines():
    for name in os.listdir('/proc'):
        if not name.isdigit():
            continue
        pid = int(name)
        if pid == os.getpid():
            continue
        try:
            with open(f'/proc/{pid}/cmdline', 'rb') as f:
                raw = f.read().replace(b'\x00', b' ').decode('utf-8', 'replace').strip()
        except Exception:
            continue
        # skip our own invocation (argv contains the search pattern)
        if 'proc.py' in raw:
            continue
        if raw:
            yield pid, raw

def main():
    if len(sys.argv) < 3:
        print(__doc__); sys.exit(1)
    action, pat = sys.argv[1], sys.argv[2]
    rx = re.compile(pat)
    hits = [(p, c) for p, c in cmdlines() if rx.search(c)]
    if action == 'pids':
        for p, _ in hits: print(p)
    elif action == 'count':
        print(len(hits))
    elif action == 'kill':
        sig = getattr(signal, sys.argv[3], signal.SIGTERM) if len(sys.argv) > 3 else signal.SIGTERM
        for p, _ in hits:
            try: os.kill(p, sig)
            except Exception: pass
        print(len(hits))
    elif action == 'list':
        for p, c in hits: print(p, c[:120])
    else:
        print('unknown action'); sys.exit(1)

if __name__ == '__main__':
    main()
