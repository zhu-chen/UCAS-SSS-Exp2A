#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

_title "总结：保护机制与 ROP 技术路线"

cat <<'EOF'
ret2text       : 程序里已有完整代码路径，直接返回过去
ret2shellcode  : 数据段可执行，写入并执行 shellcode
ret2syscall    : 没有 system，用 gadget 设置寄存器后 int 0x80
ret2libc1      : PLT 调用 system，自己构造 cdecl 栈帧
ret2libc2      : 没有 /bin/sh，用 gets 写到 buf2，再用 system
ret2libc3      : 泄露 GOT 中的 libc 地址，计算 system 和 /bin/sh
hitcon-level5  : 64 位下用 __libc_csu_init 控制 rdx/rsi/rdi

核心思路：NX 阻止执行注入代码，但挡不住复用已有代码和函数。
EOF

_pause
