## Whole Machine and Self-Developed Motherboard Roadmap (whole_machine_plan) (English)

**[English](whole_machine_plan.en.md) | [中文](whole_machine_plan.zh.md)**

---

## Whole Machine and Self-Developed Motherboard Roadmap (whole_machine_plan) (English)

Scope: System roadmap from off-the-shelf FPGA dev board to custom first-revision motherboard, then subsequent whole-machine expansion. This document only does board-level and whole-machine planning, doesn't specify CPU microarchitecture and CPU internal implementation, nor assumes z86 internal interface; address windows, capacity, clock, parameters appearing in text are board-level suggestions or thresholds, finally frozen jointly by system/CPU/firmware leads.

Status: Planning document, hasn't verified any specific device, price, inventory, timing or performance numbers. All numbers without measurement written as target or threshold, not as conclusion.

## 0. Decided Items (Finalized)

- Whole-machine material premise: User confirmed "definitely buy chips", accepts purchasing DRAM/SRAM chips and other commodity chips. Custom scope = CPU RTL (first-revision FPGA implementation) + memory controller + motherboard + boot firmware + whole-machine integration; commodity chips, connectors, passive components purchased externally, board fab/SMT usually outsourced. No longer list "whether to buy chips" as pending decision, nor discuss wafer fabrication feasibility.
- Main memory finalized: First-revision whole-machine main memory is 64 MiB SDRAM, as Linux main memory, driven by self-developed SDRAM controller. No wavering between 32MB and 64MB.
- R&D roadmap finalized (not directly investing in first board): First use off-the-shelf FPGA dev board (B0) to verify CPU core, self-developed SDRAM controller and boot flow; at B0 acceptance gate freeze bus interface, resource budget, pin assignment and board-level requirement spec, then design and invest in custom first-revision motherboard (B1). Custom board is reproduction and miniaturization of dev board verification conclusions, not first system verification venue.
- First-revision milestone finalized: Serial headless console (Linux power-on auto-boot to user mode, interact via UART). First revision no video, no USB, no PS/2 keyboard, no case; video, keyboard, case etc. placed in B2 optional expansion after first revision, not part of first-revision acceptance conditions. SD/NOR only as boot media candidates, not peripheral expansion.
- Early CPU bring-up assist: B0/B1 early can use FPGA internal BRAM, onboard small-capacity SRAM or debugger-downloaded image; they are only assist, don't replace main memory route. First revision finally must run on 64 MiB SDRAM.
- Still pending: FPGA vendor family, specific off-the-shelf dev board model, package and budget. User has chosen "give me selection thresholds and candidates, I'll buy": first look at thresholds and candidate family types, wait for CPU architecture resource estimate frozen then filter, user purchases themselves. 5.2 only gives thresholds, candidate type trade-offs and evaluation table; this document doesn't purchase, doesn't specify model, doesn't fabricate price and inventory, final resource numbers per architecture estimate.

## 1. Division of Labor and Honest Boundaries (Brief)

| Item | Position in This Project |
|---|---|
| CPU | Self-developed x86 core RTL, first revision synthesized to FPGA (first verify on off-the-shelf dev board, then install on custom board); advanced process ASIC tape-out cost and risk far exceeds personal long-term budget, not first-revision premise, no timeline promise |
| Memory subsystem | Self-developed SDRAM controller (RTL and initialization/refresh/test firmware) + onboard memory subsystem or memory stick PCB; chips purchased externally, don't claim self-manufactured storage dies |
| Motherboard | Self-developed schematic, PCB, power, clock, boot, debug, interface; prototype assembly outsourced or hand-soldered, don't fabricate price/delivery |
| Whole machine | First revision only motherboard + power + serial/JTAG + boot media; case, keyboard, video etc. structural parts and interactive peripherals are optional expansion after first revision |

One sentence: Building self-developed x86 computer = self-developed CPU core (FPGA implementation) + self-developed SDRAM controller + self-developed motherboard + self-developed boot firmware, commodity chips and peripheral devices are default and legal material input.

## 2. Whole-Machine Block Diagram and First-Revision Milestone Configuration

### 2.1 Whole-Machine Block Diagram

```text
                        +-------------------------------------------+
                        |            Self-developed x86 CPU Core (RTL) |
                        |  Fetch/Decode/Execute/Memory/Exception/Interrupt |
                        |  On-chip Boot ROM/stub + JTAG debug module |
                        +---------------------+---------------------+
                                              | SoC internal bus (addr/data/control)
                        +---------------------+---------------------+
                        |           Bus bridge + address decode + timeout |
                        +--+----------+---------+---------+--------+
                           |          |         |         |
                   +------+---+ +----+-----+ +-+------+ +-+-------+
                   |SDRAM ctrl| |Boot media | |UART16550| |GPIO/key|
                   |(self RTL)| |NOR/SD     | |level shf| |LED/dip |
                   +------+---+ +----+-----+ +-+------+ +---------+
                          |          |         |
                   +------+---+ +----+-----+ +-+--------+
                   |64 MiB    | |SPI NOR   | |USB-TTL    |
                   |SDRAM     | |/SD card   | |serial term|
                   |(commodity)| |(firmware/| |(console)  |
                   |          | | kernel/initramfs)|     |
                   +----------+ +----------+ +-----------+

  Early bring-up assist (not main memory): FPGA internal BRAM; optional onboard small SRAM (e.g. 2-4MB) via independent SRAM controller or debug download
  Clock reset: crystal/active clock -> FPGA PLL -> CPU/bus/SDRAM controller clock; POR monitor + manual reset
  FPGA config: JTAG download bitstream (volatile) or config Flash (independent of boot Flash)
  Power: external DC input -> protection -> multi-rail DC-DC/LDO -> each rail power-good -> reset release
  First revision required (serial headless only): above CPU, 64MiB SDRAM, boot media, UART, JTAG, clock reset, power
  After first revision optional (B2, not blocking first revision): PS/2 keyboard, text-mode video output, case; later consider USB/audio/network
```

Note two "Flash" are not the same thing: FPGA config memory saves FPGA bitstream, SRAM-type FPGA loses on power-down, needs config Flash or debugger download each time; boot Flash saves CPU firmware, bootloader, kernel/initramfs. B0/B1 early can only use JTAG download bitstream, to "plug-and-play auto-boot" then enable config Flash or equivalent scheme.

### 2.2 Module Responsibilities

- CPU core/FPGA: Execute x86 instructions, access memory and peripherals via SoC bus; first revision doesn't chase high performance, prioritizes correctness and debuggability.
- Clock and reset: Onboard crystal or clock source input to FPGA, PLL generates core/bus/memory clock; independent power-on reset monitor device or equivalent circuit ensures all power stable, clock oscillating before releasing reset; manual reset button debounced; CPU held in reset before FPGA config complete.
- Self-developed SDRAM controller: Sole main memory path, responsible for power-on initialization, mode register config, refresh, row/column commands, timing counters, byte mask, arbitration and error status; details see section 3.
- Boot Flash/ROM: FPGA internal Boot ROM saves minimal fetch trampoline; external SPI NOR or SD saves bootloader, kernel and initramfs.
- Bring-up assist storage: FPGA internal BRAM capacity small but zero peripheral risk; optional small SRAM (e.g. 2-4MB) only for early firmware/CPU debug foothold. They all don't replace Linux final main memory 64 MiB SDRAM.
- Debug: JTAG for FPGA download, in-system logic analysis (ILA/on-chip debug) and CPU halt/step/read registers; UART for firmware print and Linux console; board leaves test points, power indicator, disconnectable 0-ohm resistor or jumper for branch current measurement.
- Serial is first revision's only interaction channel: 3.3V UART output via USB-TTL or external serial module; first revision doesn't design PS/2, video, USB, audio, network and case.

### 2.3 First-Revision Milestone and Board-Level Configuration (B0 dev board verify first, B1 custom board reproduce)

First-revision milestone (finalized) = serial headless Linux: power-on auto-boot, kernel+initramfs run to user-mode shell, all interaction via UART console. No video, no USB, no PS/2, no case. First run prototype on B0 off-the-shelf FPGA dev board and freeze design, then B1 custom first-revision motherboard reproduces and serves as first-revision acceptance.

1. FPGA and dev board: Wait for CPU architecture resource estimate frozen, then user per 5.2 thresholds and candidate types filters and purchases off-the-shelf FPGA dev board; B0 runs CPU core, self-developed SDRAM controller and boot on selected board; B1 custom first-revision board uses same frozen FPGA family and verified logic config, specific package/resource per B0 measurement, this document doesn't fabricate model or resource numbers.
2. Main memory (finalized): 64 MiB SDRAM, driven by self-developed SDRAM controller. Recommended device category is 3.3V SDR SDRAM, 32-bit data bus, two x16 256Mbit chips each 32MiB in parallel; backup organization is 16-bit bus single x16 512Mbit (need confirm regular channel availability). If FPGA family ultimately leads to DDR3/DDR3L/DDR4, see 3.4 prerequisites. Physical address window suggested 0x0000_0000-0x03FF_FFFF (64MiB), specific base address frozen by system lead. B0 dev board needs onboard compatible SDR SDRAM or expandable SDRAM module to actually test self-developed controller, see 5.2.
3. Boot media: FPGA internal Boot ROM + external SPI NOR (suggest 16MB start, 32MB more roomy, holds bootloader+kernel+initramfs) or SD card; both can coexist. SPI NOR needs SPI read implemented in Boot ROM/bootloader, simple but read speed average; parallel NOR implements XIP simple but many pins, small capacity.
4. Debug and interaction: 3.3V UART, registers as compatible as possible with 16550 (Linux 8250 serial driver, lowest driver risk); JTAG download/debug port; reset button; 2-4 LEDs and few DIP/keys. No video/USB/PS2 interface.
5. Platform required (in FPGA): system timer, interrupt controller, necessary dividers; standard x86 Linux not only needs instruction set, also needs recognizable timer interrupt, serial console, memory info passing and correct boot protocol.
6. Power: external single DC input (e.g. 5V or 12V), protected then multi-rail regulation; specific voltage determined by FPGA/memory/interface levels; each rail has power-good and decoupling; power-on sequence per FPGA and memory manual.
7. First revision out of scope (placed in B2 or later): video, PS/2 keyboard, case, USB, audio, network, large-capacity filesystem, desktop environment. Config Flash can be added in B1 independent boot stage, doesn't block B0.

Platform software interface reminder (unrelated to CPU internal implementation, but critical to whole-machine success): Self-developed x86 running standard Linux usually hits "PC compatible platform assumptions", including entering boot path after reset, memory layout description (e.g. E820), timer/interrupt controller, serial, possibly also ACPI/PCI enumeration. Suggest early use self-developed bootloader directly loading kernel and initramfs and passing params, UART via 16550 compatible path; whether need ACPI/device tree/kernel platform patch determined by firmware and kernel leads early and frozen as "platform contract". Don't estimate all whole-machine risk as "CPU can decode then done".

### 2.4 Board-Level Address Window Suggestion (not bound to z86 implementation)

| Region | Suggestion | Description |
|---|---|---|
| Main memory SDRAM window | 0x0000_0000-0x03FF_FFFF (64MiB) | 64 MiB = 0x0400_0000 bytes = 2^26 bytes; low-end contiguous, self-developed firmware convention simple contiguous memory, first revision doesn't chase PC low-end 640KB/1MB hole compatibility |
| Boot ROM/Flash or alias | x86 reset first fetch linear address 0xFFFF_FFF0 (CS base 0xFFFF0000, EIP=0xFFF0), real mode | Board-level decode must respond to that fetch: FPGA internal Boot ROM/stub does top mapping easiest, then jumps to low-end RAM or Flash; this is x86 architecture fact, doesn't specify CPU microarchitecture |
| MMIO peripheral window | High-end concentrated: UART/timer/interrupt controller/GPIO/SDRAM controller registers | Far from 0x0000_0000-0x03FF_FFFF, doesn't conflict with main memory; specific register offsets defined by SoC lead |
| Unmapped access | Bus timeout/exception | Access hole must not hang bus, easy to catch errors |
| Later expansion | PCI/PCIe large window left near high-end | First revision doesn't need, nor designs for later peripherals prematurely |

Capacity conclusion: 64 MiB for minimal headless Linux (kernel+initramfs+shell/test) has room, more comfortable than 32MB; 32-bit x86 physical address space 4GB, 64MiB only occupies small segment, address space not bottleneck. 64MiB suitable for minimal system and experimental load, shouldn't be expected as full distro/desktop/large compile load; specific occupancy and boot behavior must be measured on B0/B1, this document doesn't fabricate MB numbers.

## 3. Storage Route and 64 MiB SDRAM Controller Details

### 3.1 Storage Trade-offs

| Dimension | FPGA BRAM / Async SRAM | SDR SDRAM (3.3V single data rate) | DDR3/DDR3L/DDR4 |
|---|---|---|---|
| Role (finalized) | Only early bring-up assist, not as 64MiB main memory | Recommended first-revision 64MiB main memory device category | Only alternative when FPGA selection binds mature hard core controller |
| Interface/timing | Simplest: BRAM zero peripheral; async SRAM read/write enable direct connect, no refresh/init | Clock+command+mode register+refresh+row/column management; protocol medium, no DQS source-synchronous capture | DQS read strobe, write training, ZQ calibration, termination and multi-power rails; physical layer hardest |
| Capacity | BRAM on-chip only KB-MB class; single async SRAM common 2-8MB class,拼到64MB要很多颗, pins/cost/power not cost-effective | Two x16 256Mbit each 32MiB=64MiB (32-bit), capacity just right and device common | Single chip capacity usually larger, 64MiB反而可能小于最小常见密度, need confirm purchasable capacity and addressing |
| Routing/layers | BRAM doesn't occupy pins; async SRAM 4-layer can start | Needs impedance control, clock/data timing constraints, suggest 6-layer start | 6-8 layers, strict SI/PI, termination, reference plane, follow vendor reference design |
| Self-developed controller | BRAM controller-free; async SRAM state machine days-level | Weeks-level RTL work, can fully self-develop and simulate board-verify | Physical layer not suggested from-scratch self-develop; digital init/calibration flow still complex |
| Procurement risk | Small-capacity SRAM easy to buy, large-capacity expensive | Mature aging, need regular channel confirm availability and EOL risk | Supply sufficient, but capacity start and voltage compatibility need verify |

Conclusion: 64 MiB SDRAM finalized, first revision doesn't self-develop wafer nor do "multiple SRAM chips拼64MB"; BRAM/small SRAM only used to let CPU run first on dev board/custom board. SDR SDRAM is sweet spot of capacity, self-develop controllability, routing difficulty three; DDR only considered when FPGA family hard core scheme clearly supports (see 3.4).

### 3.2 64 MiB Organization, Address Mapping and Chip Select

- Capacity constant: 64 MiB = 512 Mibit = 0x0400_0000 bytes; regardless of which chip organization chosen, CPU-visible main memory window is 64MiB.
- Recommended organization A (32-bit bus, preferred): Two x16 256Mbit SDR SDRAM, each 32MiB. Two share chip select, clock, RAS#/CAS#/WE#, Bank address, address bus; one connects D[15:0] responsible for low 16 bits, other connects D[31:16] responsible for high 16 bits, 16-bit parallel expanded to 32-bit word. CPU byte address A[25:2] is 32-bit word index, A[1:0] selects 4 byte channels, via each chip's DQM (byte mask) implements byte/halfword write; read selects byte channel. Chip select only one group (single rank), driven by controller CS#.
- Backup organization B (16-bit bus): Single x16 512Mbit (if available)=64MiB; CPU byte address A[25:1] is 16-bit halfword index, A[0] via DQM selects low/high byte; only 16-bit data bus, same capacity but peak bandwidth about half of main organization A, fewer pins. If can't procure 512Mbit x16 SDR SDRAM, 16-bit route naturally eliminated, don't use two 256Mbit强行接16-bit总线当64MiB (that only uses 32MiB).
- Multi-rank (optional, not preferred): If using two x16 256Mbit devices each as one 16-bit rank (each rank 32MiB, two ranks total 64MiB), need CS0#/CS1# decoded by higher address bits, bus more complex and each rank still 32MiB; first revision not recommended, prefer single rank 32-bit.
- Row/column/Bank address mapping: Chip internal row address, column address, Bank address bit count and multiplexing determined by specific datasheet; controller makes them as parameters (row bits, column bits, Bank count, data width, CAS latency, refresh row count etc.), doesn't hardcode a certain chip's bit width into CPU or decode logic. SDR SDRAM address is time-multiplexed: ACTIVE latches row address, READ/WRITE gives column address; specific pin connection determined by device manual and FPGA pin assignment.
- Chip select/decode: CPU physical address falls within 64MiB window -> address decode selects SDRAM controller; exceeds window -> doesn't generate SDRAM command. Controller internally generates SDRAM CS# (active low), each command (ACTIVE/READ/WRITE/PRECHARGE/REFRESH/MRS) encoded by CS#/RAS#/CAS#/WE# combination; controller registers in independent MMIO window, not within SDRAM window.
- Byte-addressable: 32-bit or 16-bit data bus both support byte write, via DQM masking unneeded bytes in write cycle; read path selects corresponding byte channel by address low bits.
- Clock domain: SDRAM interface clock generated by FPGA PLL and output to chips, controller and SDRAM same clock domain simplest; if CPU bus and SDRAM controller different frequency, use async FIFO for CDC and correctly constrain. First ensure function, then talk bandwidth and burst interleaving.

### 3.3 Self-Developed SDR SDRAM Controller: Initialization, Refresh, Timing, State and Test

Below are RTL requirements for 3.3V SDR SDRAM; all time values must be converted from final chip datasheet and measured working frequency to clock cycles, round up and leave margin, this document doesn't fabricate specific nanosecond/cycle quotas.

1. Power-on and clock: After power stable, clock stable, keep CKE low and wait for datasheet-specified power-on stable time (common 100-200us class, per manual), during which only send NOP/command inhibit. FPGA not config complete, PLL not locked before starting SDRAM access; after reset release controller init state machine takes over, before init complete CPU access to SDRAM window blocked/retry until ready.
2. Init sequence (SDR SDRAM): CKE high -> PRECHARGE ALL (all Banks precharged and wait tRP) -> consecutive at least 8 AUTO REFRESH (wait tRFC) -> LOAD MODE REGISTER (config burst length, CAS latency, burst type, write burst mode; params take manual supported values, prefer conservative values, e.g. burst length 1 or 4, legal CAS latency) -> wait tMRD -> enter normal ready. Init complete flag can be read by status register and light LED; failure can be judged by test firmware.
3. Mode register and read/write: Mode register determines burst length/type, CAS latency, write mode. Read latency at least CAS cycles; write burst no longer needs extra handshake but constrained by tWR etc. First-revision controller can first only support simple fixed burst and sequential access, split by bus bridge into single/small burst, reduce verification surface; later add bank interleave/multi-burst as needed.
4. Key timing parameters (all made programmable/parameterized counters): tRCD (ACTIVE to READ/WRITE), tRP (PRECHARGE to next command), tRAS (ACTIVE to PRECHARGE min hold), tRC (same Bank ACTIVE interval), tMRD (mode register to next command), tRFC (AUTO REFRESH to next command), tWR (write recovery), tAC/read data valid relative to clock (determines sample phase and wait cycles). Same Bank access needs row hit/miss走ACTIVE->READ/WRITE->PRECHARGE or keep row open; multi-Bank can interleave to hide precharge/activate delay, but first revision prioritizes correctness.
5. Refresh: SDR SDRAM must periodically refresh. Common 64ms refresh period, 4096 rows corresponds tREFI about 15.625us, 8192 rows about 7.8125us; actual row count and tREFI per selected chip manual, high temperature may have stricter requirements. Controller maintains independent refresh counter, each tREFI expiry sends AUTO REFRESH (before send ensure relevant Bank precharged/bus idle, wait tRFC; may need consecutive multiple补发), refresh prioritized over CPU request but must not starve CPU, use arbitration/max wait guarantee. Refresh must continue automatically by hardware during JTAG halt, debug step, CPU dead loop even CPU reset hold (controller not reset), otherwise main memory content lost during debug. When clock stops SDRAM self-refresh/data hold not in first-revision guarantee scope, power-down doesn't save content.
6. Read data sampling: SDR SDRAM read data output synchronous to clock, but has tAC and its PVT variation; FPGA needs to determine sample point/wait cycles per device manual and board delay, suggest first downclock and leave sufficient cycles, measure confirm then speed up; formal constraints written into SDC/timing constraints and check report, don't self-claim "timing no problem" without measurement and report. Read back unified into FIFO/synchronous register then handed to bus.
7. Bus interface and errors: CPU-side request includes address, read/write, byte enable, write data, length/burst; controller busy generates wait/ready handshake. Out-of-bounds, uninitialized access, refresh timeout, bus timeout etc. status recorded to readable status register; don't let one illegal access deadlock state machine. Whether support CPU bus burst determined after CPU team interface frozen, controller reserves config.
8. Verification and test checklist: Simulation uses behavioral SDRAM model + protocol/timing assertions (check command legality, min interval, init sequence, tREFI no timeout) + random read/write vs reference model compare; board test firmware runs address uniqueness test, 5A/A5 and Walking1/0, March-class patterns, random block read/write compare, long-time hold and refresh stress (CPU idle/JTAG halt continuously verify content), boundary first/last address and out-of-bounds check; record error count and pass/fail, results written to debug log. Failed items honestly marked red, don't fabricate performance data.
9. Verification venue: B0 first pass regression in simulation, then run above tests on off-the-shelf dev board onboard compatible SDR SDRAM or external SDRAM module; controller only completed simulation not board-tested must not serve as B1 board-investment freeze basis (unless user explicitly accepts risk and written record).

### 3.4 If Finally Choosing DDR3/DDR3L/DDR4 (Alternative Path Additional Requirements)

- Trigger condition: Only when selected FPGA family/device has usable hard core memory controller (or vendor-provided verified PHY/IP), and clearly supports target DDR chip type, width and rate, then consider DDR class; if device has no hard core and vendor scheme doesn't support, shouldn't choose DDR. B0 dev board also must have onboard storage or expansion capability to verify that route. First-revision main memory still 64MiB logical capacity. DDR chips common minimum density may be greater than 64MiB (especially DDR4), must confirm can procure suitable capacity/organization and controller can correctly address; controller initializes whole chip, system only exposes 64MiB window即可, but can't assume any model can be used as 64MiB.
- Physical layer: DDR needs DQS source-synchronous read/write capture, write training (Write Leveling), read strobe gate training (Read DQS Gate Training), reference voltage VREF and termination VTT, strict Fly-by routing/impedance/length matching/decoupling/multi-power rails (e.g. DDR3 1.5V, DDR3L 1.35V, DDR4 1.2V, per manual); strongly suggest using FPGA vendor hard core memory controller IP/verified PHY and reference design, don't write DDR PHY from scratch. Self-developed part concentrated in digital control, init/calibration flow params, test and system integration; "pure self-develop RTL soft core PHY running DDR" is unrealistic high-risk item for personal project.
- Initialization: After power-on keep RESET# active, CKE low, clock stable, per manual wait and release RESET# and CKE; sequentially configure mode register (MR, incl DLL reset/output drive impedance/ODT/RTT_WR etc.), send ZQCL long calibration, wait tZQinit and DLL lock, then do write leveling/read gate training (training results written to PHY); DDR4 also involves ACT_n/mode register and more complex init, specific sequence strictly per JEDEC/vendor IP docs. SDR SDRAM doesn't have these steps.
- ZQ calibration (only DDR3/DDR3L/DDR4 etc.): ZQ pin via high-precision external reference resistor (typical 240 ohm, precision and connection per manual) to ground, chip uses it to calibrate output drive and on-die termination impedance. Controller init sends ZQCL (long calibration, wait tZQinit), runtime per temperature/voltage drift and manual suggested period sends ZQCS (short calibration), and ensures bus idle during command; calibration fail/timeout must have status bit. SDR SDRAM has no ZQ pin, doesn't need that step.
- Risk conclusion: If user/team unwilling to bear DDR SI and training risk, should偏向 FPGA family and B0 dev board selection to devices that can use 3.3V SDR SDRAM self-developed controller; that trade-off goes into section 6 pending decision.

### 3.5 Recommended Route (Consistent with Stage Gates)

- B0 (off-the-shelf FPGA dev board): On dev board verify CPU core run, self-developed SDRAM controller board-measured, bootloader loads kernel/initramfs to SDRAM and outputs serial, run through serial headless Linux console prototype; simultaneously complete resource/timing/pin/power measurement, freeze bus interface and board-level spec. Don't directly invest in custom first board.
- B1 (custom first-revision motherboard): Per B0 frozen spec design and solder 64MiB SDRAM (recommended organization A, 32-bit, two x16 256Mbit SDR SDRAM), first BRAM/debug download light up, then reproduce SDRAM full-capacity test, independent boot and serial headless Linux console, as first-revision acceptance. Don't adopt "first only do SRAM board later talk SDRAM" delay route.
- B2 (after first revision optional): Video, PS/2 keyboard, case, later USB/audio/network; not part of first-revision milestone, doesn't block B1 delivery.

## 4. Phased Route: B0 -> B1 (First Revision) -> B2 (Later Optional)

First-revision route only goes to B1 acceptance. B0 is dev board verification stage that must be passed first; B2 is bonus expansion after first revision, not first-revision delivery premise.

### B0: Simulation + Off-the-Shelf FPGA Dev Board Prototype (First-Revision Route First Stage, Don't Invest Board Until Done)

- Pre-selection interaction (current status): User for next question chose "give me selection thresholds and candidates, I'll buy". Therefore first wait for CPU architecture lead to give and freeze resource estimate (logic, BRAM/block storage, DSP, clock, IO and debug overhead), then per 5.2 generate candidate shortlist; currently only do thresholds and candidate type analysis, don't place order for user, nor write final resource numbers hard. Before resource estimate frozen, dev board model and procurement suspended; it doesn't block RTL simulation, controller modeling and board-level requirement梳理.
- Goal: On off-the-shelf FPGA dev board complete three system verifications: (1) Self-developed x86 CPU core fetch, decode, execute, memory access, interrupt, serial output; (2) Self-developed SDRAM controller on onboard compatible SDRAM or expanded SDRAM module complete initialization, refresh and full-capacity test; (3) Boot link usable: Boot ROM/bootloader loads kernel and initramfs to SDRAM, serial print and enter headless Linux console prototype (or per review-approved minimal boot milestone). Simultaneously figure out real resource usage, reachable clock, IO pin demand, power order (all measured record, no extrapolation).
- Work: Architecture resource estimate frozen -> per 5.2 thresholds check candidates and report to user for purchase -> RTL simulation regression (Verilator/Icarus/GHDL etc.) + synthesis/place-and-route timing report + dev board download bitstream + serial print/memory test/boot monitor + SDRAM controller simulation assertions and board test; record dev board resource usage, pin occupation and conflict, power estimate; freeze CPU<->SoC bus interface, SDRAM controller interface/registers, boot scheme and board-level minimal requirement spec.
- Freeze deliverables (B0 gate delivery, missing one don't invest board): (a) Frozen bus/register interface and timing params; (b) B0 measured resource report and B1 resource budget (leave margin); (c) Pin list and FPGA package/IO bank planning; (d) 64MiB SDRAM controller board-pass record; (e) Boot and serial headless console verification record; (f) Custom first-revision motherboard requirement spec and risk list. B1 schematic/PCB only展开 per frozen version, changes go through version record.
- Acceptance gate: CPU on dev board from reset runs to serial output and memory test; self-developed SDRAM controller in simulation (init/refresh/random read-write compare/assertions no violation) and dev board board-test both pass; target frequency timing report satisfies or clear downclock strategy; boot load and serial headless console repeatable on dev board; freeze deliverables review pass.
- Failure fallback: Timing not converging -> downclock/add wait cycles/change microarchitecture, don't rush invest board; dev board lacks SDRAM interface -> change dev board meeting 5.2 thresholds or use SDRAM expansion module then verify, don't invest custom board with unverified controller; controller simulation not pass -> continue simulation fix, don't board with disease; dev board only for verification not replace final custom board.

### B1: Custom First-Revision Motherboard/Core Board Bring-up (Reproduce and Accept First-Revision Milestone)

- Goal: First自主-designed board invested per B0 frozen spec, can power on, can config, run self-developed CPU, 64MiB SDRAM full capacity usable, power-on auto-boot to serial headless Linux user-mode console. Recommend "core board + mother board" partition: core board concentrates FPGA, clock, power, SDRAM and config Flash, 6-layer and above, high-density routing outsourced SMT; mother board 2-4-layer places JTAG/UART/keys/LED/power entry etc. low-speed interfaces, easy for hand-modify iteration. If pursuing fewer connectors also can single board, but first revision not recommended to save one board让全部风险挤在一张高密度板上.
- Sub-stages:
  - B1.0 Power and empty board: First only solder power/decoupling/connectors, current-limited power-on measure each rail voltage, short, ripple, power-on sequence; goal no smoke.
  - B1.1 Config and clock: JTAG scan/download test bitstream, LED亮, PLL lock, clock output and FPGA config complete signal normal.
  - B1.2 Early CPU bring-up (not dependent on SDRAM): Use FPGA internal BRAM or optional onboard small SRAM/debugger download, let self-developed CPU run on custom board, serial output hello, JTAG halt see registers; at this time SDRAM can not yet initialized, but CPU bus access must already have timeout/wait capability.
  - B1.3 SDRAM board bring-up: Power-on init state machine; SDRAM no ID, verify via mode register config后 read/write response; run address uniqueness/pattern/random/refresh stress full 64MiB test, gradually increase frequency and measure waveform and error count. If first round unstable, downclock, relax tRCD/tRP/tRAS etc. (within manual range), check soldering/signal integrity/sample phase.
  - B1.4 Independent boot: SPI NOR burn boot/test firmware, config Flash enable power-on auto-load bitstream (脱离JTAG); bootloader can load image from NOR/SD to SDRAM execute.
  - B1.5 First-revision Linux acceptance: Boot B0-verified kernel+initramfs to 64MiB SDRAM, serial console interactive to user-mode shell; repeated cold boot/power-cycle regression; no video/keyboard/USB/case.
- Acceptance gate (first-revision milestone): Repeated cold boot repeatable; UART/JTAG stable; 64MiB SDRAM full-capacity multi-pattern and stress test no error and measured leave margin; independent power-on auto-boot to serial headless Linux user-mode console, can run basic commands via serial; power/reset/clock timing confirmed via oscilloscope/logic analyzer; board version/BOM/change record complete. First revision doesn't require any video/USB/PS2/case items.
- Failure fallback: Power problem fly-wire/cut-trace/replace-0-ohm locate, don't directly scrap whole board; signal problem use oscilloscope/logic analyzer measure, adjust termination/fly-wire/downclock, verify then revise; BGA soldering hard can outsource SMT or rework; re-invest Rev B is planned risk, reserve re-invest budget and cycle. If SDRAM short-term stuck: CPU/firmware work can continue on B0 dev board or B1 BRAM/small SRAM, but must not擅自 downgrade main memory to SRAM or change capacity; when continuously can't converge report problem and options to user for decision. B0 dev board always retained as reference platform.
- Scope discipline: Only after B1.5 serial headless milestone passes, then discuss later video/keyboard/case; any later peripheral problem must not反向 block first-revision acceptance.

### B2: Optional Expansion After First Revision (Not First-Revision Milestone)

- Goal: Under premise first-revision headless console already delivered, expand whole machine from "experimental motherboard that can boot Linux" to "usable whole machine with video, keyboard, case"; B2 optional, not doing also completed first-revision goal.
- Suggested order: (1) PS/2 keyboard + text-mode video output; (2) Optional self-developed case, power switch, reset/indicator panel, keyboard shell; (3) USB, audio, network, graphics desktop later or per target trade-off. Boot media SD/NOR and 64MiB SDRAM stability already completed in B1, B2 doesn't redefine main memory.
- Verification: Peripherals isolated test one by one, repeated cold boot, serial and video/keyboard interaction regression, whole machine full-load temp rise and power margin measured, each item record measured data not estimate.
- Failure fallback: Video/USB complex and not necessary, can permanently shrink to serial+SD/NOR headless self-developed machine; case mismatch first bare-board display or simplify acrylic/3D-printed structure, doesn't affect motherboard results.

## 5. Hardware and EDA Toolchain Suggestions

### 5.1 Tools (This document doesn't execute install, doesn't purchase)

- Schematic and PCB: KiCad (open-source, schematic/PCB/3D/DRC, sufficient for multi-panel design); high-speed SI/PI sign-off needs combined IBIS/vendor tools or board measurement, don't treat KiCad DRC as SI sign-off.
- Circuit/power simulation: ngspice/KiCad embedded SPICE for power tree, decoupling, termination preliminary simulation; device manual and vendor reference design prioritized over simulation guess.
- Digital simulation/synthesis: Verilator (high-speed RTL simulation, suitable for SDRAM controller random traffic regression), Icarus Verilog (optional GHDL) + cocotb or self-written testbench; GTKWave or Surfer view waveforms; Yosys/nextpnr etc. open-source synthesis only for exploration (per device support), actual timing sign-off per FPGA vendor tool report.
- FPGA config and measurement: Vendor downloader/in-system logic analysis (ILA etc.), independent logic analyzer (channel count sufficient, sample rate several orders above measured bus) and oscilloscope (view power ripple, reset, clock and SDRAM edges, bandwidth and probe load match target frequency); without instruments don't claim signal integrity pass.
- Firmware and verification: Cross-compile toolchain, serial terminal, version control; BOM/hardware version and bitstream/firmware version one-to-one correspondence registered.

### 5.2 Off-the-Shelf FPGA Dev Board Selection: Thresholds, Candidate Types and Resource Evaluation Checklist (Filter After Architecture Resource Estimate Frozen)

Vendor and specific dev board not yet decided; user chose first give thresholds and candidates, user purchases themselves. This section only gives hard thresholds, candidate type trade-offs and resource evaluation table; doesn't purchase, doesn't specify specific model, doesn't fabricate price, inventory or delivery. Filter time point: After CPU architecture resource estimate frozen, convert logic (LUT/FF or vendor equivalent), BRAM/URAM or equivalent block storage, DSP, clock management and IO demand given by architecture, together with debug logic overhead and margin, into a requirement table, then check dev board item by item. Finally need how many LUT/FF, how many BRAM, how many DSP, how many IO and how high clock, all wait for architecture resource estimate frozen version; this document doesn't fill speculative numbers. Goal: B0 dev board must be able to truly verify CPU core, self-developed SDRAM controller and boot, and support frozen custom first-revision board design.

A. Off-the-shelf dev board selection thresholds (hard, item-by-item evidence counts as pass):
1. Storage verification capability (deciding item): Onboard 3.3V SDR SDRAM, or provides expansion port connectable to SDRAM module and idle pins, power, clock sufficient; if board only has DDR and no expansion, can only借助 vendor scheme verify CPU/boot, can't fully board-verify self-developed SDR SDRAM controller, shouldn't serve as default choice (B0 scheme if changed to DDR route, board must have usable vendor hard core/PHY support).
2. Logic, BRAM and DSP resource margin: Can simultaneously accommodate CPU core, self-developed SDRAM controller, UART/timer/interrupt/boot logic and JTAG/in-system logic analysis debug logic; if multiply/divide etc. uses hard core, corresponding DSP or equivalent unit also counted. LUT/FF logic, block storage (BRAM/URAM or equivalent), DSP, clock management resources all must have clear margin, don't take "just fits" as qualified. Initial synthesis occupancy suggested within about 70% as empirical starting point; exact upper limit, target frequency and absolute margin待 architecture resource estimate frozen后 determined, finally per B0 synthesis, place-and-route, timing report and measurement.
3. Clock resources: Sufficient PLL/MMCM etc. clock management resources and usable clock input, can generate CPU, bus, SDRAM controller needed clocks and necessary phases; confirm needed pins belong to clock-capable pins and not occupied by onboard peripherals.
4. Usable IO, external expansion header and levels: Item-by-item count idle IO and external expansion header/module socket can bring out SDRAM all data, address, byte mask/column address strobe etc. control and clock signals, and debug JTAG, serial UART, clock input, reset, keys/LED and boot media needed pins. Can't only look at header total pin count: also check IO bank voltage and levels, clock capability, power and ground return pins, onboard peripheral occupation, expansion module or adapter board can be bought and connection reliability; FPGA usable IO count is hard constraint.
5. Toolchain maturity and debug capability: Vendor synthesis/place-and-route/timing analysis tools can run normally on dev machine, target device and needed IP within used tool version and license scope; have usable JTAG download, in-system logic analysis or equivalent waveform capture (e.g. ILA/SignalTap/Reveal etc., specific per vendor), can observe signals on CPU bus and SDRAM interface; support RTL simulation and necessary IP integration. Toolchain learning cost, documentation language, community size, license restrictions all included in evaluation.
6. Boot and testability: Have JTAG download and in-system debug; onboard UART (USB-to-serial or usable pins); have onboard config Flash or clear power-on config scheme; have measurable power points/GPIO or test header, easy for oscilloscope and logic analyzer measurement; power and cooling can support FPGA plus SDRAM operation.
7. Supply, documentation and later migration feasibility: Regular channel可持续 purchase, schematic, pin constraints, sample project, device manual complete; long-term supply risk controllable, price within user budget (this document doesn't write specific quote and inventory). Prioritize dev board same vendor, same toolchain, same device family and resource tier can migrate upward as custom first-revision board; check its clock, power, config Flash/JTAG scheme can map to custom board, needed package/reference design available, avoid toolchain and IP all redo at B1.

B. Candidate types and trade-offs (family examples only for classification, not model recommendation or ranking, specific board and resource still待 architecture frozen后 check):

| Candidate type | Family example (not specific model) | Relative advantage | Cost and risk | More applicable to |
|---|---|---|---|---|
| Mainstream mature ecosystem A (AMD/Xilinx) | Spartan-7, Artix-7 etc. 7-series and later mid-low-end families | Toolchain and in-system debug mature (e.g. Vivado/ILA/VIO), IP and reference design rich, resource tier span large, custom board migration materials many | Tool size and learning curve large, device/board budget usually higher; common BGA fine-pitch, custom board needs outsourced SMT; many dev boards配 DDR3/DDR3L not SDR SDRAM, must verify expansion capability | Budget wider, values mature tools, debug and long-term migration materials |
| Mainstream mature ecosystem B (Intel/Altera) | Cyclone IV/V, Cyclone 10 LP, Arria etc. mainstream or existing families | Quartus, SignalTap etc. mature, industrial and teaching materials many, device tiers较全 | Some devices or advanced features restricted by tool version/license; old families need check lifecycle and supply; dev boards also common DDR and BGA | Team familiar with Quartus or values SignalTap and related reference designs |
| Mid-low density and open-source friendly ecosystem (Lattice etc.) | ECP5, CertusPro-NX/Certus-NX, MachXO, iCE40 etc. | Small package, low power, mid-low density to mid-end可选; some families (iCE40/ECP5) have较 mature open-source synthesis-place flow, suitable for small-step iteration and learning | High-end logic/block storage/DSP upper limit一般不及大厂高资源档位; vendor tools and open-source flow coverage不一, debug, IP and board ecosystem relatively small; boards with SDRAM and sufficient IO need逐个核实; iCE40 capacity very small, only suitable for early small core or peripheral verification | Architecture estimate not large, willing to accept mid-low density and SDR SDRAM minimal route, values lightweight tools |
| Domestic FPGA | Gowin, Anlogic, Pango etc. | Local channel and technical support relatively convenient, relatively budget usually more friendly; teaching and small-medium dev boards较多, some boards onboard SDRAM or bring out较多 IO | Each vendor EDA, IP, timing docs and in-system debug maturity差异大, community and English materials较少; tool license, device supply and package migration must逐项确认, can't assume all support open-source toolchain | Budget sensitive, willing to first check tools and debug capability and accept prototype verification |
| High-resource family with hard core memory controller/SoC | Some Zynq/UltraScale+ models, some Cyclone V/Arria/Agilex or domestic high-end models | Resources ample, vendor hard core/PHY or IP good DDR support; if CPU scale exceeds mid-low-end can consider | Multi-rail power, high-speed routing and layer count threshold high, BGA and tool license/IP complexity high, boards usually more expensive; if only using programmable logic and hard core ARM unrelated, doesn't automatically加分; self-developed SDR SDRAM controller route doesn't use hard core DDR PHY | Only when architecture estimate shows确需 larger resources, or user accepts DDR alternative route then consider, not as default |

Candidate filter rules:
- First pass A-table hard thresholds, then talk preference. First-revision SDR SDRAM route prioritize找 onboard compatible SDR SDRAM or can reliably connect SDRAM module boards; only DDR boards can be used for CPU/boot early verification, but can't replace self-developed SDRAM controller board verification.
- Resources not bigger better: Devices exceeding demand too much will increase power, power rails, BGA and budget burden; toolchain maturity, debug visibility, materials and B1 migration reuse weight not lower than peak resources.
- Open-source toolchain friendly is bonus, not must; exploration can use Yosys/nextpnr etc., but B0 sign-off still per vendor tool timing report and measurement, don't equate "open-source usable" with strong debug capability.
- After architecture resource estimate frozen, user per above table selects 1-3 candidate family types of interest and submits specific board materials item-by-item check (official schematic, pin table, tool measurement, supply inquiry), forming evidence-backed shortlist then user purchases themselves; this document doesn't proxy order. If estimate exceeds mid-low-end comfort zone or must go DDR, return to this table re-filter and report to user for decision.

C. B0 resource evaluation table (after getting candidate board, fill item-by-item during B0 period, not filled don't invest board):
- Functional unit usage: Logic (LUT/FF or equivalent), block storage (BRAM/URAM or equivalent), DSP, clock resources, IO pins each usage and remaining percentage; compare against architecture frozen estimate fill gap.
- Extra debug overhead: After inserting ILA/in-system logic analysis still can place-and-route and meet timing, or need downclock.
- Timing: Synthesis/place-and-route timing report under target frequency; when not satisfying record downclock strategy and impact; don't fabricate Fmax numbers.
- Pins: Pin assignment table, IO bank voltage and levels, conflict check with dev board peripherals/expansion ports, frozen pin constraint file.
- Power and supply: Dev board measured or tool-estimated power order, evaluate custom board power margin and scheme.
- Verification coverage: CPU core test, SDRAM controller simulation + board full-capacity test, boot + serial headless console test each pass record.
- Conclusion: Resource budget table, frozen interface version, custom first-revision motherboard requirement spec after review, then start B1 schematic/PCB.
- When resources insufficient: Prioritize change to larger resource dev board/reduce debug logic/optimize design then retest; don't invest board with over-limit or unfrozen resource budget.

### 5.3 Storage and Power Device Selection Thresholds (Don't Give Specific Part Numbers and Quotes)

- SDR SDRAM (recommended): 3.3V, x16, 256Mbit (32MiB) x2 forming 32-bit single rank=64MiB; speed grade relative to target bus clock leave margin; have complete timing parameters; regular channel available and EOL risk controllable; first revision prioritize package easy for soldering and hand-repair (e.g. TSOP). If going single x16 512Mbit 16-bit route, first confirm availability; B0 dev board/expansion module should also cover that organization or at least cover controller core timing verification.
- DDR alternative: Only when FPGA hard core memory controller clearly supports that chip, width, capacity and rate and willing to bear SI/PI and training complexity then adopt; confirm ZQ reference resistor, power rails, VREF/VTT and reference design available.
- Boot NOR: SPI interface, 3.3V, capacity >=16MB (suggest 32MB), regular channel; config Flash capacity per FPGA vendor bitstream size requirement selected, listed separately from boot Flash BOM.
- Power: First determine FPGA core/auxiliary/IO and SDRAM voltage/current demand, leave >=30% margin (principle, need measurement check); strictly forbid 5V/3.3V灌入不耐压 IO; cross-module IO levels item-by-item confirm.

### 5.4 High-Risk Checklist (By Priority)

1. Power power-on sequence and inrush: Multi-rail DC-DC/LDO timing, slope, power-good and reset per FPGA and memory manual design; FPGA core voltage not stable or config not complete forbid CPU fetch, SDRAM power/clock not stable don't send command; each rail add measure-current point/jumper, first power-on current-limit. Specific who first who later per device manual.
2. Decoupling, reference plane and layers: FPGA power pins dense decoupling, SDRAM each chip nearby decoupling; high-speed lines don't cross split reference plane; 4-layer only suitable for low-speed SRAM + simple package; BGA/SDRAM suggest 6-layer start, DDR need 8-layer class and vendor reference design. Layer count is minimum threshold not success guarantee.
3. SDRAM timing and signal integrity: 32-bit parallel memory bus traces short, few vias, clock point-to-point or per topology terminated, control/address relative to clock routing deviation and timing budget from datasheet + board delay + FPGA IO timing; first revision first low-frequency functional correct then gradually increase frequency and measure leave margin. Don't fabricate eye diagram/frequency/margin numbers. SDR SDRAM has no DQS/ZQ, don't copy DDR training flow; choose DDR then must do training and ZQ.
4. Controller correctness: Init sequence, power-on wait, refresh no timeout, JTAG halt still refresh, write recovery/precharge/mode register timing, CDC, out-of-bounds and timeout no hang, any item omitted may manifest as "occasional random error", must simulation assertion + board stress dual verification.
5. Reset and clock: External reset monitor prioritized over unreliable RC; button debounce; JTAG can reset CPU into debug; clock waveform/load and FPGA input match; PLL unlock has visible indication; SDRAM clock output quality and timing constraints.
6. JTAG and debug: Debug port independent, foolproof, mark wire sequence, level match downloader; retain self-developed CPU debug path; note JTAG download bitstream and config Flash power-on active load mode conflict, leave jumper or mode switch; downloader ground and board reliable common ground.
7. Manufacturing and rework: BOM regular channel traceable, key IC leave spares, BGA/fine-pitch devices outsource SMT and do incoming and assembly inspection; hand solder first practice and leave rework margin; each board has serial number and test record.
8. Platform integration risk: Linux boot failure not necessarily CPU error, early serial/timer/memory probe/boot protocol any link can get stuck; retain JTAG halt and serial char-by-char print; separate "CPU can run", "SDRAM controller can pass", "Linux can boot" into independent acceptance items.

## 6. Questions Pending User Decision

Already decided no longer ask: Main memory 64MiB SDRAM; chips purchased externally; first use off-the-shelf FPGA dev board verify CPU/SDRAM controller/boot and freeze bus and resources then invest custom first-revision motherboard; first-revision milestone serial headless console, first revision no video/USB/PS2/case, these B2 later add.

1. [Highest priority, user chose first look at thresholds and candidates then purchase themselves] FPGA vendor family and specific off-the-shelf dev board/package/budget. User has明确 "give me selection thresholds and candidates, I'll buy"; 5.2 already gave hard thresholds, candidate family type trade-offs and evaluation table. Next step wait for CPU architecture to give and freeze resource estimate (logic/BRAM/DSP/IO/clock/debug overhead and margin), per that check candidate types forming shortlist, user decides budget, specific model and whether accept outsourced SMT (especially BGA). Currently don't place order for user, don't fabricate price inventory, final resource numbers待 architecture.
2. Storage generation and bus width (depends on item 1): Default recommend 3.3V SDR SDRAM, 32-bit bus two x16 256Mbit forming 64MiB (self-developed SDRAM controller full process controllable); whether confirm going SDR not DDR3/DDR3L/DDR4? If因 FPGA family/dev board倾向 DDR, whether accept only using vendor hard core controller and bear higher SI/training risk? If SDR device procurement can only choose single x16 512Mbit, whether accept 16-bit bus?
3. After first revision optional peripherals and case priority: First revision only serial headless已定案; pending is B2 first do PS/2 keyboard + text video or first do case, USB/audio/network whether never do or schedule when.
4. Board form, size and power: Accept "core board + mother board" two-stage or must single board; target size/mounting holes/interface orientation; external power 5V or 12V; first revision doesn't design video/USB/PS2/case, whether reserve few expansion headers for B2.
5. Boot media priority and firmware platform contract ownership: Boot choose SPI NOR, SD card or parallel NOR, NOR capacity target (16MB/32MB); who responsible for bootloader, E820/memory description, 16550 serial, timer/interrupt and whether need ACPI/kernel platform patch; FPGA internal Boot ROM capacity budget and CPU reset vector mapping who freezes. This item though not FPGA selection, suggest designate responsible early, otherwise B1.5集中爆发.

## 7. Data and Honesty Statement

- This document hasn't executed software install, component procurement, schematic design or board measurement, therefore doesn't give specific part numbers, dev board model quotes, inventory, price, delivery, measured clock, memory bandwidth, boot time or power numbers.
- 64MiB SDRAM can boot which kernel/distro depends on kernel config, initramfs size and CPU/firmware implementation, must B0/B1 measure; this document only gives "64MiB sufficient for minimal headless Linux and has margin, not per desktop/full distro expectation" engineering judgment.
- Stage cycle, one-shot board success etc. all common engineering经验性 reminders, not promises; each stage per measurable acceptance gate, if not达标 then回退 to previous stage or report for decision, don't use demo screen replace correctness.

---
