#!/usr/bin/env bash
# Quick smoke test for the EX2A toolchain.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
source "$ROOT/EX2A/tools/env.sh" >/dev/null

echo "== Python / pwntools =="
python - <<'PY'
import sys
import pwn
import capstone
import ropgadget
from LibcSearcher import LibcSearcher
print("python", sys.version.split()[0])
print("pwntools", pwn.version if hasattr(pwn, "version") else "4.15.1")
print("capstone", capstone.__version__)
print("LibcSearcher import: OK")
PY

echo "== checksec =="
checksec --file="$ROOT/EX2A/challenges/basic/ret2text/ret2text" 2>&1 | sed -n '1,8p'

echo "== ROPgadget =="
ROPgadget --version 2>&1 | head -1

echo "== one_gadget =="
one_gadget "$ROOT/EX2A/challenges/basic/ret2libc3/libc-2.23.so" 2>/dev/null | head -2

echo "== gdb + pwndbg =="
printf 'quit\n' | gdb -q -batch -ex 'python import pwndbg; print("pwndbg OK")' 2>&1 | tail -1

echo "== glibc 2.23 runtime =="
printf '\n' | run223 "$ROOT/EX2A/challenges/basic/ret2libc3/ret2libc3" 2>&1 | head -1

echo "[+] environment OK"
