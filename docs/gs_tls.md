# XL33 single-slot GS extension

The [compact core](../fpga/rtl/xilian32_compact.sv) can supply the thread
pointer for a trusted, single-task Linux i386 runtime. It implements one
flat data base in the 32-bit SDRAM profile. There is no descriptor table
lookup, ring check, FS base, guest isolation or hardware thread scheduler.
The separate simulation CPU is unchanged.

## Build and probe

```powershell
pwsh -NoProfile -File scripts/run_tn20_gs.ps1
pwsh -NoProfile -File scripts/run_tn20_loader.ps1 -GsTls
pwsh -NoProfile -File scripts/build_tn20.ps1 -Loader -GsTls
```

The first two commands run Verilator. The last builds a Gowin project
without programming the board. Add `-GsTls` to a normal loader, SD, video
or flash-reader build. The default is off. The slot installer does not
accept it. Other wrappers can set `GS_TLS=1` with `UNIFIED=1` and
`EXTERNAL_RAM=1`. Probe from 32-bit XL33 mode before touching any GS
instruction. The legacy Tang wrapper returns 0xFF at unassigned ports.

| Byte operation | Meaning |
| --- | --- |
| IN 0xB0 | 0x67 identifies the extension |
| OUT 0xB1, 0xB2, 0xB3 | Stage low, middle and high bytes of a linear base |
| OUT 0xB4, 1 | Commit all three bytes together. A base at or above 8 MiB faults |
| OUT 0xB4, 0 | Clear staged and active values and invalidate GS |

These ports stay inside the enabled compact core. Reads of 0xB1 through
0xB4 return zero. Writing 0xB0 or using another commit value faults.
After committing, load selector 0x33 with `mov gs,ax`. Zero unloads the
selector and retains the descriptor. Updating a loaded slot changes the
base immediately. A memory reference with GS unloaded faults. The kernel
clears the slot when a program exits. HLT or a guest fault also clears it
when returning to the ROM monitor.

Address generation truncates a 16-bit effective address before adding
the GS base. The sum wraps at 32 bits, allowing negative TLS offsets.
The normal check covers the entire operand before any byte is written.
LEA returns the offset and implicit stack accesses stay flat. The option
also enables 8/16/32-bit register XCHG, including AL/AH aliases, using two
writes to the existing register file. Memory XCHG and LOCK are unsupported.

## Companion SDK

The C SDK accepts `-SplitSections` for constrained pROM builds. Clang
emits separate function and data sections for the existing linker
garbage collector. The default SDK flags, reset vector and link address
are unchanged. XilianOS uses this option for its embedded C2 shell.
It is independent of the GS hardware option.

## Verification boundary

The [assembly cases](../examples/tn20/gs.asm) use a reset stub, two
records and stack sentinels. The [testbench](../sim/tb_xilian32_tn20_gs.sv)
stalls each byte transfer and checks the stopping IP, all writes, 16-bit
address wrap, invalid selectors and state across consecutive guests.
The loader test exercises the normal ROM, SDRAM model and UART pins.
For an OS-level replay, use the matching XilianOS `tests/compact_uart.py`
with `--gs-tls` and `--legacy-tls` in separate runs.

The 1080p30 wide build with SD write support, the desktop slot and
`spi_hd.bin` passed the project's timing checks at 27, 74.25 and
371.25 MHz. The report lists 10,167/20,736 logic units and 45/46 BSRAMs.
Gowin emitted TA1132 and PR1014 clock warnings. Verify clocks and display
on hardware before relying on this configuration. These results cover
simulation and place and route only.

## 中文说明

在 32 位 XL33 模式下先读 `0xB0`，仅在返回 `0x67` 时使用扩展。按小端顺序将
基址写入 `0xB1` 到 `0xB3`，向 `0xB4` 写 1 提交，再加载选择子 `0x33`。
允许负偏移，最终操作数必须完整落在 8 MiB 内。加载空选择子会取消当前选择，
向 `0xB4` 写 0 则连同基址一起清除。程序退出时由内核清理，硬件返回 ROM 时也会清除。

这套接口面向可信的单任务程序，只支持一个 GS 基址，没有完整的 GDT、线程调度、
内存隔离或带锁的内存交换。上面的命令只做仿真和构建。1080p30 宽屏配置已经过布局布线
和项目时序检查，仍有时钟相关警告。GS 扩展还未加载到实体板。
