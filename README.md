# Xilian-32

**[English](README.en.md) | [中文](README.zh.md)**

---

## Xilian-32 (English)

## Choose your starting point

| Goal | Implementation | Evidence |
| --- | --- | --- |
| Enter a 32-bit software interrupt | Compact XL33 INT 80h and IRETD | [Frame and fault checks](examples/tn20/int80.asm) |
| Run a bare-metal C program | Tang Nano 20K compact core, unified SDRAM and serial loader | [Board tests and setup](docs/tn20_loader.md) |
| Read microSD sectors | Optional Tang Nano 20K SPI controller and SDHC/SDXC C driver with CRC16 | [Read-only demo](docs/tn20_sd.md) |
| Bring up the board | ROM with 8 KiB scratch RAM or a separate 8 MiB SDRAM sweep | [Board guide](docs/tang_nano_20k.md) · [Memory test](docs/tn20_sdram.md) |
| Study interrupts and address translation | Simulation SoC with PIC, PIT, UART, MMU and TLB | [Pipeline](docs/pipeline.md) · [Verification ledger](docs/verification.md) |

## Software interrupt on the compact core

The unified 32-bit SDRAM build reports 0x80 at byte port 0x99. In this profile
`CD 80` reads the 8-byte interrupt gate at 0x400 (fixed IDT base zero).
Its low word is the low half of the handler address, followed by selector 8,
attributes 0x8E00 and the high half of the address. Reserve that entry and
at least 12 writable stack bytes. At handler entry [ESP], [ESP+4] and [ESP+8]
contain the next EIP, CS and EFLAGS in 32-bit slots. `CF` (IRETD) restores
the return address, ESP and CF, PF, AF, ZF, SF and OF. External IRQs stay
disabled. This same-level gate provides no isolation or general IDT support.

Use unprefixed encodings. Unsupported vectors, malformed gates, out-of-range
frames and invalid return targets fault to the serial monitor. Run
`pwsh -NoProfile -File scripts/run_tn20_loader.ps1` for the pin-level checks.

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
