# Xingli Core Running x86 Programs on Tang Nano 20K (English)

**[English](tang_nano_20k.en.md) | [中文](tang_nano_20k.zh.md)**

---

# Xingli Core Running x86 Programs on Tang Nano 20K (English)

This document records the default **8 KiB on-chip RAM** version. To use the entire **8 MiB in-package SDRAM** as data memory and stack, see [SDRAM version build and full-capacity test](tn20_sdram.md). Both versions use the same board and same serial settings, boot test and memory layout differ.

Board-level slim version uses GW2AR-LV18QN88C8/I7 and onboard 27 MHz clock. After power-on configuration, CPU fetches from `0xFFFFFFF0`, executes [boot.asm](../fpga/tang_nano_20k/boot.asm). Program initializes COM1, tests registers, memory, stack and integer arithmetic, on success outputs 1 to port `0x80`, lights user LED on pin 15, then accepts requests via serial. During normal operation this LED stays on.

## Connection and reproduction

At repo root use PowerShell 7, NASM, MSYS2 UCRT64 Verilator and Gowin Education 1.9.11.03. Connect board to computer via USB. Below two commands only do simulation and build.

```powershell
pwsh -NoProfile -File scripts/run_regression.ps1 -NamePattern 'run_tn20*.ps1' -Jobs 2
pwsh -NoProfile -File scripts/build_tn20.ps1
```
