#!/usr/bin/env bash
# Usage: source /home/zc/2026-SSS/EX2A/tools/env.sh
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
export UV_CACHE_DIR="$ROOT/.cache/uv"
export XDG_CACHE_HOME="$ROOT/.cache"
export EX2A_TOOLS="$ROOT/EX2A/tools"
export SSW_LIBC223="$EX2A_TOOLS/libc-2.23"
export SSW_LD223="$SSW_LIBC223/ld-2.23.so"
# shellcheck disable=SC1091
source "$ROOT/.venv/bin/activate"
export PATH="$EX2A_TOOLS/bin:$EX2A_TOOLS/gems/bin:$PATH"
echo "[EX2A] python: $(command -v python) ($(python --version 2>&1))"
echo "[EX2A] pwntools: $(command -v pwn)"
echo "[EX2A] gdb wrapper: $(command -v gdb)"
echo "[EX2A] glibc 2.23 loader: $SSW_LD223"
