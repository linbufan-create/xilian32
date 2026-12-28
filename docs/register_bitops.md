# XL33 register bit operations

An i386 compiler can turn `mask |= 1u << fd` into `BTS ECX, EBX`
(`0F AB D9`). The [compact core](../fpga/rtl/xilian32_compact.sv) accepts
this form with `REG_BITOPS=1` in 32-bit unified SDRAM code. Enable
`EXTERNAL_RAM` and `UNIFIED` in other wrappers. The default is off.
The [GS option](gs_tls.md) is independent. The GS probe does not report
bit operations. Select the correct build before running a guest.

| Operation | Register index | Immediate index | Destination |
| --- | --- | --- | --- |
| BT | 0F A3 | 0F BA /4 | No write |
| BTS | 0F AB | 0F BA /5 | Set bit |
| BTR | 0F B3 | 0F BA /6 | Clear bit |
| BTC | 0F BB | 0F BA /7 | Toggle bit |

The index wraps modulo 32 or 16 according to the operand size. The
compact implementation preserves the upper half on a 16-bit write.
The existing shifter rotates the operand once through all 16 or 32
positions. On the selected cycle it captures the original bit for CF
and changes only the bit entering position zero. It commits on the
last cycle. Other arithmetic flags retain their old values in this
implementation. Software should rely only on CF.

With the extension enabled, memory destinations, LOCK and non-XL33
code take the existing fault path before any operand access or writeback.
No bit-string addressing, new I/O port or atomic memory operation is
provided. The main simulation core and decoder are unchanged.

## Checks and build

```powershell
pwsh -NoProfile -File scripts/run_tn20_bitops.ps1
pwsh -NoProfile -File scripts/run_tn20_loader.ps1 -RegBitOps
pwsh -NoProfile -File scripts/run_tn20_loader.ps1 -RegBitOps -GsTls
pwsh -NoProfile -File scripts/build_tn20.ps1 -Loader -RegBitOps -GsTls
pwsh -NoProfile -File scripts/build_tn20.ps1 -Loader -RegBitOps -GsTls -SdCard -SdWrite -FlashReader -DesktopSlot -Video -VideoMode 1080p30 -WideDesktop
```

The [testbench](../sim/tb_xilian32_tn20_bitops.sv) builds instruction
bytes independently, reads and updates the expected bit by direct index,
and checks all registers, flags, the stop address, register write count
and stalled RAM traffic. It covers 1,024 combinations of operation,
width, index form, index and old bit, 16 register aliases and 64 fault
cases. A second instance rejects 16 cases with the option disabled.
The loader checks exercise the existing UART and software interrupt
paths. The Gowin commands generate bitstreams only. They do not program
a board. Installer and non-loader profiles reject `-RegBitOps`.

## XL33 寄存器位操作

编译器构造描述符集合时，可能把移位和按位或合成一条 `BTS`。需要运行这类
程序时，在统一 SDRAM 加载器中启用 `-RegBitOps`。该选项和 `-GsTls`
相互独立。GS 探测端口无法判断是否支持位操作，运行前需要核对构建参数。

四条指令均把修改前的位送入 CF。`BT` 不写寄存器，另外三条分别置位、清位、
翻转。16 位操作保留寄存器高半部。位索引按操作数宽度取模，复用移位器轮转
16 或 32 拍后提交。扩展开启时，内存目标、LOCK 前缀和非 XL33 模式均走
故障路径。上面的命令只运行仿真和构建，不会烧录开发板。仿真及布局布线
结果不能替代开发板执行和显示器验证。
