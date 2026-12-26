# Xingli Core Slim Version Using Tang Nano 20K's 8 MiB SDRAM (English)

**[English](tn20_sdram.en.md) | [中文](tn20_sdram.zh.md)**

---

# Xingli Core Slim Version Using Tang Nano 20K's 8 MiB SDRAM (English)

**Every configuration or KEY1 reset overwrites all SDRAM content.** After test completes, stack, normal data and serial program computation results all use SDRAM. Instructions still fetched from independent 64 KiB ROM window. This configuration only uses flat 23-bit physical data address in Xingli core board-level integer subset, and uses address size to cover access high address. No protected mode, paging, loading executable from RAM or unified fetch implemented.

## Build and retest

Use PowerShell 7, NASM, MSYS2 UCRT64 Verilator and Gowin Education 1.9.11.03. Below commands execute at repo root, will not touch development board.

```powershell
pwsh -NoProfile -File scripts/run_regression.ps1 -NamePattern 'run_tn20*.ps1' -Jobs 2
pwsh -NoProfile -File scripts/build_tn20.ps1 -Sdram
```

Omitting `-Sdram` builds original [8 KiB on-chip RAM version](tang_nano_20k.md). When using SDRAM, script puts project into newly created `build/obj_tn20_sdram_*` directory. Output includes boot binary, NASM listing, generated ROM, project, timing report and `impl/pnr/xilian32_tn20.fs`.
