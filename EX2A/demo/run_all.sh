#!/usr/bin/env bash
# Record the whole 2A demo in one go. Press Enter at each pause.
set -u
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
for script in \
    00_intro.sh \
    01_ret2text.sh \
    02_ret2shellcode.sh \
    03_ret2syscall.sh \
    04_ret2libc1.sh \
    05_ret2libc2.sh \
    06_ret2libc3.sh \
    07_level5.sh \
    08_summary.sh
do
    bash "$DIR/$script"
done
