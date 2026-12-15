# 实验 2A 环境配置说明

按《实验 2 讲解 2026》中 2A 的要求配置：

- 复现课堂讲授的 4~5 种 ROP：`ret2text`、`ret2shellcode`、`ret2syscall`、`ret2libc1/2/3`；
- 从 CTF-wiki 中/高级 ROP 中任选题目：已准备候选题目及其源码/二进制；
- 提供 pwntools、checksec、gdb + pwndbg、ROPgadget、ropper、LibcSearcher、one_gadget 等工具；
- 提供 32 位 glibc 2.23 运行环境，用于 `ret2libc3` 的版本匹配。

## 1. 目录结构

```text
/home/zc/2026-SSS/
├── pyproject.toml              # uv 项目依赖（默认清华 PyPI 镜像）
├── uv.lock                     # 锁定版本
├── EX2A_SETUP.md               # 本文件
├── 实验 2 讲解 2026.pdf
├── .venv/                      # uv 管理的 Python 3.10 环境
└── EX2A/
    ├── report/                 # 报告目录
    ├── screenshots/            # 截图目录
    ├── challenges/
    │   ├── basic/
    │   │   ├── ret2text/       # ret2text + ret2text.c + ref_exploit.py
    │   │   ├── ret2shellcode/  # RWE bss 版 + ret2shellcode_NX 原版
    │   │   ├── ret2syscall/
    │   │   ├── ret2libc1/
    │   │   ├── ret2libc2/
    │   │   └── ret2libc3/      # 含 libc-2.23.so 和 glibc 2.23 补丁副本
    │   ├── medium/
    │   │   ├── hitcon-level5/  # ret2csu 候选（推荐）
    │   │   └── hctf2016-brop/  # BROP 候选
    │   └── advanced/
    │       ├── srop-smallest/  # SROP 候选（推荐）
    │       └── ret2dlresolve-pwn200/  # ret2dlresolve 候选
    └── tools/
        ├── env.sh              # 激活环境、设置工具 PATH
        ├── verify_env.sh       # 环境自检
        ├── build_libc223_copy.sh
        ├── build_libc223_amd64_copy.sh
        ├── brop_server.py      # hctf2016-brop 的本地 fork server
        ├── bin/
        │   ├── gdb             # 加载本地 pwndbg 的 gdb 包装器
        │   ├── one_gadget
        │   └── run223          # 用 glibc 2.23 loader 运行 32 位程序
        ├── gdbinit             # 本地 gdb 配置，不修改 ~/.gdbinit
        ├── libc-2.23/          # ld-2.23.so + libc-2.23.so（Ubuntu 2.23-0ubuntu7）
        ├── libc-2.23-amd64/    # 64 位 ld-2.23.so + libc-2.23.so
        ├── pwndbg/             # pwndbg 2024.08.29（兼容 Python 3.10）
        └── gems/               # one_gadget 2.1.1（Ruby gem）
```

> `ref_exploit.py` 是 CTF-wiki / ctf-challenges 仓库中的官方参考脚本，部分仍是 Python 2 写法，**仅用于对照学习，不要直接复制作为自己的 exp**。自己的利用代码建议命名为 `exp.py` 放在对应题目目录，报告中写明思路与调试过程。

## 2. uv 环境

项目根目录已经建立 `pyproject.toml` 和 `uv.lock`，使用 uv 统一管理：

```bash
cd /home/zc/2026-SSS

# 按锁文件同步环境（会安装 dependencies 和 dev 组）
uv sync

# 也可以不激活直接运行
uv run python -c "from pwn import *; print(context.arch)"

# 激活环境（后续命令都建议先执行）
source EX2A/tools/env.sh
```

`env.sh` 会：

- 激活 `.venv`；
- 把 `EX2A/tools/bin` 加入 `PATH`，让 `gdb` 自动使用本地 pwndbg；
- 设置 `UV_CACHE_DIR` 和 `XDG_CACHE_HOME` 到项目内目录，避免污染 `~/.cache`；
- 导出 `SSW_LIBC223`、`SSW_LD223` 两个路径变量。

已登记的 Python 依赖：

| 工具 | 版本 | 用途 |
|---|---|---|
| pwntools | 4.15.1 | 编写 exploit、ELF 解析、checksec、ROP |
| capstone | 5.0.2 | 反汇编（按 pwndbg 2024.08.29 要求锁定） |
| ROPgadget | 7.3 | 搜索 gadget |
| ropper | 1.13.13 | 另一个 gadget 搜索工具 |
| LibcSearcher | 1.1.5 | 通过 libc.rip 在线识别 libc |
| ipython | 8.12.3 | 交互调试 |
| patchelf | 0.19.3.0 | 修改 ELF 解释器/RPATH |
| ziglang | 0.13.0 | 配合 `.venv/bin/cc32` 编译 32 位程序 |

另外安装的软件：

| 工具 | 版本/位置 | 说明 |
|---|---|---|
| gdb | 12.1（系统） | 调试器 |
| pwndbg | 2024.08.29（`EX2A/tools/pwndbg`） | gdb 插件，兼容本机 Python 3.10 |
| one_gadget | 2.1.1（`EX2A/tools/gems`） | 查找 one-gadget |
| glibc 2.23 | `EX2A/tools/libc-2.23` | 32 位 `ld-2.23.so` + `libc-2.23.so` |
| glibc 2.23 (amd64) | `EX2A/tools/libc-2.23-amd64` | 64 位 `ld-2.23.so` + `libc-2.23.so`，用于 `hitcon-level5` |

## 3. 题目文件说明

### 3.1 基础题（2A 必复现）

| 题目 | 文件 | 说明 |
|---|---|---|
| ret2text | `challenges/basic/ret2text/ret2text` | i386，NX 开，PIE 关；`secure()` 内有 `system("/bin/sh")` |
| ret2shellcode | `challenges/basic/ret2shellcode/ret2shellcode` | i386；bss 段被设为 **RWE**，可执行，配套 `ret2shellcode.c` |
| ret2shellcode_NX | `challenges/basic/ret2shellcode/ret2shellcode_NX` | ctf-challenges 原版，bss 为 RW（不可执行）；用于对照理解“最后一块拼图” |
| ret2syscall | `challenges/basic/ret2syscall/ret2syscall` | i386 静态链接；利用 `pop eax; ret`、`pop edx/ecx/ebx; ret`、`int 0x80` |
| ret2libc1 | `challenges/basic/ret2libc1/ret2libc1` | 有 `system@plt` 和 `/bin/sh` 字符串 |
| ret2libc2 | `challenges/basic/ret2libc2/ret2libc2` | 无 `/bin/sh`，用 `gets` 写到 `.bss` 再 `system` |
| ret2libc3 | `challenges/basic/ret2libc3/ret2libc3` | 需先泄露 `__libc_start_main`，再二次利用 |

**ret2shellcode 版本差异**：CTF-wiki 页面上传的原版 bss 段没有执行权限，直接跳到 `buf2` 会段错误。课堂上讲的是“rwx 区域（buf2）”，所以这里使用和 base-rop 仓库一致的、已把 bss 改为 RWE 的版本作为 `ret2shellcode`，并保留原版为 `ret2shellcode_NX`。

**ret2libc3 的 libc**：题目附带的 `libc-2.23.so` 是 Ubuntu GLIBC 2.23-0ubuntu7（Build ID `98dbab72...`）。为了本地复现，提供两种启动方式：

```bash
# 方式一：用 ld-2.23 直接启动
run223 challenges/basic/ret2libc3/ret2libc3

# 方式二：使用已 patch 好解释器和 RPATH 的副本，调试更方便
gdb challenges/basic/ret2libc3/ret2libc3_glibc223
```

`ret2libc3_glibc223` 由 `tools/build_libc223_copy.sh` 从原题复制后用 patchelf 生成，原题 `ret2libc3` 未被修改。若移动了目录，重新执行该脚本生成副本即可。

> 提示：`ret2libc3` 第一次返回 `main` 和第二次返回 `main` 时，`main` 入栈时的栈对齐不同，因此两次覆盖返回地址的偏移会相差 8 字节（参考脚本中分别是 112 和 104），建议在 gdb 中观察 `esp` 对齐变化，自行确认。

`ret2libc3` 题目自带 libc，离线计算偏移最稳妥：

```python
libc = ELF("EX2A/challenges/basic/ret2libc3/libc-2.23.so")
base = leaked___libc_start_main - libc.symbols["__libc_start_main"]
system = base + libc.symbols["system"]
binsh = base + next(libc.search(b"/bin/sh"))
```

`LibcSearcher` 1.1.5 通过 libc.rip 在线查询，只给一个泄露符号时可能返回多个候选，需要继续用第二个泄露地址约束或手动选择；本地有 libc 文件时直接用 `ELF` 计算即可。

### 3.2 中级 ROP 候选

| 题目 | 文件 | 技术点 | 说明 |
|---|---|---|---|
| hitcon-level5 | `challenges/medium/hitcon-level5/level5` | ret2csu | 64 位，附源码 `level5.c` 和 libc 2.23；推荐作为中级题 |
| hctf2016-brop | `challenges/medium/hctf2016-brop/brop` | BROP | 64 位，需反复连接，自带 `libc-2.23.so` |

`hctf2016-brop` 需要类似 `socat ... fork` 的服务端。环境里没有 socat，提供了 Python 版 fork server：

```bash
python EX2A/tools/brop_server.py    # 监听 127.0.0.1:9999
```

`hitcon-level5` 本地复现建议使用 `level5_glibc223`（已通过 patchelf 绑定 64 位 glibc 2.23），配合同目录 `libc-2.23.so` 计算偏移，避免系统 libc 版本不同带来的偏差：

```bash
cd EX2A/challenges/medium/hitcon-level5
python exp.py
```

该副本由 `tools/build_libc223_amd64_copy.sh` 生成，原题 `level5` 未被修改。

### 3.3 高级 ROP 候选

| 题目 | 文件 | 技术点 | 说明 |
|---|---|---|---|
| srop-smallest | `challenges/advanced/srop-smallest/smallest` | SROP | 64 位静态链接、无 libc；推荐作为高级题 |
| ret2dlresolve-pwn200 | `challenges/advanced/ret2dlresolve-pwn200/` | ret2dlresolve | 2015-XDCTF-pwn200，含 32/64 位、no-relro/partial-relro 多个版本及源码 |

中高级题的 CTF-wiki 说明：

- 中级：<https://ctf-wiki.org/pwn/linux/user-mode/stackoverflow/x86/medium-rop/>
- 高级：<https://ctf-wiki.org/pwn/linux/user-mode/stackoverflow/x86/advanced-rop/advanced-rop/>

## 4. 常用命令

```bash
source /home/zc/2026-SSS/EX2A/tools/env.sh

# 查看保护
checksec --file=EX2A/challenges/basic/ret2text/ret2text

# 搜索 gadget
ROPgadget --binary EX2A/challenges/basic/ret2syscall/ret2syscall --only "pop|ret"
ROPgadget --binary EX2A/challenges/basic/ret2syscall/ret2syscall | grep "int 0x80"

# 用 pwndbg 调试
gdb EX2A/challenges/basic/ret2text/ret2text
# 常用：b main / b *0x... / r / ni / si / stack 20 / vmmap / info registers

# one_gadget
one_gadget EX2A/challenges/basic/ret2libc3/libc-2.23.so

# 环境自检
bash EX2A/tools/verify_env.sh
```

编写 pwntools 脚本时，若在无 pty 的环境遇到 `OSError: out of pty devices`，把

```python
p = process("./challenge")
```

改成

```python
p = process("./challenge", stdin=PIPE, stdout=PIPE, stderr=PIPE)
```

即可。普通终端下默认的 `PTY` 方式通常可用。

## 5. 镜像源与来源说明

- **Python 包**：`pyproject.toml` 中配置了清华 PyPI 镜像 `https://pypi.tuna.tsinghua.edu.cn/simple` 为默认 index，`uv lock` / `uv sync` 会优先使用。
- **Ruby gem**：`one_gadget` 从清华 RubyGems 镜像 `https://mirrors.tuna.tsinghua.edu.cn/rubygems/` 安装。
- **题目文件**：来自 CTF-wiki 官方仓库 <https://github.com/ctf-wiki/ctf-challenges>（基础题、hitcon-level5、hctf2016-brop、smallest、2015-XDCTF-pwn200）。
- **ret2shellcode RWE 版本**：来自 <https://github.com/LittleNewton/base-rop>，其 README 说明了对 ctf-challenges 原版 bss 权限的修正。
- **pwndbg**：来自 <https://github.com/pwndbg/pwndbg>，锁定 tag `2024.08.29`（新版要求 Python 3.11+，本机 gdb 内置 Python 3.10）。
- **glibc 2.23**：Ubuntu 16.04 的旧版 2.23-0ubuntu7 已不在国内镜像保留，因此从 Launchpad 获取 `libc6_2.23-0ubuntu7_i386.deb`，解包后与题目自带 libc 的 Build ID 核对一致。
- GitHub 内容未找到稳定可用的国内镜像，使用官方源下载；如需复核，可用文件中记录的 Build ID / SHA256 进行校验。

## 6. 复现当前配置

```bash
cd /home/zc/2026-SSS
uv sync
bash EX2A/tools/build_libc223_copy.sh
bash EX2A/tools/build_libc223_amd64_copy.sh
bash EX2A/tools/verify_env.sh
```
