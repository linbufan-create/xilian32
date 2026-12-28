# Xilian-32

**[English](README.en.md) | [中文](README.zh.md)**

---

## Xilian-32 (English)

## Choose your starting point

| Goal | Implementation | Evidence |
| --- | --- | --- |
| Boot XilianOS from SPI NOR | A small first stage loads the kernel from a separate slot, with SD and serial recovery | [Boot ports and build options](docs/tn20_spi.md) |
| Connect a second serial device | Optional COM2 on P73 TX and P74 RX with an independent 16550 register bank | [Pinout and AT probe](docs/tn20_uart2.md) |
| Drive a monitor | 80x30 color console and 160x120 RGB332 graphics. Tang Nano 20K builds default to 480p, with 720p60 and 1080p30 options. The 1080p30 build can add a full-screen 320x180 indexed desktop. | [Video ports, build options and HD verification limits](docs/video.md) |
| Test or modify a register bit | Optional XL33 BT, BTS, BTR and BTC with a register or immediate index | [Register bit operations](docs/register_bitops.md) |
| Use a thread-local pointer | Optional XL33 GS base, selector 0x33 and register XCHG | [GS contract and RTL tests](docs/gs_tls.md) |
| Enter a 32-bit software interrupt | Compact XL33 LIDT, SIDT, INT and IRETD | [Vector and limit checks](examples/tn20/idt.asm) |
| Run a bare-metal C program | Tang Nano 20K compact core, unified SDRAM and serial loader | [Board tests and setup](docs/tn20_loader.md) |
| Read microSD sectors | Optional Tang Nano 20K SPI controller and SDHC/SDXC C driver with CRC16 | [Read-only demo](docs/tn20_sd.md) |
| Bring up the board | ROM with 8 KiB scratch RAM or a separate 8 MiB SDRAM sweep | [Board guide](docs/tang_nano_20k.md) · [Memory test](docs/tn20_sdram.md) |
| Study interrupts and address translation | Simulation SoC with PIC, PIT, UART, MMU and TLB | [Pipeline](docs/pipeline.md) · [Verification ledger](docs/verification.md) |

## Software interrupts on the compact core

The unified XL33 SDRAM profile reports 0x80 at byte port 0x99 and programmable
IDT version 1 at 0x9A. Each guest starts with base zero and limit 0x407.
Before the first LIDT only [INT 80h](examples/tn20/int80.asm) at 0x400 is enabled.

Use 32-bit `LIDT m16:32` and `SIDT m16:32` to load and read back the
six-byte little-endian descriptor (inclusive limit, then linear base).
`INT imm8` selects any of 256 entries at `base + 8 * vector`. `INT3` uses
vector 3 and `INTO` takes vector 4 only on overflow. Each gate contains
four 16-bit fields in order: offset low, selector 8, attributes 0x8E00
or 0x8F00, offset high. All eight bytes must fit the limit and SDRAM.

At handler entry [ESP], [ESP+4] and [ESP+8] contain the next EIP, CS and
EFLAGS. `IRETD` restores EIP, ESP and CF, PF, AF, ZF, SF and OF. Use
unprefixed INT and IRETD. Both gate types operate at the same privilege
level with external IRQs disabled. Invalid gates, frames and targets
return to the ROM monitor. There is no automatic exception dispatch.

Run `pwsh -NoProfile -File scripts/run_tn20_loader.ps1` to simulate
[all vectors, nested entry, relocation and faults](examples/tn20/idt.asm).
At XL32 READY, use the following to run the positive test on a board.
A line containing `D` followed by `XL32 DONE` indicates success.

```powershell
pwsh -NoProfile -File scripts/send_tn20.ps1 -Port COM4 -Mode32 -File examples/tn20/idt.asm -WaitForHalt
```

## Architecture

```text
                   Shared SystemVerilog
           decoder  /  integer ALU  /  16550 UART
                       |              |
        +--------------+              +---------------+
        |                                             |
  xilian32_soc                               xilian32_tn20_system
  Simulation path                            Tang Nano 20K path
  core + MMU/TLB                             compact + iterative mul/div
  RAM + optional ROM                         boot ROM + scratch or SDRAM
  PIC + PIT + UART                           COM1 + LED + board pins
```

The simulation core can overlap decode with execution. The compact core runs one instruction at a time and can fetch code from the same SDRAM it uses for data. Its flat 32-bit mode uses a board-specific ROM convention. Full i386 compatibility and OS boot remain open goals.

## Build and verify

Run from the repository root with PowerShell 7. The current runners target Windows with MSYS2 UCRT64 Verilator and GNU Make. The board tests also use NASM. The loader test compiles C with Clang, LLD and ELF-capable GNU Binutils.

```powershell
pwsh -NoProfile -File scripts/lint.ps1
pwsh -NoProfile -File scripts/run_smoke.ps1
pwsh -NoProfile -File scripts/run_regression.ps1 -NamePattern 'run_tn20*.ps1' -Jobs 2
```

For the reference board, build the loader with Gowin Education. Configure the generated bitstream using the [SRAM programming instructions](docs/tn20_loader.md) before uploading. Replace COM4 with the board's serial port.

```powershell
pwsh -NoProfile -File scripts/build_tn20.ps1 -Loader
# After SRAM configuration
pwsh -NoProfile -File scripts/send_tn20.ps1 -Port COM4 -File examples/tn20/hello.c -WaitForHalt
```

The example sums 7 through 22 and prints `Xilian C sum=0xE8`. The [SDRAM sweep](docs/tn20_sdram.md) is a separate build that overwrites memory on reset.

## Roadmap

| Stage | Scope |
| --- | --- |
| Phase 1 · Implemented | Simulation SoC and the Tang Nano 20K compact reference, including SDRAM, UART loading and freestanding C |
| Phase 2 · In development | [Common platform](fpga/common/README.md) with simulation and Yosys mapping for GW2A, Xilinx 7 series and Cyclone V |
| Planned | Implement and test additional Gowin, AMD/Xilinx and Intel board ports |

Only Tang Nano 20K has a documented hardware implementation. See the [development roadmap](https://linbufan-create.github.io/xilian32/roadmap/) and [platform requirements](docs/fpga_board_requirements.md).

## Documentation

| Directory | Contents |
| --- | --- |
| [rtl](rtl/) | Simulation CPU, SoC and shared SystemVerilog modules |
| [fpga/rtl](fpga/rtl/) · [fpga/tang_nano_20k](fpga/tang_nano_20k/) | Compact CPU, SDRAM controller, board tops, constraints and ROM firmware |
| [fpga/tn20_c](fpga/tn20_c/) · [examples/tn20](examples/tn20/) | C startup, linker script, minimal runtime and runnable guests |
| [sim](sim/) · [scripts](scripts/) | Testbenches, regression runners, builds and serial upload |
| [docs](docs/) · [verification](verification/) | [Architecture history](docs/architecture.md), [ISA gaps](docs/isa_gap_audit.md), [exception boundaries](docs/exception_semantics_deviations.md) and evidence |
| [website](website/) | [Site source, local preview and Pages instructions](website/README.md) |

## License

[CERN Open Hardware Licence Version 2, Strongly Reciprocal](LICENSE) · CERN-OHL-S-2.0

---
