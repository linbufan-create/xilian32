# Tang Nano 20K On-board microSD Driver (English)

**[English](tn20_sd.en.md) | [中文](tn20_sd.zh.md)**

---

# Tang Nano 20K On-board microSD Driver (English)

Default config read-only. Optional `-SdWrite` build and single-block write interface see end of document.

When using default read-only SD controller's [serial loader](tn20_loader.md), Xingli core can read 512-byte logical sectors from SDHC/SDXC card. Only supports SPI mode, block addressing and single-block read. No SDSC byte addressing, filesystem, write, erase or boot-from-card function.

## Reproduction

Run at repo root, tool dependencies follow serial loader. Build only generates project and bitstream.

```powershell
pwsh -NoProfile -File scripts/build_tn20.ps1 -SdCard
```

Insert card into onboard card slot, in Gowin Programmer execute SRAM Program on this output's `impl/pnr/xilian32_tn20.fs`. Config invalid after power-off. Replace COM4 below with actual onboard serial port.
