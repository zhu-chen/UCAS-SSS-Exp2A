# 2A 演示视频终端脚本

这套脚本用于 15~18 分钟的 2A 演示视频。终端内容会提前准备好，录制时只需要：

1. 打开终端；
2. 运行 `bash EX2A/demo/run_all.sh`；
3. 每讲完一步按 `Enter` 继续；
4. 对着当前屏幕讲解即可，不需要现场输入命令。

录完 `run_all.sh` 后，如需重录某一题，可以单独运行对应脚本，例如：

```bash
bash EX2A/demo/01_ret2text.sh
```

## 脚本顺序与建议时长

| 脚本 | 内容 | 建议时长 |
|---|---|---|
| `00_intro.sh` | 实验目标、工具 | 1.5 分钟 |
| `01_ret2text.sh` | ret2text | 2 分钟 |
| `02_ret2shellcode.sh` | ret2shellcode | 2 分钟 |
| `03_ret2syscall.sh` | ret2syscall | 2.5 分钟 |
| `04_ret2libc1.sh` | ret2libc1 | 1.5 分钟 |
| `05_ret2libc2.sh` | ret2libc2 | 1.5 分钟 |
| `06_ret2libc3.sh` | ret2libc3 | 2 分钟 |
| `07_level5.sh` | hitcon-level5 ret2csu | 3.5 分钟 |
| `08_summary.sh` | 总结 | 1 分钟 |

## 说明

- `run_exp` 会自动向 shell 发送 `id`、`echo PWNED`、`exit`，所以你不需要现场输入；
- gdb 部分使用 `gdb -batch` 输出，屏幕上只展示关键寄存器和计算结果；
- 录制时请先执行 `source EX2A/tools/env.sh`，脚本内部也会自动执行；
- 不需要的分段可以直接跳过，最后把录好的片段按顺序拼接成一个 MP4；
- 如果录制环境没有可用的 PTY，可以临时用 `DEMO_PIPE=1 bash EX2A/demo/run_all.sh`，但实际录制建议使用正常模式。
