# Tang Nano 20K Unified Memory and USB Serial Loader (English)

**[English](tn20_loader.en.md) | [中文](tn20_loader.zh.md)**

---

# Tang Nano 20K Unified Memory and USB Serial Loader (English)

Slim version located in `fpga/tang-nano-20k` branch. On-board ROM runs Xingli core supported x86 instructions, receives program via 16550. After boot, instructions, data and stack share same 8 MiB SDRAM. Program only writes volatile memory. Only upload trusted bare-metal programs, loader has no isolation or authentication.

## Quick use

At repo root use PowerShell 7, NASM and Gowin Education to build. Computer communicates via development board USB debugger serial, example port COM4. Close terminal occupying that port before upload.

```powershell
pwsh -NoProfile -File scripts/build_tn20.ps1 -Loader
```

Use Gowin Programmer's SRAM Program to download `impl/pnr/xilian32_tn20.fs` from that output directory to GW2AR-18C. Configure once then can continuously upload. After power-off need reconfigure. Default build uses on-chip RAM, `-Sdram` used alone runs [full-capacity self-test](tn20_sdram.md), will overwrite SDRAM.
