# Xilian-32 compact video

The [display controller](../fpga/common/xilian32_video.sv) runs on the compact
platform clock. It owns its text RAM and framebuffer. It does not fetch over
the CPU memory bus. Builds without `-Video` leave the video ports disabled.

## Connect a monitor

On a Tang Nano 20K, connect the onboard HDMI connector to a monitor that
accepts the selected timing. Select that input and keep USB connected for
power and serial input. The [board wrapper](../fpga/tang_nano_20k/xilian32_tn20_video.sv)
sends DVI-compatible TMDS video only. There is no EDID negotiation, audio,
USB keyboard interface or capture feedback.

From the repository root in PowerShell 7:

```powershell
pwsh -NoProfile -File scripts/build_tn20.ps1 -Video
```

This builds the unified serial loader with SDRAM, IDT, read-only SD and
video. It does not program the board. Use the resulting
`impl/pnr/xilian32_tn20.fs` with **SRAM Program** for a volatile test.
The board restarts and loses RAM contents. Flash is unchanged. Use the
[loader](tn20_loader.md) for XL33 guests or a compatible XilianOS kernel.
A bare video build has no embedded SD boot stage.

To include the [XilianOS Flash bootstrap](https://github.com/linbufan-create/xilianOS/tree/feat/console-fb0#embedded-flash-boot),
add `-BootImage path/to/embedded.bin`. Add `-SdWrite` only for guests that
need card writes. The scripts generate a 16-bit pROM stream counter, with
one 2 KiB bank per block. The default 480p build leaves 25 banks for the
XL33 payload (50 KiB). Without video the counter addresses up to 64 KiB. Always check
the final resource and timing reports. A guest HLT or fault still returns
to the serial loader. Power cycling reloads the programmed configuration.

At reset the console mirrors writes to COM1's transmit register, excluding divisor
writes. It accepts printable ASCII, CR, LF, backspace and form feed. The
[5x7 glyphs](../fpga/common/xilian32_font.sv) use 8x16 cells. Rows scroll,
column 80 wraps, and a blinking underline marks the cursor. A received
keystroke appears only if software echoes it. Binary writes to COM1 may
produce visible characters. Serial operation does not depend on a display.

## Choose a Tang Nano 20K video mode

Select the timing at build time. All modes retain the C2 text and RGB332
ports. **HD output still needs a physical monitor test.** The resolution on
the wire differs from the number of pixels the CPU draws.

| Options after `-Video` | Output | Centered 160x120 graphics | Extra plane | Max `-BootImage` |
| --- | --- | --- | --- | ---: |
| Default or `-VideoMode 480p` | 720x480 at 59.94 Hz | 640x480 (4x) | None | 50 KiB |
| `-VideoMode 720p60` | 1280x720 at 60 Hz | 960x720 (6x) | None | 44 KiB |
| `-VideoMode 1080p30` | 1920x1080 at 30 Hz | 1440x1080 (9x) | None | 44 KiB |
| `-VideoMode 1080p30 -WideDesktop` | 1920x1080 at 30 Hz | 1440x1080 (9x) | 320x180 indexed, full screen (6x) | 12 KiB |

Build one of these serial-loader images from the hardware repository root.
Each [build](../scripts/build_tn20.ps1) prints its own project directory.
The bitstream is `impl/pnr/xilian32_tn20.fs` under that directory.

```powershell
pwsh -NoProfile -File scripts/build_tn20.ps1 -Video -VideoMode 720p60
pwsh -NoProfile -File scripts/build_tn20.ps1 -Video -VideoMode 1080p30
pwsh -NoProfile -File scripts/build_tn20.ps1 -Video -VideoMode 1080p30 -WideDesktop
```

For a board with [XilianOS A/B kernels already installed](https://github.com/linbufan-create/xilianOS/blob/feat/cyrene-desktop/docs/spi_boot.md#pair-layout-for-the-cyrene-desktop),
use the matching first stage from the adjacent XilianOS checkout. The
size limit applies to this stage. The kernels live in external SPI Flash.

```powershell
pwsh -NoProfile -File scripts/build_tn20.ps1 -Video -VideoMode 1080p30 -WideDesktop -SdWrite -FlashReader -BootImage ../XilianOS/build/spi_pair.bin
```

The stage prefers B, checks recovery slot A if B fails validation, then
tries SD and finally the UART loader. `-FlashReader` enables read access to
the kernel slots. `-SdWrite` lets running software write to the card.
Building these files writes nothing to the board, Flash or SD card.

For an installed HD kernel in slot C, the [three-slot build](https://github.com/linbufan-create/xilianOS/blob/feat/hd-desktop/docs/hd_boot.md)
uses a different first stage. The following command produces the read-only
NOR boot configuration for that layout.

```powershell
pwsh -NoProfile -File scripts/build_tn20.ps1 -Video -VideoMode 1080p30 -WideDesktop -SdWrite -FlashReader -DesktopSlot -BootImage ../XilianOS/build/spi_hd.bin
```

The [C installer](tn20_spi.md#optional-hd-desktop-slot) is a separate SRAM
target. It cannot replace an occupied slot. No installer is included in the
normal boot configuration.

## Color bar test

Start at `XL32 READY` with the serial terminal closed. Use the actual COM port.
The [test program](../examples/tn20/video.c) fills one frame, switches modes
and waits for a byte. The example waits ten seconds and returns to the loader.

```powershell
pwsh -NoProfile -File scripts/send_tn20.ps1 -Port COM4 -File examples/tn20/video.c
if ($LASTEXITCODE) { throw 'Upload failed' }
$uart = [IO.Ports.SerialPort]::new('COM4',562500,'None',8,'One')
try {
  $uart.ReadTimeout = 10000
  $uart.Open()
  Start-Sleep -Seconds 10
  $uart.Write('x')
  $uart.ReadTo('XL32 READY')
} finally { $uart.Dispose() }
```

Check for eight bars from white through yellow, cyan, green, magenta, red
and blue to black, with a black and white checkerboard below. Check that
text returns after the key. Serial status confirms controller operation
only. A physical monitor is required to verify the link and color order.

## Byte I/O

| Port | Direction | Meaning |
| --- | --- | --- |
| 0x3D0 | IN | Bits 7:2 identify the device (mask 0xFC, value 0xB0). Bit 1 marks the first complete frame. Bit 0 selects graphics. |
| 0x3D0 | OUT | 0 selects text, 1 selects graphics after a full frame, 2 rewinds the pixel pointer, 3 clears text. |
| 0x3D1 | OUT | RRR GGG BB, left to right, top to bottom, wrapping at 19,200 bytes. |

Use byte IN/OUT instructions. After reset, write 2 to 0x3D0, stream 19,200
pixels to 0x3D1 and write 1 to 0x3D0. The complete flag stays set until
reset. Rewind does not erase the frame. There is one framebuffer, so live
updates can tear. Fill it in text mode to hide intermediate pixels.
Writing 0 restores the accumulated terminal. The ports are specific to
Xilian-32 and do not emulate a PC VGA adapter.

### Direct console and random pixel access (revision C2)

Check the 0x3D0 device signature **before** reading 0x3D2. Only use the
following extensions if 0x3D2 reads 0xC2. Older video images support the
stream and COM1 mirror above. All coordinates are zero based.

| Port | Direction | Meaning |
| --- | --- | --- |
| 0x3D0 | OUT | 4 selects direct text, resets attribute to 0x07 and clears. 5 resets to the COM1 mirror and clears. |
| 0x3D0 | OUT | In direct mode, 3 clears and homes, 6 hides the cursor, 7 shows it, 8 scrolls up and moves to (0,29). |
| 0x3D2 | IN / OUT | Read 0xC2. Write ASCII 32..126 to the cursor in direct mode. X increments up to 79. Software handles control characters and wrap. |
| 0x3D3, 0x3D4 | IN / OUT | Column 0..79, row 0..29. Invalid writes are ignored. |
| 0x3D5 | IN / OUT | Background in bits 7:4, foreground in bits 3:0. Each cell stores its own attribute. |
| 0x3D6, 0x3D7 | IN / OUT | Pixel offset. Write low byte then high to commit. Reads return the current pointer. Seeks before full or beyond 19199 are ignored. |
| 0x3D8 | IN | Bit 0 direct, bit 1 cursor enabled, bit 2 text fill busy, bit 3 readback valid. |
| 0x3D9, 0x3DA | IN | Sampled character and attribute at the current cursor in direct mode. |
| 0x3DB | IN | Sampled RGB332 byte at the current pixel pointer after a full frame. |

In direct mode COM1 writes never change text memory. Modes 0 and 1 switch
the visible plane without clearing the other. Command 3 uses the current
attribute for spaces (2400 clocks). Command 8 rotates a 32-row ring and
clears only the new bottom row (80 clocks). Poll busy until clear before
other text operations. The palette follows ANSI order: black, red, green,
yellow, blue, magenta, cyan, white, then their bright variants. Color 0
is the original dark navy and 7 the original pale white.

Any video OUT invalidates readback. Set coordinates or seek, wait for bit
3, then read the samples without auto-increment. The hardware reuses both
synchronous RAM read ports outside the 640x480 canvas. A valid sample
requires a fresh read after the last write or fill. It verifies RAM contents
independently of the software shadow. It cannot verify the HDMI cable or sink.
Return to mode 5 before handing control back to a serial-only program.

### HD and wide desktop ports

After detecting C2, read 0x3DC. The Tang HD builds return 0xD1 for
720p60 or 0xD2 for 1080p30. Bit 2 records a missed C2 row deadline until
reset (0xD5 or 0xD6). The default 480p build returns 0xFF. Software can
detect the optional [wide plane](../fpga/common/xilian32_video_wide.sv)
by checking that `(inb(0x3DD) & 0xFC) == 0xE0`.

| Port | Direction | Meaning |
| --- | --- | --- |
| 0x3DD | IN | Bit 1 marks a complete initial fill. Bit 0 reports the requested plane, 1 for wide. |
| 0x3DD | OUT | 0 returns to C2, 1 requests wide after the initial fill, 2 rewinds. Write `0x80 + (offset >> 8)` to commit a valid byte seek after the low byte. |
| 0x3DE | OUT | Two fixed Cyrene palette indices per byte, left pixel in bits 7:4. Advance by one byte and wrap after offset 28799. |
| 0x3DF | OUT | Latch the low eight bits of the byte offset. |

Rewind, write 28,800 bytes in row order (160 bytes per row), then request
wide. The controller ignores seeks before the first complete fill or
outside the buffer. Rewind preserves contents and the full flag. C2 mode
commands 0, 1, 4 and 5 also cancel wide selection. A two-flop synchronizer
transfers the request to the pixel clock. The selection takes effect on
the last blank line before a new frame. The status bit reports the request
immediately. The wide buffer has no CPU read port. Live writes can tear
because the two clocks access a single buffer.

## Porting

Define `XILIAN32_VIDEO` when compiling [platform.f](../fpga/common/platform.f).
The platform adds `rgb_o[23:0]` (red in the high byte), active-high `de_o`
and active-low `hs_o`, `vs_o`. All outputs are synchronous to the supplied
27 MHz clock. Sample after the RAM read latency together with DE and sync.
A different board must supply its own clock, reset, pins and output PHY.
The [TMDS encoder](../fpga/common/xilian32_tmds.sv) has no vendor cells.
Only the Tang wrapper selects rPLL, CLKDIV, OSER10 and TLVDS_OBUF.
[Pin reference](https://github.com/sipeed/TangNano-20K-example/blob/main/hdmi/src/hdmi.cst).

| Axis | Active | Front porch | Negative sync | Back porch | Total |
| --- | ---: | ---: | ---: | ---: | ---: |
| Horizontal | 720 | 16 | 62 | 60 | 858 |
| Vertical | 480 | 9 | 6 | 30 | 525 |

The frame rate is about 59.94 Hz. A centered 640x480 canvas leaves 40
black pixels on each side. RGB332 pixels expand to 4x4. The board uses
135 MHz DDR serialization and a divide-by-five pixel/system clock.

### HD clocking and row transfer

The [HD scaler](../fpga/common/xilian32_video_hd.sv) keeps the CPU and C2
RAM at 27 MHz. Both HD profiles use positive sync and 74.25 MHz pixels.
The timings match Linux DRM [CTA VIC 4](https://github.com/torvalds/linux/blob/master/drivers/gpu/drm/drm_edid.c#L802-L806)
(1650x750 total) and [VIC 34](https://github.com/torvalds/linux/blob/master/drivers/gpu/drm/drm_edid.c#L966-L970)
(2200x1125 total). The [PLL settings](https://github.com/sipeed/TangNano-20K-example/blob/main/hdmi/src/gowin_rpll/TMDS_rPLL.v#L39-L44)
yield 371.25 MHz for DDR serialization, or 742.5 Mb/s per data lane.
1080p60 would require 742.5 MHz and 1485 Mb/s per lane, exceeding the
GW2AR-18 [PLL limit of 625 MHz](https://cdn.gowinsemi.com.cn/DS226.pdf#page=50)
and [OSER10 limit of 1200 Mb/s](https://cdn.gowinsemi.com.cn/DS226.pdf#page=47).

The renderer produces 640 samples for each of 240 distinct C2 rows.
Two line buffers alternate between writing and scanning. Synchronized
one-bit toggles request the first or next row and acknowledge completion.
Only one request can be outstanding. A missed deadline blanks the rest
of the C2 frame. Scanning resumes at a new frame once the pending write
finishes. The wide plane reads its own dual-clock RAM directly.

The [HD timing check](../scripts/check_tn20_hd_timing.ps1) requires zero
setup and hold violations, valid clocks, CPU and pixel timing coverage,
nonnegative pulse-width slack and the specific first-stage synchronizer
exceptions. The dedicated serializer clock has no fabric Fmax measurement.
These checks cannot establish electrical signal quality or monitor lock.

The Tang Nano 20K wide build with the slot C reader, SD writes and
9,494-byte stage used 45 of 46 BSRAMs. Gowin V1.9.11.03 Education
reported zero setup and hold endpoint violations, with fabric Fmax
45.165 MHz for the 27 MHz CPU clock and 82.650 MHz for the 74.250 MHz
pixel clock. The run also emitted EX3073 for unused CLKOUTP, PR1014
for generic clock routing on clk_i_d, and TA1132 for the divider during
clock discovery. The final timing tables include both generated clocks
and an analyzed pixel domain. Retain the routing warning for board review.
The USB mirror and RTL replay check the digital data path only.

## Reproduce checks

```powershell
pwsh -NoProfile -File scripts/run_video.ps1
pwsh -NoProfile -File scripts/run_platform.ps1 -Video
pwsh -NoProfile -File scripts/run_platform.ps1
pwsh -NoProfile -File scripts/synth_platform.ps1 -Video
```

Verilator checks timing, borders, scrolling, pixel expansion, TMDS decoding
and running disparity, direct text, attributes, scroll wrap, readback and seek bounds. The platform test checks the XL glyphs from a real ROM
boot with both memory latency models. The last command maps the generic
platform including video to Gowin GW2A, AMD/Xilinx 7 series and Intel Cyclone V.
These mappings cover logic only. Only the Tang wrapper supplies a physical connector.
For 480p timing, check the board report for both 27 MHz and 135 MHz generated
clocks and zero setup/hold violations, including reset removal.

For HD builds, run these additional checks from the repository root.

| PowerShell script | Coverage |
| --- | --- |
| [run_video_hd.ps1](../scripts/run_video_hd.ps1) | Both rasters, timing, borders, text, graphics and C2 readback |
| [run_video_cdc.ps1](../scripts/run_video_cdc.ps1) | Mid-row stalls, blanking, recovery and reset |
| [run_tmds_hd.ps1](../scripts/run_tmds_hd.ps1) | [Pipelined encoder](../fpga/common/xilian32_tmds_hd.sv), control symbols, decoded bytes and disparity |
| [run_tn20_hd.ps1](../scripts/run_tn20_hd.ps1) | [32-bit guest](../examples/tn20/video_hd.asm) through the simulated UART loader in both HD modes |
| [run_video_wide.ps1](../scripts/run_video_wide.ps1) | Packed pixel order, seek bounds, palette, frame switching and C2 fallback |

## Replay a RAM snapshot

With a [C2-aware XilianOS kernel](https://github.com/linbufan-create/xilianOS/tree/feat/console-fb0)
running, use its `scripts/capture.ps1` to retrieve either plane over the serial
port. The raw text file is 4800 bytes (ASCII byte, attribute byte per cell in
visible row order). The raw pixel file is 19200 consecutive RGB332 bytes.
From this repository, substitute the path printed by the capture tool:

```powershell
pwsh -NoProfile -File scripts/run_video.ps1 -Snapshot "path/to/Text.bin"
```

The regular tests run first. The replay then writes the RAM contents via the
controller ports, waits for a frame boundary, and writes the active RGB samples
to `scanout.ppm` in a new build directory. The output includes the two 40-pixel
borders. It omits the blinking cursor and blanking intervals. This is an RTL
rendering of stored data. It does not sample the physical TMDS link.

Replay a C2 text or RGB332 capture at both HD timings, or supply a separate
28,800-byte packed desktop image. The latter must come from the software
framebuffer. It cannot be read using the C2 capture command.

```powershell
pwsh -NoProfile -File scripts/run_video_hd.ps1 -Snapshot "path/to/Text.bin"
pwsh -NoProfile -File scripts/run_video_wide.ps1 -Snapshot "path/to/Wide.bin"
```

The scripts print paths to `scanout-720p.ppm` and `scanout-1080p.ppm` for
C2, or `scanout-wide.ppm` for the full-screen desktop.
