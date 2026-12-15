#!/usr/bin/env python3
"""Local fork server for hctf2016-brop (replacement for `socat ... fork`).

Usage:
    python EX2A/tools/brop_server.py
    # then point a BROP exploit at 127.0.0.1:9999

Environment overrides:
    BROP_HOST (default 127.0.0.1)
    BROP_PORT (default 9999)
"""
from __future__ import annotations

import os
import signal
import socket
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
BINARY = ROOT / "EX2A" / "challenges" / "medium" / "hctf2016-brop" / "brop"

HOST = os.environ.get("BROP_HOST", "127.0.0.1")
PORT = int(os.environ.get("BROP_PORT", "9999"))


def main() -> None:
    srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    srv.bind((HOST, PORT))
    srv.listen(64)
    signal.signal(signal.SIGCHLD, signal.SIG_IGN)
    print(f"[brop] listening on {HOST}:{PORT}, binary={BINARY}", flush=True)

    while True:
        conn, _ = srv.accept()
        pid = os.fork()
        if pid == 0:
            srv.close()
            fd = conn.fileno()
            os.dup2(fd, 0)
            os.dup2(fd, 1)
            os.dup2(fd, 2)
            if fd > 2:
                conn.close()
            os.execv(str(BINARY), [str(BINARY)])
            os._exit(127)
        conn.close()


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        sys.exit(0)
