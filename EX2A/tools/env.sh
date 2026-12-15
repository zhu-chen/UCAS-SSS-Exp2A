#!/usr/bin/env bash
# Usage: source /home/zc/2026-SSS/EX2A/tools/env.sh
# Works when sourced from both bash (BASH_SOURCE) and zsh ($0 inside a
# sourced file).
if [ -n "${BASH_SOURCE:-}" ]; then
    _EX2A_SELF="${BASH_SOURCE[0]}"
else
    _EX2A_SELF="$0"
fi
ROOT="$(cd "$(dirname "$_EX2A_SELF")/../.." && pwd)"
unset _EX2A_SELF
export UV_CACHE_DIR="$ROOT/.cache/uv"
export XDG_CACHE_HOME="$ROOT/.cache"
export EX2A_TOOLS="$ROOT/EX2A/tools"
export SSW_LIBC223="$EX2A_TOOLS/libc-2.23"
export SSW_LD223="$SSW_LIBC223/ld-2.23.so"
export SSW_LIBC223_AMD64="$EX2A_TOOLS/libc-2.23-amd64"
export SSW_LD223_AMD64="$SSW_LIBC223_AMD64/ld-2.23.so"
# shellcheck disable=SC1091
source "$ROOT/.venv/bin/activate"
export PATH="$EX2A_TOOLS/bin:$EX2A_TOOLS/gems/bin:$PATH"
echo "[EX2A] python: $(command -v python) ($(python --version 2>&1))"
echo "[EX2A] pwntools: $(command -v pwn)"
echo "[EX2A] gdb wrapper: $(command -v gdb)"
echo "[EX2A] glibc 2.23 loader: $SSW_LD223"
