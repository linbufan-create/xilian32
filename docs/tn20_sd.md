# Tang Nano 20K On-board microSD Driver (English)

Default config read-only. Optional `-SdWrite` build and single-block write interface see end of document.

When using default read-only SD controller's [serial loader](tn20_loader.md), Xingli core can read 512-byte logical sectors from SDHC/SDXC card. Only supports SPI mode, block addressing and single-block read. No SDSC byte addressing, filesystem, write, erase or boot-from-card function.

## Reproduction

Run at repo root, tool dependencies follow serial loader. Build only generates project and bitstream.

```powershell
pwsh -NoProfile -File scripts/build_tn20.ps1 -SdCard
```

Insert card into onboard card slot, in Gowin Programmer execute SRAM Program on this output's `impl/pnr/xilian32_tn20.fs`. Config invalid after power-off. Replace COM4 below with actual onboard serial port.

## Tang Nano 20K On-board microSD Driver (Chinese)

# Tang Nano 20K 板载 microSD 驱动

默认配置只读。可选的 `-SdWrite` 构建与单块写入接口见文末。

使用默认只读 SD 控制器的[串口加载器](tn20_loader.md) 时，星璃核可从 SDHC/SDXC 卡读取 512 字节逻辑扇区。仅支持 SPI 模式、块寻址和单块读取。没有 SDSC 字节寻址、文件系统、写入、擦除或从卡启动功能。

## 复现

在仓库根目录运行，工具依赖沿用串口加载器。构建只生成工程与位流。

```powershell
pwsh -NoProfile -File scripts/build_tn20.ps1 -SdCard
```

将卡插入板载卡槽，在 Gowin Programmer 中对本次输出的 `impl/pnr/xilian32_tn20.fs` 执行 SRAM Program。断电后配置失效。把下面的 COM4 换成板载串口实际端口。

```powershell
pwsh -NoProfile -File scripts/send_tn20.ps1 -Port COM4 -File examples/tn20/sd_read.c -WaitForHalt
```

[示例](../examples/tn20/sd_read.c) 读取 CSD v2 并以十六进制打印容量，单位为 MiB，向下取整。依次读取 LBA 0、1、0，每次验证 CRC16，两份 LBA 0 逐字节一致才显示 `SD READ PASS`。串口不输出扇区内容。正常返回会看到 `XL32 DONE` 和 `XL32 READY`。失败时打印 `SD FAIL` 和一位十六进制错误码，非零返回触发启动代码的 `UD2`，加载器报告 `XL32 FAULT`。

## C 接口和端口

包含 [sd.h](../fpga/tn20_c/sd.h)，先调用 `sd_init()`，成功后调用 `sd_read_block(lba, dst)`。两者均返回 0 表示成功。调用方提供至少 512 字节可写缓冲区，失败时丢弃缓冲内容。读取错误码 1、2、3、4 分别表示数据令牌错误、CRC 不符、等待令牌超时、命令未获成功响应。

[控制器](../fpga/rtl/xilian32_sd_spi.sv) 使用 27 MHz 时钟分频至 375 kHz，SPI mode 0。按 [Sipeed 板级约束](https://github.com/sipeed/TangNano-20K-example/blob/main/nestang/src/nestang.cst) 连接 CS、MOSI、CLK、MISO 到 81、82、83、84 脚。参见 [SD SPI 协议说明](https://elm-chan.org/docs/mmc/mmc_e.html)。

| 字节端口 | 用途 |
| --- | --- |
| 0x90 | 读状态，高六位固定为 101001，bit 1 为 CS 引脚电平，bit 0 为忙。写命令号，或写 0xFF 释放 CS 并产生 8 个时钟 |
| 0x91 | 写任意值只发送 0xFF，空闲后读出接收字节 |
| 0x92–0x95 | 从低到高写入 CMD17 的 32 位 LBA |

忙时忽略写操作。两条命令之间需释放 CS。默认配置仅允许命令号 0、8、9、17、41、55、58，没有任意字节发送端口。常规构建不启用这些引脚。

## 仿真

`pwsh -NoProfile -File scripts/run_tn20_sd.ps1` 通过串口加载同一个 C 示例。[卡模型](../sim/sd_model.svh) 在 SPI 引脚检查命令和读取时的 MOSI，模拟 32 GiB 卡。第二次运行翻转 LBA 0 的一个 CRC 位，预期为 `SD FAIL A` 和 `XL32 FAULT`，随后应回到加载器。

## Optional embedded XL33 boot image

Build a trusted flat 32-bit guest at address 0x2000, then pass its binary path to
`pwsh -NoProfile -File scripts/build_tn20.ps1 -BootImage path/to/guest.bin`.
This enables the SD loader and packs 1..32768 bytes into 2 KiB Gowin pROM banks.
It only builds the bitstream. The generator embeds the full image, so do not use
private data or credentials as a boot image.

On system reset the ROM reads byte port 0x98 sequentially, copies the image to
SDRAM and reuses the serial loader's readback CRC16 and XL33 entry code.
CRC mismatch, guest halt or guest fault returns to the serial monitor. Reset
starts the embedded image again. Without -BootImage the port is absent and
the serial monitor starts as before. Test via SRAM Program before programming
the board's external configuration flash. The ROM itself reads pROM. A small guest such as the
[XilianOS stage 1](https://github.com/linbufan-create/xilianOS/tree/feat/sd-boot-fat32/boot)
can then load a larger kernel from FAT32.

## Opt-in single-sector writes

```powershell
pwsh -NoProfile -File scripts/build_tn20.ps1 -SdWrite -BootImage C:/Tools/XilianOS/build/stage1.bin
```

This builds a write-capable bitstream. Omitting -SdWrite keeps the original
read-only command whitelist, even with -BootImage. Use SRAM Program for a
temporary test. Never remove a card or reset during an active write.

- The clock, reset, LBA registers and SPI mode are unchanged. The write variant
  adds CMD13 (status) and CMD24 (one 512-byte block). Port 97h reads C7h in
  this variant. The old variant returns the last RX byte, so the value alone
  is not proof that a write succeeded.
- With CS high and the engine idle, set LBA, write A5h to 97h, then issue CMD24
  at 90h. The next accepted port write consumes the arm. LBA zero is forbidden.
  Poll the response with 91h. Only after a successful R1, send FEh, 512 data
  bytes and two CRC bytes via 96h. Wait for idle between writes. Release CS to
  cancel the remaining byte count. Busy writes are ignored.
- [sd_write.h](../fpga/tn20_c/sd_write.h) checks acceptance, bounded busy
  polling and CMD13. Callers own partition bounds, data readback and filesystem
  consistency. The arm prevents accidental commands, and trusted code can
  intentionally write arbitrary nonzero sectors. No isolation is provided.

Run `scripts/run_tn20_sd_write.ps1` for command framing, read-only defaults,
one-shot arming, LBA zero, token and byte limits. Run `scripts/run_tn20_sd.ps1`
for the existing read and damaged CRC cases. If the MSYS2 assembler or DLL
search fails on Windows, the following session-local settings select the
UCRT64 tools and statically link the test executable.

```powershell
$env:COMPILER_PATH = 'C:/msys64/ucrt64/bin/'
$env:LDFLAGS = '-static'
```
