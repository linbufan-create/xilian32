# Whole Machine and Self-Developed Motherboard Roadmap (whole_machine_plan)

**[English](#whole-machine-and-self-developed-motherboard-roadmap-whole_machine_plan-english) | [中文](#整机与自研主板路线图whole_machine_plan-中文)**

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

## 整机与自研主板路线图(whole_machine_plan) (中文)

范围: 从现成FPGA开发板到自制首版主板, 再到后续整机扩展的系统路线. 本文只做板级与整机规划, 不规定CPU微架构和CPU内部实现, 也不假设z86的内部接口; 文中出现的地址窗口, 容量, 时钟, 参数都是板级建议或门槛, 最终由系统/CPU/固件负责人共同冻结.

状态: 规划文档, 未验证任何具体器件, 价格, 库存, 时序或性能数字. 凡是没有实测的数值都写成目标或门槛, 不写成结论.

## 0. 已拍板决定(定案)

- 整机物料前提: 用户已确认"颗粒肯定买", 接受采购DRAM/SRAM颗粒等商品芯片. 自制范围 = CPU RTL(首版FPGA实现)+内存控制器+主板+启动固件+整机集成; 商品芯片, 连接器, 无源器件外购, 制板/SMT通常外发. 不再把"是否买颗粒"列为待拍板项, 也不再讨论晶圆制造可行性.
- 主内存定案: 第一版整机主内存为64 MiB SDRAM, 作为Linux主存, 由自研SDRAM控制器驱动. 不在32MB与64MB之间摇摆.
- 研发路线定案(不直接投首板): 先用现成FPGA开发板(B0)验证CPU核, 自研SDRAM控制器与引导流程; 在B0验收闸门冻结总线接口, 资源预算, 引脚分配与板级需求规格后, 才设计并投自制首版主板(B1). 自制板是开发板验证结论的复现与小型化, 不是首次系统验证场所.
- 首版里程碑定案: 串口headless控制台(Linux上电自启动到用户态, 经UART交互). 首版不做视频, 不做USB, 不做PS/2键盘, 不做机箱; 视频, 键盘, 机箱等放在首版之后的B2可选扩展, 不属于首版验收条件. SD/NOR只作为启动介质候选, 不是外设扩展.
- 早期CPU bring-up辅助: B0/B1早期可用FPGA内BRAM, 板上小容量SRAM或调试器下载镜像; 它们只是辅助, 不替代主存路线. 首版最终必须在64 MiB SDRAM上运行.
- 仍待定: FPGA厂商家族, 具体现成开发板型号, 封装与预算. 用户已选择"给我选型门槛和候选, 我再买": 先看门槛与候选家族类型, 等CPU架构资源估算冻结后再筛选, 由用户自行购买. 5.2只给门槛, 候选类型取舍与评估表; 本文不采购, 不指定型号, 不编价格与库存, 最终资源数字以architecture的估算为准.

## 1. 分工与诚实边界(简述)

| 事项 | 本项目里的定位 |
|---|---|
| CPU | 自研x86核RTL, 首版综合到FPGA(先在现成开发板验证, 再装到自制板); 先进制程ASIC流片费用与风险远超个人长期预算, 不是首版前提, 不承诺时间表 |
| 内存子系统 | 自研SDRAM控制器(RTL与初始化/刷新/测试固件)+板上内存子系统或内存条PCB; 颗粒外购, 不声称自造存储裸片 |
| 主板 | 自研原理图, PCB, 电源, 时钟, 启动, 调试, 接口; 打样贴片外发或自行焊接, 不编造价格交期 |
| 整机 | 首版仅主板+供电+串口/JTAG+启动介质; 机箱, 键盘, 视频等结构件与交互外设属首版之后可选扩展 |

一句话: 造的是自研x86计算机 = 自研CPU核(FPGA实现)+自研SDRAM控制器+自研主板+自研启动固件, 商品颗粒与外设器件是默认且合法的物料输入.

## 2. 整机框图与首版里程碑配置

### 2.1 整机框图

```text
                        +-------------------------------------------+
                        |            自研x86 CPU核 (RTL)             |
                        |  取指/译码/执行/访存/异常/中断            |
                        |  片上Boot ROM/stub + JTAG调试模块          |
                        +---------------------+---------------------+
                                              | SoC内部总线(地址/数据/控制)
                        +---------------------+---------------------+
                        |           总线桥 + 地址译码 + 超时     |
                        +--+----------+---------+---------+--------+
                           |          |         |         |
                    +------+---+ +----+-----+ +-+------+ +-+-------+
                    |SDRAM控制器| |启动介质  | |UART16550| |GPIO/按键|
                    |(自研RTL) | |NOR/SD    | |电平转换 | |LED/拨码 |
                    +------+---+ +----+-----+ +-+------+ +---------+
                           |          |         |
                    +------+---+ +----+-----+ +-+--------+
                    |64 MiB    | |SPI NOR   | |USB-TTL    |
                    |SDRAM     | |/SD卡     | |串口终端   |
                    |(商品颗粒)| |(固件/内核| |(控制台)   |
                    |          | | /initramfs)|           |
                    +----------+ +----------+ +-----------+

  早期bring-up辅助(非主存): FPGA内BRAM; 可选的板上小SRAM(如2-4MB)经独立SRAM控制器或调试下载
  时钟复位: 晶振/有源时钟 -> FPGA PLL -> CPU/总线/SDRAM控制器时钟; POR监控+手动复位
  FPGA配置: JTAG下载bitstream(易失) 或 配置Flash(独立于启动Flash)
  供电: 外部直流输入 -> 保护 -> 多路DC-DC/LDO -> 各路power-good -> 复位释放
  首版必需(仅串口headless): 上列CPU, 64MiB SDRAM, 启动介质, UART, JTAG, 时钟复位, 供电
  首版之后可选(B2, 不阻塞首版): PS/2键盘, 文本模式视频输出, 机箱; 更晚再考虑USB/音频/网络
```

注意两个"Flash"不是一回事: FPGA配置存储器保存FPGA比特流, SRAM型FPGA掉电丢失, 需要配置Flash或每次由调试器下载; 启动Flash保存CPU固件, 引导程序, 内核/initramfs. B0/B1早期可只用JTAG下载比特流, 要"插电自启动"再使能配置Flash或等效方案.

### 2.2 模块职责

- CPU核/FPGA: 执行x86指令, 经SoC总线访问内存与外设; 首版不追高性能, 优先正确性与可调试性.
- 时钟与复位: 板载晶振或时钟源输入FPGA, PLL产生内核/总线/内存时钟; 独立上电复位监控器件或等效电路保证所有电源稳定, 时钟起振后才释放复位; 手动复位按键消抖; FPGA未配置完成前CPU保持复位.
- 自研SDRAM控制器: 唯一主存通路, 负责上电初始化, 模式寄存器配置, 刷新, 行列命令, 时序计数, 字节掩码, 仲裁与错误状态; 详见第3节.
- 启动Flash/ROM: FPGA内Boot ROM保存最小取指跳板; 外部SPI NOR或SD保存引导程序, 内核与initramfs.
- bring-up辅助存储: FPGA内BRAM容量小但零外围风险; 可选的小SRAM(如2-4MB)只为早期固件/CPU调试提供落脚点. 它们都不替代Linux最终主存64 MiB SDRAM.
- 调试: JTAG用于FPGA下载, 在线逻辑分析(ILA/片上调试)与CPU停核/单步/读寄存器; UART用于固件打印与Linux控制台; 板上留测试点, 电源指示灯, 可断开0欧电阻或跳线用于分路测电流.
- 串口是首版唯一交互通道: 3.3V UART经USB-TTL或外接串口模块输出; 首版不设计PS/2, 视频, USB, 音频, 网络与机箱.

### 2.3 首版里程碑与板级配置(B0开发板先验证, B1自制板复现)

首版里程碑(定案) = 串口headless Linux: 上电自启动, 内核+initramfs运行到用户态shell, 全部交互走UART控制台. 无视频, 无USB, 无PS/2, 无机箱. 先在B0现成FPGA开发板上跑通原型并冻结设计, 再由B1自制首版主板复现并作首版验收.

1. FPGA与开发板: 等CPU架构资源估算冻结后, 由用户按5.2门槛与候选类型筛选并自行购买现成FPGA开发板; B0在所选板上跑通CPU核, 自研SDRAM控制器与引导; B1自制首版板沿用冻结后的同一FPGA家族与已验证逻辑配置, 具体封装/资源以B0实测为准, 本文不编型号或资源数字.
2. 主内存(定案): 64 MiB SDRAM, 由自研SDRAM控制器驱动. 推荐器件类别为3.3V SDR SDRAM, 32-bit数据总线, 两颗x16 256Mbit颗粒各32MiB并联; 备用组织为16-bit总线单颗x16 512Mbit(需确认正规渠道可供). 若FPGA家族最终导向DDR3/DDR3L/DDR4, 见3.4节前置条件. 物理地址窗口建议0x0000_0000-0x03FF_FFFF(64MiB), 具体基址由系统负责人冻结. B0开发板需板载兼容SDR SDRAM或可扩展SDRAM模块来实测自研控制器, 见5.2.
3. 启动介质: FPGA内Boot ROM + 外部SPI NOR(建议16MB起步, 32MB更宽裕, 放引导+内核+initramfs)或SD卡; 两者可并存. SPI NOR需要在Boot ROM/引导里实现SPI读取, 简单但读速一般; 并行NOR实现XIP简单但引脚多, 容量小.
4. 调试与交互: 3.3V UART, 寄存器尽量兼容16550(Linux 8250串口驱动, 驱动风险最低); JTAG下载/调试口; 复位按键; 2-4个LED与少量拨码/按键. 不设视频/USB/PS2接口.
5. 平台必需件(FPGA内): 系统定时器, 中断控制器, 必要分频; 标准x86 Linux不只需要指令集, 还需要可识别的定时器中断, 串口控制台, 内存信息传递与正确启动协议.
6. 供电: 外部单一直流输入(如5V或12V), 保护后多路稳压; 具体电压由FPGA/内存/接口电平决定; 每路有power-good与去耦; 上电顺序按FPGA与存储手册执行.
7. 首版范围外(放B2或更后): 视频, PS/2键盘, 机箱, USB, 音频, 网络, 大容量文件系统, 桌面环境. 配置Flash可在B1独立启动阶段补上, 不阻塞B0.

平台软件接口提醒(与CPU内部实现无关, 但属于整机成败关键): 自研x86跑标准Linux通常会撞上"PC兼容平台假设", 包括复位后进入启动路径, 内存布局描述(如E820), 定时器/中断控制器, 串口, 可能还有ACPI/PCI枚举. 建议早期用自研引导程序直接加载内核与initramfs并传参, UART走16550兼容路径; 是否需要ACPI/设备树/内核平台补丁由固件与内核负责人尽早给出结论并冻结为"平台契约". 不要把整机风险全部估成"CPU能译码就大功告成".

### 2.4 板级地址窗口建议(不绑定z86实现)

| 区域 | 建议 | 说明 |
|---|---|---|
| 主存SDRAM窗口 | 0x0000_0000-0x03FF_FFFF(64MiB) | 64 MiB = 0x0400_0000字节 = 2^26字节; 低端连续, 自研固件约定简单连续内存, 首版不追PC低端640KB/1MB洞兼容 |
| 启动ROM/Flash或别名 | x86复位后首取指线性地址0xFFFF_FFF0(CS基址0xFFFF0000, EIP=0xFFF0), 实模式 | 板级译码必须响应该取指: FPGA内Boot ROM/stub做顶端映射最省事, 再跳到低端RAM或Flash; 这是x86架构事实, 不规定CPU微架构 |
| MMIO外设窗口 | 高端集中放置: UART/定时器/中断控制器/GPIO/SDRAM控制器寄存器 | 远离0x0000_0000-0x03FF_FFFF, 不与主存冲突; 寄存器具体偏移由SoC负责人定义 |
| 未映射访问 | 总线超时/异常 | 访问空洞不得挂死总线, 便于抓错 |
| 以后扩展 | PCI/PCIe大窗口留高端附近 | 首版不需要, 也不为后续外设提前设计 |

容量结论: 64 MiB对最小headless Linux(内核+initramfs+shell/测试)留有余量, 比32MB从容; 32位x86物理地址空间4GB, 64MiB只占很小一段, 地址空间不是瓶颈. 64MiB适合最小系统与实验负载, 不应按完整发行版/桌面/大型编译负载预期; 具体占用与启动表现必须B0/B1实测, 本文不编造MB数字.

## 3. 存储路线与64 MiB SDRAM控制器细节

### 3.1 存储取舍

| 维度 | FPGA BRAM / 异步SRAM | SDR SDRAM(3.3V单倍速率) | DDR3/DDR3L/DDR4 |
|---|---|---|---|
| 角色(定案) | 仅早期bring-up辅助, 不作为64MiB主存 | 推荐的首版64MiB主存器件类别 | 仅当FPGA选型绑定成熟硬核控制器时的备选 |
| 接口/时序 | 最简: BRAM零外围; 异步SRAM读写使能直连, 无刷新/初始化 | 时钟+命令+模式寄存器+刷新+行列管理; 协议中等, 无DQS源同步捕获 | DQS读选通, 写入训练, ZQ校准, 端接与多电源轨; 物理层最难 |
| 容量 | BRAM芯片内仅KB-MB级; 单颗异步SRAM常见2-8MB量级, 拼到64MB要很多颗, 引脚/成本/功耗不划算 | 两颗x16 256Mbit各32MiB=64MiB(32-bit), 容量刚好且器件常见 | 单颗容量通常更大, 64MiB反而可能小于最小常见密度, 需确认可采购容量与寻址方式 |
| 布线/层数 | BRAM不占引脚; 异步SRAM 4层可起步 | 需阻抗控制, 时钟/数据时序约束, 建议6层起 | 6-8层, 严格SI/PI, 端接, 参考平面, 跟随厂商参考设计 |
| 自研控制器 | BRAM免控制器; 异步SRAM状态机天级 | 数周级RTL工作, 可完全自研并仿真上板验证 | 物理层不建议从零自研; 数字初始化/校准流程仍复杂 |
| 采购风险 | 小容量SRAM易买, 大容量贵 | 成熟偏老, 需正规渠道确认可供与EOL风险 | 供给充足, 但容量起步与电压兼容需核实 |

结论: 64 MiB SDRAM已定案, 首版不自研晶圆也不做"多颗SRAM拼64MB"; BRAM/小SRAM只用来让CPU先在开发板/自制板上跑起来. SDR SDRAM是容量, 自研可控性, 布线难度三者的甜点; DDR只在FPGA家族硬核方案明确支持时考虑(见3.4).

### 3.2 64 MiB的组织, 地址映射与片选

- 容量恒定: 64 MiB = 512 Mibit = 0x0400_0000字节; 不论选哪种颗粒组织, CPU可见主存窗口都是64MiB.
- 推荐组织A(32-bit总线, 首选): 两颗x16 256Mbit SDR SDRAM, 每颗32MiB. 两颗共用片选, 时钟, RAS#/CAS#/WE#, Bank地址, 地址总线; 一颗接D[15:0]负责低16位, 另一颗接D[31:16]负责高16位, 16-bit并行扩展成32-bit字. CPU字节地址A[25:2]为32-bit字索引, A[1:0]选择4个字节通道, 经各颗的DQM(字节掩码)实现字节/半字写; 读时按字节通道选通. 片选只有一组(单rank), 由控制器CS#驱动.
- 备用组织B(16-bit总线): 单颗x16 512Mbit(若可供)=64MiB; CPU字节地址A[25:1]为16-bit半字索引, A[0]经DQM选择低/高字节; 仅16位数据总线, 同容量但峰值带宽约为主组织A的一半, 引脚更少. 若采购不到512Mbit x16 SDR SDRAM, 16-bit路线自然淘汰, 不要用两颗256Mbit强行接16-bit总线当64MiB(那只用到32MiB).
- 多rank(可选, 非首选): 若用两颗x16 256Mbit器件各做一个16-bit rank(每rank 32MiB, 两个rank共64MiB), 需CS0#/CS1#由更高地址位译码, 总线更复杂且每rank仍32MiB; 首版不推荐, 优先单rank32-bit.
- 行列/Bank地址映射: 颗粒内部行地址, 列地址, Bank地址位数与复用方式由具体数据手册决定; 控制器把它们做成可参数(行位数, 列位数, Bank数, 数据宽度, CAS延迟, 刷新行数等), 不把某个颗粒的位宽硬编码进CPU或译码逻辑. SDR SDRAM地址是分时复用: ACTIVE锁存行地址, READ/WRITE给列地址; 具体引脚连接按器件手册与FPGA引脚分配确定.
- 片选/译码: CPU物理地址落在64MiB窗口内 -> 地址译码选中SDRAM控制器; 超出窗口 -> 不产生SDRAM命令. 控制器内部产生SDRAM CS#(低有效), 每个命令(ACTIVE/READ/WRITE/PRECHARGE/REFRESH/MRS)由CS#/RAS#/CAS#/WE#组合编码; 控制器寄存器在独立MMIO窗口, 不在SDRAM窗口内.
- 字节可寻址: 32-bit或16-bit数据总线都支持按字节写, 由DQM在写周期屏蔽不需要的字节; 读路径按地址低位选择对应字节通道.
- 时钟域: SDRAM接口时钟由FPGA PLL产生并输出到颗粒, 控制器与SDRAM同一时钟域最简; 若CPU总线与SDRAM控制器不同频, 用异步FIFO做跨时钟域并正确约束. 先保证功能, 再谈带宽与burst交错.

### 3.3 自研SDR SDRAM控制器: 初始化, 刷新, 时序, 状态与测试

以下为面向3.3V SDR SDRAM的RTL要求; 所有时间数值必须从最终颗粒数据手册与实测工作频率换算成时钟周期数, 向上取整并留裕量, 本文不编造具体纳秒/周期定额.

1. 上电与时钟: 电源稳定, 时钟稳定后, 保持CKE低并等待数据手册规定的上电稳定时间(常见100-200us量级, 以手册为准), 此间只发NOP/命令禁止. FPGA未配置完成, PLL未锁定前不启动SDRAM访问; 复位释放后由控制器初始化状态机接管, 初始化完成前CPU对SDRAM窗口的访问被阻塞/重试直至就绪.
2. 初始化序列(SDR SDRAM): CKE拉高 -> PRECHARGE ALL(所有Bank预充电并等tRP) -> 连续至少8次AUTO REFRESH(等tRFC) -> LOAD MODE REGISTER(配置突发长度, CAS延迟, 突发类型, 写突发模式; 参数取手册支持值, 首选保守值, 例如突发长度1或4, 合法CAS延迟) -> 等tMRD -> 进入正常就绪. 初始化完成标志可由状态寄存器读取并点灯; 失败可由测试固件判断.
3. 模式寄存器与读写: 模式寄存器决定突发长度/类型, CAS延迟, 写模式. 读延迟至少CAS个周期; 写突发不再需要额外握手但受tWR等约束. 首版控制器可先只支持简单固定突发与顺序访问, 由总线桥拆分为单次/小突发, 降低验证面; 之后按需要加bank interleave/多突发.
4. 关键时序参数(全部做成可编程/参数化计数器): tRCD(ACTIVE到READ/WRITE), tRP(PRECHARGE到下一命令), tRAS(ACTIVE到PRECHARGE最小保持), tRC(同Bank ACTIVE间隔), tMRD(模式寄存器到下一命令), tRFC(AUTO REFRESH到下一命令), tWR(写恢复), tAC/读数据有效相对时钟(决定采样相位与等待周期). 同Bank访问需按行命中/缺失走ACTIVE->READ/WRITE->PRECHARGE或保持行打开; 多Bank可交错隐藏预充电/激活延迟, 但首版以正确为先.
5. 刷新: SDR SDRAM必须周期刷新. 常见64ms刷新周期, 4096行对应tREFI约15.625us, 8192行约7.8125us; 实际行数与tREFI以所选颗粒手册为准, 高温可能有更严要求. 控制器维护独立刷新计数器, 每tREFI到期发AUTO REFRESH(发前确保相关Bank已预充电/总线空闲, 等tRFC; 可能需连续多次补发), 刷新优先于CPU请求但不得饿死CPU, 用仲裁/最大等待保证. 刷新必须在JTAG停核, 调试单步, CPU死循环甚至CPU复位保持期间(控制器不被复位)继续由硬件自动运行, 否则调试时主存内容会丢失. 时钟停止时SDRAM自刷新/数据保持不在首版保证范围, 掉电不保存内容.
6. 读数据采样: SDR SDRAM读数据与时钟同步输出, 但存在tAC及其随PVT变化; FPGA需按器件手册与板级延时确定采样点/等待周期, 建议先降频并留足周期, 实测确认再提速; 正式约束写入SDC/时序约束并检查报告, 不自称"时序没问题"而无实测与报告. 读回统一进FIFO/同步寄存后交总线.
7. 总线接口与错误: CPU侧请求含地址, 读/写, 字节使能, 写数据, 长度/突发; 控制器忙时产生等待/就绪握手. 越界, 未初始化访问, 刷新超时, 总线超时等状态记录到可读状态寄存器; 不因为一次非法访问让状态机死锁. 是否支持CPU总线burst由CPU团队接口冻结后决定, 控制器预留配置.
8. 验证与测试清单: 仿真用行为级SDRAM模型+协议/时序断言(检查命令合法性, 最小间隔, 初始化顺序, tREFI不超时) + 随机读写与参考模型比对; 上板测试固件跑地址唯一性测试, 5A/A5与Walking1/0, March类图样, 随机块读写比对, 长时间保持与刷新压力(CPU空闲/JTAG停核时持续校验内容), 边界首尾地址与越界检查; 记录错误计数与通过/失败, 结果写入调试日志. 未通过的项如实标红, 不伪造性能数据.
9. 验证场所: B0先在仿真中过回归, 再在现成开发板板载兼容SDR SDRAM或外接SDRAM模块上跑通上述测试; 只完成仿真未上板的控制器不得作为B1投板冻结依据(除非用户明确接受风险并书面记录).

### 3.4 若最终选DDR3/DDR3L/DDR4(备选路径的额外要求)

- 触发条件: 只有当选定FPGA家族/器件带有可用的硬核内存控制器(或厂商提供的经验证PHY/IP), 并明确支持目标DDR颗粒类型, 位宽与速率时, 才考虑DDR类; 若器件没有硬核且厂商方案不支持, 就不应选DDR. B0开发板也必须具备可验证该路线的板载存储或扩展能力. 首版主存仍为64MiB逻辑容量. DDR颗粒常见最小密度可能大于64MiB(尤其DDR4), 必须确认能采购到合适容量/组织且控制器能正确寻址; 控制器按整颗初始化, 系统只暴露64MiB窗口即可, 但不能假设任意型号都能当64MiB用.
- 物理层: DDR需要DQS源同步读写捕获, 写入训练(Write Leveling), 读选通门控训练(Read DQS Gate Training), 参考电压VREF与端接VTT, 严格Fly-by布线/阻抗/等长/去耦/多电源轨(如DDR3 1.5V, DDR3L 1.35V, DDR4 1.2V, 以手册为准); 强烈建议使用FPGA厂商硬核存储控制器IP/经验证的PHY与参考设计, 不从零写DDR PHY. 自研部分集中在数字控制, 初始化/校准流程参数, 测试与系统集成; "纯自研RTL软核PHY跑DDR"对个人项目是不现实的高风险项.
- 初始化: 上电后保持RESET#有效, CKE低, 时钟稳定, 按手册等待并释放RESET#与CKE; 依次配置模式寄存器(MR, 含DLL复位/输出驱动阻抗/ODT/RTT_WR等), 发ZQCL长校准, 等tZQinit与DLL锁定, 再做写均衡/读门控训练(训练结果写入PHY); DDR4还涉及ACT_n/模式寄存器与更复杂初始化, 具体序列严格按JEDEC/厂商IP文档. SDR SDRAM没有这些步骤.
- ZQ校准(仅DDR3/DDR3L/DDR4等): ZQ引脚经高精度外部参考电阻(典型240欧姆, 精度与接法按手册)接地, 芯片用其校准输出驱动与片内端接阻抗. 控制器初始化时发ZQCL(长校准, 等tZQinit), 运行期按温度/电压漂移与手册建议周期发ZQCS(短校准), 并保证命令期间总线空闲; 校准失败/超时要有状态位. SDR SDRAM无ZQ引脚, 不需要该步骤.
- 风险结论: 若用户/团队不愿承担DDR的SI与训练风险, 应把FPGA家族与B0开发板的选择偏向能用3.3V SDR SDRAM自研控制器的器件; 该取舍归入第6节待拍板.

### 3.5 推荐路线(与阶段闸门一致)

- B0(现成FPGA开发板): 在开发板上验证CPU核运行, 自研SDRAM控制器上板实测, 引导程序加载内核/initramfs到SDRAM并输出串口, 跑通串口headless Linux控制台原型; 同时完成资源/时序/引脚/功耗实测, 冻结总线接口与板级规格. 不直接投自制首板.
- B1(自制首版主板): 按B0冻结规格设计并焊接64MiB SDRAM(推荐组织A, 32-bit, 两颗x16 256Mbit SDR SDRAM), 先BRAM/调试下载点亮, 再复现SDRAM全容量测试, 独立启动与串口headless Linux控制台, 作为首版验收. 不采用"先只做SRAM板以后再说SDRAM"的拖延路线.
- B2(首版之后可选): 视频, PS/2键盘, 机箱, 更晚USB/音频/网络; 不属于首版里程碑, 不阻塞B1交付.

## 4. 分阶段路线: B0 -> B1(首版) -> B2(后续可选)

首版路线只到B1验收为止. B0是必须先过的开发板验证阶段; B2是首版之后的加分扩展, 不是首版交付前提.

### B0: 仿真 + 现成FPGA开发板原型(首版路线第一阶段, 不做完不投板)

- 选型前提交互(当前状态): 用户对下一问选择"给我选型门槛和候选, 我再买". 因此先等CPU架构负责人给出并冻结资源估算(逻辑, BRAM/块存储, DSP, 时钟, IO与调试开销), 再据此按5.2生成候选短名单; 当前只做门槛与候选类型分析, 不替用户下单, 也不把最终资源数字写死. 资源估算未冻结前, 开发板型号与采购暂缓; 它不阻塞RTL仿真, 控制器建模和板级需求梳理.
- 目标: 在现成FPGA开发板上完成三项系统验证: (1) 自研x86 CPU核取指, 译码, 执行, 访存, 中断, 串口输出; (2) 自研SDRAM控制器在板载兼容SDRAM或扩展SDRAM模块上完成初始化, 刷新与全容量测试; (3) 引导链路可用: Boot ROM/引导程序把内核与initramfs加载到SDRAM, 串口打印并进入headless Linux控制台原型(或按评审认可的最小引导里程碑). 同时摸清真实资源占用, 可达主频, IO引脚需求, 功耗量级(全部实测记录, 不外推).
- 工作: 架构资源估算冻结 -> 按5.2门槛核对候选并报用户选购 -> RTL仿真回归(Verilator/Icarus/GHDL等) + 综合/布局布线时序报告 + 开发板下载bitstream + 串口打印/内存测试/引导监视器 + SDRAM控制器仿真断言与上板测试; 记录开发板上的资源使用, 引脚占用与冲突, 功耗估计; 冻结CPU<->SoC总线接口, SDRAM控制器接口/寄存器, 启动方案与板级最小需求规格.
- 冻结物(B0闸门交付, 缺一不投板): (a) 冻结版总线/寄存器接口与时序参数; (b) B0实测资源报告与B1资源预算(留余量); (c) 引脚清单与FPGA封装/IO bank规划; (d) 64MiB SDRAM控制器上板通过记录; (e) 引导与串口headless控制台验证记录; (f) 自制首版主板需求规格与风险清单. B1原理图/PCB只按冻结版本展开, 变更走版本记录.
- 验收闸门: CPU在开发板上从复位跑到串口输出与内存测试; 自研SDRAM控制器在仿真(初始化/刷新/随机读写比对/断言无违例)与开发板上板测试均通过; 目标频率时序报告满足或明确降频运行策略; 引导加载与串口headless控制台在开发板上可重复; 冻结物评审通过.
- 失败回退: 时序不收敛->降频/加等待周期/改微架构, 不急投板; 开发板缺SDRAM接口->换满足5.2门槛的开发板或改用SDRAM扩展模块后再验证, 不在未验证控制器的情况下投自制板; 控制器仿真不过->继续仿真修, 不带病上板; 开发板只作验证不替代最终自制板.

### B1: 自制首版主板/核心板bring-up(复现并验收首版里程碑)

- 目标: 第一块自主设计的板卡按B0冻结规格投板, 可上电, 可配置, 运行自研CPU, 64MiB SDRAM全容量可用, 上电自启动到串口headless Linux用户态控制台. 推荐"核心板+母板"分区: 核心板集中FPGA, 时钟, 电源, SDRAM与配置Flash, 6层及以上, 高密度走线外发SMT; 母板2-4层放JTAG/UART/按键/LED/电源入口等低速接口, 便于手改迭代. 若追求少连接器也可单板, 但首版不推荐为省一块板让全部风险挤在一张高密度板上.
- 子阶段:
  - B1.0 电源与空板: 先只焊电源/去耦/连接器, 限流上电测各路电压, 短路, 纹波, 上电顺序; 目标不冒烟.
  - B1.1 配置与时钟: JTAG扫描/下载测试bitstream, LED亮, PLL锁定, 时钟输出与FPGA配置完成信号正常.
  - B1.2 早期CPU bring-up(不依赖SDRAM): 用FPGA内BRAM或可选的板上小SRAM/调试器下载, 让自研CPU在自制板上跑起来, 串口输出hello, JTAG停核看寄存器; 此时SDRAM可尚未初始化, 但CPU总线访问必须已具备超时/等待能力.
  - B1.3 SDRAM上板bring-up: 上电初始化状态机; SDRAM无ID, 通过模式寄存器配置后的读写响应验证; 跑地址唯一性/图样/随机/刷新压力全64MiB测试, 逐步提频并实测波形与错误计数. 若首轮不稳定, 降频, 放宽tRCD/tRP/tRAS等(在手册范围内), 查焊接/信号完整性/采样相位.
  - B1.4 独立启动: SPI NOR烧录引导/测试固件, 配置Flash使能上电自动加载bitstream(脱离JTAG); 引导程序可从NOR/SD加载镜像到SDRAM执行.
  - B1.5 首版Linux验收: 引导B0已验证的内核+initramfs到64MiB SDRAM, 串口控制台可交互到用户态shell; 反复冷启动/断电重启回归; 不接视频/键盘/USB/机箱.
- 验收闸门(首版里程碑): 反复冷启动可重复; UART/JTAG稳定; 64MiB SDRAM全容量多图样与压力测试无错并实测留有余量; 独立上电自启动到串口headless Linux用户态控制台, 能通过串口运行基本命令; 电源/复位/时钟时序经示波器/逻辑分析仪确认; 板卡版本/BOM/改动记录完整. 首版不要求任何视频/USB/PS2/机箱项.
- 失败回退: 电源问题飞线/割线/换0欧定位, 不直接报废整板; 信号问题用示波器/逻辑分析仪测, 调端接/飞线/降频, 经验证再改版; BGA焊接难可外发SMT或返修; 重投Rev B是计划内风险, 预留重投预算与周期. 若SDRAM短期卡死: CPU/固件工作可继续在B0开发板或B1的BRAM/小SRAM上推进, 但不得擅自把主存降级为SRAM或改容量; 连续无法收敛时把问题与选项上报用户拍板. B0开发板始终保留为参照平台.
- 范围纪律: 仅当B1.5串口headless里程碑通过后, 才讨论后续视频/键盘/机箱; 任一后续外设问题不得反向阻塞首版验收.

### B2: 首版之后的可选扩展(非首版里程碑)

- 目标: 在首版headless控制台已交付的前提下, 把整机从"能启动Linux的实验主板"扩展到"带视频, 键盘, 机箱的可用整机"; B2可选, 不做也已完成首版目标.
- 顺序建议: (1) PS/2键盘+文本模式视频输出; (2) 可选自研机箱, 电源开关, 复位/指示灯面板, 键盘外壳; (3) USB, 音频, 网络, 图形桌面更晚或按目标取舍. 启动介质SD/NOR与64MiB SDRAM稳定性在B1已完成, B2不重复定义主存.
- 验证: 外设逐个隔离测试, 反复冷启动, 串口与视频/键盘交互回归, 整机满载温升与电源余量实测, 每项记录实测数据而非估计.
- 失败回退: 视频/USB复杂且非必需, 可永久缩减为串口+SD/NOR的headless自研机; 机箱不匹配先裸板展示或简化亚克力/3D打印结构, 不影响主板成果.

## 5. 硬件与EDA工具链建议

### 5.1 工具(本文不执行安装, 不采购)

- 原理图与PCB: KiCad(开源, 原理图/PCB/3D/DRC, 足够多面板级设计); 高速SI/PI签核需结合IBIS/厂商工具或样板实测, 不把KiCad DRC当SI签核.
- 电路/电源仿真: ngspice/KiCad内嵌SPICE做电源树, 退耦, 端接初步仿真; 器件手册与厂商参考设计优先于仿真猜测.
- 数字仿真/综合: Verilator(高速RTL仿真, 适合SDRAM控制器随机流量回归), Icarus Verilog(可选GHDL) + cocotb或自写testbench; GTKWave或Surfer看波形; Yosys/nextpnr等开源综合仅作探索(视器件支持), 实际时序签核以FPGA厂商工具报告为准.
- FPGA配置与测量: 厂商下载器/在线逻辑分析(ILA等), 独立逻辑分析仪(通道数够, 采样率高于被测总线数个档次)和示波器(看电源纹波, 复位, 时钟与SDRAM边沿, 带宽与探头负载匹配目标频率); 没有仪器就不声称信号完整性通过.
- 固件与验证: 交叉编译工具链, 串口终端, 版本管理; BOM/硬件版本与bitstream/固件版本一一对应登记.

### 5.2 现成FPGA开发板选型: 门槛, 候选类型与资源评估清单(架构资源估算冻结后筛选)

厂商与具体开发板尚未拍板; 用户选择先给门槛和候选, 由用户自行购买. 本节只给硬性门槛, 候选类型取舍与资源评估表; 不采购, 不指定具体型号, 不编价格, 库存或交期. 筛选时点: CPU架构资源估算冻结后, 把architecture给出的逻辑(LUT/FF或厂商等效), BRAM/URAM或等效块存储, DSP, 时钟管理与IO需求, 连同调试逻辑开销和余量, 换算成一张需求表, 再逐项核对开发板. 最终需要多少LUT/FF, 多少BRAM, 多少DSP, 多少IO与多高主频, 一律等architecture资源估算冻结版; 本文不填臆测数字. 目标: B0开发板必须能真实验证CPU核, 自研SDRAM控制器与引导, 并支撑冻结后的自制首版板设计.

A. 现成开发板选型门槛(硬性, 逐项有证据才算通过):
1. 存储验证能力(决定项): 板载3.3V SDR SDRAM, 或提供可接SDRAM模块的扩展口且空闲引脚, 电源, 时钟足够; 若板子只有DDR且无扩展, 只能借助厂商方案验证CPU/引导, 不能完整上板验证自研SDR SDRAM控制器, 不应作为默认选择(B0方案若改为DDR路线, 板子必须有可用厂商硬核/PHY支持).
2. 逻辑, BRAM与DSP资源余量: 能同时容纳CPU核, 自研SDRAM控制器, UART/定时器/中断/引导逻辑和JTAG/在线逻辑分析调试逻辑; 若乘法/乘除等使用硬核, 相应DSP或等效单元也计入. LUT/FF逻辑, 块存储(BRAM/URAM或等效), DSP, 时钟管理资源均须有明确余量, 不以"刚好装下"为合格. 初期综合占用建议以约70%以内为经验性起点; 精确上限, 目标频率与绝对余量待architecture资源估算冻结后确定, 最终以B0综合, 布局布线, 时序报告与实测为准.
3. 时钟资源: 足够PLL/MMCM等时钟管理资源与可用时钟输入, 能产生CPU, 总线, SDRAM控制器所需时钟及必要相位; 确认所需引脚属于时钟能力引脚且未被板载外设占用.
4. 可用IO, 外接扩展排针与电平: 逐项清点空闲IO及外接扩展排针/模块座能否引出SDRAM全部数据, 地址, 字节掩码/列地址选通等控制与时钟信号, 以及调试JTAG, 串口UART, 时钟输入, 复位, 按键/LED与启动介质所需引脚. 不能只看排针总针数: 还要核对IO bank电压与电平, 时钟能力, 电源与地回流针脚, 板载外设占用, 扩展模块或转接板能否买到及连接可靠性; FPGA处可用IO数才是硬约束.
5. 工具链成熟度与调试能力: 厂商综合/布局布线/时序分析工具能在开发机正常运行, 目标器件与所需IP在所用工具版本和许可范围内; 有可用的JTAG下载, 在线逻辑分析或等效波形抓取(如ILA/SignalTap/Reveal等, 具体看厂商), 能在CPU总线与SDRAM接口上观测信号; 支持RTL仿真与必要IP集成. 工具链学习成本, 文档语言, 社区规模, 许可证限制均纳入评估.
6. 启动与可测性: 具备JTAG下载与在线调试; 板载UART(USB转串口或可用引脚); 有板载配置Flash或明确的上电配置方案; 有可测电源点/GPIO或测试排针, 便于示波器与逻辑分析仪测量; 供电与散热能支撑FPGA加SDRAM运行.
7. 供货, 资料与后续迁移可行性: 正规渠道可持续购买, 原理图, 引脚约束, 示例工程, 器件手册齐全; 长期供货风险可控, 价格在用户预算内(本文不写具体报价与库存). 优先考虑与自制首版板同厂商, 同工具链, 同器件家族并且资源档位可向上迁移的开发板; 检查其时钟, 电源, 配置Flash/JTAG方案能否映射到自制板, 所需封装/参考设计是否可得, 避免工具链和IP在B1全部重来.

B. 候选类型与取舍(家族举例仅供分类, 不是型号推荐或排名, 具体板卡与资源仍待architecture冻结后核对):

| 候选类型 | 家族举例(非具体型号) | 相对优势 | 代价与风险 | 更适用于 |
|---|---|---|---|---|
| 主流成熟生态A(AMD/Xilinx) | Spartan-7, Artix-7等7系列及后续中低端家族 | 工具链与在线调试成熟(如Vivado/ILA/VIO), IP与参考设计丰富, 资源档位跨度大, 自制板迁移资料多 | 工具体积与学习曲线大, 器件/板卡预算通常偏高; 常见BGA细间距, 自制板需外发SMT; 很多开发板配DDR3/DDR3L而非SDR SDRAM, 须核实扩展能力 | 预算较宽, 重视成熟工具, 调试与长期迁移资料 |
| 主流成熟生态B(Intel/Altera) | Cyclone IV/V, Cyclone 10 LP, Arria等主流或存量家族 | Quartus, SignalTap等成熟, 工业与教学资料多, 器件档位较全 | 部分器件或高级功能受工具版本/许可限制; 老家族需核查生命周期与供货; 开发板也常见DDR与BGA | 团队熟悉Quartus或重视SignalTap与相关参考设计 |
| 中低密度与开源友好生态(Lattice等) | ECP5, CertusPro-NX/Certus-NX, MachXO, iCE40等 | 小封装, 低功耗, 中低密度到中端可选; 部分家族(iCE40/ECP5)有较成熟开源综合布线流程, 适合小步迭代与学习 | 高端逻辑/块存储/DSP上限一般不及大厂高资源档位; 厂商工具与开源流程覆盖不一, 调试, IP与板卡生态相对小; 带SDRAM且IO足够的板需逐个核实; iCE40容量很小, 只宜早期小核或外设验证 | 架构估算不算大, 愿意接受中低密度与SDR SDRAM极简路线, 看重轻量工具 |
| 国产FPGA | 高云Gowin, 安路Anlogic, 紫光同创Pango等 | 本地渠道与技术支持相对便利, 相对预算通常更友好; 教学与中小型开发板较多, 部分板卡板载SDRAM或引出较多IO | 各家EDA, IP, 时序文档与在线调试成熟度差异大, 社区与英文资料较少; 工具许可, 器件供货与封装迁移须逐项确认, 不能假设都支持开源工具链 | 预算敏感, 愿意先核对工具与调试能力并接受样机验证 |
| 带硬核内存控制器/SoC的高资源家族 | 部分Zynq/UltraScale+型号, 部分Cyclone V/Arria/Agilex或国产高端型号 | 资源充裕, 厂商硬核/PHY或IP对DDR支持好; 若CPU规模超出中低端可考虑 | 多轨供电, 高速布线与层数门槛高, BGA与工具许可/IP复杂度高, 板卡通常更贵; 若只用到其中可编程逻辑与硬核ARM无关, 并不自动加分; 自研SDR SDRAM控制器路线用不到硬核DDR PHY | 仅当architecture估算显示确需更大资源, 或用户接受DDR备选路线时考虑, 不作为默认 |

候选筛选规则:
- 先过A表硬门槛, 再谈偏好. 首版SDR SDRAM路线优先找板载兼容SDR SDRAM或能可靠接入SDRAM模块的板卡; 只有DDR的板子可用于CPU/引导早期验证, 但不能替代自研SDRAM控制器上板验证.
- 资源不是越大越好: 超过需求太多的器件会增加功耗, 电源轨, BGA与预算负担; 工具链成熟度, 调试可见性, 资料与B1迁移复用权重不低于峰值资源.
- 开源工具链友好是加分项, 不是必须项; 探索可用Yosys/nextpnr等, 但B0签核仍以厂商工具时序报告和实测为准, 不把"开源可用"等同于调试能力强.
- 架构资源估算冻结后, 由用户按上表选择关注的1-3类候选家族并提交具体板卡资料逐项核对(官方原理图, 引脚表, 工具实测, 供货询问), 形成带证据的短名单后由用户自行购买; 本文不代办下单. 若估算超出中低端舒适区或必须走DDR, 回到本表重新筛选并上报用户拍板.

C. B0资源评估表(拿到候选板后与B0期间逐项实测填写, 未填不投板):
- 功能单元使用率: 逻辑(LUT/FF或等效), 块存储(BRAM/URAM或等效), DSP, 时钟资源, IO引脚各自使用量与剩余百分比; 对照architecture冻结估算填缺口.
- 额外调试开销: 插入ILA/在线逻辑分析后是否仍可布局布线与满足时序, 是否需降频运行.
- 时序: 目标频率下的综合/布局布线时序报告; 不满足时记录降频策略与影响; 不虚构Fmax数字.
- 引脚: 引脚分配表, IO bank电压与电平, 与开发板外设/扩展口的冲突检查, 冻结后的引脚约束文件.
- 功耗与电源: 开发板实测或工具估算的功耗量级, 评估自制板电源余量与方案.
- 验证覆盖: CPU核测试, SDRAM控制器仿真+上板全容量测试, 引导+串口headless控制台测试各自的通过记录.
- 结论: 资源预算表, 冻结接口版本, 自制首版主板需求规格经评审后, 才启动B1原理图/PCB.
- 资源不足时: 优先换更大资源开发板/降低调试逻辑/优化设计后重测; 不带着超限或未冻结的资源预算投板.

### 5.3 存储与电源器件选型门槛(不给具体料号与报价)

- SDR SDRAM(推荐): 3.3V, x16, 256Mbit(32MiB) x2组成32-bit单rank=64MiB; 速度等级相对目标总线时钟留余量; 有完整时序参数; 正规渠道可供且EOL风险可控; 首版优先便于焊接与手修的封装(如TSOP). 若走单颗x16 512Mbit 16-bit路线, 先确认可供; B0开发板/扩展模块也应能覆盖该组织或至少覆盖控制器核心时序验证.
- DDR备选: 仅在FPGA硬核内存控制器明确支持该颗粒, 位宽, 容量与速率且愿意承担SI/PI与训练复杂度时采用; 确认ZQ参考电阻, 电源轨, VREF/VTT与参考设计可用.
- 启动NOR: SPI接口, 3.3V, 容量>=16MB(建议32MB), 正规渠道; 配置Flash容量按FPGA厂商bitstream大小要求选, 与启动Flash分开列BOM.
- 电源: 先定FPGA内核/辅助/IO与SDRAM电压/电流需求, 留>=30%余量(原则, 需实测校核); 严禁把5V/3.3V灌入不耐压IO; 跨模块IO电平逐项确认.

### 5.4 高风险清单(按优先级)

1. 电源上电顺序与浪涌: 多路DC-DC/LDO的时序, 斜率, power-good与复位按FPGA与存储手册设计; FPGA核电压未稳或配置未完成时禁止CPU取指, SDRAM供电/时钟未稳时不发命令; 每路加测流点/跳线, 首次上电限流. 具体谁先谁后以器件手册为准.
2. 去耦, 参考平面与层数: FPGA电源引脚密集去耦, SDRAM每颗就近去耦; 高速线不跨分割参考平面; 4层仅适合低速SRAM+简单封装; BGA/SDRAM建议6层起, DDR需8层级与厂商参考设计. 层数是最低门槛不是成功保证.
3. SDRAM时序与信号完整性: 32-bit并行存储总线走线短, 少过孔, 时钟点对点或按拓扑端接, 控制/地址相对时钟的布线偏差与时序预算来自数据手册+板级延时+FPGA IO时序; 首版先低频功能正确再逐步提频并实测留裕量. 不编造眼图/频率/余量数字. SDR SDRAM没有DQS/ZQ, 不要照搬DDR训练流程; 选DDR则必须做训练与ZQ.
4. 控制器正确性: 初始化顺序, 上电等待, 刷新不超时, JTAG停核仍刷新, 写恢复/预充电/模式寄存器时序, 跨时钟域, 越界与超时不挂死, 任一项遗漏都可能表现为"偶发随机错", 必须仿真断言+上板压力双验证.
5. 复位与时钟: 外部复位监控优先于不可靠RC; 按键消抖; JTAG可复位CPU进入调试; 时钟波形/负载与FPGA输入匹配; PLL失锁有可见指示; SDRAM时钟输出质量与时序约束.
6. JTAG与调试: 调试口独立, 防呆, 标注线序, 电平匹配下载器; 保留自研CPU调试通路; 注意JTAG下载bitstream与配置Flash上电主动加载的模式冲突, 留跳线或模式开关; 下载器地线与板子可靠共地.
7. 制造与返修: BOM正规渠道可追溯, 关键IC留备件, BGA/细间距器件外发SMT并做来料与贴片检验; 手工焊先练并留返修余量; 每块板有序列号与测试记录.
8. 平台集成风险: Linux启动失败不一定是CPU错, 早期串口/定时器/内存探测/启动协议任何一环都会卡; 保留JTAG停核与串口逐字符打印; 把"CPU能跑", "SDRAM控制器能过", "Linux能起"分成独立验收项.

## 6. 待用户拍板的问题

已定案不再问: 主存64MiB SDRAM; 颗粒外购; 先用现成FPGA开发板验证CPU/SDRAM控制器/引导并冻结总线与资源后再投自制首版主板; 首版里程碑串口headless控制台, 首版无视频/USB/PS2/机箱, 这些B2后加.

1. [最优先, 用户选择先看门槛与候选再自行购买] FPGA厂商家族与具体现成开发板/封装/预算. 用户已明确"给我选型门槛和候选, 我再买"; 5.2已给硬性门槛, 候选家族类型取舍与评估表. 下一步等CPU architecture给出并冻结资源估算(逻辑/BRAM/DSP/IO/时钟/调试开销与余量), 据此核对候选类型形成短名单, 由用户决定预算, 具体型号与是否接受外发SMT(尤其BGA). 当前不替用户下单, 不编价格库存, 最终资源数字待architecture.
2. 存储代际与总线宽度(依赖第1项): 默认推荐3.3V SDR SDRAM, 32-bit总线两颗x16 256Mbit组成64MiB(自研SDRAM控制器全流程可控); 是否确认走SDR而非DDR3/DDR3L/DDR4? 若因FPGA家族/开发板倾向DDR, 是否接受仅采用厂商硬核控制器并承担更高SI/训练风险? 若SDR器件采购只能选单颗x16 512Mbit, 是否接受16-bit总线?
3. 首版之后可选外设与机箱的优先级: 首版只做串口headless已定案; 待定的是B2先做PS/2键盘+文本视频还是先做机箱, USB/音频/网络是否永远不做或排到何时.
4. 板卡形态, 尺寸与供电: 接受"核心板+母板"两段式还是必须单板; 目标尺寸/安装孔/接口朝向; 外部供电5V还是12V; 首版不设计视频/USB/PS2/机箱, 是否预留少量扩展排针供B2使用.
5. 启动介质优先级与固件平台契约归属: 启动选SPI NOR, SD卡还是并行NOR, NOR容量目标(16MB/32MB); 谁负责引导程序, E820/内存描述, 16550串口, 定时器/中断与是否需要ACPI/内核平台补丁; FPGA内Boot ROM容量预算与CPU复位向量映射由谁冻结. 此项虽非FPGA选型, 建议尽早指定负责人, 否则B1.5集中爆发.

## 7. 数据与诚实性声明

- 本文没有执行软件安装, 元件采购, 原理图设计或板卡实测, 因此不给出具体料号, 开发板型号报价, 库存, 价格, 交期, 实测主频, 内存带宽, 启动耗时或功耗数字.
- 64MiB SDRAM能启动哪个内核/发行版取决于内核配置, initramfs大小与CPU/固件实现, 必须B0/B1实测; 本文只给"64MiB对最小headless Linux够用且有余量, 不按桌面/完整发行版预期"的工程判断.
- 阶段周期, 一次投板成功等均为常见工程经验性提醒, 不是承诺; 每阶段以可测量验收闸门为准, 不达标就回退到上一阶段或上报拍板, 不用演示画面替代正确性.
