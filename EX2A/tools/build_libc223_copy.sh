#!/usr/bin/env bash
# Rebuild the glibc-2.23-patched copy of ret2libc3.
# Usage: bash EX2A/tools/build_libc223_copy.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
BIN_DIR="$ROOT/EX2A/challenges/basic/ret2libc3"
LIBC_DIR="$ROOT/EX2A/tools/libc-2.23"
PATCHELF="$ROOT/.venv/bin/patchelf"

cp "$BIN_DIR/ret2libc3" "$BIN_DIR/ret2libc3_glibc223"
"$PATCHELF" \
  --set-interpreter "$LIBC_DIR/ld-2.23.so" \
  --set-rpath '$ORIGIN/../../../tools/libc-2.23' \
  "$BIN_DIR/ret2libc3_glibc223"

echo "[+] Built $BIN_DIR/ret2libc3_glibc223"
"$PATCHELF" --print-interpreter "$BIN_DIR/ret2libc3_glibc223"
"$PATCHELF" --print-rpath "$BIN_DIR/ret2libc3_glibc223"
