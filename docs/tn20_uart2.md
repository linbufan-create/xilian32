# Tang Nano 20K auxiliary UART (COM2)

Pass `-Uart2` to [build_tn20.ps1](../scripts/build_tn20.ps1) to add a second
[16550 subset](../rtl/xilian32_uart16550.sv) to the compact SoC. The default
build leaves the two header pins unassigned and reads 0xFF at COM2.
The option applies to the local RAM, SDRAM, loader and video tops.
It does not change the generic simulation SoC, ROM, or COM1 console mirror.

## Connections

| Direction at the FPGA | FPGA | V3923 | XEB-01A R0.2 | ESP32-C3 |
| --- | --- | --- | --- | --- |
| TX, idle high | P73 | J6.1 / IDC2 | R1, JP1 3-4, U2 3 to 6 | GPIO6 RX |
| RX, pull-up | P74 | J6.2 / IDC4 | R2, JP1 1-2, U2 2 from 7 | GPIO7 TX |
| Original USB console | P69 TX, P70 RX | Onboard USB bridge | No change | - |

The [V3923 schematic, page 1](https://dl.sipeed.com/TANG/Nano_20K/2_Schematic/v3923/Tang_Nano_20K_3923_Schematics.pdf)
places both HSPI header lines on bank 1 with VCCO at 3.3 V.
[Physical constraints](../fpga/tang_nano_20k/uart2.cst) use LVCMOS33.
Disconnect other drivers before enabling P73. Configure shunts with both
sides off. For the isolated radio fit both JP1 links horizontally, leave
J7 unused and power J9 separately. J8 is the radio programming UART0.
For a host-side 3.3 V TTL adapter instead, remove both links, cross TX/RX
on J7 and use J7.3 for ground. Leave adapter power disconnected.
See the [ESP-AT serial connections](https://docs.espressif.com/projects/esp-at/en/latest/esp32c3/Get_Started/Hardware_connection.html).
Use UART1 for AT commands with hardware flow control disabled.

## Byte I/O contract

COM1 remains at 0x3F8-0x3FF. COM2 has its own divider, RX and TX FIFOs,
line status and scratch register. The CPU asserts a one-cycle chip select
for each byte IN or OUT. Reads are combinational and side effects occur on
the selected rising edge. The interrupt output is unused. Poll with timeouts.

| Port | Read | Write |
| --- | --- | --- |
| 0x2F8 | RBR, zero if empty | THR |
| 0x2F9 | IER | IER |
| 0x2FA | IIR | FCR, 0x07 enables and clears both FIFOs |
| 0x2FB | LCR | Bit 7 selects DLL/DLM instead of the first two ports |
| 0x2FC | MCR | Bit 4 enables internal loopback |
| 0x2FD | LSR, read clears sticky errors | Ignored |
| 0x2FE | MSR | Ignored |
| 0x2FF | SCR | SCR |

Check LSR bit 0 before reading and bit 5 before writing. LSR bit 6 means
both the shift register and queue are empty. A full TX FIFO drops new writes.
RX overrun sets bit 1. Check bits 3 and 4 for framing errors and break.
Reset disables FIFO mode (one queued byte). Enabled depth is 16 bytes per
direction. Sustained input requires prompt software service.

The SoC uses 27 MHz and the existing asynchronous reset assertion with
synchronized release. The UART synchronizes asynchronous P74 internally
using two flip-flops. No new clock domain or timing exception is introduced.
A radio-only reset does not clear the UART. Drain stale data before retrying.

The line format is fixed 8N1. Baud = 27000000 / (16 * divisor).
COM2 resets to divisor 15, or **112500 baud**, 2.34375% below 115200.
Divisor 3 gives 562500. Set divisors only while idle. An ideal nominal
115200 peer passed pin simulation. Check the actual endpoint and oscillator
tolerance before continuous use. Matching both endpoints at 112500 avoids
the nominal mismatch if the peer supports that rate.

## Reproduce

~~~powershell
pwsh -NoProfile -File scripts/run_tn20_uart2.ps1
pwsh -NoProfile -File scripts/run_tn20_loader.ps1 -Uart2 -GsTls -RegBitOps
pwsh -NoProfile -File scripts/run_tn20_loader.ps1
pwsh -NoProfile -File scripts/build_tn20.ps1 -Loader -Uart2
pwsh -NoProfile -File scripts/build_tn20.ps1 -Video -VideoMode 1080p30 -WideDesktop -SdWrite -FlashReader -DesktopSlot -GsTls -RegBitOps -Uart2
~~~

Build scripts generate files only. Once a suitable XL33 loader is running
and a ready ESP-AT peer is attached, send the [one-shot C probe](../examples/tn20/uart2_at.c)
through the original console. Replace COM4 with the actual loader port.

~~~powershell
pwsh -NoProfile -File scripts/send_tn20.ps1 -Port COM4 -File examples/tn20/uart2_at.c -WaitForHalt
~~~

The probe expects exclusive access to COM2. It checks SCR, sets both
divisor bytes, clears the FIFOs and sends one AT command with CR/LF.
It reports `COM2 AT OK` on COM1 for a framed OK response. On failure,
`COM2 absent` or `COM2 no OK` is followed by the SDK's FAULT return.
No credentials, flash writes or network configuration commands are sent.

## Design self-test scope

Verilator 5.054 exercised concurrent TX and RX, reset in a frame, full
address decoding, latch isolation, continuous reply bytes, a divider
change, simulated command echo and loader recovery. A disposable copy
wired COM2 RX to COM1 RX and failed the guest check as expected.
The same C guest also exercised the missing-port path without the option.

Gowin V1.9.11.03 Education, GW2AR-LV18QN88C8/I7, wide 1080p30 command above:
10437/20736 logic, 40/46 BSRAM. The final pin report lists P73 output
and P74 input on bank 1. The HD timing checker passed with zero reported
setup/hold violations. EX3073 (unused PLL output), TA1132 (clock creation)
and PR1014 (generic clock routing) were reported. The final report lists
27, 74.25 and 371.25 MHz. This is not physical I/O timing, CDC or board
sign-off. No physical radio or network transaction was tested.
