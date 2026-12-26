# xilian32 Independent Verification and Bring-up Plan (English)

**[English](verification.en.md) | [中文](verification.zh.md)**

---

# xilian32 Independent Verification and Bring-up Plan (English)

2026-12-25 · Tang Nano 20K optional built-in XL33 image (local design self-test). XilianOS 0.2 image 9910 bytes, SHA-256 `61ECA0B55511959CF0BE5FC9CE33385A4FB5B84E5E20E01AD3559F2974AB5F66`. Bitstream SHA-256 `81DE89A61D42A815A0187FDCA78B91AE7268D993834C8DDC1BD6C597923FA97C`. 6902/20736 Logic, 6/46 BSRAM. At 27 MHz setup/hold violation endpoints all 0, still PR1014 routing warning. SRAM boot, HLT return serial, external Flash program verify, auto-boot after Reprogram and FAT32 mount passed, not physically power-cycled. lint.ps1, run_tn20_sd.ps1 and run_tn20_loader.ps1 passed, latter two cover unembedded kernel original config. Built-in pROM path based on Gowin build and real board result.

2026-12-25 · [Tang Nano 20K microSD read-only driver](tn20_sd.md) (local design self-test). Gowin build `-SdCard` uses 6759/20736 logic cells, at 27 MHz setup/hold negative endpoints all 0, still PR1014 routing warning, external I/O timing signoff not completed. SRAM temporary config bitstream SHA-256 `801C2C640ADAC1CC37BA54A7D558EBDAF7D16F9F5E9C27AA18D759DA2E1D53BF`. Same card on COM4 continuously four times uploaded 1090-byte sd_read.c compiled product, all reported capacity 0x00747C MiB, LBA 0/1 CRC OK, SD READ PASS and returned to XL32 READY. Only verified two different sectors and sector 0 reread consistency, no full disk scan.

This time lint.ps1, run_tn20_sd.ps1, run_tn20_loader.ps1 and run_tn20_sdram.ps1 all passed. SD simulation includes CRC single-bit flip negative control. First negative control mistakenly expected DONE, corrected to FAULT per start.asm nonzero return path then rerun. To solve local MSYS2 assembler and simulation program DLL load failure, three simulations run after setting following variables in current PowerShell process.

```powershell
$env:CXXFLAGS = '-BC:/msys64/ucrt64/bin/'
$env:LDFLAGS = '-BC:/msys64/ucrt64/bin/ -static'
$env:COMPILER_PATH = 'C:/msys64/ucrt64/bin/'
```

2026-12-24 · Xilian-32 naming migration (local design self-test). Main tree and FPGA total 25 RTL source files after restoring names byte-identical to pre-rename `f4aad41`. Updated main tree 16 source files checksum manifest. Historical logs, snapshots, frozen expectations, verification data format, CPUID vendor identifier and boot serial protocol preserve original values. Newly compiled hello.c in loader simulation continuously twice outputs `Xilian C sum=0xE8`.
