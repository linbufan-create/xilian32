# Tang Nano 20K SPI NOR boot

The compact loader shares the configuration Flash with a separate kernel.
The FPGA reads its configuration at zero. After configuration the user design
owns MSPI through Gowin's `-use_mspi_as_gpio 1` option. Check the
[pin constraints](../fpga/tang_nano_20k/flash.cst), the configuration extent
below 4 MiB and the availability of the slot before provisioning.

| Range | Use |
| --- | --- |
| From 0x000000 | Configuration including XL33 ROM and the small first stage |
| 0x400000 through 0x43FFFF | 256 KiB slot starting with the XOS1 header |

Follow the [XilianOS guide](https://github.com/linbufan-create/xilianOS/blob/feat/spi-kernel-boot/docs/spi_boot.md)
to build the OS first. These commands only generate files or run simulations.

```powershell
pwsh -NoProfile -File scripts/run_flash_reader.ps1
pwsh -NoProfile -File scripts/run_slot_installer.ps1
pwsh -NoProfile -File scripts/build_tn20.ps1 -SlotInstaller
pwsh -NoProfile -File scripts/build_tn20.ps1 -Video -SdWrite -FlashReader -BootImage ../XilianOS/build/spi_stage.bin
```

Use the installer **only in SRAM** with a trusted UART guest and a blank
slot. The video configuration contains only the NOR reader. The separate
`-SdWrite` option preserves the explicit SD file creation command.
Omit it for hardware read-only SD. Both boot paths read SD without writing.

## Read-only I/O

The [reader](../fpga/rtl/xilian32_flash_reader.sv) uses SPI mode 0, MSB
first, with SCK at one quarter of the platform clock (6.75 MHz on this board).
It holds CS and SCK low between bytes.

| Byte access | Effect |
| --- | --- |
| OUT 0x9C, 0 | Release CS and drop the current transfer |
| OUT 0x9C, 1 | From idle, read three JEDEC ID bytes with 0x9F |
| OUT 0x9C, 2 | From idle, read up to 256 KiB with 0x03 at 0x400000 |
| IN 0x9C | 0xA0 idle, 0xA2 shifting, 0xA3 byte available |
| IN 0x9D | Consume one available byte and prime the next, otherwise return 0xFF |

The final byte returns the reader to idle. Stop early with command zero.
The reader exposes no raw opcode, address, erase or program path.

## Temporary installer

The [installer](../fpga/rtl/xilian32_slot_installer.sv) wraps the same
reader. Its build excludes video, a boot image and SD writes.
Commands 0x10, 0x11 and 0x12 at 0x9C issue WREN, read status register 1
and begin Page Program. Read status via 0x9D at 0xA3. Status 0xB2 means
busy. At 0xB3 send one payload byte to 0x9D. Each page consumes exactly
256 bytes. In the full-window build the counter resets to zero and locks out
further WREN and program commands after 1,024 pages. No erase or address
input is implemented. The guest checks the ID, blank space, WEL, WIP
and full readback. Interruption can leave a partial image.

The [reader bench](../sim/tb_xilian32_flash_reader.sv) and
[installer bench](../sim/tb_xilian32_slot_installer.sv) check pin-level
traffic and the last address. Use the independent readback guest after
programming to check the actual board contents.

## Upper-only installer for the Cyrene desktop

The optional [paired XilianOS boot](https://github.com/linbufan-create/xilianOS/blob/feat/cyrene-desktop/docs/spi_boot.md)
uses the two halves of the same 256 KiB window. Retain a known working
XOS1 image in A at 0x400000. B starts at 0x420000 and ends at 0x43FFFF.
Both images include the header within the 128 KiB limit per half.

```powershell
pwsh -NoProfile -File scripts/build_tn20.ps1 -SlotInstaller -UpperSlot
pwsh -NoProfile -File scripts/build_tn20.ps1 -Video -SdWrite -FlashReader -BootImage ../XilianOS/build/spi_pair.bin
```

The first command produces an **SRAM-only** installer. It starts at page
512, forces address bit 17 high in every program command, and stops at
page 1024. While idle, reading 0x9D returns the signature 0xB1. The matching
guest requires that signature and checks the entire lower half before
writing to blank B. The original installer and all normal boot builds
return 0xFF there while idle. Do not substitute the full-window installer.
Both variants use the same read pointer starting at 0x400000.

The second command uses the existing read-only peripheral. The sequence
for normal startup is B, A, SD, UART. With either installer the CPU has no
erase command. Keep the previous verified boot FS and both XOS1 files.
The [installer testbench](../sim/tb_xilian32_slot_installer.sv) checks every
address in each variant and verifies write lockout at the end.

## Optional HD desktop slot

The [wide desktop](video.md) can boot its kernel independently of the
existing A and B images. Reserve 0x440000 through 0x45FFFF for C and
follow the [OS build and provisioning guide](https://github.com/linbufan-create/xilianOS/blob/feat/hd-desktop/docs/hd_boot.md).
With `-DesktopSlot` and `-FlashReader`, command 3 at 0x9C reads
exactly this 128 KiB window and then stops. An early stop works as for
command 2. Command 2 still starts at A. Without the option command 3
is ignored. All runtime profiles are read-only on NOR.

The temporary `-SlotInstaller -DesktopSlot` profile has an idle 0x9D
signature of 0xB4. It hardwires address bits 23 through 17 to 0x22
and stops accepting write enables and page programs after 512 pages.
The serial guest checks the entire blank window and verifies all bytes
including unused space after programming. No erase opcode, address input
or mid-image restart is available. Keep this build in SRAM only.

The reader and installer simulations cover complete windows, invalid
commands, abort, page addresses, the mutually exclusive B/C selectors
and write lockout. The build script rejects combining these selectors.

## Tang Nano 20K bring-up

All three C2 configurations enable SD writes. The first two used the same
kernel. The paired build adds the desktop kernel and retains the earlier
SPI kernel for recovery.
The Gowin P&R reports for GW2AR-18C gave the following results.

| Configuration | Boot payload in pROM | BSRAM used | BSRAM free |
| --- | ---: | ---: | ---: |
| Embedded compressed kernel | 47,989 bytes | 45 / 46 | 1 |
| Single-image SPI first stage | 8,978 bytes | 26 / 46 | 20 |
| Paired SPI first stage | 9,278 bytes | 26 / 46 | 20 |

The single-image SPI configuration used 9,380 of 20,736 logic units. The timing
report showed zero setup and hold violations for the analyzed paths. The
installed FS SHA-256 was
`968c68c83f7ceab95e0f6d794e3a8aa66d7bd96867f85916eebbbeab44a0e0e3`.

On the tested 0x0B4017 part, the blank-slot boot reached the 37,918-byte
SD kernel. After programming, the read-only guest compared the entire
slot against the packed kernel and erased padding. Four JTAG reconfiguration
cycles from persistent Flash reached the 73,888-byte SPI kernel and shell.
The board also ran the manual SD boot and serial upload paths. The display
checks used the serial test harness. Physical power removal and visual
monitor inspection were outside this run.

The paired configuration used 9,494 of 20,736 logic units. Its timing report
showed zero setup and hold violations on the analyzed paths. The boot FS
reported user code 0x8594 and SHA-256
`c93625eee9f6613647a580ec6c6c695ebc7607d00a7a6c9768752c7f2fcdf885`.
The previous FS still verified after programming B. The installed paired FS
passed the programmer's write verification and a separate verify operation.
A UART guest running on the read-only configuration compared all 262,144
bytes against both XOS1 files and erased padding. With B blank the paired
stage started A in SRAM testing. After provisioning, reloading from NOR
started B by default and the three UART overrides started A, SD and the
serial ROM respectively. See the [OS verification notes](https://github.com/linbufan-create/xilianOS/blob/feat/cyrene-desktop/docs/spi_boot.md#tang-nano-20k-checks).
