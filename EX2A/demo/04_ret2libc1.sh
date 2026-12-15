#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

DIR="$CH/basic/ret2libc1"
cd "$DIR"

_title "4. ret2libc1：system@plt 和 /bin/sh"

_cmd "cat ret2libc1.c"
cat ret2libc1.c
_pause

_cmd "查找 system@plt 和 /bin/sh"
python - <<'PY'
from pwn import *

elf = ELF('./ret2libc1', checksec=False)
print("system@plt =", hex(elf.plt['system']))
print("/bin/sh    =", hex(next(elf.search(b'/bin/sh'))))
PY
echo "偏移 = 0x70"
_pause

_run_exp "$DIR" 1
_pause
