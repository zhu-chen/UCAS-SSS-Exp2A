#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

_title "实验 2A：栈溢出与 ROP 利用"

printf '本次演示内容：\n\n'
printf '  %-14s %s\n' "ret2text"      "跳到程序已有的 system(\"/bin/sh\") 代码"
printf '  %-14s %s\n' "ret2shellcode" "把 shellcode 写入可执行的 buf2"
printf '  %-14s %s\n' "ret2syscall"   "用 gadget + int 0x80 执行 execve"
printf '  %-14s %s\n' "ret2libc1"     "system@plt + /bin/sh，构造栈帧"
printf '  %-14s %s\n' "ret2libc2"     "用 gets 写入 /bin/sh，再调用 system"
printf '  %-14s %s\n' "ret2libc3"     "泄露 __libc_start_main，计算 libc 基址"
printf '  %-14s %s\n' "hitcon-level5" "64 位 ret2csu"

_cmd "python --version"
python --version
_cmd "gdb --version | head -1"
gdb --version | head -1
_cmd "ROPgadget --version | head -1"
ROPgadget --version | head -1

_pause
