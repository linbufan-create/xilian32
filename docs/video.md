# Xilian-32 compact video

The [display controller](../fpga/common/xilian32_video.sv) runs on the compact
platform clock. It owns its text RAM and framebuffer. It does not fetch over
the CPU memory bus. Existing builds leave the video ports disabled.

## Connect a monitor

On a Tang Nano 20K, connect the onboard HDMI connector to a monitor that
accepts 480p. Select that input and keep USB connected for power and serial
input. The [board wrapper](../fpga/tang_nano_20k/xilian32_tn20_video.sv)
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

The console mirrors writes to COM1's transmit register, excluding divisor
writes. It accepts printable ASCII, CR, LF, backspace and form feed. The
[5x7 glyphs](../fpga/common/xilian32_font.sv) use 8x16 cells. Rows scroll,
column 80 wraps, and a blinking underline marks the cursor. A received
keystroke appears only if software echoes it. Binary writes to COM1 may
produce visible characters. Serial operation does not depend on a display.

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

## Reproduce checks

```powershell
pwsh -NoProfile -File scripts/run_video.ps1
pwsh -NoProfile -File scripts/run_platform.ps1 -Video
pwsh -NoProfile -File scripts/run_platform.ps1
pwsh -NoProfile -File scripts/synth_platform.ps1 -Video
```

Verilator checks timing, borders, scrolling, pixel expansion, TMDS decoding
and running disparity. The platform test checks the XL glyphs from a real ROM
boot with both memory latency models. The last command maps the generic
platform including video to Gowin GW2A, AMD/Xilinx 7 series and Intel Cyclone V.
These are logic mappings, not implementations of three physical connectors.
For timing, check the board report for both 27 MHz and 135 MHz generated
clocks and zero setup/hold violations, including reset removal.
