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
256 bytes. A hardware page counter starts at zero on reset and locks out
further WREN and program commands after 1,024 pages. No erase or address
input is implemented. The guest checks the ID, blank space, WEL, WIP
and full readback. Interruption can leave a partial image.

The [reader bench](../sim/tb_xilian32_flash_reader.sv) and
[installer bench](../sim/tb_xilian32_slot_installer.sv) check pin-level
traffic and the last address. Use the independent readback guest after
programming to check the actual board contents.

## Tang Nano 20K bring-up

The C2 video configurations below used the same kernel and SD write option.
The Gowin P&R reports for GW2AR-18C gave the following results.

| Configuration | Boot payload in pROM | BSRAM used | BSRAM free |
| --- | ---: | ---: | ---: |
| Embedded compressed kernel | 47,989 bytes | 45 / 46 | 1 |
| SPI first stage | 8,978 bytes | 26 / 46 | 20 |

The installed SPI configuration used 9,380 of 20,736 logic units. The timing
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
