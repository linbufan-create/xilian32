# Hand-Solder Custom Motherboard Route: From Practice Board to Minimal Custom x86 Computer

**[English](#hand-solder-custom-motherboard-route-from-practice-board-to-minimal-custom-x86-computer-english) | [中文](#手焊自研主板路线-从练习板到最小自研-x86-电脑-中文)**

---

## Hand-Solder Custom Motherboard Route: From Practice Board to Minimal Custom x86 Computer (English)

Version: v0.2, 2026-12-18. Status: Scheme research and procurement thresholds, no software installed, no components purchased, no RTL synthesized, no board drawn, no prototype made, no measurement taken. Performance, capacity conclusions and yield below must be verified by subsequent prototypes, not promises.

Companion list: `docs/hand_solder_shopping_list.md` is the list of tools, consumables and practice boards that can be ordered tomorrow. This file explains why choose this way, how to make the board, how to accept it, and where it might fail.

## 0. Conclusion First

User tonight changed direction from "buy off-the-shelf motherboard and memory" to "hand-build own motherboard", finally explicitly "solder own". Therefore this scheme only studies exposed-pin schemes that can be soldered by hand, doesn't change CPU RTL, doesn't change Arty A7-100T main verification line's decided approach. Hand-solder line is hardware practice and second landing route parallel to Arty, not replacing Arty tonight.

Recommended route in three steps:

| Stage | What to do | Main purpose | Pass gate before next step | Failure fallback |
|---|---|---|---|---|
| H0 Practice | First solder low-price, low-voltage, visible small boards: basic SMD and small-outline chip kit, then solder 0.5mm pitch four-side pin kit | Learn to use knife or chisel tip for drag soldering, use flux and desoldering braid to fix bridges, use magnifier to inspect, use current-limited supply for first power-up | At least two boards pass visual inspection, continuity check, current-limited power-up and visible function; don't use FPGA as test subject | Desoldering braid rework and re-practice; if soldered badly throw away practice board, keep practicing until stable |
| H1 Minimal light-up board | Custom small board, only populate one hand-solder FPGA, with clock, download port, serial header, LED, test points and basic decoupling; temporarily no external main memory | Prove self-drawn small board can safely power up, download program, generate clock and continuously report "alive" | Under current-limited supply each power rail correct; downloader recognizes chip and configures successfully; test program without CPU can blink LED, serial continuously sends heartbeat; after connecting CPU run minimal self-test | First fix bridges and power; if board burns or can't fix, repair board or re-spin a version, don't add memory with disease |
| H2 Board with memory | On H1 basis add one exposed-pin synchronous dynamic memory, custom memory controller and auto-refresh; then gradually connect Xilian core and minimal Linux | First prove every memory address can reliably read/write, then prove CPU can use it to run programs, finally try serial terminal into minimal Linux | Memory dedicated test passes; CPU self-test passes; adapted kernel and minimal userland actually boot; record actual capacity, clock, power and temperature | If memory unstable first downclock and fix timing, still no good then fall back to H1 as custom FPGA board retained; Linux continues on Arty main line, doesn't block overall |

One-sentence version: First version is not "hand-solder a high-performance computer", but first hand-solder a small FPGA board that can power itself up, run itself, then connect 64MiB procurable chip custom memory subsystem. FPGA core first soldered as soft core on custom board, not first tape-out to make CPU-dedicated chip; memory is self-selected chips, draw memory module/memory circuit, write controller, not make DRAM wafer at home.

## 1. Route Boundaries and Relationship of Two Lines

### 1.1 What Layers Custom Can Cover

- Can custom: Motherboard PCB design, select buyable FPGA and memory chips, hand-solder exposed pins, write board-level top and memory controller, do power and test points, later do enclosure and keyboard etc.
- Chips still from factory: Making DRAM storage cells and advanced packaging at home unrealistic; hand-solder is just putting bought chips on self-designed board. Similarly, first version processor is programmable logic inside FPGA, not custom silicon.
- Custom memory subsystem includes: Memory chip selection, memory routing on motherboard, decoupling, 3.3V power and test points, and initialization, read/write, refresh, timing control inside FPGA. This scheme first version solders chips directly on motherboard, doesn't first make independent memory module; independent slot/memory module is later matter, connectors and insertion reliability actually increase first version variables.
- Don't touch ball-grid direct solder: Ball Grid Array (solder joints hidden under chip bottom, abbreviated BGA) needs stencil, solder paste, reflow oven or more professional hot air/IR rework skills, not suitable as first route for DIY. This scheme H0 to H2 all chips choose exposed-pin packages.

### 1.2 What Arty A7-100T Main Line Continues to Do

Arty A7-100T remains main verification platform for CPU function, firmware and minimal Linux. Reasons unchanged:

- Its chip is AMD Artix-7 series ball-grid package, existing board already solved high-speed memory and power routing, has onboard memory and vendor Vivado tool-provided mature memory interface scheme, can focus energy first on Xilian core, firmware and boot process.
- It is responsible for making fetch, addressing, 486/Pentium early required protected mode etc. work section by section, and give real post-synthesis LUT, memory, flip-flop, clock margin and power data. These results currently don't exist, can't treat planning estimates as measurements.
- Hand-solder line doesn't require CPU ready tomorrow. Even if Xilian core hasn't run Linux yet, H0 and H1 can use independent test programs to verify hand-made board and soldering. Wait until both CPU and memory are mature then merge.

This file doesn't overturn Arty main line's memory decision: Arty continues to use onboard memory and its vendor controller; below custom Single Data Rate SDRAM (SDR SDRAM) controller is another hand-solder hardware independent work package, only serves custom motherboard, doesn't force back into Arty main line.

### 1.3 Extra Work Needed for Hand-Solder Line

1. Board-level hardware: Schematic, footprint, layout, procurement, hand-solder, power-up, hardware debug.
2. FPGA adaptation: After choosing new vendor redo project, clock, pin constraints, download and config flow.
3. New memory controller: Read/write commands, initialization, refresh, byte stitching. This is independent of CPU module, needs separate verification; doesn't modify CPU instruction execution implementation.
4. Software and firmware: If first version only has serial, interactive terminal needs receive direction also working; independent boot needs putting kernel and minimal userland into non-volatile storage board can read or loaded by host. Hardware soldered well doesn't equal Linux automatically can boot.

## 2. Which FPGAs Can Really Be Hand-Soldered, Are Resources Enough

### 2.1 Requirement Baseline

Planning estimate, not measurement: Current architecture and microarchitecture docs leave margin for Xilian core plus basic SoC of about 20K to 30K four-input look-up tables (abbreviated LUT4), about 4K to 7K flip-flops, 0.25 to 0.55Mb on-chip block RAM, hard multiplier not required. This upper limit includes fetch cache etc. designs in blueprint, current implemented serial FSM may be smaller, but not yet synthesized, must close both sides by measurement.

Hard constraints decide feasibility before resources:

1. Package must be four-side or two-side exposed pins, pin pitch realistic for iron drag-solder and hot air rework: 0.5mm four-side pins is already practice upper limit; ultra-thin four-side packages with bottom thermal pad don't count as simple drag-solder packages.
2. Must find specific vendor part number on sale or at least obtainable via authorized channel, datasheet and pinout complete. Only marketing page table without current production package, can't serve as basis for buying chips tomorrow.
3. Same chip must simultaneously satisfy logic, on-chip memory, clock resources and pin count; only having lots of logic but all BGA is useless, only having solderable pins but poor memory also not solid.

### 2.2 Candidate Comparison

Below is public info checked on 2026-12-18, mainly official vendor pages, don't cite inventory and quotes.

| Candidate | Hand-solderable package and docs | Logic and memory resources | Judgment for Xilian core whole-machine route |
|---|---|---|---|
| Lattice ECP5 series LFE5U-45F | TQFP144, 20mm x 20mm, 0.5mm pin pitch, four-side exposed pins, 98 user I/O. Official product page and large distributor public product page both can find 45F 144-pin model, latter marked in stock. | 44K LUT4, 108 x 18Kb system RAM blocks total 1944Kb, 351Kb distributed RAM, 72 x 18x18 multipliers, 4 PLLs. Official page didn't list total flip-flops in this check, must fill from complete datasheet and actual synthesis report before design. | Temporarily listed as preferred hand-solder candidate. Logic upper limit about 1.47x of 30K estimate, block RAM about 3.5x of 0.55Mb estimate upper limit, nominal margin enough and more pins than peers. Only conditionally pass, not yet synthesized, no measurement, not ordered. |
| Gowin GW2AR-18 QFP claimed packages | Official English product page currently lists LQ144 and EQ144, both 20mm x 20mm, 0.5mm pitch, 120 user I/O; also LQ176/EQ176 0.4mm pitch 140 I/O; QN88 0.4mm pitch only 66 I/O and has bottom pad. Doc contradictions see below. | 20,736 LUT4, 15,552 flip-flops, 828Kb block RAM, 46 RAM blocks, 48 x 18x18 multipliers, 4 PLLs. Block RAM converts to about 103.5KiB. Official page also promotes series integrated 64Mbit or 128Mbit memory, but package correspondence must be per latest datasheet. | Not recommended as first version main force. 20.7K LUT4 falls at lower edge of 20K-30K estimate, 828Kb block RAM below 0.6Mb-1Mb board selection target line, no margin for minimal system with cache. Only if actual synthesis on this chip proves it fits smoothly and official written confirmation of buyable pure exposed-pin package, then as degraded backup. |
| Gowin GW2A-55 | 54,720 LUT4 etc. resources seem sufficient, but official package table all BGA or bottom pad arrays, no four-side exposed pin package suitable for this route. | Resources not problem, package is hard block. | Directly excluded from this hand-solder route. If later willing to use stencil reflow or buy SMT service, discuss separately, doesn't belong to DIY first version. |
| Lattice ECP5 LFE5U-25F, LFE5U-85F | 25F may have similar packages, but fewer resources; didn't find 85F on-sale 144-pin exposed package model this time, can't assume exists. | 25F is 24K LUT4, 56 RAM blocks about 1008Kb; 85F is 84K LUT4 but needs BGA high-capacity package. | 25F too tight for estimate upper limit, not preferred. 85F has no confirmed hand-solder part number, can't serve as backup shortcut. |
| Intel/Altera Cyclone IV E etc. old series four-side pin devices | Some entry models have four-side flat packages, but public resources about 20K+ logic elements, on-chip memory below 0.6Mb threshold, many packages also have bottom thermal pad; old series tools and long-term supply need separate verification. | Logic and memory at lower edge of estimate or below. | Only as backup research, not first version preferred, avoid switching to a platform with tighter resources and older tools just for hand-solder. |

### 2.3 Gowin Package Contradiction Must Be Clear

This search found three mutually inconsistent official or vendor ecosystem info:

- Gowin English product page on 2026-12-18 still lists GW2AR-18 LQ144, EQ144, LQ176, EQ176 etc. packages, parameter 20,736 LUT4.
- Public search index shows DS226 datasheet 2.3E revision record writes 2023-02-27 2.2E version removed GW2AR-18 LQ144 and LQ176. Official Japanese version citing manual search summary also shows 2023-03-10 1.7J version deleted LQ176 and LQ144. Gowin doc index shows latest datasheet is DS226 2.7E, date 2026-07-31, but this time didn't successfully read its full text to confirm whether these packages were re-added later.
- Vendor partner Sipeed board docs explain, Gowin standard version needs license application, education version license-free but supports very few chip models; its 2026-11-19 updated page lists education version supports GW2AR-LV18QN88C8/I7 etc., not any EQ144/LQ144 can be used license-free. This affects tool authorization for DIY QFP boards, needs verification with vendor, can't default free.

Conclusion is not asserting Gowin QFP definitely discontinued, but: as of check date can't confirm a resource-sufficient and stably buyable GW2AR-18 pure exposed-pin package. So only list it as conditional backup, not as main bet for first version board. If user insists on Gowin, first solve package and tool license two problems then draw board.

### 2.4 Why ECP5-45F Is Only "Tentative Preferred"

Needs to pass four gates to be called selected:

1. Target tool can read current SystemVerilog source and pass synthesis. Currently no vendor synthesis report. Run full existing core plus basic SoC on target device, record real resource usage and timing; if target frequency fails, allow optimize first then judge, but acceptance is actual report, not estimate.
2. Real purchasable part number confirmed. Need confirm from official and authorized channels TQFP144 industrial/commercial model current status, lead time and complete datasheet, not just see old pages.
3. Pin budget passes. Single 16-bit SDRAM needs about 39 signal lines, plus serial, reset, LED, clock and config etc., looks within 98 user I/O, but power pins, dedicated config pins, usable clock pins and each pin's voltage bank must be checked pin-by-pin against official pinout. This scheme doesn't decide specific pins by number alone.
4. Power and temperature threshold. Final design estimate power in tool, then measure on prototype; 1.1V core, 2.5V auxiliary and 3.3V interface currents determine power and cooling, currently no measured values.

Resource-wise 44K LUT4 relative to 30K planning upper limit has about 14K extra, i.e. about 32% of chip total logic, or about 47% of estimate upper limit. This is not loose margin, because later still need to add memory controller, debug logic and possible cache. If finally need to add lots of peripherals or timing causes resource inflation, this QFP may not be enough, then should honestly switch to BGA package or other scheme, not force-stuff or secretly delete features.

## 3. How to Choose External Main Memory: First Light Up, Then Connect Procurable Synchronous Dynamic Memory

### 3.1 First Distinguish Capacity Units

1 byte equals 8 bits. 512Mbit equals 64MiB, i.e. about 67.1 million bytes; vendor-labeled 512Mb is 32M words x 16 bits. Below uniformly write storage capacity as MiB or KiB.

### 3.2 On-Chip Small Memory Only Enough to Light Up

- ECP5-45F block RAM total 1944Kb, converts to about 243KiB, plus distributed small memory about 44KiB, but distributed resources not suitable for counting as contiguous main memory block. These block RAM even slightly less than 256KiB, far from enough for modern Linux kernel and userland.
- So H1 uses on-chip memory only for small test programs, clock divider, LED and serial heartbeat, verify board alive. Don't promise running full system on-chip, let alone Linux on-chip.
- Gowin GW2AR-18 828Kb block RAM about 103.5KiB, even less. Official promoted internal integrated memory even if some packages really buyable, max 64Mbit i.e. 8MiB or 128Mbit i.e. 16MiB; 8MiB also too tight for modern general Linux, and belongs to same-package hard resource, constrained by vendor controller and specific model supply, first version doesn't count it.

### 3.3 Preferred Exposed-Pin Synchronous Dynamic Memory

Publicly verifiable candidate is Alliance Memory AS4C32M16SB series: 512Mbit Single Data Rate SDRAM, organized as 8M x 16-bit x 4 banks, total capacity 32M x 16-bit i.e. 64MiB; 54-pin TSOP II plastic package, exposed pins, 0.8mm pin pitch, about 400mil wide. Single 3.3V supply, allowed voltage range about 3.0V to 3.6V, LVTTL compatible I/O, supports CAS latency 2 or 3, auto-refresh and self-refresh. Official page lists models including commercial and industrial grade, speed grades have 143MHz and 166MHz data. Also official AS4C32M16SC page lists 512Mbit, 32M x 16, TSOP II models; specific part numbers and supply status of both series must be rechecked with original manufacturer or authorized channel before procurement.

Important distinction: Chip nominal up to 143MHz or 166MHz is device upper limit, not speed we can reach in first version. First version must start from lower frequency, single read/write, final frequency determined by controller timing, board-level signal integrity and measured waveforms together. This file doesn't give performance numbers, doesn't use speed upper limit as promise.

Why tentatively choose it:

- Exposed pins 0.8mm pitch easier to handle with iron and hot air than 0.5mm four-side package, and much more realistic than BGA memory.
- 3.3V single supply and LVTTL levels compatible with mainstream FPGA 3.3V I/O banks, no power conversion or dedicated impedance matching network needed.
- Single chip provides 64MiB, unlike early small-capacity schemes only 8MiB or 16MiB, leaves reasonable target space for trimmed minimal Linux, and uses only one chip, less routing risk.
- Lifecycle not performance is biggest hidden danger. Same-type past common models can be found with obsolete marks on original manufacturer page, so choose currently on-sale series in official list, and recheck when formally ordering. This file doesn't write inventory, price, lead time, specific buyable quantity; today also can't order memory based solely on this file.

Package key point: TSOP pins on two sides, soldering relatively easy, but pins fine and thin, heat and prying easily lift pads. When practicing should first master fine-pitch QFP drag soldering and post-solder desoldering braid cleanup, then solder memory; don't suggest desoldering memory before practice.

### 3.4 Trade-offs of Several Memory Routes

| Route | Capacity | Hand-solder difficulty | Controller and routing | Conclusion |
|---|---|---|---|---|
| Only FPGA on-chip block RAM | About 243KiB or less | Lowest, no external memory needed | Existing on-chip resources enough for small test | H1 light-up use; can't run practical Linux |
| Single 16-bit 512Mbit SDR SDRAM, TSOP54, 3.3V | 64MiB | Medium, simpler than QFP144 | Custom or port and re-verify SDR controller; data bus only 16-bit, CPU each 32-bit access split into two 16-bit cycles; clock and data timing need analysis | Recommended H2 target route; capacity and pins relatively balanced |
| Two 16-bit 512Mbit SDR SDRAM paralleled to 32-bit | 128MiB | Harder, two fine-pitch chips and losing one is big loss | One access 32-bit more efficient, but data bus 16 more wires, control mask and power decoupling more, needs new timing analysis | Upgrade for later when wanting more space for more complete Linux, not first version |
| Asynchronous Static RAM (SRAM) | Common single chip only few MiB class, much smaller than SDRAM | Exposed pins also OK, but small capacity, old stock hard to find | Interface simple, no refresh needed, but can't be final main memory | Only as optional teaching bridge, don't recommend buying separately, because can't reach Linux target |
| Gowin package-integrated memory | Max 8MiB or 16MiB depending on model | No extra memory soldering needed | Constrained by specific model, vendor memory controller and usage docs | Capacity too tight and availability unclear, not first version main memory |
| DDR3L or higher bandwidth BGA memory | Large capacity | BGA balls, not suitable for DIY solder | High-speed routing, impedance, termination, timing and power integrity threshold far higher than this route | Hand-solder first version excluded, left for later SMT prototype or Arty main line |

### 3.5 Is Address Space Enough, and What's the Relationship with Current 32MB Setting

- 32-bit x86 linear physical address space upper limit is 4GiB. 64MiB only occupies small part of it, address width not problem; real problem is whether controller decodes correctly, whether firmware tells kernel available memory range, and whether Linux kernel config can work on such small physical memory.
- Per this project's currently public 32MiB main memory setting, 64MiB hardware has enough space: initially can let firmware only use and report low 32MiB, or limit available range to 32MiB for comparison, hardware can still continue using more. Later expanding to 64MiB needs simultaneously check memory controller address row count, address decode, boot params and kernel config; this is subsequent firmware and interface work. This conclusion only faces new whole machine, doesn't require existing CPU core code bound to 32MiB, doesn't use existing z86 implementation details as hardware premise.
- 64MiB is starting point to reduce first version difficulty, not permanent upper limit. If first version memory subsystem stable, phase two can use two same chips to expand to 128MiB and 32-bit data width, but must re-evaluate controller, pins, power and signal integrity.

### 3.6 Can 64MiB Run Linux, Must Be Honest

- For mainstream full distros, conclusion conservative: Alpine Linux community-maintained official wiki requirements page lists x86 boot memory as 96MB, install as 128MB; that page itself marks these numbers still being organized, so only borrow it to see magnitude of general distros, don't treat as hard standard. That x86 port also requires processor at least CMOV and SSE2 etc. newer instructions, Xilian core even if memory enough may not satisfy, so here not saying it can install Alpine as-is. Common 32-bit desktop or headless distro recommended values even higher, so 64MiB not suitable for directly applying off-the-shelf general distro and expecting comfortable run, let alone graphical desktop.
- For专门裁剪 minimal system, 64MiB is hopeful target: only keep necessary drivers small kernel, plus BusyBox or similar tiny userland, embedded read-only initramfs, no desktop, no network desktop services, only serial console. Kernel itself can be very small, but modern kernel features, debug info and file cache eat memory; feasibility must wait for real adapted kernel for Xilian core to run and measure, currently can't externally say already enough.
- H2 Linux acceptance is not "see kernel decompress" counts as success, must enter userland shell and run several basic commands, record actual physical memory recognized in kernel log, process memory and whether frequent OOM. If target changes to "can daily use in normal distro", 64MiB not enough, should directly plan 128MiB or higher capacity route, not force-stuff.

### 3.7 Where Exactly Is Hard in Custom SDR Controller

Synchronous dynamic memory not just connect few wires and it works. Controller至少要做:

1. Power-on wait stable, precharge all banks, do several auto-refreshes as required, configure mode register, e.g. CAS latency and burst length.
2. Transform CPU read/write requests into activate row, give column address, read or write, precharge commands; handle row conflicts, can't write to multiple banks simultaneously.
3. Periodic auto-refresh and track refresh interval; after initialization, refresh can't only rely on software remembering to do.
4. Read/write latency fixed, read data comes back several cycles late; write must generate correct byte mask; 16-bit chip must split by CPU byte addressing into low halfword or high halfword, 32-bit write split into two consecutive cycles. Bus interface to CPU should remain simple, wait until data processed then respond.
5. Pin timing must satisfy tRCD, tRP, tRAS, tRFC, CAS latency and setup/hold times; data sampling must consider output delay, clock routing, board-level skew and input delay. These symbols and specific values per Alliance datasheet and ECP5 timing docs, don't拍 numbers here.
6. Before board simulation includes full controller with initialization and refresh, after board first independently run memory test. On error first downclock, check soldering and power, then use oscilloscope to check clock/control/data relative relationships. Before attributing error to CPU first prove memory subsystem itself correct.

This is main new R&D workload added by hand-solder route, may take more time than soldering board. Existing Arty main line doesn't stop for it; hand-solder board even if CPU not yet complete, can use independent test image to verify memory.

## 4. Phased Route, Tools and Acceptance

### 4.1 H0: Soldering Practice and Power-up Habits

Goal is low-risk mistakes. Suggest two independent small kits, powered by 5V or 3.3V DC input, bench adjustable current-limited supply, don't draw from mains directly, don't choose motherboard kits with SMPS or hot plate.

| Practice | Content | Pass gate | Failure fallback |
|---|---|---|---|
| H0A Basic soldering | A set of ordinary SMD resistors/capacitors, LEDs and small-outline pinned chip practice board, with schematic, silkscreen and header test points; practice SMD, polarity, flux amount and desoldering braid | Solder joints shiny and proper solder amount, no bridges; continuity per schematic correct; solder side no obvious unsoldered solder balls and burns; under current-limited supply LED lights normal, current matches kit instructions | Cold joint or bridge use flux and desoldering braid to rework; if pad damaged change board or practice piece, don't bring questionable technique to main chip |
| H0B Fine-pitch four-side pins | A set of real QFP/LQFP, four-side exposed pins, 0.5mm pitch, common like LQFP48 scale, with LED, test points or runnable test; first practice alignment on four corners and adjacent pins, drag solder, desoldering braid cleanup | Under 10x+ magnification or phone macro no adjacent pin bridges; continuity and function per kit schematic; two consecutive boards repeatably done; first board allowed to fail | Desoldering braid clear bridge, hot air assist desolder, wash board then re-inspect; if even practice chips repeatedly fail, first increase practice board quantity, don't rush to刀贵 chip |

Tool baseline: Grounded temperature-controlled iron, suitable knife or chisel tip, lead-free solder and no-clean flux gel, desoldering braid, ESD tweezers, magnifier, multimeter, adjustable current-limited supply, ventilation and activated carbon smoke extraction, ESD wrist strap and mat. Hot air station not absolutely necessary for H0, but convenient for rework; if budget allows choose regular digital temp control product. Leaded solder lower melting point better wetting but brings lead into home, home default lead-free, both types of solder smoke must be exhausted. Details see companion procurement list.

### 4.2 H1: First Minimal Light-up Board

H1 is真正第一次自己画并焊 FPGA custom board, but no external memory, doesn't require CPU to boot Linux at this moment. It uses one completed-solder Lattice ECP5 LFE5U-45F TQFP144 as tentative target, final per pre-order gate results. If ECP5 resource gate fails or tool can't synthesize, don't invest H1 first, continue H0 and Arty main line.

Board-level minimal config suggestion:

| Module | First version approach | Why |
|---|---|---|
| FPGA | One ECP5 LFE5U-45F TQFP144, 0.5mm four-side exposed pins, direct solder | Tentatively resource-stablest exposed-pin candidate; first board buy quantity that can bear failure risk, don't堆贵 devices |
| FPGA power | Don't first do complex onboard power; use multi-channel independent adjustable current-limited bench supply to provide core ~1.1V, auxiliary ~2.5V, interface 3.3V; board place decoupling caps and per-rail test points. Exact tolerance, power-on sequence and reset threshold per ECP5 datasheet and hardware checklist. | ECP5 is multi-rail SRAM-type device, first power-up use off-the-shelf current-limited source convenient for per-rail current limiting and troubleshooting, avoid learning to draw SMPS while trial-and-error with only FPGA. H1 doesn't require independent power-on away from bench. |
| Decoupling | Place datasheet-recommended ceramic decoupling near each power pin, each rail has appropriate bulk capacitance; specific quantity and value per official recommendation and power integrity review | Only凭经验少放电容会造成配置或运行不稳, but also don't need to blind-copy other boards' BOM |
| Clock and reset | Reserve active 3.3V oscillator position or 2.54mm clock input header, with reset button or external reset input; H1 can also use known-good external clock module | First confirm can generate clean clock, then consider onboard crystal and later PLL; clock frequency selection determined after synthesis and timing evaluation, don't order crystal at H0 |
| Download and debug | 2.54mm JTAG header brought to downloader probe reliably supporting ECP5; don't populate random download chip; serial at 3.3V TTL levels via header to external USB-to-serial module, common ground, not RS-232 voltage | Reduce fine-pitch USB socket and protocol chip risk; first borrow or buy corresponding ECP5 probe, specific model wait FPGA selection formally locked then buy |
| Human observation | At least one power indicator and two user LEDs, test points for reset/clock/config-done/serial TX etc. key nets, four-corner mounting holes; suggest board outline first control within about 100mm x 80mm, prioritize easy-to-solder and easy-to-test, final size待用户定 | Test points determine whether can safely measure, more improves first-time success rate than堆 interfaces |
| Non-volatile config | H1 first only via JTAG download to FPGA internal volatile config memory; board reserve 3.3V, SOIC-8 wide body etc. easy-solder SPI NOR flash position and config resistors, can first not populate; later burn via verified config flow | First separate variable whether board alive; ECP5 is SRAM-type, needs reconfig after power-down, true independent cold boot needs non-volatile memory |
| First version not populate | SDRAM, USB host, video transmit, Ethernet PHY, sound card, complex power and chassis | Only add one class of major risk at a time |

H1 power-up and acceptance sequence:

1. After soldering first wash board, magnifier check each side for bridges and misalignment, re-solder suspicious points, without power measure each voltage rail to ground resistance, check adjacent pins for shorts.
2. Before connecting current-limited supply confirm each probe voltage setting, current limit first take conservative small value, and per datasheet and power tool estimate. When using multi-channel supplies on bench simultaneously prevent misconnection, mark ground wires and voltage rail colors clearly, each channel has current limit.
3. Power per official allowed sequence or power management requirements, first空测 or low-voltage confirm, then per rail to correct value, observe whether current reasonable. Can't let external device灌电 into FPGA I/O pins when FPGA not on certain supplies.
4. Downloader read chip identity, first download test image independent of CPU: internal clock divider blink LED, serial continuously send heartbeat. This proves power, config, clock, pins and peripheral basic paths. When needed use oscilloscope or logic analyzer to see clock and serial waveforms, don't rely on guessing.
5. Then download adapted Xilian core small self-test or board test image, run in on-chip small memory, serial output results. At this time don't claim can run Linux.
6. If populate config flash, verify JTAG can indirectly burn via FPGA or directly burn, cold boot multiple times all automatically complete config and heartbeat appears; then enter H2.

Common H1 failures and fallbacks:

- Solder bridge: Add no-clean flux, use desoldering braid to drag away excess solder, wash then magnify recheck. QFP same spot repeatedly heated until pad darkens or lifts stop, use hot air to remove and replace chip, don't continue猛烫 on bad pad.
- A rail short or current hits limit: Immediately power off, first check power and ground routing, polarized caps, adjacent pin bridges, cap breakdown or wrong part; don't rely on increasing current limit to force through.
- Can't recognize chip: Item-by-item check JTAG wire order, probe and target voltage compatibility, FPGA each supply, reset and config pin pull-ups/downs, first solve basic conditions, don't随意改 RTL.
- Can recognize but config doesn't enter or LED doesn't blink: Use simplest vendor template or test image to confirm toolchain and probe, then check whether clock oscillates, config mode pins, pin constraints; if tool or device support problem, return to Arty main line, hand-solder line pause, don't misjudge debug mistake as CPU design failure.
- Board damaged beyond repair: H1 only populate cheap and replaceable basic components, don't first solder expensive or non-replaceable devices on first board; before re-spin fix test points and package problems. Failure is expected cost of this learning line, can't use components and budget affecting main line verification.

### 4.3 H2a/H2b/H2c: From Can Light to Can Run Minimal Linux

H2 can be done as independent memory sub-board/new motherboard version after H1 passes, or reserve pads in H1 design but first not populate. To reduce risk, recommend H1 clean baseline passes then invest memory-bearing formal board or assemble memory. First version memory fixed as single 16-bit 512Mbit 3.3V SDR SDRAM TSOP54, specific model recheck before ordering.

| Sub-stage | Goal | Necessary verification gate | Failure fallback |
|---|---|---|---|
| H2a Assembly and static check | Solder memory and all decoupling, clock, data, control test points measurable; still first use current-limited supply | Magnifier check each pin no solder bridge and misalignment; power off measure each supply to ground and adjacent pins; when giving 3.3V first don't drive FPGA data pins or ensure FPGA normally powered, to prevent back-drive; no-load current no anomaly. | Use flux and desoldering braid to fix bridge; if pin lifted or pad damaged stop in time, hot air rework or re-spin, don't powered反复试. |
| H2b Memory dedicated test | Make minimal memory test image in FPGA, can initialize and continuously read/write; can first not connect CPU | Power-on init no hang; address lines walking-1 and walking-0 bit by bit, data lines bit-by-bit patterns, multi-bank boundaries, low halfword and high halfword, byte mask, checkerboard and address-value patterns etc. tests all pass; refresh running repeated readback correct; test covers whole chip 64MiB or clearly record covered range; record working frequency and measured signal quality. | First downclock, increase wait cycles to check timing; check power ripple, decoupling, routing, pin soldering; still no good then change memory controller or re-spin memory board. Don't connect Linux before passing this gate. |
| H2c CPU connected to memory | Connect Xilian core memory interface via adaptation logic to custom controller, run memory self-test and basic programs | CPU can fetch and execute, memory read/write test initiated by CPU consistent with simulation results without memory; can run self-test and basic system programs, record real resources, frequency, power. | Separate CPU and memory problems: when memory dedicated image passes first fix adaptation or CPU timing, if necessary downclock or pause merge. |
| H2d Minimal Linux | Use trimmed kernel and minimal userland, serial console, initially can let debug/load channel put image into RAM; independent cold boot is next increment | Actually complete kernel to userland boot, get shell prompt, can run few basic commands and stable for a while; record actual physical memory, clock, current, temperature and failure logs. | If stuck on OOM, first confirm is真不足 or config waste; if can't be practical on 64MiB, switch to dual-chip 128MiB scheme or leave Linux on Arty, hand-solder board retained as custom FPGA hardware achievement. Don't claim completion with false success口径. |

About boot media, needs separate decision: H1 config flash only saves FPGA config, not equal to x86 Linux disk. CPU to boot kernel, either implemented firmware receives from serial or other debug channel then jumps to kernel, or board has non-volatile media CPU can read and can contain kernel plus initramfs, e.g. large enough SPI NOR or later add SD card. Existing CPU boot path and firmware capability not yet cover this whole segment, so H2d can first use online download to prove Linux runnable, but "auto-boot into Linux without connecting computer" needs另算一个明确阶段, can't automatically成立 when memory soldered.

Serial direction also needs reminder: only output boot log only needs transmit direction, but after login input commands needs reliable receive direction and terminal software. Should check whether existing core already has usable receive channel; if currently only did transmit, filling receive and interrupt or polling handling is extra software and RTL work, can't be automatically filled by soldering board. This doesn't change board-level scheme of this file.

### 4.4 Can Add Later, But Not First Version抢跑

Onboard voltage regulators, config flash, large-capacity data flash or SD card, chassis, PS/2 keyboard or USB, serial-to-display character terminal etc. all can be done later. If only want minimal bootable Linux, serial already enough to observe, display and keyboard not necessary. Wait H2 Linux runs through then gradually add per needs, don't make first version into undbuggable big integration.

## 5. Board-Level Design and High-Risk Points

### 5.1 PCB Layer Count and Layout

- H0 is off-the-shelf kit, doesn't require self-drawing high-speed board.
- H1 and H2 suggest at least four-layer board, H2 strongly don't suggest using two-layer board to run memory for省事. Recommend top layer for main signals and components, adjacent solid ground plane for return, inner layer power or split power, bottom layer few traces or ground. Specific board fab stackup and impedance per actual order rules.
- 0.5mm QFP and 0.8mm TSOP pads must use vendor recommended pads or verified library and print/magnify check; don't use unknown-source footprints. Pin 1 and chip polarity prominently marked on silkscreen.
- FPGA each power pin nearby decoupling, don't only place one big cap at board edge; power entry and each rail leave measurement points and ground clip points. Try to make test points safely hookable, avoid probe slipping to adjacent pin short.
- Memory placed near FPGA, clock, address and control routed in groups over short distance, data routed high-byte and low-byte配合各自掩码; don't cross ground plane splits under high-edge-rate signals. When many traces and vias, keeping return continuous more important than blind length matching.
- Clock output and readback data need to be selected per ECP5 pin capability and datasheet clock scheme, don't assume any ordinary IO can be clock. Clock traces try to avoid long stubs, if necessary reserve series resistor position; whether populate determined by simulation and measurement.
- First formal board suggest about 100mm x 80mm, fits 2.54mm headers and four-corner mounting holes enough, too big increases routing, too small hard to rework; final size decided by user.

### 5.2 Power and Power-up

- ECP5 core voltage typical about 1.1V, datasheet recommended range about 1.045V to 1.155V; auxiliary about 2.5V, recommended range about 2.375V to 2.625V; each I/O bank powered per selected standard, SDRAM, JTAG and config banks use 3.3V-compatible voltage. Specific maximums, power-on reset and power-up/down behavior per latest official datasheet and hardware checklist.
- When unsure multi-rail sequence don't凭感觉乱序. First debug use independent current-limited supplies, control power-up per official recommendation, avoid灌电流 into interface when a rail missing; all devices common ground but don't reverse power output +/-
- Onboard regulators when to add: H1 doesn't need first; H2 if want to脱离多路台式电源, must select after actual power estimate and measurement, leave current and cooling margin, add power-on enable and power-good monitoring. SMPS ripple and inductor layout bad will introduce hard-to-find intermittent faults, don't treat it as simplest step.
- SDRAM 3.3V and FPGA I/O bank sharing same voltage level doesn't mean can随意连接, need ensure FPGA IO bank voltage set correctly and power sequence doesn't produce back-drive; each chip power pin就地放去耦.

### 5.3 Memory Timing and Signal Integrity

- First version goal not to run at chip nominal frequency. First choose low and stable clock, use tool for static timing analysis, after board use oscilloscope to verify SDRAM clock to command and address relative timing, read data sampling window and setup/hold margin. Without oscilloscope can also use self-test and downclock to troubleshoot, but high-speed boundary can't rely on guessing.
- Output clock to SDRAM trace delay, data round-trip delay from SDRAM back to FPGA, both may cause read errors at high speed. Clock initial phase adjustment, output delay cell or downclock belong to controller and top-level timing design content, determined by subsequent implementation and measurement.
- Data lines don't all need to be length-matched to memory clock, but deviation within same group should be constrained by budget; address control also constrained by clock relative relationship. Don't copy DDR length matching rules from internet to single-data-rate SDRAM. Use tool and measurement.
- Typical bad memory manifestations are occasional bit flips, random errors at different addresses, errors after heating, correct near refresh but data loss after long time. Test must cover boundaries and readback after repeated refresh, can't just print "memory OK" once.

### 5.4 Download, Boot and Levels

- JTAG only manages download debug, ECP5 needs external non-volatile flash to load config itself after power-down. First use JTAG to prove can config, then add flash; flash must be vendor-supported capacity and command set, 3.3V, SOIC-8 etc. easy-solder package, pin definitions and pull-ups connected as required. Don't let user buy wrong flash first.
- External USB-to-serial module must be 3.3V TTL levels and confirm pinout; traditional serial DB9 RS-232 +/- high swing may directly damage FPGA pins, can't directly connect.
- Don't use FPGA pins to directly receive buttons or external long wires without proper protection; current-limit resistors, debounce, ESD protection added as needed, debug ports注意防静电.

### 5.5 Common Hand-Solder Pits

- Iron temperature insufficient or停留过久: Cold joint,尖峰, pad lift or chip thermal damage. Use temp control, suitable tip, enough flux and preheat practice to solve, don't rely on猛压.
- Flux excessive or insufficient: Insufficient hard to wet easy to bridge, excessive residue affects visual inspection and smokes when heated. Wash board then magnify recheck, don't treat uncleaned and unclear bridge as pass.
- Hot air temperature/airflow too high: Blow components移位, blow away small RCs, even plastic deformation. Fix board, low airflow, practice first.
- Blindly trust multimeter continuity and power up: Continuity check and observation only reduce risk, can't guarantee chip not soldered backwards or power not shorted; first power-up still use current limit.
- Ignore ESD and tool grounding: FPGA and DRAM both ESD-sensitive devices, only operate under good grounded mat and wrist strap, put in ESD packaging when not in use.

## 6. Hardware and EDA Tool Suggestions

### 6.1 Software Direction, Not Installing This Time

| Purpose | Suggestion | Note |
|---|---|---|
| Schematic, footprint, PCB design | KiCad current stable version, open-source free; H0 doesn't need EDA, install and practice before H1 | Self-verify footprint dimensions and pin numbers; first do simple board to run through flow; after drawing do electrical rule and spacing check, ask someone or use checklist to review then prototype |
| Board-level circuit simulation | Can use ngspice, LTspice etc. for power filtering, power-on transient or decoupling auxiliary analysis; vendor IBIS models for later signal integrity | Beginner doesn't need to do complex simulation from start; simulation model and board fab stackup authoritative, if no model don't pretend simulated |
| Logic simulation | Use project's existing available RTL simulation method to verify controller and adaptation logic, can配 Verilator or Icarus etc. open-source tools, per existing project actual support | This file doesn't generate source code, doesn't install tools; first do memory controller behavioral model and self-test, then do timing-aware gate/board-level verification |
| General FPGA open-source flow | ECP5 has Project Trellis bitstream database, combined with Yosys synthesis and nextpnr place-and-route, tool and device support publicly available | Open-source tools have limited full SystemVerilog support, current project uses SystemVerilog, doesn't equal directly synthesizable; need actual试编 or use licensed vendor tool |
| Vendor FPGA tool | ECP5 corresponds to Lattice Diamond flow, official product page and reference designs all list Diamond; official说明有免费许可选项, also need commercial license, must check free version covered devices and features and selected 45F usage | Free license not all features or all devices unconditionally available; when to download, install which version, decided by subsequent responsible person, this scheme doesn't install. Gowin standard license and package support even more need先确认. |

Tool choice doesn't cost to buy advanced simulator to start H0. Only when selection gate requires synthesis then install target vendor tool. Don't first buy a pile of incompatible downloaders and dev boards.

### 6.2 Dev Board Migration Impact

Arty A7-100T's AMD Artix-7 is BGA package, its onboard DDR3L memory and Vivado flow can't directly搬 to hand-made QFP board. If走 ECP5 hand-solder line, at least need to do:

1. Independent FPGA project: Top-level, clock input, reset sync, pin location and level constraints, timing constraints, bitstream and download all redo. Pin numbers can't沿用 Arty.
2. Clock and primitive adaptation: Clock generation, PLL, reset, I/O buffers and bidirectional external memory data pin三态缓冲, may need vendor primitives or inference. Best put in separate board-level top and wrapper layer, CPU core remains vendor-agnostic.
3. Config reboot: Arty has onboard download circuit and management, custom board must self-handle JTAG header, config mode, power sequence, flash burning and auto-boot.
4. Memory path: Arty is off-the-shelf onboard DDR3L with vendor memory interface scheme, controller logic occupies quite a bit of FPGA resources; hand-solder board H2 is custom single-data-rate SDR controller. Protocol, physical layer and tools all different, this doesn't count as "porting" Arty's decision, but another route's independent module. Artix-7 synthesis report also can't serve as ECP5 new controller overhead measurement.
5. Resource data: Vivado report for Artix-7 is main line authenticity evidence, but can't replace ECP5 synthesis and place-and-route report; two vendors' chip internal structures different.
6. Source compatibility: Current RTL only simulation-verified, not yet synthesized. After switching vendor first step is实测 syntax and tool support, may need to rewrite some SystemVerilog for synthesis, but this round doesn't change RTL, doesn't预先断言难度. If open-source tools can't承载, then evaluate free or licensed vendor tool license.

Therefore, switching to ECP5 impact mainly at board-level, toolchain and memory controller; try to keep CPU core generic. Don't suggest changing CPU internal microarchitecture to accommodate hand-solder. If user unwilling to leave AMD or unwilling to bear another toolchain, hand-solder line just does practice boards or搁置, Arty main line照常, this is acceptable degradation, not failure.

## 7. Risk Ledger and Fallback Order

| Risk | Early identification | Prevention | Fallback after trigger |
|---|---|---|---|
| 44K LUT4 actually not enough or timing fails | Section 2.4 first gate, synthesize first then buy chip | First run target device full synthesis and place-and-route, leave real margin | Don't invest H1; continue Arty; evaluate other exposed-pin schemes or later accept BGA SMT service |
| Gowin QFP or tool license falls through | Before procurement check latest original manufacturer manual and authorized channels,实测 tool license | Don't choose it as first version preferred, don't first buy chips and draw footprints | Return to ECP5 route or temporarily don't switch vendor |
| Open-source or vendor tool can't directly synthesize SystemVerilog | Before synthesis first试编 existing source | Keep core portable, write incompatibilities in actual report | Use compliant vendor tool or small-scale syntax adaptation; don't change architecture when not tested |
| Hand-solder bridge or solder-damaged QFP/TSOP | H0 repeated practice, each board magnified inspection | First practice 0.5mm, prepare desoldering braid/hot air/spare parts, H1 first use cheap peripherals | Rework, replace chip, re-spin small board; soldering bad practice board doesn't count as project failure |
| Power-up misconnection, overvoltage or back-drive burns chip | Current-limited supply, clear labeling, measure rails before power-up, prevent back-drive | Multi-rail independent current limit, don't hot-plug, use ESD protection | Immediately power off and check cause, don't反复试; repair board or re-spin, record lesson |
| SDR controller or board-level timing can't tune | Simulate first then board, H2b dedicated test | Low frequency start, test points complete, reserve series resistors and clock adjustment space | Downclock, adjust phase and drive, fix timing; still no good then re-spin or stop at H1 |
| 64MiB can't run target Linux | Early evaluate with real candidate kernel and minimal userland, look at actual logs | Only promise custom tiny system; control kernel config and userland size | First optimize and trim; if not达标 change to dual-chip 128MiB or leave Linux on Arty |
| Time or budget stretched by hand-solder line | Phased investment, don't buy all expensive devices at once | H0/H1 can bear failure, main line and hand-solder line parallel; second-confirm footprint before ordering | Hand-solder line degraded to custom FPGA learning board, main line priority, don't continue加码 due to sunk cost |

## 8. Few Choices Needing User Decision

Only four items below. First two decide whether to continue designing downward, third decides memory and software target, fourth decides first batch board investment and workstation cost.

1. Agree hand-solder board tentatively evaluated and prepared per Lattice ECP5 LFE5U-45F TQFP144, i.e. accept switching to vendor other than AMD for hand-solder, but don't buy FPGA chip first, wait for existing RTL target synthesis result then decide board investment. If insist on AMD or want to bet on Gowin now, please state directly, route and risk must change.
2. Accept first version "custom motherboard circuit and controller + buy procurable SDR SDRAM chips from original manufacturer or authorized channels"; recommend first single 16-bit 512Mbit i.e. 64MiB, leave 128MiB dual-chip for phase two more practical Linux. This is confirming custom boundary, not requiring ordering chips today.
3. Accept first version Linux target as "custom tiny kernel + tiny userland, no graphics, no desktop, only serial, first allow computer to load image to boot"; or require day one offline auto-boot, even run more complete distro. Latter need higher memory and extra boot storage, route and cycle different.
4. Tomorrow tool budget choose A entry sufficient, B solid recommended or C ample config, and whether later board size can first be about 100mm x 80mm small board. Recommend B tier iron/supply/smoke/magnifier inspection, hot air as rework config; H0 practice boards and tools can order now, all chips, crystals, flash and downloaders etc. model gates pass then talk.

Recommended default combo is: 1 accept tentative ECP5 and wait for synthesis gate; 2 accept commodity chips and single-chip 64MiB first version; 3 accept custom tiny system, serial, boot media as clear increment; 4 B tier tools and first buy practice boards. User can also proceed H0 and resource evaluation without changing defaults.

## 9. Sources and Verification Boundaries

Verification dates all 2026-12-18. Official vendor pages and device datasheets authoritative, distributor pages only as auxiliary evidence that industrial-grade packages still on sale; don't cite price, inventory and lead time.

1. Lattice official ECP5/ECP5-5G product page: Family LUT, memory, multipliers, PLLs and package table, and datasheet, hardware checklist, pinout files, config and memory user guide index. https://www.latticesemi.com/en/Products/FPGAandCPLD/ECP5
2. DigiKey Lattice LFE5U-45F TQFP144 public product listing, used to verify four-side exposed 144-pin model indeed listed in stock and on sale, shows 98 I/O, about 44K logic elements, about 1.99Mb total memory. Only as availability evidence, don't copy online inventory or price. https://www.digikey.sg/zh/products/detail/lattice-semiconductor-corporation/LFE5U-45F-6TG144C/18138924
3. Lattice official Diamond product and license info page: Vendor flow used by ECP5, has free and commercial license options, specific device and feature coverage needs item-by-item check. https://www.latticesemi.com/Products/DesignSoftwareAndIP/FPGAandLDS/LatticeDiamond
4. YosysHQ Project Trellis open-source bitstream database and tool repo, can see LFE5U-45F data and database contains TQFP144 package commits. https://github.com/YosysHQ/prjtrellis and https://github.com/YosysHQ/prjtrellis-db
5. Gowin official Arora II FPGA product page: GW2A and GW2AR-18 resources and package list. https://www.gowinsemi.com/en/product/arora-ii-fpga/
6. Gowin official doc index: Shows GW2AR datasheet DS226 latest version 2.7E, date 31/07/2026, and pinout manual version; this time didn't successfully read latest full text. https://www.gowinsemi.com/en/document/main/product/38/?support_search=&type=version&order=DESC&page=1
7. Old Gowin GW2AR datasheet DS226 2.3E external hosted copy, this time read revision summary via public search index: 2023-02-27 2.2E version removed GW2AR-18 LQ144 and LQ176 packages. Direct download unsuccessful, must use original manufacturer latest version before procurement. https://alcom.be/uploads/DS226-2.3E_GW2AR-series-of-FPGA-Products-Data-Sheet.pdf
8. Gowin GW2AR-18 pinout manual Japanese version public file, this time saw via search summary revision record shows 2023-03-10 1.7J version deleted LQ176 and LQ144; didn't read full text page by page, only as package change risk evidence. https://www.gowinsemi.com/upload/database_doc/1850/document_ja/64a298b36b9ee.pdf?_file=database_doc%2F1850%2Fdocument_ja%2F64a298b36b9ee.pdf
9. Sipeed-maintained Gowin Tang series IDE install instructions: Standard version needs license, education version license-free but only supports limited models, page notes update date.属厂商合作板卡生态文档, not Gowin license legal guarantee, only used to提示风险. https://wiki.sipeed.com/hardware/en/tang/common-doc/get_started/install-the-ide.html
10. Alliance Memory official AS4C32M16SB product page: 512Mbit, 32M x 16, TSOP II 54-pin, lists -6TIN etc. models. https://www.alliancememory.com/as4c32m16sb/
11. Alliance Memory official AS4C32M16SC product page: 512Mbit, 32M x 16, 54-pin TSOP II, lists -7TIN etc. https://www.alliancememory.com/as4c32m16sc/
12. Alliance Memory official synchronous DRAM product overview: Lists 3.3V powered AS4C32M16SB/SC etc. series, 54-pin TSOP II package, and explains has models replacing old Micron SDR SDRAM. Specific voltage tolerance, CAS latency and timing per original manufacturer corresponding part number latest datasheet, download full version to check before procurement. https://www.alliancememory.com/product/synchronous-drams/
13. Micron old model MT48LC32M16A2P original page marked Obsolete, shows same-type old SDR SDRAM has obsolete risk, can't随意囤旧型号. https://sg.micron.com/products/obsolete/obsolete-sdram/part-catalog/part-detail/mt48lc32m16a2p-75-c
14. ECP5 official datasheet public excerpt: Core 1.1V, auxiliary 2.5V, config and JTAG bank I/O power and power-on reset instructions; must download official latest FPGA-DS-02012 and FPGA-TN-02038 original to check item-by-item before procurement and board drawing. This file doesn't replace original manufacturer datasheet.
15. Alpine Linux community-maintained official wiki hardware requirements page, x86 table lists boot 96MB, install 128MB, same page notes numbers still being organized, and x86 port requires CMOV and SSE2. Used to explain 64MiB below mainstream distro general magnitude, not negation of custom Tiny kernel, also doesn't represent Xilian core satisfies its instruction requirements. https://wiki.alpinelinux.org/wiki/Requirements
16. Linux kernel mailing list 2013 historical discussion: Developers in that thread discussed tiny x86 32-bit kernel 5MiB, 8MiB to 16MiB memory magnitude. Only as background that kernel itself can be very small, not modern kernel test data, let alone represents this CPU verified. https://lkml.org/lkml/2013/3/6/523
17. Assembly and ESD general reference: IPC J-STD-001 requirements for electrical/electronic soldered assemblies, ANSI/ESD S20.20 ESD control program. This file doesn't give standard full text, operational threshold is engineering suggestion, not certification training.
18. Digilent Arty A7 reference manual: Onboard 256MB DDR3L and 16MB serial flash and pin connections; AMD 7 series memory interface scheme docs show it is Vivado-generated interface core, needs to occupy programmable logic resources, can't assume Artix-7 has logic-overhead-free hard controller directly搬 to ECP5. https://digilent.com/reference/programmable-logic/arty-a7/reference-manual and https://docs.amd.com/api/khub/documents/7b4Th7H78dnaWvBcej5x4g/content

## 10. Glossary

- FPGA: Programmable logic chip, hand-solder first version's "processor chip" is circuit configured inside it, not custom tape-out.
- LUT4: Four-input look-up table, rough measure of FPGA logic capacity; 4K means about four thousand.
- BRAM/block RAM: Small blocks inside FPGA专门做存储; this file lists by kilobit Kb or megabit Mb, 8 bits per byte.
- PLL: Phase-locked loop, used to stabilize clock and generate different frequencies.
- I/O/pin: Chip's pins connecting to PCB; user I/O means pins usable for signals, not including or different from power pins, per table baseline.
- QFP/LQFP/TQFP: Flat package with exposed pins on all four sides, this scheme only selects 0.5mm pitch actually solderable models.
- TSOP: Memory package with exposed fine pins on two sides, this scheme candidate is 54-pin, 0.8mm pitch.
- JTAG: Interface for download and boundary-scan debug; chip still needs non-volatile flash to restore config after power-down.
- SDR SDRAM: Single Data Rate Synchronous Dynamic RAM, transfers data once per clock edge; needs initialization and periodic refresh, more complex than static memory but larger capacity.
- Current-limited supply: Bench supply that can simultaneously set output voltage and max output current; limits current when power-up anomaly, reduces board-burn risk.

---

## Hand-Solder Custom Motherboard Route: From Practice Board to Minimal Custom x86 Computer (English)

Version: v0.2, 2026-12-18. Status: scheme research and procurement gates; no software installed, no parts purchased, no RTL synthesized, no board drawn, no prototype fabricated, no measurements taken. All performance, capacity conclusions, and yield estimates below must be verified on later prototypes and are not promises.

Companion list: `docs/hand_solder_shopping_list.md` is the tool, consumable, and practice-board list that can be ordered first tomorrow. This file explains why those choices were made, and how the board is built, accepted, and where it can fail.

## 0. Conclusion first

The user tonight changed the direction from "buy a ready motherboard and memory" to "hand-build my own motherboard," and finally specified "solder it myself." Therefore this scheme only studies exposed-pin schemes that one can solder by hand, does not change the CPU RTL, and does not change the already-decided approach on the Arty A7-100T main verification line. The hand-solder line is a hardware practice and second landing route parallel to Arty, not a replacement for Arty tonight.

The recommended route has three steps:

| Stage | What to do | Main purpose | Gate to pass before next step | What to do on failure |
|---|---|---|---|---|
| H0 Practice | First solder low-price, low-voltage, visible small boards: basic SMD and small-outline chip kit, then a 0.5mm-pitch quad-flat-pack (QFP) soldering practice board | Learn drag soldering with a knife or chisel tip, fix bridges with flux and desoldering braid, inspect with a magnifier, and first-power with a current-limited supply | At least two boards pass visual inspection, continuity checks, current-limited power-up, and visible function; do not use the FPGA as a guinea pig | Desoldering-braid rework and re-practice; if a board is ruined, toss the practice board and keep practicing until stable |
| H1 Minimal light-up board | A self-made small board with only one hand-soldered FPGA, plus clock, download header, serial header, LEDs, test points, and basic decoupling; no external main memory yet | Prove that your own small board can power up safely, download a program, generate a clock, and keep reporting "alive" | Under a current-limited supply all rails are correct; the downloader recognizes the chip and configures it; a test program that does not involve the CPU still makes the LED blink and the serial port emit a heartbeat continuously; after attaching the CPU the minimal self-test also passes | Fix bridges and power first; if the board burns or cannot be fixed, repair or respin, and do not add memory on a sick board |
| H2 Memory motherboard | On top of H1 add one hand-solderable synchronous dynamic RAM (SDRAM) with exposed pins, a self-developed memory controller, and automatic refresh; then gradually attach the Xingli core and minimal Linux | First prove every memory address can be read and written reliably, then prove the CPU can run programs on it, and finally try to enter minimal Linux over a serial terminal | Memory-specific tests pass; CPU self-test passes; the adapted kernel and minimal userland truly boot; record actual capacity, clock, power, and temperature | If memory is unstable, first lower the frequency and fix timing; if still failing, fall back to keeping H1 as a self-made FPGA board; Linux continues on the Arty main line and does not block the whole effort |

One-sentence version: the first version is not "a hand-soldered high-performance computer," but first a hand-soldered small FPGA board that can power itself up and run itself, then a self-developed memory subsystem attached to a purchasable 64MiB chip. The FPGA core is first soldered onto the self-made board as a soft core, not first taped out as a CPU-dedicated chip; the memory is a chip you choose, buy, draw the memory circuit for, and write a controller for, not DRAM wafers fabricated at home.

## 1. Route boundaries and the relationship between the two lines

### 1.1 What "self-made" can cover

- Can be made yourself: motherboard PCB design, selecting purchasable FPGA and memory chips, hand-soldering exposed pins, writing board-level top level and memory controller, doing power and test points, and later the case and keyboard etc.
- Chips still come from the factory: fabricating DRAM memory cells and advanced packaging at home is unrealistic; hand-soldering just means mounting bought chips onto a board you designed yourself. Likewise, the first-version processor is programmable logic inside an FPGA, not a self-made silicon die.
- The self-made memory subsystem includes: memory chip selection, memory routing on the motherboard, decoupling, 3.3V supply and test points, and the initialization, read/write, refresh, and timing control inside the FPGA. The first version of this scheme solders the chip directly onto the main board, and does not first make a separate memory module; a separate slot/memory module is a later matter, and the connector and insertion reliability actually add first-version variables.
- Do not touch ball-grid-array (BGA, solder joints hidden under the chip) direct soldering: BGA requires a stencil, solder paste, a reflow oven or more professional hot-air/infrared rework skills, and is not suitable as the first route for self-hand work. All chips in H0 through H2 of this scheme use exposed-pin packages.

### 1.2 What the Arty A7-100T main line continues to do

The Arty A7-100T remains the main verification platform for CPU function, firmware, and minimal Linux. The reasons remain unchanged:

- Its chip is an AMD Artix-7 series ball-grid-package part; the existing board already solves high-speed memory and power routing, has on-board memory and a vendor Vivado-provided mature memory-interface scheme, so effort can first go to the Xingli core, firmware, and the boot process.
- It is responsible for getting fetch, addressing, and the early 486/Pentium-era protected mode working stage by stage, and gives real post-synthesis look-up-table (LUT), memory, flip-flop, clock-margin, and power data. These results do not exist yet, and planning estimates must not be treated as measurements.
- The hand-solder line does not require the CPU to be ready tomorrow. Even if the Xingli core has not yet booted Linux, H0 and H1 can use independent test programs to verify the hand-made board and soldering. Merge the two only after both CPU and memory are mature.

This file does not overturn the Arty main line's memory decision: Arty continues to use on-board memory and its vendor controller; the self-developed single-data-rate SDRAM (SDR SDRAM) controller below is an independent work package for another hand-solder hardware route, serving only the self-made motherboard, and is not forced back into the Arty main line.

### 1.3 Additional work the hand-solder line requires

1. Board-level hardware: schematic, footprint, layout and routing, procurement, hand-soldering, power-up, hardware debug.
2. FPGA adaptation: after choosing a new vendor, redo the project, clock, pin constraints, download and configuration flow.
3. New memory controller: read/write commands, initialization, refresh, byte stitching. This is a module independent of the CPU and must be verified separately; it does not modify the CPU instruction-execution implementation.
4. Software and firmware: if the first version only has serial, the interactive terminal needs the receive direction to work too; independent boot requires putting the kernel and minimal userland into non-volatile storage the board can read, or loading from a host. A soldered board does not equal Linux automatically booting.

## 2. Which FPGAs can really be hand-soldered, and are the resources enough

### 2.1 Requirement basis

Planning estimate, not measurement: the current architecture and microarchitecture documents leave a margin of roughly 20K to 30K four-input look-up tables (LUT4), about 4K to 7K flip-flops, 0.25 to 0.55Mb on-chip block memory, and a hardware multiplier is not required for the Xingli core plus a basic on-chip system. This upper bound includes the blueprint's fetch cache and other designs; the currently implemented serial state machine may be smaller, but it has not been synthesized, and both sides must be closed by measurement.

Hard constraints decide feasibility before resources:

1. The package must have quad or dual exposed pins, with a pitch realistic for iron drag-soldering and hot-air rework: 0.5mm quad-flat is already the practice limit; ultra-thin quad-flat with an exposed thermal pad is not simple drag-soldering.
2. You must find a specific vendor part number that is on sale or at least obtainable through authorized channels, with a complete datasheet and pinout. Only a marketing table without a current production package cannot be the basis for buying chips tomorrow.
3. The same chip must satisfy logic, on-chip memory, clock resources, and pin count simultaneously; having only lots of logic but all BGA is useless, and having only easy-to-solder pins but poor memory is also not solid.

### 2.2 Candidate comparison

The following is public information checked on 2026-12-18, primarily official vendor pages, not citing inventory or quotes.

| Candidate | Hand-solderable package and data | Logic and memory resources | Judgment for the Xingli-core whole-machine route |
|---|---|---|---|
| Lattice ECP5 family LFE5U-45F | TQFP144, 20mm x 20mm, 0.5mm pin pitch, quad exposed pins, 98 user I/O. The official product page and a major distributor's public product page both list the 45F 144-pin part, the latter marked in stock. | 44K LUT4, 108 18Kb system memory blocks totaling 1944Kb, 351Kb distributed memory, 72 18x18 multipliers, 4 PLLs. The official page did not list a total flip-flop count in this check; the full datasheet and a measured synthesis report must fill it in before design. | Provisionally the first-choice hand-solder candidate. The logic upper bound is about 1.47x the 30K estimate, block memory is about 3.5x the 0.55Mb estimate upper bound, nominal margin is enough and pins are more than similar parts. Only a conditional pass, not yet synthesized, no measurement, not ordered. |
| Gowin GW2AR-18 QFP claimed packages | The official English product page currently lists LQ144 and EQ144, both 20mm x 20mm, 0.5mm pitch, 120 user I/O; also LQ176/EQ176 at 0.4mm pitch with 140 I/O; QN88 at 0.4mm pitch with only 66 I/O and an exposed pad. The documentation is self-contradictory, see below. | 20,736 LUT4, 15,552 flip-flops, 828Kb block memory, 46 memory blocks, 48 18x18 multipliers, 4 PLLs. Block memory converts to about 103.5KiB. The official page also advertises that the series integrates 64Mbit or 128Mbit memory, but the package correspondence must be taken from the latest datasheet. | Not recommended as the first-version main force. 20.7K LUT4 sits at the lower edge of the 20K-30K estimate, 828Kb block memory is below the 0.6Mb-1Mb board-selection target line, and there is no margin for a minimal system with cache. Only if synthesis on that chip proves it fits and the vendor confirms in writing a buyable pure exposed-pin package does it become a degraded backup. |
| Gowin GW2A-55 | 54,720 LUT4 and other resources look sufficient, but the official package table is all BGA or exposed-pad arrays, with no quad exposed-pin package suitable for this route. | Resources are not the problem; the package is a hard block. | Directly excluded from this hand-solder route. If you are later willing to use a stencil and reflow or buy assembly services, discuss again; it does not belong to the self-solder first version. |
| Lattice ECP5 LFE5U-25F, LFE5U-85F | 25F may have a similar package but fewer resources; no in-stock 85F 144-pin exposed-package part was found this time, and one must not assume it exists. | 25F has 24K LUT4 and 56 memory blocks about 1008Kb; 85F has 84K LUT4 but needs a BGA high-capacity package. | 25F is too tight for the estimate upper bound, not preferred. 85F has no confirmed hand-solder part number and cannot be a backup shortcut. |
| Intel/Altera Cyclone IV E and other old-series quad-flat parts | Some entry parts have quad-flat packages, but public resources are about 20K+ logic elements, on-chip memory is below the 0.6Mb threshold, and many packages also have an exposed pad; old-series tools and long-term supply must be verified separately. | Logic and memory sit at the lower edge or below the estimate. | Only a backup investigation, not the first-choice, to avoid switching to a platform with tighter resources and older tools just for hand-soldering. |

### 2.3 The Gowin package contradiction must be stated clearly

This search found three mutually inconsistent official or vendor-ecosystem pieces of information:

- The Gowin English product page on 2026-12-18 still lists GW2AR-18 LQ144, EQ144, LQ176, EQ176 packages, parameterized as 20,736 LUT4.
- The public-search-index-displayed DS226 datasheet 2.3E revision history states that the 2.2E version dated 2023-02-27 removed GW2AR-18 LQ144 and LQ176. The official Japanese-version datasheet search summary also shows the 1.7J version dated 2023-03-10 deleted LQ176 and LQ144. The Gowin documentation index shows the latest datasheet is DS226 2.7E, dated 2026-07-31, but the full text was not successfully read this time to confirm whether these packages were later re-added.
- The vendor-partner Sipeed board documentation says the Gowin standard edition requires an applied license, and the education edition is license-free but supports very few chip models; its page updated 2026-11-19 lists education-edition support for GW2AR-LV18QN88C8/I7 etc., not any EQ144/LQ144. This affects tool authorization for drawing your own QFP board and must be verified with the vendor, not assumed free.

The conclusion is not to assert that Gowin QFP is definitely end-of-life, but: as of the check date, a resource-sufficient and stably buyable GW2AR-18 pure exposed-pin package cannot be confirmed. So it is only listed as a conditional backup, not the main bet for the first board. If the user insists on Gowin, solve the package and tool-authorization problems before drawing the board.

### 2.4 Why ECP5-45F is only a "provisional first choice"

It must pass four gates before being called selected:

1. The target tool can read in the current SystemVerilog source and pass synthesis. There is currently no vendor synthesis report. Run the full existing core plus basic on-chip system on the target device, record real resource usage and timing; if the target frequency fails, allow optimization first and then judge, but acceptance is the actual report, not an estimate.
2. Real purchasable part number confirmed. The current status, lead time, and full datasheet of the TQFP144 industrial/commercial part must be confirmed from official and authorized channels, not just seen on an old page.
3. Pin budget passes. A single 16-bit SDRAM needs about 39 signal lines, plus serial, reset, LED, clock, and configuration etc., which looks within 98 user I/O, but power pins, dedicated configuration pins, usable clock pins, and the voltage group of each pin must be checked pin-by-pin against the official pinout. This scheme does not decide specific pins from numbers alone.
4. Power and temperature gate. The final design's power is estimated in the tool and then measured on the prototype; the currents of 1.1V core, 2.5V aux, and 3.3V interface decide power and cooling, and there are no measured values now.

In terms of resources, 44K LUT4 is about 14K more than the 30K planning upper bound, i.e., about 32% of the chip's total logic, or about 47% of the estimate upper bound. This is not a loose margin, because the memory controller, debug logic, and possible cache must be added later. If the final design adds many peripherals or timing causes resource bloat, this QFP may not be enough; at that point honestly move to a BGA package or another scheme, rather than forcing it in or secretly deleting features.

## 3. How to choose external main memory: light up first, then attach a purchasable SDRAM

### 3.1 First distinguish capacity units

1 byte equals 8 bits. 512Mbit equals 64MiB, i.e., about 67.1 million bytes; the vendor's labeled 512Mb is 32M words times 16 bits. The following uniformly writes storage capacity as MiB or KiB.

### 3.2 On-chip small memory is only enough to light up

- ECP5-45F block memory totals 1944Kb, converting to about 243KiB, plus distributed small memory about 44KiB, but distributed resources are not suitable for being counted as a contiguous main-memory block. These blocks are even slightly less than 256KiB, far from enough for a modern Linux kernel and userland.
- So H1 uses on-chip memory only for a small test program, clock divider, LED, and serial heartbeat, to verify the board is alive. It does not promise to run a full system on-chip, much less Linux on-chip.
- Gowin GW2AR-18's 828Kb block memory is about 103.5KiB, even less. The officially advertised internal integrated memory, even if some package can really be bought, is at most 64Mbit i.e. 8MiB or 128Mbit i.e. 16MiB; 8MiB is too tight for a general-purpose Linux, and it is a hard resource inside the same package, subject to the vendor controller and specific-model supply, so the first version does not count on it.

### 3.3 The preferred exposed-pin synchronous dynamic memory

A verifiable public candidate is Alliance Memory's AS4C32M16SB series: 512Mbit single-data-rate SDRAM, organized as 8M x 16-bit x 4 banks, total capacity 32M x 16-bit i.e. 64MiB; 54-pin TSOP II plastic package, exposed pins, 0.8mm pin pitch, about 400mil wide. Single chip 3.3V supply, allowed voltage range about 3.0V to 3.6V, LVTTL-compatible I/O, supports CAS latency 2 or 3, auto-refresh, and self-refresh. The official page lists ordinary commercial and industrial grades, with speed grades of 143MHz and 166MHz data. There is also an official AS4C32M16SC page listing a 512Mbit, 32M x 16, TSOP II part; the exact part numbers and supply status of the two series must be rechecked with the manufacturer or authorized channel before procurement.

Important distinction: the chip's nominal 143MHz or 166MHz is the device limit, not the speed we can reach in the first version. The first version must start from a lower frequency, single read/write, and the final frequency is decided by controller timing, board-level signal integrity, and measured waveforms together. This file does not give a performance number, and does not use the speed limit as a promise.

Why choose it for now:

- Exposed-pin 0.8mm pitch is easier to handle with iron and hot air than 0.5mm quad-flat, and much more realistic than BGA memory.
- 3.3V single supply and LVTTL levels are compatible with mainstream FPGA 3.3V I/O groups, requiring no power conversion or dedicated impedance-matching network.
- A single chip provides 64MiB, unlike early small-capacity schemes of only 8MiB or 16MiB, leaving a reasonable target space for a trimmed minimal Linux while using only one chip, with less routing risk.
- Lifecycle rather than performance is the biggest hidden danger. Similar past common parts can be found marked end-of-life on the manufacturer page, so choose a series currently on the official in-production list, and recheck at formal ordering. This file does not write inventory, price, lead time, or specific buyable quantity; today it also cannot be the sole basis for ordering memory from this file.

Package points: TSOP pins are on two sides, relatively easy to solder, but the pins are thin and delicate, and heat and prying easily lift pads. Practice should first master fine-pitch QFP drag soldering and post-solder braid cleanup, then solder memory;拆焊 memory is not recommended before practice.

### 3.4 Trade-offs of several memory routes

| Route | Capacity | Hand-solder difficulty | Controller and routing | Conclusion |
|---|---|---|---|---|
| Use only FPGA on-chip block memory | Within about 243KiB | Lowest, no external memory | Existing on-chip resources can do a small test | For H1 light-up; cannot run practical Linux |
| Single 16-bit 512Mbit SDR SDRAM, TSOP54, 3.3V | 64MiB | Medium, simpler than QFP144 | Self-developed or ported-and-reverified SDR controller; only 16 data lines, so each CPU 32-bit access splits into two 16-bit beats; clock and data timing must be analyzed | Recommended H2 target route; capacity and pins are balanced |
| Two 16-bit 512Mbit SDR SDRAM in parallel to 32-bit | 128MiB | Harder, two fine-pitch chips and losing one hurts a lot | One access is 32-bit and more efficient, but 16 more data lines, more control masks and power decoupling, and new timing analysis needed | An upgrade for later when more space is wanted for a more complete Linux, not the first version |
| Asynchronous SRAM | Common single chips are only a few MiB-class, much smaller than SDRAM | Exposed pins also possible, but small capacity and old stock hard to find | Interface is simple, no refresh needed, but cannot be the final main memory | Only an optional teaching bridge, not recommended to buy separately, because it cannot reach the Linux target |
| Gowin in-package integrated memory | At most 8MiB or 16MiB depending on part | No separate memory soldering | Subject to specific part, vendor memory controller, and usage documentation constraints | Capacity too tight and availability unclear, not the first-version main memory |
| DDR3L or higher-bandwidth BGA memory | Large capacity | BGA balls, not suitable for self-soldering | High-speed routing, impedance, termination, timing, and power-integrity thresholds far above this route | Excluded from the hand-solder first version, left for later assembly prototyping or the Arty main line |

### 3.5 Is the address space enough, and what is the relation to the current 32MB setting

- The 32-bit x86 linear physical address space upper limit is 4GiB. 64MiB is only a small part of it, so address width is not the problem; the real problems are whether the controller decodes correctly, whether firmware tells the kernel the usable memory range, and whether the Linux kernel configuration can work on such small physical memory.
- Under the project's currently public 32MiB main-memory setting, 64MiB hardware has enough space: initially firmware can use and report only the low 32MiB, or limit the usable range to 32MiB for comparison, and the hardware can still continue to use more. Later expanding to 64MiB requires simultaneously checking memory-controller address rows, address decoding, boot parameters, and kernel configuration; this is later firmware and interface work. This conclusion is only for the new whole machine, does not require the existing CPU kernel code to be bound to 32MiB, and does not take existing z86 implementation details as a hardware premise.
- 64MiB is a starting point that lowers first-version difficulty, not a permanent upper limit. If the first-version memory subsystem is stable, phase two can use two of the same chips to expand to 128MiB and a 32-bit data width, but must re-evaluate controller, pins, power, and signal integrity.

### 3.6 Can 64MiB run Linux, stated honestly

- For mainstream complete distributions, the conclusion is conservative: the community-maintained official Alpine Linux wiki requirements page lists x86 boot memory as 96MB and install as 128MB; the page itself notes these numbers are still being organized, so it is only borrowed to see the magnitude of general distributions, not treated as a hard standard. That x86 port also requires the processor to have at least CMOV and SSE2 and other newer instructions, so even if the Xingli core has enough memory it may not satisfy them, so this is not saying it can be installed as-is. Common 32-bit desktop or headless distributions recommend even higher values, so 64MiB is not suitable for directly applying a ready general distribution and expecting comfortable operation, much less a graphical desktop.
- For a specifically trimmed minimal system, 64MiB is a hopeful target: a small kernel keeping only necessary drivers, plus BusyBox or similar minimal userland, an embedded read-only initial ramdisk, no desktop, no network desktop services, only a serial console. The kernel itself can be very small, but modern kernel features, debug information, and file cache eat memory; feasibility must wait for a real adapted kernel running on the Xingli core to be measured, and currently cannot be claimed externally as sufficient.
- H2's Linux acceptance is not "saw the kernel decompress" that counts as success; it must enter a userland shell and run a few basic commands, record the physical memory the kernel log actually recognizes, process memory, and whether it frequently runs out of memory. If the target changes to "usable daily in a general distribution," 64MiB is not enough, and one should directly plan a 128MiB or higher-capacity route rather than forcing it.

### 3.7 Where exactly is the difficulty of a self-developed SDR controller

Synchronous dynamic memory is not something you can use by just wiring a few lines. The controller at least must do:

1. Wait for power to stabilize after power-on, precharge all banks, do several auto-refreshes as required, configure the mode register, e.g., CAS latency and burst length.
2. Transform CPU read/write requests into activate-row, give-column-address, read-or-write, precharge commands; handle row conflicts, and cannot write to multiple banks simultaneously.
3. Periodically auto-refresh and track the refresh interval; after initialization, refresh cannot rely only on software remembering to do it.
4. Fixed read/write latency, read data returns several beats late; writes must generate correct byte masks; a 16-bit chip must be split into low or high halfword according to CPU byte addressing, and a 32-bit write must split into two consecutive beats. The bus interface to the CPU should remain simple, and only acknowledge after data is handled.
5. Pin timing must satisfy tRCD, tRP, tRAS, tRFC, CAS latency, and setup/hold times; data sampling must consider output delay, clock routing, board-level skew, and input delay. These symbols and specific values are taken from the Alliance datasheet and ECP5 timing data, and are not decided here.
6. Before board, simulate the complete controller including initialization and refresh; after board, first run independent memory tests. On error, first lower frequency, check soldering and power, then use an oscilloscope to check clock/control/data relative relationships. Before blaming errors on the CPU, first prove the memory subsystem itself is correct.

This is the main new R&D workload added by the hand-solder route, and may take more time than soldering the board. The existing Arty main line does not stop for it; the hand-solder board, even if the CPU is not yet complete, can verify memory with an independent test image.

## 4. Phased route, tools, and acceptance

### 4.1 H0: soldering practice and power-up habits

The goal is to make mistakes at low risk. Recommend two independent small kits, powered by 5V or 3.3V DC input, a bench current-limited supply, not drawing power directly from mains, and not choosing a kit with a switching supply or hot plate.

| Practice | Content | Pass threshold | Failure fallback |
|---|---|---|---|
| H0A Basic soldering | A practice board with ordinary SMD resistors/capacitors, LEDs, and a small-outline through-hole chip, with schematic, silkscreen, and header test points; practice placement, polarity, flux amount, and braid cleanup | Solder joints have shine and appropriate solder volume, no bridges; continuity measured against schematic is correct; solder side has no obvious unmelted solder balls or burns; under current-limited supply the LED is normal and current matches the kit instructions | Cold joints or bridges are reworked with flux and braid; if a pad is damaged, change board or practice part, and do not bring a doubtful technique to the main chip |
| H0B Fine-pitch quad | A real QFP/LQFP, quad exposed pins, 0.5mm pitch, commonly LQFP48 scale, with LED, test points or a runnable test; first practice alignment on the four corners and adjacent pins, then drag solder and braid cleanup | Under 10x magnification or phone macro, adjacent pins have no bridges; continuity and function measured against the kit schematic are correct; two boards in a row repeatably achieve this; the first board is allowed to fail | Braid to clear bridges, hot air to assist desoldering, wash and re-inspect; if even the practice chip repeatedly fails, increase practice boards first, and do not rush to wield a knife on an expensive chip |

Tool baseline: grounded temperature-controlled iron, suitable knife or chisel tip, lead-free solder and no-clean flux gel, desoldering braid, ESD tweezers, magnifier, multimeter, adjustable current-limited supply, ventilation and activated-carbon smoke extraction, ESD wrist strap and mat. A hot-air station is not absolutely necessary for H0, but rework is convenient; if budget allows, choose a proper digital temperature-controlled product. Leaded solder has a lower melting point and wets better, but brings lead into the home, so the default for home use is lead-free, and the fumes of both solders must be extracted. Details are in the companion shopping list.

### 4.2 H1: the first minimal light-up board

H1 is the first time you really draw and solder an FPGA yourself, but without external memory, and without requiring the CPU to boot Linux at this moment. It uses one already-soldered Lattice ECP5 LFE5U-45F TQFP144 as the provisional target, with the final decision subject to the pre-order gate results. If the ECP5 resource gate fails or the tool cannot synthesize, do not invest in H1 yet, and continue H0 and the Arty main line.

Suggested board-level minimal configuration:

| Module | First-version approach | Why |
|---|---|---|
| FPGA | One ECP5 LFE5U-45F TQFP144, 0.5mm quad exposed pins, direct-soldered | Provisionally the most resource-stable exposed-pin candidate; the first board buys a quantity that can bear failure risk, and does not pile on expensive parts |
| FPGA power | Do not first do complex on-board power; use multi-channel independent adjustable current-limited bench supplies for core about 1.1V, aux about 2.5V, interface 3.3V; put decoupling capacitors and a test point per rail on the board. Exact tolerances, power-up sequence, and reset thresholds are taken from the ECP5 datasheet and hardware checklist. | ECP5 is a multi-rail SRAM-type device; first power-up with ready current-limited sources makes per-rail current limiting and troubleshooting easy, and avoids learning to draw a switching supply while testing on the only FPGA. H1 does not require independent power-on away from the bench. |
| Decoupling | Put the datasheet-recommended ceramic decoupling near each power pin, and appropriate bulk capacitance per rail; specific quantity and value are checked against official recommendations and power integrity | Only relying on experience to place too few capacitors causes configuration or run instability, but one also should not blindly copy another board's BOM |
| Clock and reset | Reserve a place for an active 3.3V oscillator or a 2.54mm clock-input header, with a reset button or external reset input; H1 can also use a known-good external clock module | First confirm a clean clock can be generated, then consider on-board crystal and later PLL; clock frequency selection is decided after synthesis and timing evaluation, not ordered at H0 |
| Download and debug | 2.54mm JTAG header brought out to a download probe that reliably supports ECP5; do not install a random download chip; serial is 3.3V TTL levels via header to an external USB-serial module, common ground, not RS-232 voltage | Reduces fine-pitch USB socket and protocol-chip risk; first borrow or buy a probe for the corresponding ECP5, specific model decided after FPGA selection is formally locked |
| Human observation | At least one power indicator and two user LEDs, test points for key networks like reset/clock/config-done/serial TX, four-corner mounting holes; suggest first keeping board outline within about 100mm x 80mm, prioritizing easy soldering and testing, final size to be decided by user | Test points decide whether you can safely measure, and raise first-time success rate more than piling on interfaces |
| Non-volatile configuration | H1 first only downloads to FPGA internal volatile configuration via JTAG; reserve on board a place for a 3.3V, SOIC-8 wide-body etc. easy-solder SPI NOR flash and configuration resistors, can leave unpopulated; later burn via a verified configuration flow | First separate the variable of whether the board is alive; ECP5 is SRAM-type and needs reconfiguration after power loss, so true independent cold boot needs non-volatile storage |
| Not populated in first version | SDRAM, USB host, video, Ethernet PHY, sound, complex power, and case | Add only one class of main risk at a time |

H1 power-up and acceptance order:

1. After soldering, first wash the board, use a magnifier to check each side for bridges and offsets, reflow suspicious points, and before powering measure each voltage rail to ground resistance and check adjacent pins for shorts.
2. Before connecting the current-limited supply, confirm each probe's voltage setting, set current limit to a conservative small value first, and take the datasheet and power-tool estimate as the basis. When using multi-channel supplies on the bench at the same time, prevent miswiring, mark ground and voltage-rail colors clearly, and limit each channel.
3. Power up in the official allowed sequence or power-management requirement, first empty-test or low-voltage confirm, then bring each rail to the correct value, and observe whether current is reasonable. When the FPGA does not have certain powers, external devices must not drive current into its I/O pins.
4. The downloader reads the chip identity, first downloads a test image independent of the CPU: internal clock divider makes the LED blink, serial continuously emits a heartbeat. This proves power, configuration, clock, pins, and basic peripheral paths. Use an oscilloscope or logic analyzer to view clock and serial waveforms when needed, not by guessing.
5. Then download the adapted Xingli-core minimal self-test or on-board test image, run it in on-chip small memory, and output results over serial. At this point do not claim it can run Linux.
6. If configuration flash is populated, verify JTAG can indirectly burn via the FPGA or burn directly, and that cold boot multiple times can automatically complete configuration and show a heartbeat; then enter H2.

Common H1 failures and fallbacks:

- Solder bridge: add no-clean flux, drag braid to wick away excess solder, wash and re-inspect under magnification. If the same QFP spot is repeatedly heated until the pad darkens or lifts, stop, use hot air to remove and replace the chip, and do not keep fiercely heating a bad pad.
- A rail shorted or current hit limit: immediately power off, first check power and ground direction, polarized capacitor orientation, adjacent-pin bridges, capacitor breakdown or wrong part; do not rely on increasing current limit to force it.
- Chip not recognized: check JTAG wiring order, probe and target-voltage compatibility, FPGA powers, reset and configuration-pin pull-ups one by one, first solve basic conditions, and do not randomly change RTL.
- Recognized but configuration does not enter or LED does not blink: use the simplest vendor template or test image to confirm toolchain and probe, then check whether clock is oscillating, configuration-mode pins, and pin constraints; if it is a tool or device-support problem, return to the Arty main line, pause the hand-solder line, and do not misjudge a debug mistake as a CPU design failure.
- Board is damaged beyond repair: H1 populates only cheap and replaceable basic components, and does not first solder expensive or non-replaceable devices on the first board; before respinning, fix test-point and footprint problems. Failure is the expected cost of this learning line, and must not use devices and budget that affect main-line verification.

### 4.3 H2a/H2b/H2c: from can-light to can-run minimal Linux

H2 can be done as an independent memory sub-board/new-version main board after H1 passes, or by reserving pads in the H1 design but not populating. To reduce risk, recommend investing in a memory-bearing formal board or populating memory only after H1's clean baseline passes. The first-version memory is fixed as a single 16-bit 512Mbit 3.3V SDR SDRAM TSOP54, with the exact part rechecked before ordering.

| Sub-stage | Goal | Necessary acceptance gate | Failure fallback |
|---|---|---|---|
| H2a Assembly and static check | Solder memory and all decoupling, clock, data, control test points measurable; still use current-limited supply first | Magnifier-check every pin for bridges and offset; power-off measure each power to ground and adjacent pins; when giving 3.3V first do not drive FPGA data pins or ensure FPGA is normally powered to prevent back-feeding; no-load current is normal. | Fix bridges with flux and braid; if pins lift or pads are damaged, stop in time, hot-air rework or respin, and do not repeatedly try powered. |
| H2b Memory-specific test | Make a minimal memory test image in the FPGA that can initialize and continuously read/write; can first not attach the CPU | Power-on initialization does not hang; address-line walking-1 and walking-0, data-line bit patterns, multi-bank boundaries, low and high halfword, byte mask, checkerboard and address-value patterns etc. all pass; repeated readback correct under running refresh; tests cover the whole 64MiB or clearly record covered range; record working frequency and measured signal quality. | First lower clock, add wait cycles to check timing; check power ripple, decoupling, routing, pin soldering; if still failing, change memory controller or respin memory board. Do not attach Linux before passing this gate. |
| H2c CPU attached to memory | Attach the Xingli core's memory interface to the self-developed controller through adaptation logic, run memory self-test and basic programs | CPU can fetch and execute, memory read/write tests initiated by the CPU match results without memory in simulation; can run self-test and basic system programs, record real resources, frequency, power. | Separate CPU and memory problems: if the memory-specific image passes, first fix adaptation or CPU timing, lower frequency if necessary or pause merging. |
| H2d Minimal Linux | Use a trimmed kernel and minimal userland, serial console, initially the image can be loaded into RAM via a debug/load channel; independent cold boot is the next increment | Really complete kernel-to-userland boot, get a shell prompt, run a few basic commands and stay stable for a while; record actual physical memory, clock, current, temperature, and failure logs. | If stuck on insufficient memory, first confirm whether it is really insufficient or configuration waste; if the target cannot be practical on 64MiB, switch to a dual-chip 128MiB scheme or keep Linux on Arty, and keep the hand-solder board as a self-made FPGA hardware achievement. Do not claim false success. |

On boot media, a separate decision is needed: H1's configuration flash only saves FPGA configuration, not equal to an x86 Linux disk. For the CPU to boot a kernel, either the implemented firmware receives it from serial or another debug channel and then jumps to the kernel, or the board has non-volatile media the CPU can read and that can hold the kernel plus initial ramdisk, e.g., large enough SPI NOR or later SD card. The existing CPU boot path and firmware capability do not yet cover this whole segment, so H2d can first use online download to prove Linux can run, but "auto-boot to Linux without a computer" needs another clearly counted stage, and cannot automatically hold when memory soldering is done.

Serial direction also needs a reminder: outputting boot log only needs the transmit direction, but entering commands after login needs a reliable receive direction and terminal software. Should check whether the existing core already has a usable receive channel; if currently only transmit is done, completing receive and interrupt or polling handling is additional software and RTL work, and cannot be automatically completed by soldering the board. This does not change the board-level scheme in this file.

### 4.4 Can add later, but not抢跑 in the first version

On-board voltage regulators, configuration flash, large data flash or SD card, case, PS/2 keyboard or USB, character-generator serial-to-display terminal etc. can all be done later. If only minimal bootable Linux is wanted, serial is already enough for observation, and display and keyboard are not necessary. After H2 Linux runs, add step by step according to need, and do not make the first version into an undbuggable big integration.

## 5. Board-level design and high-risk points

### 5.1 Board layers and layout

- H0 is a ready kit, does not require you to draw a high-speed board yourself.
- H1 and H2 recommend at least four layers, and H2 strongly does not recommend using two layers to save trouble for memory. Recommend top layer for main signals and components, adjacent solid ground plane for return, inner layer for power or split supply, bottom layer for few traces or ground. Specific board-fab stackup and impedance are taken from actual ordering rules.
- 0.5mm QFP and 0.8mm TSOP pads must use vendor-recommended footprints or verified libraries and print/zoom to check; do not use footprints of unknown origin. Pin 1 and chip polarity are marked prominently on silkscreen.
- Decouple each FPGA power pin nearby, do not only put one big capacitor at the board edge; leave measurement points and ground-clip points at the power entry and each rail. Try to make test points safely hookable, and avoid probe slips shorting adjacent pins.
- Place memory near the FPGA, route clock, address, and control in short groups, and data according to high-byte and low-byte with their respective masks; do not cross ground-plane splits under high-edge-rate signals. When there are many traces and vias, keeping return continuous matters more than blind length matching.
- Clock output and readback data must be chosen according to ECP5 pin capability and datasheet clock scheme, and do not assume any ordinary I/O can be a clock. Clock traces should avoid long stubs, and reserve series-resistor places if necessary; whether to populate is decided by simulation and measurement.
- The first formal board suggests about 100mm x 80mm, enough to fit 2.54mm headers and four-corner mounting holes; too large increases routing, too small is hard to rework; final size is decided by the user.

### 5.2 Power and power-up

- ECP5 core voltage is typically about 1.1V, datasheet recommended range about 1.045V to 1.155V; aux about 2.5V, recommended range about 2.375V to 2.625V; each I/O group is powered according to the selected standard, and SDRAM, JTAG, and configuration groups use a 3.3V-compatible voltage. Specific maximums, power-up reset, and power-down behavior are taken from the latest official datasheet and hardware checklist.
- When uncertain about multi-rail order, do not乱序 by feel. First debug with independent current-limited supplies, control power-up per official recommendation, and avoid driving current into interfaces when a rail is missing. All devices share ground but do not reverse power output positive and negative.
- When to add on-board regulators: H1 does not need to do it first; H2 if wanting to leave multi-channel bench supplies, must select after actual power estimate and measurement, leaving current and thermal margin, and adding power-enable and power-good monitoring. Switching-supply ripple and inductor layout done poorly will introduce hard-to-find intermittent faults, so do not treat it as the simplest step.
- SDRAM 3.3V and FPGA I/O group sharing the same voltage level does not mean they can be connected arbitrarily; must ensure FPGA I/O group voltage is set correctly and power sequence does not cause back-feeding; put decoupling near each chip power pin.

### 5.3 Memory timing and signal integrity

- The first-version target is not to run at the chip's nominal frequency. First choose a low and stable clock, do static timing analysis in the tool, and after board use an oscilloscope to verify SDRAM clock relative to command and address timing, read data sampling window, and setup/hold margin. Without an oscilloscope one can also use self-test and frequency-lowering to troubleshoot, but high-speed boundaries cannot be guessed.
- Output-clock-to-SDRAM trace delay, data round-trip delay from SDRAM back to FPGA, can both cause read errors at high speed. Clock initial-phase adjustment, output delay cells, or frequency lowering belong to controller and top-level timing design, and are decided by later implementation and measurement.
- Data lines do not all need to be length-matched to the memory clock, but intra-group skew should be within budget; address and control are also constrained by clock relative relationships. Do not copy DDR length-matching rules from the internet to single-data-rate SDRAM. Use tools and measurement.
- Bad memory typically shows as occasional bit flips, random errors at different addresses, errors after warming up, correct near refresh but data lost after a while. Tests must cover boundaries and readback after repeated refresh, and cannot just print "memory OK" once.

### 5.4 Download, boot, and levels

- JTAG only manages download and debug; ECP5 needs external non-volatile flash to load configuration by itself after power loss. First use JTAG to prove it can configure, then add flash; the flash must be a vendor-supported capacity and command set, 3.3V, SOIC-8 etc. easy-solder package, with pin definitions and pull-ups connected as required. Do not let the user buy the wrong flash first.
- External USB-serial modules must be 3.3V TTL levels and confirm pinout; traditional serial DB9 RS-232 positive/negative high swing can directly damage FPGA pins, and cannot be connected directly.
- Do not directly receive buttons or long external wires with FPGA pins without appropriate protection; add current-limiting resistors, debounce, and ESD protection as needed, and pay attention to ESD on debug ports.

### 5.5 Common hand-soldering pits

- Iron temperature insufficient or dwell too long: cold joints, icicles, lifted pads or chip thermal damage. Use temperature control, suitable tip, enough flux, and preheat practice to solve, do not rely on fierce pressure.
- Flux too much or too little: too little fails to wet and easily bridges, too much residue affects visual inspection and smokes when heated. Wash and re-inspect under magnification, and do not treat an uncleaned and unclear bridge as pass.
- Hot-air temperature or wind speed too high: blows parts away, blows away small R/C, even deforms plastic. Fix the board, use low wind speed, and practice first.
- Trusting multimeter continuity and then powering: continuity checks and observation can only reduce risk, and cannot guarantee the chip is not soldered backward or power is not shorted; first power still uses current limiting.
- Ignoring ESD and tool grounding: FPGA and DRAM are ESD-sensitive devices, operate only on a well-grounded mat and wrist strap, and store in ESD packaging when not in use.

## 6. Board and EDA tool suggestions

### 6.1 Software direction, not installed this time

| Purpose | Suggestion | Note |
|---|---|---|
| Schematic, footprint, board design | KiCad current stable version, open source and free; H0 does not need EDA, install and practice before H1 | Verify footprint dimensions and pin numbers yourself; do a simple board first to run the flow; after drawing do electrical-rule and spacing checks, and have a person or checklist recheck before prototyping |
| Board-level circuit simulation | Can use ngspice, LTspice etc. to assist analysis of power filtering, power-up transient, or decoupling; vendor IBIS models for later signal integrity | Beginners do not need to do complex simulation from the start; simulation models and board-fab stackup are authoritative, and if there is no model do not pretend to have simulated |
| Logic simulation | Continue using the project's existing available RTL simulation methods to verify controller and adaptation logic, can配 Verilator or Icarus etc. open-source tools, subject to actual support in the existing project | This file does not generate source, does not install tools; first do a behavioral model and self-test of the memory controller, then do timing/gate-level/board-level verification |
| General FPGA open-source flow | ECP5 has the Project Trellis bitstream database, with Yosys synthesis and nextpnr place-and-route, and tool and device support can be publicly found | Open-source tools have limited full-SystemVerilog support, and the current project uses SystemVerilog, which does not equal directly synthesizable; must actually try compiling or use a licensed vendor tool |
| Vendor FPGA tool | ECP5 corresponds to the Lattice Diamond flow, listed on the official product page and reference designs; official说明 has a free license option, and also a commercial license, and must check item by item which devices and functions the free version covers and the chosen 45F use | Free license is not unconditionally available for all functions or all devices; when to download, which version to install, is decided by the later responsible person, and this scheme does not install. Gowin standard-edition license and package support need to be confirmed first. |

Tool selection can start H0 without buying expensive simulators. Only install the target vendor tool when the selection gate requires synthesis. Do not first buy a pile of incompatible downloaders and dev boards.

### 6.2 Dev-board migration impact

Arty A7-100T's AMD Artix-7 is a BGA package, and its on-board DDR3L memory and Vivado flow cannot be directly moved to a hand-solder QFP board. If going the ECP5 hand-solder route, at least do:

1. Independent FPGA project: top level, clock input, reset synchronization, pin locations and level constraints, timing constraints, bitstream, and download are all redone. Pin numbers cannot be carried over from Arty.
2. Clock and primitive adaptation: clock generation, PLL, reset, I/O buffers, and tri-state buffers for bidirectional external-memory data pins may need vendor primitives or inference. Best placed in a separate board-level top and wrapper layer, keeping the CPU core vendor-agnostic.
3. Configuration reboot: Arty has on-board download circuit and management, self-made board must handle JTAG header, configuration mode, power sequence, flash burning, and auto-start yourself.
4. Memory path: Arty is ready on-board DDR3L with a vendor memory-interface scheme, and the controller logic occupies quite a lot of FPGA resources; hand-solder board H2 is a self-developed single-data-rate SDR controller. Protocol, physical layer, and tools are all different, so this is not "porting" the Arty decision over, but an independent module of another route. The Artix-7 synthesis report also cannot be treated as measured overhead of the new controller on ECP5.
5. Resource data: Vivado's report on Artix-7 is the evidence of main-line reality, but cannot replace the ECP5 synthesis and place-and-route report; the two chips' internal structures differ.
6. Source compatibility: current RTL is only simulation-verified, not yet synthesized. After changing vendor, the first step is to measure syntax and tool support, and may need to rewrite some SystemVerilog constructs for synthesis, but this round does not change RTL, and does not pre-judge difficulty. If open-source tools cannot carry it, then evaluate free or licensed vendor tool licenses.

Therefore, switching to ECP5 mainly affects board level, toolchain, and memory controller; try to keep the CPU core general-purpose. Do not change the CPU internal microarchitecture to accommodate hand-soldering. If the user is unwilling to leave AMD or unwilling to bear another toolchain, the hand-solder line only goes to practice boards or is shelved, and the Arty main line continues as usual, which is an acceptable degradation, not failure.

## 7. Risk ledger and fallback order

| Risk | Early identification | Prevention | Fallback after trigger |
|---|---|---|---|
| 44K LUT4 actually not enough or timing fails | Section 2.4 first gate, synthesize before buying chip | First run full synthesis and place-and-route on target device, leave real margin | Do not invest in H1; continue Arty; evaluate other exposed-pin schemes or later accept BGA assembly services |
| Gowin QFP or tool license falls through | Before procurement check latest original manual and authorized channels, measure tool license | Do not choose it as first-version first choice, do not buy chips or draw footprint first | Return to ECP5 route or temporarily not change vendor |
| Open-source or vendor tool cannot directly synthesize SystemVerilog | Try compiling existing source before synthesis | Keep core portable, write incompatibilities in measured report | Use compliant vendor tool or small-scale syntax adaptation; do not change architecture when untested |
| Hand-solder bridges or ruins QFP/TSOP | H0 repeated practice, magnifier-check every board | Practice 0.5mm first, prepare braid/hot air/spare parts, H1 first uses cheap peripherals | Rework, replace chip, respin small board; ruining a practice board is not project failure |
| Power miswire, overvoltage, or back-feed burns chip | Current-limited supply, clear marking, measure rails before power, prevent back-feed | Multi-rail independent current limiting, do not plug/unplug when powered, use ESD | Immediately power off and find cause, do not repeatedly try; repair or respin board, record lesson |
| SDR controller or board-level timing cannot be tuned | Simulate first then board, H2b specific test | Start at low frequency, test points complete, reserve series-resistor and clock-adjustment space | Lower frequency, adjust phase and drive, fix timing; if still failing respin or stay at H1 |
| 64MiB cannot run target Linux | Early evaluate with real candidate kernel and minimal userland, look at actual logs | Only promise custom tiny system; control kernel configuration and userland size | First optimize and trim; if not up to target switch to dual-chip 128MiB or keep Linux on Arty |
| Time or budget stretched by hand-solder line | Stage investment, do not buy expensive parts all at once | H0/H1 can bear failure, main line and hand-solder line parallel; reconfirm package before ordering | Downgrade hand-solder line to self-made FPGA learning board, main line priority, do not continue加码 due to sunk cost |

## 8. A few choices the user must decide

Only four items. The first two decide whether to continue design, the third decides memory and software target, the fourth decides the first batch of board investment and bench cost.

1. Agree to evaluate and prepare the hand-solder board provisionally as Lattice ECP5 LFE5U-45F TQFP144, i.e., accept changing to a vendor other than AMD for hand-soldering, but first do not buy the FPGA chip, and decide board investment after the existing RTL's target synthesis result comes out. If insisting on AMD or wanting to bet on Gowin now, say so directly, and the route and risk must change.
2. Accept the first version as "self-made board circuit and controller + purchasing purchasable SDR SDRAM chips from manufacturer or authorized channels"; recommend first a single 16-bit 512Mbit i.e. 64MiB, and leave 128MiB dual-chip for phase two of a more practical Linux. This is confirming the self-made boundary, not requiring ordering chips today.
3. Is the first-version Linux target accepted as "custom tiny kernel + tiny userland, no graphics, no desktop, serial only, initially allowing image loaded from a computer to boot"; or require day-one offline auto-boot, or even run a more complete distribution. The latter needs higher memory and extra boot storage, and the route and schedule differ.
4. Choose tool budget tomorrow as A entry-level enough, B recommended solid, or C ample, and whether later board size can first be done as a small board about 100mm x 80mm. Recommend B-tier iron/supply/smoke/magnifier inspection, with hot air as rework configuration; H0 practice boards and tools can be ordered now, and all chips, crystals, flash, and downloaders are said after the model gate passes.

Recommended default combination is: 1 accept provisional ECP5 and wait for synthesis gate; 2 accept commodity chips and single-chip 64MiB first version; 3 accept custom tiny system, serial, boot media as a clear increment; 4 B-tier tools and buy practice boards first. If the user does not change the default, H0 and resource evaluation can still proceed.

## 9. Sources and verification boundaries

Verification dates are all 2026-12-18. Official vendor pages and device data are authoritative, distributor pages only as auxiliary evidence that industrial-grade packages are still on sale; do not cite price, inventory, or lead time.

1. Lattice official ECP5/ECP5-5G product page: family LUT, memory, multiplier, PLL, and package table, and datasheet, hardware checklist, pinout file, configuration and memory user-guide index. https://www.latticesemi.com/en/Products/FPGAandCPLD/ECP5
2. DigiKey's Lattice LFE5U-45F TQFP144 public product listing, used to check that the quad exposed 144-pin part is indeed listed in stock and on sale, showing 98 I/O, about 44K logic elements, about 1.99Mb total memory. Only as availability evidence, do not copy online inventory or price. https://www.digikey.sg/zh/products/detail/lattice-semiconductor-corporation/LFE5U-45F-6TG144C/18138924
3. Lattice official Diamond product and license page: vendor flow used by ECP5, has free and commercial license options, specific device and function coverage must be checked item by item. https://www.latticesemi.com/Products/DesignSoftwareAndIP/FPGAandLDS/LatticeDiamond
4. YosysHQ Project Trellis open-source bitstream database and tool repo, can see LFE5U-45F data and a database commit containing TQFP144 package. https://github.com/YosysHQ/prjtrellis and https://github.com/YosysHQ/prjtrellis-db
5. Gowin official Arora II FPGA product page: GW2A and GW2AR-18 resources and package list. https://www.gowinsemi.com/en/product/arora-ii-fpga/
6. Gowin official documentation index: shows GW2AR datasheet DS226 latest version 2.7E, dated 31/07/2026, and pinout-manual versions; latest full text not successfully read this time. https://www.gowinsemi.com/en/document/main/product/38/?support_search=&type=version&order=DESC&page=1
7. Old-version Gowin GW2AR datasheet DS226 2.3E external hosted copy, this time read revision summary via public search index: the 2.2E version dated 2023-02-27 removed GW2AR-18 LQ144 and LQ176 packages. Direct download unsuccessful, procurement must be based on the latest original version. https://alcom.be/uploads/DS226-2.3E_GW2AR-series-of-FPGA-Products-Data-Sheet.pdf
8. Gowin GW2AR-18 pinout manual Japanese version public file, this time saw via search summary that the revision record shows the 1.7J version dated 2023-03-10 deleted LQ176 and LQ144; full text not read page by page, only as package-change risk evidence. https://www.gowinsemi.com/upload/database_doc/1850/document_ja/64a298b36b9ee.pdf?_file=database_doc%2F1850%2Fdocument_ja%2F64a298b36b9ee.pdf
9. Sipeed-maintained Gowin Tang series IDE installation instructions: standard edition requires license, education edition is license-free but only supports limited models, page notes update date. Belongs to vendor-partner board ecosystem documentation, not a Gowin license legal guarantee, only used to提示 risk. https://wiki.sipeed.com/hardware/en/tang/common-doc/get_started/install-the-ide.html
10. Alliance Memory official AS4C32M16SB product page: 512Mbit, 32M x 16, TSOP II 54-pin, lists -6TIN etc. part numbers. https://www.alliancememory.com/as4c32m16sb/
11. Alliance Memory official AS4C32M16SC product page: 512Mbit, 32M x 16, 54-pin TSOP II, lists -7TIN etc. https://www.alliancememory.com/as4c32m16sc/
12. Alliance Memory official synchronous DRAM product overview: lists 3.3V-powered AS4C32M16SB/SC etc. series, 54-pin TSOP II package, and says there are models replacing old Micron SDR SDRAM. Specific voltage tolerances, CAS latency, and timing are taken from the latest datasheet of the corresponding original part number, and download the full version to check before procurement. https://www.alliancememory.com/product/synchronous-drams/
13. Micron old part MT48LC32M16A2P original page marked Obsolete, shows similar old SDR SDRAM has end-of-life risk, and old models should not be stocked arbitrarily. https://sg.micron.com/products/obsolete/obsolete-sdram/part-catalog/part-detail/mt48lc32m16a2p-75-c
14. ECP5 official datasheet public excerpt: core 1.1V, aux 2.5V, configuration and JTAG group I/O power and power-up reset说明; before procurement and drawing must download official latest FPGA-DS-02012 and FPGA-TN-02038 originals and check item by item. This file does not replace the original datasheet.
15. Alpine Linux community-maintained official wiki hardware requirements page, x86 table lists boot 96MB, install 128MB, same page notes numbers are still being organized, and x86 port requires CMOV and SSE2. Used to show 64MiB is below the general magnitude of mainstream distributions, not a negation of custom Tiny kernel, and does not mean the Xingli core satisfies its instruction requirements. https://wiki.alpinelinux.org/wiki/Requirements
16. Linux kernel mailing list 2013 historical discussion: developers in that thread talked about the 5MiB, 8MiB to 16MiB memory magnitude of a minimal x86 32-bit kernel. Only as background that the kernel itself can be very small, not modern kernel test data, and does not mean this CPU is verified. https://lkml.org/lkml/2013/3/6/523
17. Assembly and ESD general reference: IPC J-STD-001 for requirements of electrical and electronic soldered assemblies, ANSI/ESD S20.20 for ESD control programs. This file does not give the full standard text, operational thresholds are engineering suggestions, not certification training.
18. Digilent Arty A7 reference manual: on-board 256MB DDR3L and 16MB serial flash and pin connections; AMD 7-series memory-interface scheme data shows it is a Vivado-generated interface core, needs to occupy programmable logic resources, and cannot assume Artix-7 has a logic-overhead-free hard controller that can be directly copied to ECP5. https://digilent.com/reference/programmable-logic/arty-a7/reference-manual and https://docs.amd.com/api/khub/documents/7b4Th7H78dnaWvBcej5x4g/content

## 10. Glossary

- FPGA: programmable logic chip; the "processor chip" of the hand-solder first version is the circuit configured inside it, not a custom tape-out.
- LUT4: four-input look-up table, roughly measuring FPGA logic capacity; 4K is about four thousand.
- BRAM/block memory: small blocks inside FPGA specifically for memory; this file lists in kilobits Kb or megabits Mb, 8 bits per byte.
- PLL: phase-locked loop, used to stabilize clock and generate different frequencies.
- I/O/pin: chip-to-board connection pins; user I/O refers to pins usable for signals, not including or different from power pins, depending on the table's basis.
- QFP/LQFP/TQFP: flat package with exposed pins on all four sides, this scheme only selects actual solderable 0.5mm-pitch parts.
- TSOP: memory package with fine exposed pins on two sides, this scheme candidate is 54-pin, 0.8mm pitch.
- JTAG: download and boundary-scan debug interface; chip still needs non-volatile flash to restore configuration after power loss.
- SDR SDRAM: single-data-rate synchronous dynamic RAM, transfers data once per clock edge; needs initialization and periodic refresh, more complex than static memory but larger capacity.
- Current-limited supply: bench supply that can set both output voltage and maximum output current; limits current on power anomaly, reducing board-burn risk.

## Hand-Solder Custom Motherboard Route: From Practice Board to Minimal Custom x86 Computer (English)

Version: v0.2, 2026-12-18. Status: scheme research and procurement gates; no software installed, no parts purchased, no RTL synthesized, no board drawn, no prototype fabricated, no measurements taken. All performance, capacity conclusions, and yield estimates below must be verified on later prototypes and are not promises.

Companion list: `docs/hand_solder_shopping_list.md` is the tool, consumable, and practice-board list that can be ordered first tomorrow. This file explains why those choices were made, and how the board is built, accepted, and where it can fail.

## 0. Conclusion first

The user tonight changed the direction from "buy a ready motherboard and memory" to "hand-build my own motherboard," and finally specified "solder it myself." Therefore this scheme only studies exposed-pin schemes that one can solder by hand, does not change the CPU RTL, and does not change the already-decided approach on the Arty A7-100T main verification line. The hand-solder line is a hardware practice and second landing route parallel to Arty, not a replacement for Arty tonight.

The recommended route has three steps:

| Stage | What to do | Main purpose | Gate to pass before next step | What to do on failure |
|---|---|---|---|---|
| H0 Practice | First solder low-price, low-voltage, visible small boards: basic SMD and small-outline chip kit, then a 0.5mm-pitch quad-flat-pack (QFP) soldering practice board | Learn drag soldering with a knife or chisel tip, fix bridges with flux and desoldering braid, inspect with a magnifier, and first-power with a current-limited supply | At least two boards pass visual inspection, continuity checks, current-limited power-up, and visible function; do not use the FPGA as a guinea pig | Desoldering-braid rework and re-practice; if a board is ruined, toss the practice board and keep practicing until stable |
| H1 Minimal light-up board | A self-made small board with only one hand-soldered FPGA, plus clock, download header, serial header, LEDs, test points, and basic decoupling; no external main memory yet | Prove that your own small board can power up safely, download a program, generate a clock, and keep reporting "alive" | Under a current-limited supply all rails are correct; the downloader recognizes the chip and configures it; a test program that does not involve the CPU still makes the LED blink and the serial port emit a heartbeat continuously; after attaching the CPU the minimal self-test also passes | Fix bridges and power first; if the board burns or cannot be fixed, repair or respin, and do not add memory on a sick board |
| H2 Memory motherboard | On top of H1 add one hand-solderable synchronous dynamic RAM (SDRAM) with exposed pins, a self-developed memory controller, and automatic refresh; then gradually attach the Xingli core and minimal Linux | First prove every memory address can be read and written reliably, then prove the CPU can run programs on it, and finally try to enter minimal Linux over a serial terminal | Memory-specific tests pass; CPU self-test passes; the adapted kernel and minimal userland truly boot; record actual capacity, clock, power, and temperature | If memory is unstable, first lower the frequency and fix timing; if still failing, fall back to keeping H1 as a self-made FPGA board; Linux continues on the Arty main line and does not block the whole effort |

One-sentence version: the first version is not "a hand-soldered high-performance computer," but first a hand-soldered small FPGA board that can power itself up and run itself, then a self-developed memory subsystem attached to a purchasable 64MiB chip. The FPGA core is first soldered onto the self-made board as a soft core, not first taped out as a CPU-dedicated chip; the memory is a chip you choose, buy, draw the memory circuit for, and write a controller for, not DRAM wafers fabricated at home.

## 1. Route boundaries and the relationship between the two lines

### 1.1 What "self-made" can cover

- Can be made yourself: motherboard PCB design, selecting purchasable FPGA and memory chips, hand-soldering exposed pins, writing board-level top level and memory controller, doing power and test points, and later the case and keyboard etc.
- Chips still come from the factory: fabricating DRAM memory cells and advanced packaging at home is unrealistic; hand-soldering just means mounting bought chips onto a board you designed yourself. Likewise, the first-version processor is programmable logic inside an FPGA, not a self-made silicon die.
- The self-made memory subsystem includes: memory chip selection, memory routing on the motherboard, decoupling, 3.3V supply and test points, and the initialization, read/write, refresh, and timing control inside the FPGA. The first version of this scheme solders the chip directly onto the main board, and does not first make a separate memory module; a separate slot/memory module is a later matter, and the connector and insertion reliability actually add first-version variables.
- Do not touch ball-grid-array (BGA, solder joints hidden under the chip) direct soldering: BGA requires a stencil, solder paste, a reflow oven or more professional hot-air/infrared rework skills, and is not suitable as the first route for self-hand work. All chips in H0 through H2 of this scheme use exposed-pin packages.

### 1.2 What the Arty A7-100T main line continues to do

The Arty A7-100T remains the main verification platform for CPU function, firmware, and minimal Linux. The reasons remain unchanged:

- Its chip is an AMD Artix-7 series ball-grid-package part; the existing board already solves high-speed memory and power routing, has on-board memory and a vendor Vivado-provided mature memory-interface scheme, so effort can first go to the Xingli core, firmware, and the boot process.
- It is responsible for getting fetch, addressing, and the early 486/Pentium-era protected mode working stage by stage, and gives real post-synthesis look-up-table (LUT), memory, flip-flop, clock-margin, and power data. These results do not exist yet, and planning estimates must not be treated as measurements.
- The hand-solder line does not require the CPU to be ready tomorrow. Even if the Xingli core has not yet booted Linux, H0 and H1 can use independent test programs to verify the hand-made board and soldering. Merge the two only after both CPU and memory are mature.

This file does not overturn the Arty main line's memory decision: Arty continues to use on-board memory and its vendor controller; the self-developed single-data-rate SDRAM (SDR SDRAM) controller below is an independent work package for another hand-solder hardware route, serving only the self-made motherboard, and is not forced back into the Arty main line.

### 1.3 Additional work the hand-solder line requires

1. Board-level hardware: schematic, footprint, layout and routing, procurement, hand-soldering, power-up, hardware debug.
2. FPGA adaptation: after choosing a new vendor, redo the project, clock, pin constraints, download and configuration flow.
3. New memory controller: read/write commands, initialization, refresh, byte stitching. This is a module independent of the CPU and must be verified separately; it does not modify the CPU instruction-execution implementation.
4. Software and firmware: if the first version only has serial, the interactive terminal needs the receive direction to work too; independent boot requires putting the kernel and minimal userland into non-volatile storage the board can read, or loading from a host. A soldered board does not equal Linux automatically booting.

## 2. Which FPGAs can really be hand-soldered, and are the resources enough

### 2.1 Requirement basis

Planning estimate, not measurement: the current architecture and microarchitecture documents leave a margin of roughly 20K to 30K four-input look-up tables (LUT4), about 4K to 7K flip-flops, 0.25 to 0.55Mb on-chip block memory, and a hardware multiplier is not required for the Xingli core plus a basic on-chip system. This upper bound includes the blueprint's fetch cache and other designs; the currently implemented serial state machine may be smaller, but it has not been synthesized, and both sides must be closed by measurement.

Hard constraints decide feasibility before resources:

1. The package must have quad or dual exposed pins, with a pitch realistic for iron drag-soldering and hot-air rework: 0.5mm quad-flat is already the practice limit; ultra-thin quad-flat with an exposed thermal pad is not simple drag-soldering.
2. You must find a specific vendor part number that is on sale or at least obtainable through authorized channels, with a complete datasheet and pinout. Only a marketing table without a current production package cannot be the basis for buying chips tomorrow.
3. The same chip must satisfy logic, on-chip memory, clock resources, and pin count simultaneously; having only lots of logic but all BGA is useless, and having only easy-to-solder pins but poor memory is also not solid.

### 2.2 Candidate comparison

The following is public information checked on 2026-12-18, primarily official vendor pages, not citing inventory or quotes.

| Candidate | Hand-solderable package and data | Logic and memory resources | Judgment for the Xingli-core whole-machine route |
|---|---|---|---|
| Lattice ECP5 family LFE5U-45F | TQFP144, 20mm x 20mm, 0.5mm pin pitch, quad exposed pins, 98 user I/O. The official product page and a major distributor's public product page both list the 45F 144-pin part, the latter marked in stock. | 44K LUT4, 108 18Kb system memory blocks totaling 1944Kb, 351Kb distributed memory, 72 18x18 multipliers, 4 PLLs. The official page did not list a total flip-flop count in this check; the full datasheet and a measured synthesis report must fill it in before design. | Provisionally the first-choice hand-solder candidate. The logic upper bound is about 1.47x the 30K estimate, block memory is about 3.5x the 0.55Mb estimate upper bound, nominal margin is enough and pins are more than similar parts. Only a conditional pass, not yet synthesized, no measurement, not ordered. |
| Gowin GW2AR-18 QFP claimed packages | The official English product page currently lists LQ144 and EQ144, both 20mm x 20mm, 0.5mm pitch, 120 user I/O; also LQ176/EQ176 at 0.4mm pitch with 140 I/O; QN88 at 0.4mm pitch with only 66 I/O and an exposed pad. The documentation is self-contradictory, see below. | 20,736 LUT4, 15,552 flip-flops, 828Kb block memory, 46 memory blocks, 48 18x18 multipliers, 4 PLLs. Block memory converts to about 103.5KiB. The official page also advertises that the series integrates 64Mbit or 128Mbit memory, but the package correspondence must be taken from the latest datasheet. | Not recommended as the first-version main force. 20.7K LUT4 sits at the lower edge of the 20K-30K estimate, 828Kb block memory is below the 0.6Mb-1Mb board-selection target line, and there is no margin for a minimal system with cache. Only if synthesis on that chip proves it fits and the vendor confirms in writing a buyable pure exposed-pin package does it become a degraded backup. |
| Gowin GW2A-55 | 54,720 LUT4 and other resources look sufficient, but the official package table is all BGA or exposed-pad arrays, with no quad exposed-pin package suitable for this route. | Resources are not the problem; the package is a hard block. | Directly excluded from this hand-solder route. If you are later willing to use a stencil and reflow or buy assembly services, discuss again; it does not belong to the self-solder first version. |
| Lattice ECP5 LFE5U-25F, LFE5U-85F | 25F may have a similar package but fewer resources; no in-stock 85F 144-pin exposed-package part was found this time, and one must not assume it exists. | 25F has 24K LUT4 and 56 memory blocks about 1008Kb; 85F has 84K LUT4 but needs a BGA high-capacity package. | 25F is too tight for the estimate upper bound, not preferred. 85F has no confirmed hand-solder part number and cannot be a backup shortcut. |
| Intel/Altera Cyclone IV E and other old-series quad-flat parts | Some entry parts have quad-flat packages, but public resources are about 20K+ logic elements, on-chip memory is below the 0.6Mb threshold, and many packages also have an exposed pad; old-series tools and long-term supply must be verified separately. | Logic and memory sit at the lower edge or below the estimate. | Only a backup investigation, not the first-choice, to avoid switching to a platform with tighter resources and older tools just for hand-soldering. |

### 2.3 The Gowin package contradiction must be stated clearly

This search found three mutually inconsistent official or vendor-ecosystem pieces of information:

- The Gowin English product page on 2026-12-18 still lists GW2AR-18 LQ144, EQ144, LQ176, EQ176 packages, parameterized as 20,736 LUT4.
- The public-search-index-displayed DS226 datasheet 2.3E revision history states that the 2.2E version dated 2023-02-27 removed GW2AR-18 LQ144 and LQ176. The official Japanese-version datasheet search summary also shows the 1.7J version dated 2023-03-10 deleted LQ176 and LQ144. The Gowin documentation index shows the latest datasheet is DS226 2.7E, dated 2026-07-31, but the full text was not successfully read this time to confirm whether these packages were later re-added.
- The vendor-partner Sipeed board documentation says the Gowin standard edition requires an applied license, and the education edition is license-free but supports very few chip models; its page updated 2026-11-19 lists education-edition support for GW2AR-LV18QN88C8/I7 etc., not any EQ144/LQ144. This affects tool authorization for drawing your own QFP board and must be verified with the vendor, not assumed free.

The conclusion is not to assert that Gowin QFP is definitely end-of-life, but: as of the check date, a resource-sufficient and stably buyable GW2AR-18 pure exposed-pin package cannot be confirmed. So it is only listed as a conditional backup, not the main bet for the first board. If the user insists on Gowin, solve the package and tool-authorization problems before drawing the board.

### 2.4 Why ECP5-45F is only a "provisional first choice"

It must pass four gates before being called selected:

1. The target tool can read in the current SystemVerilog source and pass synthesis. There is currently no vendor synthesis report. Run the full existing core plus basic on-chip system on the target device, record real resource usage and timing; if the target frequency fails, allow optimization first and then judge, but acceptance is the actual report, not an estimate.
2. Real purchasable part number confirmed. The current status, lead time, and full datasheet of the TQFP144 industrial/commercial part must be confirmed from official and authorized channels, not just seen on an old page.
3. Pin budget passes. A single 16-bit SDRAM needs about 39 signal lines, plus serial, reset, LED, clock, and configuration etc., which looks within 98 user I/O, but power pins, dedicated configuration pins, usable clock pins, and the voltage group of each pin must be checked pin-by-pin against the official pinout. This scheme does not decide specific pins from numbers alone.
4. Power and temperature gate. The final design's power is estimated in the tool and then measured on the prototype; the currents of 1.1V core, 2.5V aux, and 3.3V interface decide power and cooling, and there are no measured values now.

In terms of resources, 44K LUT4 is about 14K more than the 30K planning upper bound, i.e., about 32% of the chip's total logic, or about 47% of the estimate upper bound. This is not a loose margin, because the memory controller, debug logic, and possible cache must be added later. If the final design adds many peripherals or timing causes resource bloat, this QFP may not be enough; at that point honestly move to a BGA package or another scheme, rather than forcing it in or secretly deleting features.

## 3. How to choose external main memory: light up first, then attach a purchasable SDRAM

### 3.1 First distinguish capacity units

1 byte equals 8 bits. 512Mbit equals 64MiB, i.e., about 67.1 million bytes; the vendor's labeled 512Mb is 32M words times 16 bits. The following uniformly writes storage capacity as MiB or KiB.

### 3.2 On-chip small memory is only enough to light up

- ECP5-45F block memory totals 1944Kb, converting to about 243KiB, plus distributed small memory about 44KiB, but distributed resources are not suitable for being counted as a contiguous main-memory block. These blocks are even slightly less than 256KiB, far from enough for a modern Linux kernel and userland.
- So H1 uses on-chip memory only for a small test program, clock divider, LED, and serial heartbeat, to verify the board is alive. It does not promise to run a full system on-chip, much less Linux on-chip.
- Gowin GW2AR-18's 828Kb block memory is about 103.5KiB, even less. The officially advertised internal integrated memory, even if some package can really be bought, is at most 64Mbit i.e. 8MiB or 128Mbit i.e. 16MiB; 8MiB is too tight for a general-purpose Linux, and it is a hard resource inside the same package, subject to the vendor controller and specific-model supply, so the first version does not count on it.

### 3.3 The preferred exposed-pin synchronous dynamic memory

A verifiable public candidate is Alliance Memory's AS4C32M16SB series: 512Mbit single-data-rate SDRAM, organized as 8M x 16-bit x 4 banks, total capacity 32M x 16-bit i.e. 64MiB; 54-pin TSOP II plastic package, exposed pins, 0.8mm pin pitch, about 400mil wide. Single chip 3.3V supply, allowed voltage range about 3.0V to 3.6V, LVTTL-compatible I/O, supports CAS latency 2 or 3, auto-refresh, and self-refresh. The official page lists ordinary commercial and industrial grades, with speed grades of 143MHz and 166MHz data. There is also an official AS4C32M16SC page listing a 512Mbit, 32M x 16, TSOP II part; the exact part numbers and supply status of the two series must be rechecked with the manufacturer or authorized channel before procurement.

Important distinction: the chip's nominal 143MHz or 166MHz is the device limit, not the speed we can reach in the first version. The first version must start from a lower frequency, single read/write, and the final frequency is decided by controller timing, board-level signal integrity, and measured waveforms together. This file does not give a performance number, and does not use the speed limit as a promise.

Why choose it for now:

- Exposed-pin 0.8mm pitch is easier to handle with iron and hot air than 0.5mm quad-flat, and much more realistic than BGA memory.
- 3.3V single supply and LVTTL levels are compatible with mainstream FPGA 3.3V I/O groups, requiring no power conversion or dedicated impedance-matching network.
- A single chip provides 64MiB, unlike early small-capacity schemes of only 8MiB or 16MiB, leaving a reasonable target space for a trimmed minimal Linux while using only one chip, with less routing risk.
- Lifecycle rather than performance is the biggest hidden danger. Similar past common parts can be found marked end-of-life on the manufacturer page, so choose a series currently on the official in-production list, and recheck at formal ordering. This file does not write inventory, price, lead time, or specific buyable quantity; today it also cannot be the sole basis for ordering memory from this file.

Package points: TSOP pins are on two sides, relatively easy to solder, but the pins are thin and delicate, and heat and prying easily lift pads. Practice should first master fine-pitch QFP drag soldering and post-solder braid cleanup, then solder memory; desoldering memory is not recommended before practice.

### 3.4 Trade-offs of several memory routes

| Route | Capacity | Hand-solder difficulty | Controller and routing | Conclusion |
|---|---|---|---|---|
| Use only FPGA on-chip block memory | Within about 243KiB | Lowest, no external memory | Existing on-chip resources can do a small test | For H1 light-up; cannot run practical Linux |
| Single 16-bit 512Mbit SDR SDRAM, TSOP54, 3.3V | 64MiB | Medium, simpler than QFP144 | Self-developed or ported-and-reverified SDR controller; only 16 data lines, so each CPU 32-bit access splits into two 16-bit beats; clock and data timing must be analyzed | Recommended H2 target route; capacity and pins are balanced |
| Two 16-bit 512Mbit SDR SDRAM in parallel to 32-bit | 128MiB | Harder, two fine-pitch chips and losing one hurts a lot | One access is 32-bit and more efficient, but 16 more data lines, more control masks and power decoupling, and new timing analysis needed | An upgrade for later when more space is wanted for a more complete Linux, not the first version |
| Asynchronous SRAM | Common single chips are only a few MiB-class, much smaller than SDRAM | Exposed pins also possible, but small capacity and old stock hard to find | Interface is simple, no refresh needed, but cannot be the final main memory | Only an optional teaching bridge, not recommended to buy separately, because it cannot reach the Linux target |
| Gowin in-package integrated memory | At most 8MiB or 16MiB depending on part | No separate memory soldering | Subject to specific part, vendor memory controller, and usage documentation constraints | Capacity too tight and availability unclear, not the first-version main memory |
| DDR3L or higher-bandwidth BGA memory | Large capacity | BGA balls, not suitable for self-soldering | High-speed routing, impedance, termination, timing, and power-integrity thresholds far above this route | Excluded from the hand-solder first version, left for later assembly prototyping or the Arty main line |

### 3.5 Is the address space enough, and what is the relation to the current 32MB setting

- The 32-bit x86 linear physical address space upper limit is 4GiB. 64MiB is only a small part of it, so address width is not the problem; the real problems are whether the controller decodes correctly, whether firmware tells the kernel the usable memory range, and whether the Linux kernel configuration can work on such small physical memory.
- Under the project's currently public 32MiB main-memory setting, 64MiB hardware has enough space: initially firmware can use and report only the low 32MiB, or limit the usable range to 32MiB for comparison, and the hardware can still continue to use more. Later expanding to 64MiB requires simultaneously checking memory-controller address rows, address decoding, boot parameters, and kernel configuration; this is later firmware and interface work. This conclusion is only for the new whole machine, does not require the existing CPU kernel code to be bound to 32MiB, and does not take existing z86 implementation details as a hardware premise.
- 64MiB is a starting point that lowers first-version difficulty, not a permanent upper limit. If the first-version memory subsystem is stable, phase two can use two of the same chips to expand to 128MiB and a 32-bit data width, but must re-evaluate controller, pins, power, and signal integrity.

### 3.6 Can 64MiB run Linux, stated honestly

- For mainstream complete distributions, the conclusion is conservative: the community-maintained official Alpine Linux wiki requirements page lists x86 boot memory as 96MB and install as 128MB; the page itself notes these numbers are still being organized, so it is only borrowed to see the magnitude of general distributions, not treated as a hard standard. That x86 port also requires the processor to have at least CMOV and SSE2 and other newer instructions, so even if the Xingli core has enough memory it may not satisfy them, so this is not saying it can be installed as-is. Common 32-bit desktop or headless distributions recommend even higher values, so 64MiB is not suitable for directly applying a ready general distribution and expecting comfortable operation, much less a graphical desktop.
- For a specifically trimmed minimal system, 64MiB is a hopeful target: a small kernel keeping only necessary drivers, plus BusyBox or similar minimal userland, an embedded read-only initial ramdisk, no desktop, no network desktop services, only a serial console. The kernel itself can be very small, but modern kernel features, debug information, and file cache eat memory; feasibility must wait for a real adapted kernel running on the Xingli core to be measured, and currently cannot be claimed externally as sufficient.
- H2's Linux acceptance is not "saw the kernel decompress" that counts as success; it must enter a userland shell and run a few basic commands, record the physical memory the kernel log actually recognizes, process memory, and whether it frequently runs out of memory. If the target changes to "usable daily in a general distribution," 64MiB is not enough, and one should directly plan a 128MiB or higher-capacity route rather than forcing it.

### 3.7 Where exactly is the difficulty of a self-developed SDR controller

Synchronous dynamic memory is not something you can use by just wiring a few lines. The controller at least must do:

1. Wait for power to stabilize after power-on, precharge all banks, do several auto-refreshes as required, configure the mode register, e.g., CAS latency and burst length.
2. Transform CPU read/write requests into activate-row, give-column-address, read-or-write, precharge commands; handle row conflicts, and cannot write to multiple banks simultaneously.
3. Periodically auto-refresh and track the refresh interval; after initialization, refresh cannot rely only on software remembering to do it.
4. Fixed read/write latency, read data returns several beats late; writes must generate correct byte masks; a 16-bit chip must be split into low or high halfword according to CPU byte addressing, and a 32-bit write must split into two consecutive beats. The bus interface to the CPU should remain simple, and only acknowledge after data is handled.
5. Pin timing must satisfy tRCD, tRP, tRAS, tRFC, CAS latency, and setup/hold times; data sampling must consider output delay, clock routing, board-level skew, and input delay. These symbols and specific values are taken from the Alliance datasheet and ECP5 timing data, and are not decided here.
6. Before board, simulate the complete controller including initialization and refresh; after board, first run independent memory tests. On error, first lower frequency, check soldering and power, then use an oscilloscope to check clock/control/data relative relationships. Before blaming errors on the CPU, first prove the memory subsystem itself is correct.

This is the main new R&D workload added by the hand-solder route, and may take more time than soldering the board. The existing Arty main line does not stop for it; the hand-solder board, even if the CPU is not yet complete, can verify memory with an independent test image.

## 4. Phased route, tools, and acceptance

### 4.1 H0: soldering practice and power-up habits

The goal is to make mistakes at low risk. Recommend two independent small kits, powered by 5V or 3.3V DC input, a bench current-limited supply, not drawing power directly from mains, and not choosing a kit with a switching supply or hot plate.

| Practice | Content | Pass threshold | Failure fallback |
|---|---|---|---|
| H0A Basic soldering | A practice board with ordinary SMD resistors/capacitors, LEDs, and a small-outline through-hole chip, with schematic, silkscreen, and header test points; practice placement, polarity, flux amount, and braid cleanup | Solder joints have shine and appropriate solder volume, no bridges; continuity measured against schematic is correct; solder side has no obvious unmelted solder balls or burns; under current-limited supply the LED is normal and current matches the kit instructions | Cold joints or bridges are reworked with flux and braid; if a pad is damaged, change board or practice part, and do not bring a doubtful technique to the main chip |
| H0B Fine-pitch quad | A real QFP/LQFP, quad exposed pins, 0.5mm pitch, commonly LQFP48 scale, with LED, test points or a runnable test; first practice alignment on the four corners and adjacent pins, then drag solder and braid cleanup | Under 10x magnification or phone macro, adjacent pins have no bridges; continuity and function measured against the kit schematic are correct; two boards in a row repeatably achieve this; the first board is allowed to fail | Braid to clear bridges, hot air to assist desoldering, wash and re-inspect; if even the practice chip repeatedly fails, increase practice boards first, and do not rush to wield a knife on an expensive chip |

Tool baseline: grounded temperature-controlled iron, suitable knife or chisel tip, lead-free solder and no-clean flux gel, desoldering braid, ESD tweezers, magnifier, multimeter, adjustable current-limited supply, ventilation and activated-carbon smoke extraction, ESD wrist strap and mat. A hot-air station is not absolutely necessary for H0, but rework is convenient; if budget allows, choose a proper digital temperature-controlled product. Leaded solder has a lower melting point and wets better, but brings lead into the home, so the default for home use is lead-free, and the fumes of both solders must be extracted. Details are in the companion shopping list.

### 4.2 H1: the first minimal light-up board

H1 is the first time you really draw and solder an FPGA yourself, but without external memory, and without requiring the CPU to boot Linux at this moment. It uses one already-soldered Lattice ECP5 LFE5U-45F TQFP144 as the provisional target, with the final decision subject to the pre-order gate results. If the ECP5 resource gate fails or the tool cannot synthesize, do not invest in H1 yet, and continue H0 and the Arty main line.

Suggested board-level minimal configuration:

| Module | First-version approach | Why |
|---|---|---|
| FPGA | One ECP5 LFE5U-45F TQFP144, 0.5mm quad exposed pins, direct-soldered | Provisionally the most resource-stable exposed-pin candidate; the first board buys a quantity that can bear failure risk, and does not pile on expensive parts |
| FPGA power | Do not first do complex on-board power; use multi-channel independent adjustable current-limited bench supplies for core about 1.1V, aux about 2.5V, interface 3.3V; put decoupling capacitors and a test point per rail on the board. Exact tolerances, power-up sequence, and reset thresholds are taken from the ECP5 datasheet and hardware checklist. | ECP5 is a multi-rail SRAM-type device; first power-up with ready current-limited sources makes per-rail current limiting and troubleshooting easy, and avoids learning to draw a switching supply while testing on the only FPGA. H1 does not require independent power-on away from the bench. |
| Decoupling | Put the datasheet-recommended ceramic decoupling near each power pin, and appropriate bulk capacitance per rail; specific quantity and value are checked against official recommendations and power integrity | Only relying on experience to place too few capacitors causes configuration or run instability, but one also should not blindly copy another board's BOM |
| Clock and reset | Reserve a place for an active 3.3V oscillator or a 2.54mm clock-input header, with a reset button or external reset input; H1 can also use a known-good external clock module | First confirm a clean clock can be generated, then consider on-board crystal and later PLL; clock frequency selection is decided after synthesis and timing evaluation, not ordered at H0 |
| Download and debug | 2.54mm JTAG header brought out to a download probe that reliably supports ECP5; do not install a random download chip; serial is 3.3V TTL levels via header to an external USB-serial module, common ground, not RS-232 voltage | Reduces fine-pitch USB socket and protocol-chip risk; first borrow or buy a probe for the corresponding ECP5, specific model decided after FPGA selection is formally locked |
| Human observation | At least one power indicator and two user LEDs, test points for key networks like reset/clock/config-done/serial TX, four-corner mounting holes; suggest first keeping board outline within about 100mm x 80mm, prioritizing easy soldering and testing, final size to be decided by user | Test points decide whether you can safely measure, and raise first-time success rate more than piling on interfaces |
| Non-volatile configuration | H1 first only downloads to FPGA internal volatile configuration via JTAG; reserve on board a place for a 3.3V, SOIC-8 wide-body etc. easy-solder SPI NOR flash and configuration resistors, can leave unpopulated; later burn via a verified configuration flow | First separate the variable of whether the board is alive; ECP5 is SRAM-type and needs reconfiguration after power loss, so true independent cold boot needs non-volatile storage |
| Not populated in first version | SDRAM, USB host, video, Ethernet PHY, sound, complex power, and case | Add only one class of main risk at a time |

H1 power-up and acceptance order:

1. After soldering, first wash the board, use a magnifier to check each side for bridges and offsets, reflow suspicious points, and before powering measure each voltage rail to ground resistance and check adjacent pins for shorts.
2. Before connecting the current-limited supply, confirm each probe's voltage setting, set current limit to a conservative small value first, and take the datasheet and power-tool estimate as the basis. When using multi-channel supplies on the bench at the same time, prevent miswiring, mark ground and voltage-rail colors clearly, and limit each channel.
3. Power up in the official allowed sequence or power-management requirement, first empty-test or low-voltage confirm, then bring each rail to the correct value, and observe whether current is reasonable. When the FPGA does not have certain powers, external devices must not drive current into its I/O pins.
4. The downloader reads the chip identity, first downloads a test image independent of the CPU: internal clock divider makes the LED blink, serial continuously emits a heartbeat. This proves power, configuration, clock, pins, and basic peripheral paths. Use an oscilloscope or logic analyzer to view clock and serial waveforms when needed, not by guessing.
5. Then download the adapted Xingli-core minimal self-test or on-board test image, run it in on-chip small memory, and output results over serial. At this point do not claim it can run Linux.
6. If configuration flash is populated, verify JTAG can indirectly burn via the FPGA or burn directly, and that cold boot multiple times can automatically complete configuration and show a heartbeat; then enter H2.

Common H1 failures and fallbacks:

- Solder bridge: add no-clean flux, drag braid to wick away excess solder, wash and re-inspect under magnification. If the same QFP spot is repeatedly heated until the pad darkens or lifts, stop, use hot air to remove and replace the chip, and do not keep fiercely heating a bad pad.
- A rail shorted or current hit limit: immediately power off, first check power and ground direction, polarized capacitor orientation, adjacent-pin bridges, capacitor breakdown or wrong part; do not rely on increasing current limit to force it.
- Chip not recognized: check JTAG wiring order, probe and target-voltage compatibility, FPGA powers, reset and configuration-pin pull-ups one by one, first solve basic conditions, and do not randomly change RTL.
- Recognized but configuration does not enter or LED does not blink: use the simplest vendor template or test image to confirm toolchain and probe, then check whether clock is oscillating, configuration-mode pins, and pin constraints; if it is a tool or device-support problem, return to the Arty main line, pause the hand-solder line, and do not misjudge a debug mistake as a CPU design failure.
- Board is damaged beyond repair: H1 populates only cheap and replaceable basic components, and does not first solder expensive or non-replaceable devices on the first board; before respinning, fix test-point and footprint problems. Failure is the expected cost of this learning line, and must not use devices and budget that affect main-line verification.

### 4.3 H2a/H2b/H2c: from can-light to can-run minimal Linux

H2 can be done as an independent memory sub-board/new-version main board after H1 passes, or by reserving pads in the H1 design but not populating. To reduce risk, recommend investing in a memory-bearing formal board or populating memory only after H1's clean baseline passes. The first-version memory is fixed as a single 16-bit 512Mbit 3.3V SDR SDRAM TSOP54, with the exact part rechecked before ordering.

| Sub-stage | Goal | Necessary acceptance gate | Failure fallback |
|---|---|---|---|
| H2a Assembly and static check | Solder memory and all decoupling, clock, data, control test points measurable; still use current-limited supply first | Magnifier-check every pin for bridges and offset; power-off measure each power to ground and adjacent pins; when giving 3.3V first do not drive FPGA data pins or ensure FPGA is normally powered to prevent back-feeding; no-load current is normal. | Fix bridges with flux and braid; if pins lift or pads are damaged, stop in time, hot-air rework or respin, and do not repeatedly try powered. |
| H2b Memory-specific test | Make a minimal memory test image in the FPGA that can initialize and continuously read/write; can first not attach the CPU | Power-on initialization does not hang; address-line walking-1 and walking-0, data-line bit patterns, multi-bank boundaries, low and high halfword, byte mask, checkerboard and address-value patterns etc. all pass; repeated readback correct under running refresh; tests cover the whole 64MiB or clearly record covered range; record working frequency and measured signal quality. | First lower clock, add wait cycles to check timing; check power ripple, decoupling, routing, pin soldering; if still failing, change memory controller or respin memory board. Do not attach Linux before passing this gate. |
| H2c CPU attached to memory | Attach the Xingli core's memory interface to the self-developed controller through adaptation logic, run memory self-test and basic programs | CPU can fetch and execute, memory read/write tests initiated by the CPU match results without memory in simulation; can run self-test and basic system programs, record real resources, frequency, power. | Separate CPU and memory problems: if the memory-specific image passes, first fix adaptation or CPU timing, lower frequency if necessary or pause merging. |
| H2d Minimal Linux | Use a trimmed kernel and minimal userland, serial console, initially the image can be loaded into RAM via a debug/load channel; independent cold boot is the next increment | Really complete kernel-to-userland boot, get a shell prompt, run a few basic commands and stay stable for a while; record actual physical memory, clock, current, temperature, and failure logs. | If stuck on insufficient memory, first confirm whether it is really insufficient or configuration waste; if the target cannot be practical on 64MiB, switch to a dual-chip 128MiB scheme or keep Linux on Arty, and keep the hand-solder board as a self-made FPGA hardware achievement. Do not claim false success. |

On boot media, a separate decision is needed: H1's configuration flash only saves FPGA configuration, not equal to an x86 Linux disk. For the CPU to boot a kernel, either the implemented firmware receives it from serial or another debug channel and then jumps to the kernel, or the board has non-volatile media the CPU can read and that can hold the kernel plus initial ramdisk, e.g., large enough SPI NOR or later SD card. The existing CPU boot path and firmware capability do not yet cover this whole segment, so H2d can first use online download to prove Linux can run, but "auto-boot to Linux without a computer" needs another clearly counted stage, and cannot automatically hold when memory soldering is done.

Serial direction also needs a reminder: outputting boot log only needs the transmit direction, but entering commands after login needs a reliable receive direction and terminal software. Should check whether the existing core already has a usable receive channel; if currently only transmit is done, completing receive and interrupt or polling handling is additional software and RTL work, and cannot be automatically completed by soldering the board. This does not change the board-level scheme in this file.

### 4.4 Can add later, but not抢跑 in the first version

On-board voltage regulators, configuration flash, large data flash or SD card, case, PS/2 keyboard or USB, character-generator serial-to-display terminal etc. can all be done later. If only minimal bootable Linux is wanted, serial is already enough for observation, and display and keyboard are not necessary. After H2 Linux runs, add step by step according to need, and do not make the first version into an undbuggable big integration.

## 5. Board-level design and high-risk points

### 5.1 Board layers and layout

- H0 is a ready kit, does not require you to draw a high-speed board yourself.
- H1 and H2 recommend at least four layers, and H2 strongly does not recommend using two layers to save trouble for memory. Recommend top layer for main signals and components, adjacent solid ground plane for return, inner layer for power or split supply, bottom layer for few traces or ground. Specific board-fab stackup and impedance are taken from actual ordering rules.
- 0.5mm QFP and 0.8mm TSOP pads must use vendor-recommended footprints or verified libraries and print/zoom to check; do not use footprints of unknown origin. Pin 1 and chip polarity are marked prominently on silkscreen.
- Decouple each FPGA power pin nearby, do not only put one big capacitor at the board edge; leave measurement points and ground-clip points at the power entry and each rail. Try to make test points safely hookable, and avoid probe slips shorting adjacent pins.
- Place memory near the FPGA, route clock, address, and control in short groups, and data according to high-byte and low-byte with their respective masks; do not cross ground-plane splits under high-edge-rate signals. When there are many traces and vias, keeping return continuous matters more than blind length matching.
- Clock output and readback data must be chosen according to ECP5 pin capability and datasheet clock scheme, and do not assume any ordinary I/O can be a clock. Clock traces should avoid long stubs, and reserve series-resistor places if necessary; whether to populate is decided by simulation and measurement.
- The first formal board suggests about 100mm x 80mm, enough to fit 2.54mm headers and four-corner mounting holes; too large increases routing, too small is hard to rework; final size is decided by the user.

### 5.2 Power and power-up

- ECP5 core voltage is typically about 1.1V, datasheet recommended range about 1.045V to 1.155V; aux about 2.5V, recommended range about 2.375V to 2.625V; each I/O group is powered according to the selected standard, and SDRAM, JTAG, and configuration groups use a 3.3V-compatible voltage. Specific maximums, power-up reset, and power-down behavior are taken from the latest official datasheet and hardware checklist.
- When uncertain about multi-rail order, do not乱序 by feel. First debug with independent current-limited supplies, control power-up per official recommendation, and avoid driving current into interfaces when a rail is missing. All devices share ground but do not reverse power output positive and negative.
- When to add on-board regulators: H1 does not need to do it first; H2 if wanting to leave multi-channel bench supplies, must select after actual power estimate and measurement, leaving current and thermal margin, and adding power-enable and power-good monitoring. Switching-supply ripple and inductor layout done poorly will introduce hard-to-find intermittent faults, so do not treat it as the simplest step.
- SDRAM 3.3V and FPGA I/O group sharing the same voltage level does not mean they can be connected arbitrarily; must ensure FPGA I/O group voltage is set correctly and power sequence does not cause back-feeding; put decoupling near each chip power pin.

### 5.3 Memory timing and signal integrity

- The first-version target is not to run at the chip's nominal frequency. First choose a low and stable clock, do static timing analysis in the tool, and after board use an oscilloscope to verify SDRAM clock relative to command and address timing, read data sampling window, and setup/hold margin. Without an oscilloscope one can also use self-test and frequency-lowering to troubleshoot, but high-speed boundaries cannot be guessed.
- Output-clock-to-SDRAM trace delay, data round-trip delay from SDRAM back to FPGA, can both cause read errors at high speed. Clock initial-phase adjustment, output delay cells, or frequency lowering belong to controller and top-level timing design, and are decided by later implementation and measurement.
- Data lines do not all need to be length-matched to the memory clock, but intra-group skew should be within budget; address and control are also constrained by clock relative relationships. Do not copy DDR length-matching rules from the internet to single-data-rate SDRAM. Use tools and measurement.
- Bad memory typically shows as occasional bit flips, random errors at different addresses, errors after warming up, correct near refresh but data lost after a while. Tests must cover boundaries and readback after repeated refresh, and cannot just print "memory OK" once.

### 5.4 Download, boot, and levels

- JTAG only manages download and debug; ECP5 needs external non-volatile flash to load configuration by itself after power loss. First use JTAG to prove it can configure, then add flash; the flash must be a vendor-supported capacity and command set, 3.3V, SOIC-8 etc. easy-solder package, with pin definitions and pull-ups connected as required. Do not let the user buy the wrong flash first.
- External USB-serial modules must be 3.3V TTL levels and confirm pinout; traditional serial DB9 RS-232 positive/negative high swing can directly damage FPGA pins, and cannot be connected directly.
- Do not directly receive buttons or long external wires with FPGA pins without appropriate protection; add current-limiting resistors, debounce, and ESD protection as needed, and pay attention to ESD on debug ports.

### 5.5 Common hand-soldering pits

- Iron temperature insufficient or dwell too long: cold joints, icicles, lifted pads or chip thermal damage. Use temperature control, suitable tip, enough flux, and preheat practice to solve, do not rely on fierce pressure.
- Flux too much or too little: too little fails to wet and easily bridges, too much residue affects visual inspection and smokes when heated. Wash and re-inspect under magnification, and do not treat an uncleaned and unclear bridge as pass.
- Hot-air temperature or wind speed too high: blows parts away, blows away small R/C, even deforms plastic. Fix the board, use low wind speed, and practice first.
- Trusting multimeter continuity and then powering: continuity checks and observation can only reduce risk, and cannot guarantee the chip is not soldered backward or power is not shorted; first power still uses current limiting.
- Ignoring ESD and tool grounding: FPGA and DRAM are ESD-sensitive devices, operate only on a well-grounded mat and wrist strap, and store in ESD packaging when not in use.

## 6. Board and EDA tool suggestions

### 6.1 Software direction, not installed this time

| Purpose | Suggestion | Note |
|---|---|---|
| Schematic, footprint, board design | KiCad current stable version, open source and free; H0 does not need EDA, install and practice before H1 | Verify footprint dimensions and pin numbers yourself; do a simple board first to run the flow; after drawing do electrical-rule and spacing checks, and have a person or checklist recheck before prototyping |
| Board-level circuit simulation | Can use ngspice, LTspice etc. to assist analysis of power filtering, power-up transient, or decoupling; vendor IBIS models for later signal integrity | Beginners do not need to do complex simulation from the start; simulation models and board-fab stackup are authoritative, and if there is no model do not pretend to have simulated |
| Logic simulation | Continue using the project's existing available RTL simulation methods to verify controller and adaptation logic, can配 Verilator or Icarus etc. open-source tools, subject to actual support in the existing project | This file does not generate source, does not install tools; first do a behavioral model and self-test of the memory controller, then do timing/gate-level/board-level verification |
| General FPGA open-source flow | ECP5 has the Project Trellis bitstream database, with Yosys synthesis and nextpnr place-and-route, and tool and device support can be publicly found | Open-source tools have limited full-SystemVerilog support, and the current project uses SystemVerilog, which does not equal directly synthesizable; must actually try compiling or use a licensed vendor tool |
| Vendor FPGA tool | ECP5 corresponds to the Lattice Diamond flow, listed on the official product page and reference designs; official说明 has a free license option, and also a commercial license, and must check item by item which devices and functions the free version covers and the chosen 45F use | Free license is not unconditionally available for all functions or all devices; when to download, which version to install, is decided by the later responsible person, and this scheme does not install. Gowin standard-edition license and package support need to be confirmed first. |

Tool selection can start H0 without buying expensive simulators. Only install the target vendor tool when the selection gate requires synthesis. Do not first buy a pile of incompatible downloaders and dev boards.

### 6.2 Dev-board migration impact

Arty A7-100T's AMD Artix-7 is a BGA package, and its on-board DDR3L memory and Vivado flow cannot be directly moved to a hand-solder QFP board. If going the ECP5 hand-solder route, at least do:

1. Independent FPGA project: top level, clock input, reset synchronization, pin locations and level constraints, timing constraints, bitstream, and download are all redone. Pin numbers cannot be carried over from Arty.
2. Clock and primitive adaptation: clock generation, PLL, reset, I/O buffers, and tri-state buffers for bidirectional external-memory data pins may need vendor primitives or inference. Best placed in a separate board-level top and wrapper layer, keeping the CPU core vendor-agnostic.
3. Configuration reboot: Arty has on-board download circuit and management, self-made board must handle JTAG header, configuration mode, power sequence, flash burning, and auto-start yourself.
4. Memory path: Arty is ready on-board DDR3L with a vendor memory-interface scheme, and the controller logic occupies quite a lot of FPGA resources; hand-solder board H2 is a self-developed single-data-rate SDR controller. Protocol, physical layer, and tools are all different, so this is not "porting" the Arty decision over, but an independent module of another route. The Artix-7 synthesis report also cannot be treated as measured overhead of the new controller on ECP5.
5. Resource data: Vivado's report on Artix-7 is the evidence of main-line reality, but cannot replace the ECP5 synthesis and place-and-route report; the two chips' internal structures differ.
6. Source compatibility: current RTL is only simulation-verified, not yet synthesized. After changing vendor, the first step is to measure syntax and tool support, and may need to rewrite some SystemVerilog constructs for synthesis, but this round does not change RTL, and does not pre-judge difficulty. If open-source tools cannot carry it, then evaluate free or licensed vendor tool licenses.

Therefore, switching to ECP5 mainly affects board level, toolchain, and memory controller; try to keep the CPU core general-purpose. Do not change the CPU internal microarchitecture to accommodate hand-soldering. If the user is unwilling to leave AMD or unwilling to bear another toolchain, the hand-solder line only goes to practice boards or is shelved, and the Arty main line continues as usual, which is an acceptable degradation, not failure.

## 7. Risk ledger and fallback order

| Risk | Early identification | Prevention | Fallback after trigger |
|---|---|---|---|
| 44K LUT4 actually not enough or timing fails | Section 2.4 first gate, synthesize before buying chip | First run full synthesis and place-and-route on target device, leave real margin | Do not invest in H1; continue Arty; evaluate other exposed-pin schemes or later accept BGA assembly services |
| Gowin QFP or tool license falls through | Before procurement check latest original manual and authorized channels, measure tool license | Do not choose it as first-version first choice, do not buy chips or draw footprint first | Return to ECP5 route or temporarily not change vendor |
| Open-source or vendor tool cannot directly synthesize SystemVerilog | Try compiling existing source before synthesis | Keep core portable, write incompatibilities in measured report | Use compliant vendor tool or small-scale syntax adaptation; do not change architecture when untested |
| Hand-solder bridges or ruins QFP/TSOP | H0 repeated practice, magnifier-check every board | Practice 0.5mm first, prepare braid/hot air/spare parts, H1 first uses cheap peripherals | Rework, replace chip, respin small board; ruining a practice board is not project failure |
| Power miswire, overvoltage, or back-feed burns chip | Current-limited supply, clear marking, measure rails before power, prevent back-feed | Multi-rail independent current limiting, do not plug/unplug when powered, use ESD | Immediately power off and find cause, do not repeatedly try; repair or respin board, record lesson |
| SDR controller or board-level timing cannot be tuned | Simulate first then board, H2b specific test | Start at low frequency, test points complete, reserve series-resistor and clock-adjustment space | Lower frequency, adjust phase and drive, fix timing; if still failing respin or stay at H1 |
| 64MiB cannot run target Linux | Early evaluate with real candidate kernel and minimal userland, look at actual logs | Only promise custom tiny system; control kernel configuration and userland size | First optimize and trim; if not up to target switch to dual-chip 128MiB or keep Linux on Arty |
| Time or budget stretched by hand-solder line | Stage investment, do not buy expensive parts all at once | H0/H1 can bear failure, main line and hand-solder line parallel; reconfirm package before ordering | Downgrade hand-solder line to self-made FPGA learning board, main line priority, do not continue加码 due to sunk cost |

## 8. A few choices the user must decide

Only four items. The first two decide whether to continue design, the third decides memory and software target, the fourth decides the first batch of board investment and bench cost.

1. Agree to evaluate and prepare the hand-solder board provisionally as Lattice ECP5 LFE5U-45F TQFP144, i.e., accept changing to a vendor other than AMD for hand-soldering, but first do not buy the FPGA chip, and decide board investment after the existing RTL's target synthesis result comes out. If insisting on AMD or wanting to bet on Gowin now, say so directly, and the route and risk must change.
2. Accept the first version as "self-made board circuit and controller + purchasing purchasable SDR SDRAM chips from manufacturer or authorized channels"; recommend first a single 16-bit 512Mbit i.e. 64MiB, and leave 128MiB dual-chip for phase two of a more practical Linux. This is confirming the self-made boundary, not requiring ordering chips today.
3. Is the first-version Linux target accepted as "custom tiny kernel + tiny userland, no graphics, no desktop, serial only, initially allowing image loaded from a computer to boot"; or require day-one offline auto-boot, or even run a more complete distribution. The latter needs higher memory and extra boot storage, and the route and schedule differ.
4. Choose tool budget tomorrow as A entry-level enough, B recommended solid, or C ample, and whether later board size can first be done as a small board about 100mm x 80mm. Recommend B-tier iron/supply/smoke/magnifier inspection, with hot air as rework configuration; H0 practice boards and tools can be ordered now, and all chips, crystals, flash, and downloaders are said after the model gate passes.

Recommended default combination is: 1 accept provisional ECP5 and wait for synthesis gate; 2 accept commodity chips and single-chip 64MiB first version; 3 accept custom tiny system, serial, boot media as a clear increment; 4 B-tier tools and buy practice boards first. If the user does not change the default, H0 and resource evaluation can still proceed.

## 9. Sources and verification boundaries

Verification dates are all 2026-12-18. Official vendor pages and device data are authoritative, distributor pages only as auxiliary evidence that industrial-grade packages are still on sale; do not cite price, inventory, or lead time.

1. Lattice official ECP5/ECP5-5G product page: family LUT, memory, multiplier, PLL, and package table, and datasheet, hardware checklist, pinout file, configuration and memory user-guide index. https://www.latticesemi.com/en/Products/FPGAandCPLD/ECP5
2. DigiKey's Lattice LFE5U-45F TQFP144 public product listing, used to check that the quad exposed 144-pin part is indeed listed in stock and on sale, showing 98 I/O, about 44K logic elements, about 1.99Mb total memory. Only as availability evidence, do not copy online inventory or price. https://www.digikey.sg/zh/products/detail/lattice-semiconductor-corporation/LFE5U-45F-6TG144C/18138924
3. Lattice official Diamond product and license page: vendor flow used by ECP5, has free and commercial license options, specific device and function coverage must be checked item by item. https://www.latticesemi.com/Products/DesignSoftwareAndIP/FPGAandLDS/LatticeDiamond
4. YosysHQ Project Trellis open-source bitstream database and tool repo, can see LFE5U-45F data and a database commit containing TQFP144 package. https://github.com/YosysHQ/prjtrellis and https://github.com/YosysHQ/prjtrellis-db
5. Gowin official Arora II FPGA product page: GW2A and GW2AR-18 resources and package list. https://www.gowinsemi.com/en/product/arora-ii-fpga/
6. Gowin official documentation index: shows GW2AR datasheet DS226 latest version 2.7E, dated 31/07/2026, and pinout-manual versions; latest full text not successfully read this time. https://www.gowinsemi.com/en/document/main/product/38/?support_search=&type=version&order=DESC&page=1
7. Old-version Gowin GW2AR datasheet DS226 2.3E external hosted copy, this time read revision summary via public search index: the 2.2E version dated 2023-02-27 removed GW2AR-18 LQ144 and LQ176 packages. Direct download unsuccessful, procurement must be based on the latest original version. https://alcom.be/uploads/DS226-2.3E_GW2AR-series-of-FPGA-Products-Data-Sheet.pdf
8. Gowin GW2AR-18 pinout manual Japanese version public file, this time saw via search summary that the revision record shows the 1.7J version dated 2023-03-10 deleted LQ176 and LQ144; full text not read page by page, only as package-change risk evidence. https://www.gowinsemi.com/upload/database_doc/1850/document_ja/64a298b36b9ee.pdf?_file=database_doc%2F1850%2Fdocument_ja%2F64a298b36b9ee.pdf
9. Sipeed-maintained Gowin Tang series IDE installation instructions: standard edition requires license, education edition is license-free but only supports limited models, page notes update date. Belongs to vendor-partner board ecosystem documentation, not a Gowin license legal guarantee, only used to提示 risk. https://wiki.sipeed.com/hardware/en/tang/common-doc/get_started/install-the-ide.html
10. Alliance Memory official AS4C32M16SB product page: 512Mbit, 32M x 16, TSOP II 54-pin, lists -6TIN etc. part numbers. https://www.alliancememory.com/as4c32m16sb/
11. Alliance Memory official AS4C32M16SC product page: 512Mbit, 32M x 16, 54-pin TSOP II, lists -7TIN etc. https://www.alliancememory.com/as4c32m16sc/
12. Alliance Memory official synchronous DRAM product overview: lists 3.3V-powered AS4C32M16SB/SC etc. series, 54-pin TSOP II package, and says there are models replacing old Micron SDR SDRAM. Specific voltage tolerances, CAS latency, and timing are taken from the latest datasheet of the corresponding original part number, and download the full version to check before procurement. https://www.alliancememory.com/product/synchronous-drams/
13. Micron old part MT48LC32M16A2P original page marked Obsolete, shows similar old SDR SDRAM has end-of-life risk, and old models should not be stocked arbitrarily. https://sg.micron.com/products/obsolete/obsolete-sdram/part-catalog/part-detail/mt48lc32m16a2p-75-c
14. ECP5 official datasheet public excerpt: core 1.1V, aux 2.5V, configuration and JTAG group I/O power and power-up reset说明; before procurement and drawing must download official latest FPGA-DS-02012 and FPGA-TN-02038 originals and check item by item. This file does not replace the original datasheet.
15. Alpine Linux community-maintained official wiki hardware requirements page, x86 table lists boot 96MB, install 128MB, same page notes numbers are still being organized, and x86 port requires CMOV and SSE2. Used to show 64MiB is below the general magnitude of mainstream distributions, not a negation of custom Tiny kernel, and does not mean the Xingli core satisfies its instruction requirements. https://wiki.alpinelinux.org/wiki/Requirements
16. Linux kernel mailing list 2013 historical discussion: developers in that thread talked about the 5MiB, 8MiB to 16MiB memory magnitude of a minimal x86 32-bit kernel. Only as background that the kernel itself can be very small, not modern kernel test data, and does not mean this CPU is verified. https://lkml.org/lkml/2013/3/6/523
17. Assembly and ESD general reference: IPC J-STD-001 for requirements of electrical and electronic soldered assemblies, ANSI/ESD S20.20 for ESD control programs. This file does not give the full standard text, operational thresholds are engineering suggestions, not certification training.
18. Digilent Arty A7 reference manual: on-board 256MB DDR3L and 16MB serial flash and pin connections; AMD 7-series memory-interface scheme data shows it is a Vivado-generated interface core, needs to occupy programmable logic resources, and cannot assume Artix-7 has a logic-overhead-free hard controller that can be directly copied to ECP5. https://digilent.com/reference/programmable-logic/arty-a7/reference-manual and https://docs.amd.com/api/khub/documents/7b4Th7H78dnaWvBcej5x4g/content

## 10. Glossary

- FPGA: programmable logic chip; the "processor chip" of the hand-solder first version is the circuit configured inside it, not a custom tape-out.
- LUT4: four-input look-up table, roughly measuring FPGA logic capacity; 4K is about four thousand.
- BRAM/block memory: small blocks inside FPGA specifically for memory; this file lists in kilobits Kb or megabits Mb, 8 bits per byte.
- PLL: phase-locked loop, used to stabilize clock and generate different frequencies.
- I/O/pin: chip-to-board connection pins; user I/O refers to pins usable for signals, not including or different from power pins, depending on the table's basis.
- QFP/LQFP/TQFP: flat package with exposed pins on all four sides, this scheme only selects actual solderable 0.5mm-pitch parts.
- TSOP: memory package with fine exposed pins on two sides, this scheme candidate is 54-pin, 0.8mm pitch.
- JTAG: download and boundary-scan debug interface; chip still needs non-volatile flash to restore configuration after power loss.
- SDR SDRAM: single-data-rate synchronous dynamic RAM, transfers data once per clock edge; needs initialization and periodic refresh, more complex than static memory but larger capacity.
- Current-limited supply: bench supply that can set both output voltage and maximum output current; limits current on power anomaly, reducing board-burn risk.

## 手焊自研主板路线: 从练习板到最小自研 x86 电脑 (中文)

版本: v0.2, 2026-12-18. 状态: 方案研究与采购门槛, 未安装软件, 未购买器件, 未综合 RTL, 未画板, 未打样, 未实测. 下文性能, 容量结论和良率都必须由后续样机验证, 不是承诺.

配套清单: `docs/hand_solder_shopping_list.md` 是明天可以先下单的工具, 耗材和练习板清单. 本文件解释为什么这样选, 以及板子怎么做, 怎么验收, 哪里可能失败.

## 0. 先给结论

用户今晚先把方向从"买现成主板和内存"改成"自己手搓主板", 最后明确"自己焊". 因此本方案只研究自己动手能焊的外露引脚方案, 不改 CPU 的 RTL, 不改 Arty A7-100T 主验证线已定的做法. 手焊线是和 Arty 并行的硬件练习与第二落地路线, 不是今晚就替代 Arty.

推荐路线分三步:

| 阶段 | 做什么 | 主要目的 | 过关才做下一步 | 失败怎么办 |
|---|---|---|---|---|
| H0 练习 | 先焊低价, 低压, 可见的小板: 基础贴片和小外形芯片套件, 再焊 0.5mm 间距四边引脚套件 | 学会拿刀头或马蹄头拖焊, 用助焊剂和吸锡带修桥连, 用放大镜检验, 用限流电源首次上电 | 至少两块板通过目检, 通断检查, 限流上电和功能可见; 不拿 FPGA 当试验品 | 吸锡带返修重练; 焊坏就丢练习板, 继续练到稳定 |
| H1 最小点亮板 | 自制小板, 只装一颗手焊 FPGA, 配时钟, 下载口, 串口排针, LED, 测试点和基本去耦; 暂时不装外部主存 | 证明自己画的小板能安全上电, 能下载程序, 能产生时钟并持续报告"活着" | 在限流电源下各电源轨正确; 下载器认出芯片并配置成功; 不接 CPU 的测试程序也能让 LED 闪烁, 串口连续发心跳; 接 CPU 后再跑通最小自检 | 先修桥连和电源; 板子烧坏或修不好就修板或重投一版, 不带病加内存 |
| H2 带内存主板 | 在 H1 基础上加一颗带外露引脚的同步动态内存, 自研内存控制器和自动刷新; 之后逐步接上星璃核和最小 Linux | 先证明内存每个地址都能可靠读写, 再证明 CPU 能用它跑程序, 最后尝试串口终端进入最小 Linux | 内存专项测试通过; CPU 自检通过; 适配后的内核和最小用户态真正启动; 记录实际容量, 时钟, 功耗和温度 | 内存不稳先降频和修时序, 仍不行就退回 H1 当自制 FPGA 板保留; Linux 继续在 Arty 主线推进, 不阻塞整体 |

一句话版本: 首版不是"手焊一颗高性能电脑", 而是先手焊一块能自己上电, 自己跑起来的小 FPGA 板, 再接 64MiB 可采购颗粒的自研内存子系统. FPGA 核先以软核焊在自研板上, 不是先去流片做 CPU 专用芯片; 内存是自己选颗粒, 画内存条/内存电路, 写控制器, 不是在家造 DRAM 晶圆.

## 1. 路线边界与两条线的关系

### 1.1 自制能覆盖到哪一层

- 能自制: 主板印刷电路板设计, 选可买的 FPGA 和内存芯片, 自己焊外露引脚, 写板级顶层和内存控制器, 做电源与测试点, 以后再做外壳和键盘等.
- 芯片仍来自工厂: 在家造 DRAM 存储单元和先进封装不现实; 手焊只是把买来的芯片装到自己设计的板子上. 同理, 首版处理器是 FPGA 内部的可编程逻辑, 不是自制的硅片.
- 自制内存子系统包括: 内存颗粒选型, 主板上的内存布线, 去耦, 3.3V 供电和测试点, 以及 FPGA 内的初始化, 读写, 刷新, 时序控制. 本方案首版把颗粒直接焊在母板上, 不先做独立内存条; 独立插槽/内存条是以后的事, 连接器和插拔可靠性反而增加首版变量.
- 不碰球脚直焊: 球栅阵列(焊接点藏在芯片底部, 简称 BGA)需要钢网, 锡膏, 回流炉或较专业的热风/红外返修技巧, 不适合作为自己动手的第一条路线. 本方案 H0 到 H2 的所有芯片都选外露引脚封装.

### 1.2 Arty A7-100T 主线继续做什么

Arty A7-100T 仍是 CPU 功能, 固件和最小 Linux 的主验证平台. 理由不变:

- 它的芯片是 AMD Artix-7 系列的球脚封装, 现有板子已经解决高速内存和供电布线, 有板载内存和厂商 Vivado 工具提供的成熟存储接口方案, 可以把精力先放在星璃核, 固件和启动过程.
- 它负责把取指, 寻址, 486/Pentium 初期所需保护模式等逐段做通, 并给出真实综合后的查找表, 存储器, 触发器, 时钟余量和功耗数据. 这些结果目前都没有, 不能把规划估算当实测.
- 手焊线不要求 CPU 明天就绪. 即使星璃核尚未跑通 Linux, H0 和 H1 也可以用独立测试程序验证手工板和焊接. 等 CPU 和内存两件事都成熟再合流.

本文件不推翻 Arty 主线的存储决定: Arty 继续用板载内存及其厂商控制器; 下面自研单倍速率同步动态内存(SDR SDRAM)控制器是另一条手焊硬件的独立工作包, 只服务于自制主板, 不强行塞回 Arty 主线.

### 1.3 手焊线需要的额外工作

1. 板级硬件: 原理图, 封装, 布局布线, 采购, 手焊, 上电, 硬件调试.
2. FPGA 适配: 选新厂商后重做工程, 时钟, 管脚约束, 下载与配置流程.
3. 新内存控制器: 读写命令, 初始化, 刷新, 字节拼接. 这是独立于 CPU 的模块, 需单独验证; 不修改 CPU 指令执行实现.
4. 软件和固件: 首版若只有串口, 交互终端需要接收方向也工作; 可独立启动则需要把内核和最小用户态放进板子能读取的非易失存储或由上位机加载. 硬件焊好不等于 Linux 自动能启动.

## 2. 哪些 FPGA 真的能手焊, 资源是否够

### 2.1 需求口径

规划估算, 不是实测: 当前架构和微架构文档给星璃核加基础片上系统留的余量为大约 2 万到 3 万个四输入查找表(简称 LUT4), 约 4 千到 7 千个触发器, 0.25 到 0.55Mb 片上块存储, 硬乘法器不是必需. 这个上限包含蓝图中的取指缓存等设计, 当前已落地的串行状态机可能更小, 但尚未综合, 必须两边都靠实测收口.

硬约束比资源更先决定可行性:

1. 封装必须是四边或两边外露引脚, 引脚间距对烙铁拖焊和热风返修现实: 0.5mm 四边引脚已是练习上限; 带底部散热焊盘的超薄四边封装不算简单的拖焊封装.
2. 必须查到具体厂商料号在售或至少可经授权渠道获得, 数据手册和管脚资料齐全. 只有宣传页表格而没有当前量产封装, 不能作为明天买片的依据.
3. 同一颗芯片要同时满足逻辑, 片上存储, 时钟资源和引脚数; 只有逻辑多但全是球脚没有用, 只有引脚好焊但存储差也不稳妥.

### 2.2 候选对照

以下为 2026-12-18 查到的公开资料, 官方厂商页面为主, 不引用库存和报价.

| 候选 | 可手焊封装与资料 | 逻辑和存储资源 | 对星璃核整机路线的判断 |
|---|---|---|---|
| Lattice(莱迪斯) ECP5 系列 LFE5U-45F | TQFP144, 20mm x 20mm, 0.5mm 引脚间距, 四边外露引脚, 98 个用户可用输入输出口. 官方产品页和大型分销商公开产品页都能查到 45F 的 144 脚型号, 后者标注有货. | 44K LUT4, 108 个 18Kb 系统存储块共 1944Kb, 351Kb 分布式存储, 72 个 18x18 乘法器, 4 个锁相环. 官方页面未在本次核对中列出触发器总数, 设计前必须从完整数据手册和实测综合报告补齐. | 暂列首选手焊候选. 逻辑上限约为 3 万估算的 1.47 倍, 块存储是估算上限 0.55Mb 的约 3.5 倍, 名义余量够而且引脚比同类多. 只是条件性通过, 尚未综合, 没有实测, 未下单. |
| Gowin(高云) GW2AR-18 的 QFP 宣称封装 | 官方英文产品页当前列 LQ144 和 EQ144, 均为 20mm x 20mm, 0.5mm 间距, 120 个用户输入输出; 另有 LQ176/EQ176 为 0.4mm 间距 140 个输入输出; QN88 为 0.4mm 间距仅 66 个输入输出且有底部焊盘. 文档自相矛盾见下文. | 20,736 LUT4, 15,552 触发器, 828Kb 块存储, 46 个存储块, 48 个 18x18 乘法器, 4 个锁相环. 块存储换算约 103.5KiB. 官方页面还宣传该系列集成 64Mbit 或 128Mbit 存储, 但封装对应关系必须以最新数据手册为准. | 不推荐作首版主力. 20.7K LUT4 落在估算 20K 到 30K 的下沿, 828Kb 块存储低于 0.6Mb 到 1Mb 的选板目标线, 对带缓存的最小系统没有余量. 只有针对该片实测综合证明顺利装下且官方书面确认可买的纯外露引脚封装, 才作降级备选. |
| Gowin GW2A-55 | 54,720 LUT4 等资源看似充足, 但官方封装表全是球脚或底部焊盘阵列, 没有适合本路线的四边外露引脚封装. | 资源不是问题, 封装是硬阻塞. | 本手焊路线直接排除. 若以后愿意用钢网回流或买贴片服务, 再另议, 不属于自己焊首版. |
| Lattice ECP5 LFE5U-25F, LFE5U-85F | 25F 可能有相近封装, 但资源更少; 本次没有找到 85F 在售的 144 脚外露封装型号, 不能假设有. | 25F 为 24K LUT4, 56 个存储块约 1008Kb; 85F 为 84K LUT4 但需球脚高容量封装. | 25F 对估算上限太紧, 不优先. 85F 没有确认的手焊料号, 不能当后备捷径. |
| Intel/Altera Cyclone IV E 等老系列四边引脚器件 | 部分入门型号有四边扁平封装, 但公开资源约两万多逻辑单元, 片上存储低于 0.6Mb 门槛, 很多封装也带底部散热焊盘; 老系列工具和长期供货要单独核实. | 逻辑和存储处在估算下沿或以下. | 只作后备调研, 不作首版首选, 避免为了手焊换一个资源更紧且工具更老的平台. |

### 2.3 高云的封装矛盾必须说清

本次检索到三类互相不一致的官方或厂商生态信息:

- 高云英文产品页在 2026-12-18 仍列 GW2AR-18 的 LQ144, EQ144, LQ176, EQ176 等封装, 参数是 20,736 LUT4.
- 公开检索索引展示的 DS226 数据手册 2.3E 版修订记录写明 2023-02-27 的 2.2E 版已移除 GW2AR-18 的 LQ144 和 LQ176. 官方日文版引脚手册的检索摘要也显示 2023-03-10 的 1.7J 版删除了 LQ176 和 LQ144. 高云文档索引则显示最新数据手册是 DS226 2.7E, 日期 2026-07-31, 但本次没有成功读取其完整正文来确认后来是否重新增加这些封装.
- 厂商合作方 Sipeed 的板卡文档说明, 高云标准版需申请许可证, 教育版免许可但支持芯片型号很少; 其 2026-11-19 更新的页面列出教育版支持 GW2AR-LV18QN88C8/I7 等, 并不是任意 EQ144/LQ144 都能免许可使用. 这会影响自行画 QFP 板的工具授权, 需要向厂商核实, 不能默认免费.

结论不是断言高云 QFP 一定停产, 而是: 截至查证日不能确认一款资源足够且稳定可买的 GW2AR-18 纯外露引脚封装. 所以只把它列为有条件的备选, 不把它作为第一版板子的主要押注. 若用户坚持高云, 先解决封装和工具授权两个问题再画板.

### 2.4 ECP5-45F 为什么只是"暂定首选"

需要通过四道闸门才能称为选定:

1. 目标工具能读入当前 SystemVerilog 源码并通过综合. 当前没有任何厂商综合报告. 用目标器件跑完整的现有核心加基础片上系统, 记录真实资源占用和时序; 若目标频率失败, 允许先优化再判断, 但验收是实际报告, 不是估算.
2. 真实可购买料号确认. 需从官方和授权渠道确认 TQFP144 工业/商业型号的当前状态, 交付周期和完整数据手册, 而不是只见旧页面.
3. 管脚预算通过. 单颗 16 位 SDRAM 约需 39 根信号线, 加串口, 复位, LED, 时钟和配置等, 看起来在 98 个用户输入输出内, 但电源脚, 专用配置脚, 可用时钟脚和每个管脚所处电压组必须逐脚核对官方管脚表. 本方案不凭数字拍板具体管脚.
4. 功耗和温度门槛. 最终设计在工具里估算功耗, 再在样机上实测; 1.1V 核心, 2.5V 辅助和 3.3V 接口的电流决定电源和散热, 现在没有实测值.

资源上 44K LUT4 相对 30K 的规划上限多出约 14K, 即芯片总逻辑的约 32%, 或相当于估算上限的约 47%. 这不是宽松余量, 因为以后还要加内存控制器, 调试逻辑和可能的缓存. 如果最终要加大量外设或者时序导致资源膨胀, 这块 QFP 可能不够, 到时应诚实转入球脚封装或其他方案, 而不是硬塞或偷偷删功能.

## 3. 外部主存怎么选: 先点亮, 再接可采购的同步动态内存

### 3.1 先分清容量单位

1 字节等于 8 位. 512Mbit 等于 64MiB, 即约 67.1 百万字节; 厂商标的 512Mb 是每个 32M 字乘 16 位. 以下统一把存储容量写成 MiB 或 KiB.

### 3.2 片内小存储只够点亮

- ECP5-45F 的块存储共 1944Kb, 换算约 243KiB, 另有分布式小存储约 44KiB, 但分布式资源不适合当连续主存整块统计. 这些块存储甚至略少于 256KiB, 放现代 Linux 内核和用户态远远不够.
- 所以 H1 用片内存储只做小测试程序, 时钟分频, LED 和串口心跳, 验证板子活着. 不承诺片内跑完整系统, 更不承诺片内跑 Linux.
- 高云 GW2AR-18 的 828Kb 块存储约 103.5KiB, 更少. 官方宣传的内部集成存储即使某些封装真能买到, 最多 64Mbit 即 8MiB 或 128Mbit 即 16MiB; 8MiB 对现代通用 Linux 也太紧, 且属于同一封装内硬资源, 受厂商控制器和具体型号供货限制, 首版不算它.

### 3.3 带引脚同步动态内存的首选

公开资料可核验的候选是 Alliance Memory 的 AS4C32M16SB 系列: 512Mbit 单倍速率同步动态内存, 组织为 8M x 16 位 x 4 个存储体, 总容量 32M x 16 位即 64MiB; 54 脚 TSOP II 塑料封装, 引脚外露, 0.8mm 引脚间距, 约 400mil 宽. 单颗 3.3V 供电, 允许电压范围约 3.0V 到 3.6V, LVTTL 兼容输入输出, 支持 CAS 延迟 2 或 3, 自动刷新和自刷新. 官方页面列出的型号包括普通商用和工业级, 速度等级有 143MHz 和 166MHz 资料. 另有官方 AS4C32M16SC 页面列 512Mbit, 32M x 16, TSOP II 的型号; 两系列具体料号和供货状态须在采购前向原厂或授权渠道复核.

重要区别: 芯片标称可到 143MHz 或 166MHz 是器件上限, 不是我们首版能达到的速度. 第一版必须从较低频率, 单次读写做起, 最终频率由控制器时序, 板级信号完整性和实测波形共同决定. 本文件不给出的性能数字, 也不拿速度上限当承诺.

为什么暂选它:

- 外露引脚 0.8mm 间距比 0.5mm 四边封装更容易用烙铁和热风处理, 又比球脚内存现实得多.
- 3.3V 单电源和 LVTTL 电平与主流 FPGA 的 3.3V 接口组兼容, 无需电源转换或专用阻抗匹配网络.
- 单颗就提供 64MiB, 不像早期小容量方案只有 8MiB 或 16MiB, 给裁剪后的最小 Linux 留出合理目标空间, 又只用一颗颗粒, 较少布线风险.
- 生命周期而非性能才是最大隐患. 同类过去常见型号已可在原厂页面查到停产标记, 因此选当前官方列表中的在售系列, 并在正式下单时再次核对. 本文件不写库存, 价格, 交期, 具体可买数量; 今天也不能仅凭本文件下单内存.

封装要点: TSOP 的引脚在两侧, 焊接相对容易, 但引脚细而薄, 受热和撬动易翘起焊盘. 练习时应先掌握细间距 QFP 拖焊和焊后吸锡带清理, 再焊内存; 不建议在未练习前拆焊内存.

### 3.4 几种内存路线的取舍

| 路线 | 容量 | 手焊难度 | 控制器和布线 | 结论 |
|---|---|---|---|---|
| 只用 FPGA 片内块存储 | 约 243KiB 以内 | 最低, 无需外部内存 | 现有片上资源即可做小测试 | H1 点亮用; 不能跑实用 Linux |
| 单颗 16 位 512Mbit SDR SDRAM, TSOP54, 3.3V | 64MiB | 中等, 比 QFP144 简单 | 自研或移植并重验 SDR 控制器; 数据线只有 16 位, CPU 每次 32 位访问拆为两个 16 位节拍; 时钟和数据时序要分析 | 推荐 H2 目标路线; 容量和引脚较平衡 |
| 两颗 16 位 512Mbit SDR SDRAM 并联成 32 位 | 128MiB | 较难, 两颗细间距芯片且焊坏一颗损失大 | 一次访问 32 位效率更高, 但数据线多 16 根, 控制掩码和电源去耦更多, 需新的时序分析 | 以后想给更完整 Linux 留更大空间时的升级, 不作首版 |
| 异步静态随机存取内存(SRAM) | 常见单颗只有几 MiB 级, 比 SDRAM 小很多 | 外露引脚也可, 但容量小, 老货难找 | 接口简单, 不需刷新, 但做不了最终主存 | 只可当可选教学桥梁, 不推荐另买, 因不能达到 Linux 目标 |
| 高云封装内自带存储 | 最多 8MiB 或 16MiB 视型号 | 无需另焊内存 | 受具体型号, 厂商存储控制器和使用文档约束 | 容量太紧且可得性未清, 不作首版主存 |
| DDR3L 或更高带宽球脚内存 | 容量大 | BGA 球脚, 不适合自己焊 | 高速布线, 阻抗, 端接, 时序和电源完整性门槛远高于本路线 | 手焊首版排除, 留给以后贴片打样或 Arty 主线 |

### 3.5 地址空间够不够, 和当前 32MB 设定是什么关系

- 32 位 x86 的线性物理地址空间上限是 4GiB. 64MiB 只占其中很小一部分, 地址位宽不是问题; 真正的问题是控制器是否译码正确, 固件是否把可用内存范围告诉内核, 以及 Linux 内核配置能否在这么小的物理内存上工作.
- 按本项目目前公开的 32MiB 主存设定, 64MiB 硬件有足够空间: 初期可以只让固件使用和报告低 32MiB, 或把可用范围限制在 32MiB 做对照, 硬件仍能继续用到更多. 以后扩到 64MiB 需要同时核对内存控制器地址行数, 地址译码, 启动参数和内核配置; 这是后续固件和接口工作. 本结论只面向新整机, 不要求现有 CPU 内核代码绑定 32MiB, 也不拿现有 z86 实现细节当硬件前提.
- 64MiB 是降低首版难度的起点, 不是永远的上限. 若首版内存子系统稳定, 二期可以用两颗同样颗粒扩到 128MiB 和 32 位数据宽, 但要重新评估控制器, 引脚, 电源和信号完整性.

### 3.6 64MiB 能跑 Linux 吗, 必须如实说

- 对主流完整发行版, 结论偏保守: Alpine Linux 社区维护的官方 wiki 要求页把 x86 启动内存列为 96MB, 安装为 128MB; 该页自己标注这些数字仍在整理, 因此只借它看通用发行版的量级, 不当成硬性标准. 该 x86 端口还要求处理器至少有 CMOV 和 SSE2 等较新的指令, 星璃核即使内存足够也未必满足, 所以这里不是说它可以原样安装 Alpine. 常见 32 位桌面或无界面发行版推荐值还更高, 因此 64MiB 不适合直接套用现成通用发行版并期望舒适运行, 更不能指望图形桌面.
- 对专门裁剪的最小系统, 64MiB 是有希望的目标: 只保留必需驱动的小内核, 加 BusyBox 或类似极小用户态, 内嵌只读初始内存盘, 无桌面, 无网络桌面服务, 仅串口控制台. 内核本身可以很小, 但现代内核功能, 调试信息和文件缓存会吃内存; 可行性必须等针对星璃核的真实适配内核跑过后实测, 目前不能对外说已经足够.
- H2 的 Linux 验收不是"看到内核解压"就算成功, 要进入用户态 shell 并运行几条基本命令, 记录内核日志中实际识别到的物理内存, 进程内存和是否频繁内存不足. 如果目标改成"能在普通发行版里日常用", 64MiB 不够, 应直接规划 128MiB 或更高容量路线, 而不是硬撑.

### 3.7 自研 SDR 控制器到底难在哪里

同步动态内存不是接几根线就会用. 控制器至少要做:

1. 上电等待稳定, 预充电所有存储体, 按要求做若干次自动刷新, 配置模式寄存器, 例如 CAS 延迟和突发长度.
2. 把 CPU 的读写请求变换为激活行, 给列地址, 读或写, 预充电命令; 处理行冲突, 不能同时写给多个体.
3. 周期性自动刷新并跟踪刷新间隔; 初始化后, 刷新不能只靠软件记得做.
4. 读写延迟固定, 读数据晚若干拍回来; 写要生成正确的字节掩码; 16 位颗粒要按 CPU 字节选址拆成低半字或高半字, 32 位写要拆两个连续节拍. 对 CPU 的总线接口应保持简单, 等数据处理好再应答.
5. 引脚时序必须满足 tRCD, tRP, tRAS, tRFC, CAS 延迟和建立保持时间; 数据采样要考虑输出延迟, 时钟走线, 板级 skew 和输入延迟. 这些符号和具体数值以 Alliance 数据手册和 ECP5 时序资料为准, 不在这里拍数字.
6. 上板前仿真包含初始化和刷新的完整控制器, 上板后先独立跑内存测试. 出错时先降频, 查焊接和电源, 再用示波器查时钟/控制/数据相对关系. 把错误归因于 CPU 之前先证明内存子系统自身正确.

这是手焊路线新增的主要研发工作量, 可能比焊板更花时间. 现有 Arty 主线不为它停下; 手焊板即使 CPU 尚未完成, 也可以用独立测试图像验证内存.

## 4. 分阶段路线, 工具和验收

### 4.1 H0: 焊接练习和上电习惯

目标是低风险地犯错. 建议两块独立小套件, 通过 5V 或 3.3V 直流输入, 台式可调限流电源供电, 不从市电直接取电, 不选带开关电源或热板的主板套件.

| 练习 | 内容 | 过关门槛 | 失败回退 |
|---|---|---|---|
| H0A 基础焊接 | 一套普通贴片电阻电容, 发光二极管和小外形有引脚芯片的练习板, 有原理图, 丝印和排针测试点; 练贴片, 极性, 助焊剂用量和吸锡带 | 焊点有光泽和合适锡量, 无桥连; 按原理图测通断正确; 焊接面无明显未熔锡珠和烧伤; 限流电源下发光正常, 电流符合套件说明 | 冷焊或桥连用助焊剂和吸锡带返修; 焊盘损坏就换板或换练习件, 不把带疑问的手法带到主芯片 |
| H0B 细间距四边引脚 | 一套真正的 QFP/LQFP, 四边外露引脚, 0.5mm 间距, 常见如 LQFP48 规模, 有 LED, 测试点或可运行测试; 先对四个角和相邻引脚练习对位, 拖焊, 吸锡带清理 | 在 10 倍以上放大或手机微距下相邻引脚无桥连; 按套件原理图测通断和功能; 连续两块可重复做到; 第一块允许失败 | 吸锡带清桥, 热风辅助拆件, 洗板后重检; 连练习片都反复失败时, 先增加练习板数量, 不急着给贵芯片动刀 |

工具底线: 接地温控烙铁, 合适刀头或马蹄头, 无铅焊锡和免清洗助焊剂凝胶, 吸锡带, 防静电手镊, 放大镜, 万用表, 可调限流电源, 通风和活性炭排烟, 防静电手环及台垫. 热风台不是 H0 绝对必需, 但返修方便; 预算允许就选正规数显温控产品. 含铅锡熔点低更好润湿但把铅带进家里, 家用默认无铅, 两种锡的烟都必须排走. 明细见配套采购清单.

### 4.2 H1: 第一块最小点亮板

H1 是真正第一次自己画并焊 FPGA 的自制板, 但不加外部内存, 不要求 CPU 此刻能启动 Linux. 它用一片已完成焊接的 Lattice ECP5 LFE5U-45F TQFP144 作为暂定目标, 最终以下单前闸门结果为准. 如果 ECP5 资源闸门失败或工具无法综合, 先不投 H1, 继续 H0 和 Arty 主线.

板级最小配置建议:

| 模块 | 首版做法 | 为什么 |
|---|---|---|
| FPGA | 一颗 ECP5 LFE5U-45F TQFP144, 0.5mm 四边外露引脚, 直焊 | 暂定资源最稳的外露引脚候选; 第一块板先买可承担失败风险的量, 不堆贵器件 |
| FPGA 电源 | 不先做复杂板载电源; 用多路独立可调限流台式电源提供核心约 1.1V, 辅助约 2.5V, 接口 3.3V; 板上放去耦电容和每轨测试点. 精确容差, 上电时序和复位阈值以 ECP5 数据手册和硬件检查清单为准. | ECP5 是多电源轨 SRAM 型器件, 首次通电用现成限流源便于逐轨限流和排查, 避免一边学画开关电源一边拿唯一 FPGA 试错. H1 不要求脱离实验台独立开机. |
| 去耦 | 每个电源引脚附近放数据手册建议的陶瓷去耦, 每个轨有适当大容量电容; 具体数量和容值按官方推荐与电源完整性复核 | 只凭经验少放电容会造成配置或运行不稳, 但也不必盲抄其他板子的物料清单 |
| 时钟和复位 | 预留有源 3.3V 振荡器位置或 2.54mm 时钟输入排针, 配复位按键或外部复位输入; H1 用已知良好的外部时钟模块也可 | 先确认能产生干净时钟, 再考虑板上晶振和以后 PLL; 时钟频率选型在综合和时序评估后定, 不在 H0 下单晶振 |
| 下载和调试 | 2.54mm JTAG 排针引到可靠支持 ECP5 的下载探头; 不装随机下载芯片; 串口以 3.3V TTL 电平经排针接外部 USB 转串口模块, 共地, 不是 RS-232 电压 | 降低细间距 USB 座和协议芯片风险; 先借或买对应 ECP5 的探针, 具体型号等 FPGA 选型正式锁定再买 |
| 人机观察 | 至少一个电源指示灯和两个用户 LED, 复位/时钟/配置完成/串口 TX 等关键网络的测试点, 四角固定孔; 建议板外形先控制在约 100mm x 80mm 内, 以好焊和好测为先, 最终尺寸待用户定 | 测试点决定能不能安全测, 比堆接口更能提高首次成功率 |
| 非易失配置 | H1 先只经 JTAG 下载到 FPGA 内部易失配置存储; 板上预留 3.3V, SOIC-8 宽体等易焊封装的 SPI NOR 闪存位置和配置电阻, 可先不装; 以后由经验证的配置流程烧写 | 先分离板子是否活着的变量; ECP5 是 SRAM 型, 断电后要重新配置, 真正独立冷启动需要非易失存储 |
| 首版不装 | SDRAM, USB 主机, 视频发送, 以太网物理层, 声卡, 复杂电源和机箱 | 一次只增加一类主要风险 |

H1 上电和验收顺序:

1. 焊完先洗板, 放大镜逐边查桥连和偏移, 补焊可疑点, 不带电测各电压轨对地电阻, 查相邻脚是否短路.
2. 接限流电源前确认每个探头的电压设置, 电流上限先取保守小值, 并以数据手册和电源工具估算为准. 台面上同时使用多路电源时防接错, 标清地线和电压轨颜色, 每路都有限流.
3. 按官方允许的上电顺序或电源管理要求加电, 先空测或低压确认, 再逐轨到正确值, 观察电流是否合理. 不能在 FPGA 未上某些电源时由外部设备向它的输入输出脚灌电.
4. 下载器读芯片身份, 先下载独立于 CPU 的测试图: 内部时钟分频让 LED 闪, 串口持续发心跳. 这证明供电, 配置, 时钟, 管脚和外设基本通路. 需要时用示波器或逻辑分析仪看时钟和串口波形, 不靠猜测.
5. 再下载已适配的星璃核小自检或上板测试镜像, 在片内小存储运行, 串口输出结果. 此时不宣称能跑 Linux.
6. 若装配置闪存, 验证 JTAG 能经 FPGA 间接烧写或直接烧写, 冷启动多次都能自动完成配置并出现心跳; 再进入 H2.

常见 H1 失败与回退:

- 焊桥: 加免清洗助焊剂, 用吸锡带拖走多余锡, 洗后放大复查. QFP 同一处反复烫到焊盘发暗或翘起时停手, 用热风拆下换片, 不在坏焊盘上继续猛烫.
- 某轨短路或电流触限: 立即断电, 先查电源和地去向, 极性电容, 相邻脚桥连, 电容击穿或错件; 不靠增大电流上限硬顶.
- 识别不到芯片: 逐项查 JTAG 线序, 探头和目标电压兼容性, FPGA 各电源, 复位和配置脚上下拉, 先解决基本条件, 不随意改 RTL.
- 能识别但配置不进或 LED 不闪: 用最简单的原厂模板或测试图确认工具链和探头, 再查时钟是否起振, 配置模式脚, 引脚约束; 如果是工具或器件支持问题, 回 Arty 主线, 手焊线暂停, 不把调试失误误判成 CPU 设计失败.
- 板子已损坏到修不好: H1 只装便宜且可替换的基本元件, 不在第一块板上先焊昂贵或不可换的器件; 改版重投前把测试点和封装问题修掉. 失败是这条学习线的预期成本, 不能动用影响主线验证的器件和预算.

### 4.3 H2a/H2b/H2c: 从能亮到能跑最小 Linux

H2 可在 H1 通过后做独立内存子板/新一版主板, 或在 H1 设计时预留焊盘但先不装. 为降低风险, 推荐 H1 的干净基线通过后再投带内存的正式板或装配内存. 首版内存固定为单颗 16 位 512Mbit 3.3V SDR SDRAM TSOP54, 具体型号下单前复核.

| 子阶段 | 目标 | 必要检验门槛 | 失败回退 |
|---|---|---|---|
| H2a 装配和静态检查 | 焊上内存及全部去耦, 时钟, 数据, 控制测试点可测; 仍先用限流电源 | 放大镜检查每个引脚无锡桥和偏位; 断电测各电源对地和邻近脚; 给 3.3V 时先不驱动 FPGA 数据脚或确保 FPGA 已正常上电, 以防反灌; 空载电流无异常. | 用助焊剂和吸锡带修桥; 引脚翘起或焊盘损坏时及时停手, 热风返修或重投, 不带电反复试. |
| H2b 内存专项测试 | 在 FPGA 内做一个最小内存测试图, 能初始化并连续读写; 可先不接 CPU | 上电初始化无挂死; 地址线逐位走 1 和走 0, 数据线逐位模式, 多存储体边界, 低半字和高半字, 字节掩码, 棋盘格和地址值模式等测试全部通过; 刷新运行下重复回读正确; 测试覆盖整片 64MiB 或明确记录已覆盖范围; 记录工作频率和实测信号质量. | 先降时钟, 增加等待周期查时序; 查电源纹波, 去耦, 走线, 引脚焊接; 还不行改内存控制器或重投内存板. 未过此门不接 Linux. |
| H2c CPU 接内存 | 将星璃核的存储接口通过适配逻辑接到自研控制器, 运行内存自检和基础程序 | CPU 能取指和执行, 通过 CPU 发起的内存读写测试和无内存时的仿真结果一致; 能运行自检和基本系统程序, 记录真实资源, 主频, 功耗. | 把 CPU 和内存问题分开: 内存专项图通过时先修适配或 CPU 时序, 必要时降频或暂停合流. |
| H2d 最小 Linux | 用裁剪内核和最小用户态, 串口控制台, 初始可先由调试/加载通道把镜像放入 RAM; 独立冷启动是下一个增量 | 真正完成内核到用户态启动, 得到 shell 提示符, 能运行少量基本命令并稳定一段时间; 记录实际物理内存, 时钟, 电流, 温度和失败日志. | 若卡在内存不足, 先确认是真不足还是配置浪费; 若无法在 64MiB 实用, 改走双颗 128MiB 方案或把 Linux 留在 Arty, 手焊板保留为自制 FPGA 硬件成果. 不以虚假成功口径宣称完成. |

关于启动介质, 需要单独决定: H1 的配置闪存只保存 FPGA 配置, 不等于 x86 Linux 磁盘. CPU 要启动内核, 要么由已实现的固件从串口或其他调试通道接收后再跳到内核, 要么板上有 CPU 能读取并能容纳内核加初始内存盘的非易失介质, 例如足够大的 SPI NOR 或以后加 SD 卡. 现有 CPU 启动路径和固件能力尚未覆盖这一整段, 因此 H2d 可以先用线上下载证明 Linux 可运行, 但"不接电脑自动开机进 Linux"需要另算一个明确阶段, 不能在焊完内存时自动成立.

串口方向也要提醒: 仅输出启动日志只需要发送方向, 但登录后输入命令需要可靠的接收方向和终端软件. 应核对现有核心是否已有可用接收通道; 若目前只做了发送, 补齐接收和中断或轮询处理是额外的软件与 RTL 工作, 不能由焊板自动补齐. 这不改变本文件的板级方案.

### 4.4 以后可加, 但不在首版抢跑

板载电源稳压器, 配置闪存, 大容量数据闪存或 SD 卡, 机箱, PS/2 键盘或 USB, 串口转显示的字模终端等都可以以后做. 若只想要最小可启动 Linux, 串口已够观察, 显示和键盘不是必需. 等 H2 Linux 跑通再按需求逐步加, 不把首版做成不可调试的大整合.

## 5. 板级设计与高风险点

### 5.1 电路板层数和布局

- H0 是现成套件, 不要求自己画高速板.
- H1 和 H2 建议至少四层板, H2 强烈不建议为省事用双面板跑内存. 推荐顶层走主要信号和元件, 相邻完整地平面作回流, 内层电源或分区供电, 底层少量走线或地. 具体板厂叠层和阻抗以实际下单规则为准.
- 0.5mm QFP 和 0.8mm TSOP 焊盘必须用厂商推荐焊盘或经核验的库并打印/放大核对; 不要用来源不明封装. 引脚 1 和芯片极性在丝印上醒目标出.
- FPGA 每个电源脚就近去耦, 不要只在板边放一颗大电容; 电源入口和每个轨留测量点与地夹点. 尽量让测试点可安全钩住, 避免表笔滑到相邻引脚短路.
- 内存放在 FPGA 附近, 时钟, 地址和控制在短距离内按组走, 数据按高字节和低字节配合各自掩码走; 高边沿速率的信号下方不要跨地平面裂缝. 线和过孔数量多时保持回流连续比盲目等长更重要.
- 时钟输出和回读数据需根据 ECP5 引脚能力和数据手册时钟方案选择, 不假设任意普通 IO 都能当时钟. 时钟线尽量避免长支路, 必要时预留串阻位置; 是否贴装由仿真和实测决定.
- 第一块正式板建议约 100mm x 80mm, 放得下 2.54mm 排针和四角安装孔即可, 太大增加布线, 太小难返修; 最终尺寸由用户决定.

### 5.2 电源和上电

- ECP5 核心电压典型约 1.1V, 数据手册推荐范围约 1.045V 到 1.155V; 辅助约 2.5V, 推荐范围约 2.375V 到 2.625V; 各输入输出组按所选标准供电, SDRAM, JTAG 和配置组用兼容 3.3V 的电压. 具体最大值, 上电复位和上下电行为以最新官方数据手册和硬件检查清单为准.
- 不确定多轨先后时不要凭感觉乱序. 首次调试用独立限流电源, 按官方推荐控制上电, 避免在某一轨缺失时向接口灌电流; 所有设备共地但不要把电源输出正负接反.
- 板载稳压器什么时候加: H1 不必先做; H2 若想脱离多路台式电源, 必须在实际功耗估算和测量后选型, 留出电流和散热余量, 加上电使能和电源良好监测. 开关电源纹波和电感布局不好会引入难查的间歇故障, 不要把它当最简单步骤.
- SDRAM 3.3V 和 FPGA 接口组共用同一电压级别不意味着可随意连接, 需确保 FPGA IO 组电压设对且电源时序不产生反灌; 每个颗粒电源脚就地放去耦.

### 5.3 内存时序和信号完整性

- 首版目标不是跑满芯片标称频率. 先选低而稳的时钟, 用工具做静态时序分析, 上板后用示波器验证 SDRAM 时钟到命令和地址的相对时序, 读取时数据采样窗口和建立保持余量. 没有示波器时也可以用自测和降频排查, 但高速边界不能靠猜.
- 输出时钟到 SDRAM 的走线延迟, 数据从 SDRAM 回 FPGA 的往返延迟, 都可能使高速时读错. 时钟初相位调整, 输出延迟单元或降频属于控制器和顶层时序设计内容, 由后续实现和实测确定.
- 数据线不必全部按内存时钟等长, 但同组内偏差应受预算约束; 地址控制也按时钟相对关系约束. 不要从网上照搬 DDR 的长度匹配规则到单倍速率 SDRAM. 用工具和实测.
- 坏内存的典型表现是偶发位翻转, 不同地址随机出错, 升温后出错, 刚刷新附近正确但放久后数据丢失. 测试必须覆盖边界和反复刷新后的回读, 不能只打印一次"内存OK".

### 5.4 下载, 启动和电平

- JTAG 只管下载调试, ECP5 需要外部非易失闪存才能在断电后自己加载配置. 先用 JTAG 证明能配置, 再加闪存; 闪存必须是厂商支持容量和命令集, 3.3V, SOIC-8 等易焊封装, 引脚定义和上拉按要求接. 不让用户先买错闪存.
- 外部 USB 转串口模块一定是 3.3V TTL 电平并确认引脚排列; 传统串口 DB9 的 RS-232 正负高摆幅可能直接损坏 FPGA 管脚, 不能直接接.
- 不要用 FPGA 引脚直接接收按钮或外部长线而没有适当保护; 限流电阻, 去抖, 静电防护按需要添加, 调试口注意防静电.

### 5.5 常见手工焊坑

- 烙铁温度不够或停留过久: 冷焊, 拉尖, 焊盘翘起或芯片热损伤. 用温控, 合适头子, 足够助焊剂和预热练习解决, 不要靠猛压.
- 助焊剂过量或不足: 不足难润湿易拉桥, 过量残渣影响目检且受热冒烟. 洗板后用放大镜复查, 不把未清洗又看不清的桥当通过.
- 热风温度风速过高: 吹移位, 吹飞小阻容, 甚至塑料变形. 固定板子, 小风速, 先练习.
- 轻信万用表通断就上电: 通断检查和观察只能减少风险, 不能保证芯片没焊反或电源没短路; 首次上电仍用限流.
- 忽略静电和工具接地: FPGA 和 DRAM 都是静电敏感器件, 只在良好接地台垫和手环下操作, 不用时放防静电包装.

## 6. 硬件和电子设计自动化工具建议

### 6.1 软件方向, 本次不安装

| 用途 | 建议 | 注意 |
|---|---|---|
| 原理图, 封装, 电路板设计 | KiCad 当前稳定版, 开源免费; H0 不需要 EDA, H1 前再装并练手 | 自己核验封装尺寸和引脚编号; 先做简单板跑通流程; 画完做电气规则和间距检查, 请人或借助清单复核后再打样 |
| 板级电路仿真 | 可用 ngspice, LTspice 等对电源滤波, 上电瞬态或去耦做辅助分析; 厂商 IBIS 模型用于后续信号完整性 | 新手不必一开始做复杂仿真; 仿真模型和板厂叠层为准, 没模型就不假装仿真过 |
| 逻辑仿真 | 沿用项目现有可用的 RTL 仿真方法验证控制器和适配逻辑, 可配 Verilator 或 Icarus 等开源工具, 以现有工程实际支持为准 | 本文件不生成源码, 不安装工具; 先做内存控制器行为模型和自检, 再做带时序的门级/板级验证 |
| 通用 FPGA 开源流程 | ECP5 有 Project Trellis 位流数据库, 配合 Yosys 综合和 nextpnr 布局布线, 工具和器件支持可公开查到 | 开源工具对完整 SystemVerilog 支持有限, 当前项目用 SystemVerilog, 不等于直接可综合; 需实际试编或使用获许可的厂商工具 |
| 厂商 FPGA 工具 | ECP5 对应 Lattice Diamond 流程, 官方产品页和参考设计均列 Diamond; 官方说明有免费许可选项, 同时也要商业许可, 必须核对免费版覆盖的器件和功能以及所选 45F 用途 | 免费许可不是所有功能或所有器件无条件可用; 何时下载, 装哪个版本, 由后续负责人决定, 本方案不安装. 高云标准版许可证和封装支持更需先确认. |

工具选择不花钱买高级仿真器也能开始 H0. 只有当选型闸门要求综合时才装目标厂商工具. 不要先买一堆不兼容的下载器和开发板.

### 6.2 开发板迁移影响

Arty A7-100T 的 AMD Artix-7 是球脚封装, 它的板载 DDR3L 内存和 Vivado 流程不能直接搬到手工 QFP 板. 如果走 ECP5 手焊线, 至少要做:

1. 独立 FPGA 工程: 顶层, 时钟输入, 复位同步, 管脚位置和电平约束, 时序约束, 位流和下载全都重做. 管脚号不能沿用 Arty.
2. 时钟和原语适配: 时钟产生, 锁相环, 复位, 输入输出缓冲和双向外存数据脚的三态缓冲, 可能需要厂商原语或推断. 最好放在单独的板级顶层和封装层, CPU 核心保持厂商无关.
3. 配置重启: Arty 有板载下载电路和管理, 自制板要自己处理 JTAG 排针, 配置模式, 上电顺序, 闪存烧写和自动启动.
4. 存储路径: Arty 是现成板载 DDR3L 配合厂商存储接口方案, 控制器逻辑要占用不少 FPGA 资源; 手焊板 H2 是自研单倍速率 SDR 控制器. 协议, 物理层和工具都不同, 这不算把 Arty 的决定"移植"过来, 而是另一条路线的独立模块. Artix-7 的综合报告也不能当作 ECP5 上新增控制器开销的实测.
5. 资源数据: Vivado 对 Artix-7 的报告是主线真实性的证据, 但不能代替 ECP5 综合和布局布线报告; 两家芯片内部结构不同.
6. 源码兼容: 当前 RTL 只有仿真验证, 尚未综合. 换厂商后第一步是实测语法和工具支持, 可能要为综合改写部分 SystemVerilog 写法, 但本轮不改 RTL, 也不预先断言难度. 如果开源工具不能承载, 再评估免费或正版厂商工具许可.

因此, 换到 ECP5 的影响主要在板级, 工具链和内存控制器; 尽量保持 CPU 核心通用. 不建议为了迁就手焊去改 CPU 内部微架构. 如果用户不愿换离 AMD 或不愿承担另一套工具链, 手焊线就只做到练习板或搁置, Arty 主线照常, 这是可接受的降级, 不是失败.

## 7. 风险台账和回退顺序

| 风险 | 早期识别 | 预防 | 触发后的回退 |
|---|---|---|---|
| 44K LUT4 实际不够或时序过不了 | 2.4 节第一道闸门, 先综合再买片 | 先跑目标器件完整综合和布局布线, 留真实余量 | 不投 H1; 继续 Arty; 评估其他外露引脚方案或以后接受球脚贴片服务 |
| 高云 QFP 或工具许可落空 | 采购前查最新原厂手册和授权渠道, 实测工具许可 | 不选它当首版首选, 不先买片和画封装 | 回 ECP5 路线或暂不换厂商 |
| 开源或厂商工具不能直接综合 SystemVerilog | 综合前先试编现有源码 | 保持核心可移植, 把不兼容写在实测报告 | 用合规厂商工具或小范围语法适配; 不在没测过时改架构 |
| 手焊桥连或焊坏 QFP/TSOP | H0 反复练习, 每板放大检查 | 先练 0.5mm, 准备吸锡带/热风/备用件, H1 先用便宜外围 | 返修, 换芯片, 重投小板; 焊坏练习板不算项目失败 |
| 上电接错, 过压或反灌烧片 | 限流电源, 清楚标注, 上电前测轨, 防反灌 | 多轨独立限流, 不在带电时插拔, 使用防静电 | 立即断电查因, 不反复试; 修板或重投, 记录教训 |
| SDR 控制器或板级时序调不通 | 先仿真再上板, H2b 专项测试 | 低频起步, 测试点齐全, 预留串阻和时钟调整空间 | 降频, 调相位和驱动, 修时序; 仍不行重投或停在 H1 |
| 64MiB 跑不动目标 Linux | 早点用真实候选内核和最小用户态评估, 看实际日志 | 只承诺定制极小系统; 控制内核配置和用户态体积 | 先优化精简; 不达标改双颗 128MiB 或 Linux 留 Arty |
| 时间或预算被手焊线拉长 | 分阶段投入, 不一次买齐贵器件 | H0/H1 可承受失败, 主线和手焊线并行; 下单前二次确认封装 | 手焊线降级为自制 FPGA 学习板, 主线优先, 不因沉没成本继续加码 |

## 8. 需要用户拍板的少数选择

只要下面四项. 前两项决定是否继续往下设计, 第三项决定内存和软件目标, 第四项决定第一批投板和工位花费.

1. 是否同意手焊板暂按 Lattice ECP5 LFE5U-45F TQFP144 评估和准备, 即接受为手焊而改用 AMD 之外的厂商, 但先不买 FPGA 芯片, 等现有 RTL 的目标综合结果出来再决定投板. 如果坚持 AMD 或现在就要押高云, 请直接说明, 路线和风险要改.
2. 是否接受首版"自制主板电路和控制器 + 向原厂或授权渠道购买可采购的 SDR SDRAM 颗粒"; 推荐先单颗 16 位 512Mbit 即 64MiB, 把 128MiB 双颗留给更实用 Linux 的二期. 这是确认自制边界, 不是要求今天下单颗粒.
3. 首版 Linux 的目标是否接受"定制极小内核 + 极小用户态, 无图形, 无桌面, 只走串口, 先允许由电脑加载镜像启动"; 还是要求第一天就能脱机自动启动, 甚至要跑较完整的发行版. 后一种需求需要更高内存和额外启动存储, 路线和周期不同.
4. 明天工具预算选 A 入门够用, B 稳妥推荐还是 C 充裕配置, 以及以后板卡尺寸是否可先按约 100mm x 80mm 的小板做. 推荐 B 档电烙铁/电源/排烟/放大检查, 热风作为返修配置; H0 练习板和工具现在可下单, 所有芯片, 晶振, 闪存和下载器等型号门通过后再说.

推荐默认组合是: 1 接受暂定 ECP5 并等综合闸门; 2 接受商品颗粒和单颗 64MiB 首版; 3 接受定制极小系统, 串口, 启动介质作为明确增量; 4 B 档工具和先买练习板. 用户不改默认也能推进 H0 和资源评估.

## 9. 资料来源和查证边界

查证日期均为 2026-12-18. 官方厂商页面和器件数据为准, 分销页面只作工业级封装仍在售的辅助佐证; 不引用价格, 库存和交期.

1. Lattice 官方 ECP5/ECP5-5G 产品页: 家族 LUT, 存储, 乘法器, 锁相环和封装表, 以及数据手册, 硬件检查清单, 引脚文件, 配置与内存用户指南索引. https://www.latticesemi.com/en/Products/FPGAandCPLD/ECP5
2. DigiKey 的 Lattice LFE5U-45F TQFP144 公开产品列表, 用于核对四边外露 144 脚型号确实列有货并在售, 显示 98 个输入输出, 约 44K 逻辑单元, 约 1.99Mb 总存储. 仅作可得性佐证, 不照抄在线库存或价格. https://www.digikey.sg/zh/products/detail/lattice-semiconductor-corporation/LFE5U-45F-6TG144C/18138924
3. Lattice 官方 Diamond 产品与许可说明页: ECP5 使用的厂商流程, 有免费和商业许可选项, 具体器件与功能覆盖需逐项核对. https://www.latticesemi.com/Products/DesignSoftwareAndIP/FPGAandLDS/LatticeDiamond
4. YosysHQ Project Trellis 开源位流数据库及工具仓库, 可见 LFE5U-45F 数据和数据库含 TQFP144 封装的提交. https://github.com/YosysHQ/prjtrellis 和 https://github.com/YosysHQ/prjtrellis-db
5. 高云官方 Arora II FPGA 产品页: GW2A 和 GW2AR-18 资源与封装列表. https://www.gowinsemi.com/en/product/arora-ii-fpga/
6. 高云官方文档索引: 显示 GW2AR 数据手册 DS226 最新版本 2.7E, 日期 31/07/2026, 以及引脚手册版本; 本次未能读取最新完整正文. https://www.gowinsemi.com/en/document/main/product/38/?support_search=&type=version&order=DESC&page=1
7. 旧版高云 GW2AR 数据手册 DS226 2.3E 的外部托管副本, 本次通过公开检索索引读到修订摘要: 2023-02-27 的 2.2E 版本移除 GW2AR-18 的 LQ144 和 LQ176 封装. 直接下载未成功, 采购前必须以原厂最新版为准. https://alcom.be/uploads/DS226-2.3E_GW2AR-series-of-FPGA-Products-Data-Sheet.pdf
8. 高云 GW2AR-18 引脚手册日文版公开文件, 本次通过检索摘要看到修订记录显示 2023-03-10 的 1.7J 版删除 LQ176 和 LQ144; 未逐页读取全文, 只作封装变动风险佐证. https://www.gowinsemi.com/upload/database_doc/1850/document_ja/64a298b36b9ee.pdf?_file=database_doc%2F1850%2Fdocument_ja%2F64a298b36b9ee.pdf
9. Sipeed 维护的高云 Tang 系列 IDE 安装说明: 标准版需许可证, 教育版免许可但只支持有限型号, 页面注明更新日期. 属厂商合作板卡生态文档, 不是高云许可证法律保证, 仅用于提示风险. https://wiki.sipeed.com/hardware/en/tang/common-doc/get_started/install-the-ide.html
10. Alliance Memory 官方 AS4C32M16SB 产品页: 512Mbit, 32M x 16, TSOP II 54 脚, 列出 -6TIN 等型号. https://www.alliancememory.com/as4c32m16sb/
11. Alliance Memory 官方 AS4C32M16SC 产品页: 512Mbit, 32M x 16, 54 针 TSOP II, 列 -7TIN 等. https://www.alliancememory.com/as4c32m16sc/
12. Alliance Memory 官方同步动态内存产品总览: 列 3.3V 供电的 AS4C32M16SB/SC 等系列, 54 针 TSOP II 封装, 并说明有可替换旧款 Micron SDR SDRAM 的型号. 具体电压容差, CAS 延迟和时序以原厂对应料号最新数据手册为准, 采购前下载完整版本核对. https://www.alliancememory.com/product/synchronous-drams/
13. Micron 旧型号 MT48LC32M16A2P 原厂页面标注 Obsolete, 说明同类旧 SDR SDRAM 有停产风险, 不能随意囤旧型号. https://sg.micron.com/products/obsolete/obsolete-sdram/part-catalog/part-detail/mt48lc32m16a2p-75-c
14. ECP5 官方数据手册公开摘录: 核心 1.1V, 辅助 2.5V, 配置与 JTAG 组在内的输入输出供电和上电复位说明; 采购和画板前须下载官方最新 FPGA-DS-02012 与 FPGA-TN-02038 原版逐条核对. 本文件不替代原厂数据手册.
15. Alpine Linux 社区维护的官方 wiki 硬件要求页, x86 表列启动 96MB, 安装 128MB, 同页注明数字仍在整理, 且 x86 端口要求 CMOV 和 SSE2. 用作说明 64MiB 低于主流发行版的一般量级, 不是对定制 Tiny 内核的否定, 也不代表星璃核满足其指令要求. https://wiki.alpinelinux.org/wiki/Requirements
16. Linux 内核邮件列表 2013 年历史讨论: 开发者在该串讨论中谈到极小 x86 32 位内核的 5MiB, 8MiB 到 16MiB 内存量级. 仅作内核本身可以很小的背景, 不是现代内核测试数据, 更不代表本 CPU 已验证. https://lkml.org/lkml/2013/3/6/523
17. 装配和静电通用参考: IPC J-STD-001 对电气电子焊接组件的要求, ANSI/ESD S20.20 防静电控制方案. 本文件不给标准全文, 操作门槛是工程建议, 不是认证培训.
18. Digilent Arty A7 参考手册: 板载 256MB DDR3L 和 16MB 串行闪存及管脚连接; AMD 7 系列存储接口方案资料显示其为 Vivado 生成的接口核, 需占用可编程逻辑资源, 不能假设 Artix-7 有免逻辑开销的硬控制器可直接照搬到 ECP5. https://digilent.com/reference/programmable-logic/arty-a7/reference-manual 和 https://docs.amd.com/api/khub/documents/7b4Th7H78dnaWvBcej5x4g/content

## 10. 术语小抄

- FPGA: 可编程逻辑芯片, 手焊首版的"处理器芯片"是它内部配置出来的电路, 不是定制流片.
- LUT4: 四输入查找表, 粗略衡量 FPGA 逻辑容量; 4K 即约四千个.
- BRAM/块存储: FPGA 内部专门做存储的小块; 本文件按千比特 Kb 或兆比特 Mb 列, 8 位为一字节.
- PLL: 锁相环, 用来稳定时钟和生成不同频率.
- IO/引脚: 芯片与电路板连接的脚; 用户输入输出指可用于信号的脚, 不含或不同于电源脚, 看表格口径.
- QFP/LQFP/TQFP: 四边都有外露引脚的扁平封装, 本方案只选 0.5mm 间距的实际可焊型号.
- TSOP: 两侧有外露细引脚的内存封装, 本方案候选为 54 脚, 0.8mm 间距.
- JTAG: 下载和边界扫描调试用的接口; 芯片断电后仍要靠非易失闪存恢复配置.
- SDR SDRAM: 单倍速率同步动态内存, 每个时钟沿传一次数据; 需要初始化和周期刷新, 比静态内存复杂但容量大.
- 限流电源: 可同时设定输出电压和最大输出电流的台式电源; 上电异常时把电流限制住, 降低烧板风险.

版本: v0.2, 2026-12-18. 状态: 方案研究与采购门槛, 未安装软件, 未购买器件, 未综合 RTL, 未画板, 未打样, 未实测. 下文性能, 容量结论和良率都必须由后续样机验证, 不是承诺.

配套清单: `docs/hand_solder_shopping_list.md` 是明天可以先下单的工具, 耗材和练习板清单. 本文件解释为什么这样选, 以及板子怎么做, 怎么验收, 哪里可能失败.

## 0. 先给结论

用户今晚先把方向从"买现成主板和内存"改成"自己手搓主板", 最后明确"自己焊". 因此本方案只研究自己动手能焊的外露引脚方案, 不改 CPU 的 RTL, 不改 Arty A7-100T 主验证线已定的做法. 手焊线是和 Arty 并行的硬件练习与第二落地路线, 不是今晚就替代 Arty.

推荐路线分三步:

| 阶段 | 做什么 | 主要目的 | 过关才做下一步 | 失败怎么办 |
|---|---|---|---|---|
| H0 练习 | 先焊低价, 低压, 可见的小板: 基础贴片和小外形芯片套件, 再焊 0.5mm 间距四边引脚套件 | 学会拿刀头或马蹄头拖焊, 用助焊剂和吸锡带修桥连, 用放大镜检验, 用限流电源首次上电 | 至少两块板通过目检, 通断检查, 限流上电和功能可见; 不拿 FPGA 当试验品 | 吸锡带返修重练; 焊坏就丢练习板, 继续练到稳定 |
| H1 最小点亮板 | 自制小板, 只装一颗手焊 FPGA, 配时钟, 下载口, 串口排针, LED, 测试点和基本去耦; 暂时不装外部主存 | 证明自己画的小板能安全上电, 能下载程序, 能产生时钟并持续报告"活着" | 在限流电源下各电源轨正确; 下载器认出芯片并配置成功; 不接 CPU 的测试程序也能让 LED 闪烁, 串口连续发心跳; 接 CPU 后再跑通最小自检 | 先修桥连和电源; 板子烧坏或修不好就修板或重投一版, 不带病加内存 |
| H2 带内存主板 | 在 H1 基础上加一颗带外露引脚的同步动态内存, 自研内存控制器和自动刷新; 之后逐步接上星璃核和最小 Linux | 先证明内存每个地址都能可靠读写, 再证明 CPU 能用它跑程序, 最后尝试串口终端进入最小 Linux | 内存专项测试通过; CPU 自检通过; 适配后的内核和最小用户态真正启动; 记录实际容量, 时钟, 功耗和温度 | 内存不稳先降频和修时序, 仍不行就退回 H1 当自制 FPGA 板保留; Linux 继续在 Arty 主线推进, 不阻塞整体 |

一句话版本: 首版不是"手焊一颗高性能电脑", 而是先手焊一块能自己上电, 自己跑起来的小 FPGA 板, 再接 64MiB 可采购颗粒的自研内存子系统. FPGA 核先以软核焊在自研板上, 不是先去流片做 CPU 专用芯片; 内存是自己选颗粒, 画内存条/内存电路, 写控制器, 不是在家造 DRAM 晶圆.

## 1. 路线边界与两条线的关系

### 1.1 自制能覆盖到哪一层

- 能自制: 主板印刷电路板设计, 选可买的 FPGA 和内存芯片, 自己焊外露引脚, 写板级顶层和内存控制器, 做电源与测试点, 以后再做外壳和键盘等.
- 芯片仍来自工厂: 在家造 DRAM 存储单元和先进封装不现实; 手焊只是把买来的芯片装到自己设计的板子上. 同理, 首版处理器是 FPGA 内部的可编程逻辑, 不是自制的硅片.
- 自制内存子系统包括: 内存颗粒选型, 主板上的内存布线, 去耦, 3.3V 供电和测试点, 以及 FPGA 内的初始化, 读写, 刷新, 时序控制. 本方案首版把颗粒直接焊在母板上, 不先做独立内存条; 独立插槽/内存条是以后的事, 连接器和插拔可靠性反而增加首版变量.
- 不碰球脚直焊: 球栅阵列(焊接点藏在芯片底部, 简称 BGA)需要钢网, 锡膏, 回流炉或较专业的热风/红外返修技巧, 不适合作为自己动手的第一条路线. 本方案 H0 到 H2 的所有芯片都选外露引脚封装.

### 1.2 Arty A7-100T 主线继续做什么

Arty A7-100T 仍是 CPU 功能, 固件和最小 Linux 的主验证平台. 理由不变:

- 它的芯片是 AMD Artix-7 系列的球脚封装, 现有板子已经解决高速内存和供电布线, 有板载内存和厂商 Vivado 工具提供的成熟存储接口方案, 可以把精力先放在星璃核, 固件和启动过程.
- 它负责把取指, 寻址, 486/Pentium 初期所需保护模式等逐段做通, 并给出真实综合后的查找表, 存储器, 触发器, 时钟余量和功耗数据. 这些结果目前都没有, 不能把规划估算当实测.
- 手焊线不要求 CPU 明天就绪. 即使星璃核尚未跑通 Linux, H0 和 H1 也可以用独立测试程序验证手工板和焊接. 等 CPU 和内存两件事都成熟再合流.

本文件不推翻 Arty 主线的存储决定: Arty 继续用板载内存及其厂商控制器; 下面自研单倍速率同步动态内存(SDR SDRAM)控制器是另一条手焊硬件的独立工作包, 只服务于自制主板, 不强行塞回 Arty 主线.

### 1.3 手焊线需要的额外工作

1. 板级硬件: 原理图, 封装, 布局布线, 采购, 手焊, 上电, 硬件调试.
2. FPGA 适配: 选新厂商后重做工程, 时钟, 管脚约束, 下载与配置流程.
3. 新内存控制器: 读写命令, 初始化, 刷新, 字节拼接. 这是独立于 CPU 的模块, 需单独验证; 不修改 CPU 指令执行实现.
4. 软件和固件: 首版若只有串口, 交互终端需要接收方向也工作; 可独立启动则需要把内核和最小用户态放进板子能读取的非易失存储或由上位机加载. 硬件焊好不等于 Linux 自动能启动.

## 2. 哪些 FPGA 真的能手焊, 资源是否够

### 2.1 需求口径

规划估算, 不是实测: 当前架构和微架构文档给星璃核加基础片上系统留的余量为大约 2 万到 3 万个四输入查找表(简称 LUT4), 约 4 千到 7 千个触发器, 0.25 到 0.55Mb 片上块存储, 硬乘法器不是必需. 这个上限包含蓝图中的取指缓存等设计, 当前已落地的串行状态机可能更小, 但尚未综合, 必须两边都靠实测收口.

硬约束比资源更先决定可行性:

1. 封装必须是四边或两边外露引脚, 引脚间距对烙铁拖焊和热风返修现实: 0.5mm 四边引脚已是练习上限; 带底部散热焊盘的超薄四边封装不算简单的拖焊封装.
2. 必须查到具体厂商料号在售或至少可经授权渠道获得, 数据手册和管脚资料齐全. 只有宣传页表格而没有当前量产封装, 不能作为明天买片的依据.
3. 同一颗芯片要同时满足逻辑, 片上存储, 时钟资源和引脚数; 只有逻辑多但全是球脚没有用, 只有引脚好焊但存储差也不稳妥.

### 2.2 候选对照

以下为 2026-12-18 查到的公开资料, 官方厂商页面为主, 不引用库存和报价.

| 候选 | 可手焊封装与资料 | 逻辑和存储资源 | 对星璃核整机路线的判断 |
|---|---|---|---|
| Lattice(莱迪斯) ECP5 系列 LFE5U-45F | TQFP144, 20mm x 20mm, 0.5mm 引脚间距, 四边外露引脚, 98 个用户可用输入输出口. 官方产品页和大型分销商公开产品页都能查到 45F 的 144 脚型号, 后者标注有货. | 44K LUT4, 108 个 18Kb 系统存储块共 1944Kb, 351Kb 分布式存储, 72 个 18x18 乘法器, 4 个锁相环. 官方页面未在本次核对中列出触发器总数, 设计前必须从完整数据手册和实测综合报告补齐. | 暂列首选手焊候选. 逻辑上限约为 3 万估算的 1.47 倍, 块存储是估算上限 0.55Mb 的约 3.5 倍, 名义余量够而且引脚比同类多. 只是条件性通过, 尚未综合, 没有实测, 未下单. |
| Gowin(高云) GW2AR-18 的 QFP 宣称封装 | 官方英文产品页当前列 LQ144 和 EQ144, 均为 20mm x 20mm, 0.5mm 间距, 120 个用户输入输出; 另有 LQ176/EQ176 为 0.4mm 间距 140 个输入输出; QN88 为 0.4mm 间距仅 66 个输入输出且有底部焊盘. 文档自相矛盾见下文. | 20,736 LUT4, 15,552 触发器, 828Kb 块存储, 46 个存储块, 48 个 18x18 乘法器, 4 个锁相环. 块存储换算约 103.5KiB. 官方页面还宣传该系列集成 64Mbit 或 128Mbit 存储, 但封装对应关系必须以最新数据手册为准. | 不推荐作首版主力. 20.7K LUT4 落在估算 20K 到 30K 的下沿, 828Kb 块存储低于 0.6Mb 到 1Mb 的选板目标线, 对带缓存的最小系统没有余量. 只有针对该片实测综合证明顺利装下且官方书面确认可买的纯外露引脚封装, 才作降级备选. |
| Gowin GW2A-55 | 54,720 LUT4 等资源看似充足, 但官方封装表全是球脚或底部焊盘阵列, 没有适合本路线的四边外露引脚封装. | 资源不是问题, 封装是硬阻塞. | 本手焊路线直接排除. 若以后愿意用钢网回流或买贴片服务, 再另议, 不属于自己焊首版. |
| Lattice ECP5 LFE5U-25F, LFE5U-85F | 25F 可能有相近封装, 但资源更少; 本次没有找到 85F 在售的 144 脚外露封装型号, 不能假设有. | 25F 为 24K LUT4, 56 个存储块约 1008Kb; 85F 为 84K LUT4 但需球脚高容量封装. | 25F 对估算上限太紧, 不优先. 85F 没有确认的手焊料号, 不能当后备捷径. |
| Intel/Altera Cyclone IV E 等老系列四边引脚器件 | 部分入门型号有四边扁平封装, 但公开资源约两万多逻辑单元, 片上存储低于 0.6Mb 门槛, 很多封装也带底部散热焊盘; 老系列工具和长期供货要单独核实. | 逻辑和存储处在估算下沿或以下. | 只作后备调研, 不作首版首选, 避免为了手焊换一个资源更紧且工具更老的平台. |

### 2.3 高云的封装矛盾必须说清

本次检索到三类互相不一致的官方或厂商生态信息:

- 高云英文产品页在 2026-12-18 仍列 GW2AR-18 的 LQ144, EQ144, LQ176, EQ176 等封装, 参数是 20,736 LUT4.
- 公开检索索引展示的 DS226 数据手册 2.3E 版修订记录写明 2023-02-27 的 2.2E 版已移除 GW2AR-18 的 LQ144 和 LQ176. 官方日文版引脚手册的检索摘要也显示 2023-03-10 的 1.7J 版删除了 LQ176 和 LQ144. 高云文档索引则显示最新数据手册是 DS226 2.7E, 日期 2026-07-31, 但本次没有成功读取其完整正文来确认后来是否重新增加这些封装.
- 厂商合作方 Sipeed 的板卡文档说明, 高云标准版需申请许可证, 教育版免许可但支持芯片型号很少; 其 2026-11-19 更新的页面列出教育版支持 GW2AR-LV18QN88C8/I7 等, 并不是任意 EQ144/LQ144 都能免许可使用. 这会影响自行画 QFP 板的工具授权, 需要向厂商核实, 不能默认免费.

结论不是断言高云 QFP 一定停产, 而是: 截至查证日不能确认一款资源足够且稳定可买的 GW2AR-18 纯外露引脚封装. 所以只把它列为有条件的备选, 不把它作为第一版板子的主要押注. 若用户坚持高云, 先解决封装和工具授权两个问题再画板.

### 2.4 ECP5-45F 为什么只是"暂定首选"

需要通过四道闸门才能称为选定:

1. 目标工具能读入当前 SystemVerilog 源码并通过综合. 当前没有任何厂商综合报告. 用目标器件跑完整的现有核心加基础片上系统, 记录真实资源占用和时序; 若目标频率失败, 允许先优化再判断, 但验收是实际报告, 不是估算.
2. 真实可购买料号确认. 需从官方和授权渠道确认 TQFP144 工业/商业型号的当前状态, 交付周期和完整数据手册, 而不是只见旧页面.
3. 管脚预算通过. 单颗 16 位 SDRAM 约需 39 根信号线, 加串口, 复位, LED, 时钟和配置等, 看起来在 98 个用户输入输出内, 但电源脚, 专用配置脚, 可用时钟脚和每个管脚所处电压组必须逐脚核对官方管脚表. 本方案不凭数字拍板具体管脚.
4. 功耗和温度门槛. 最终设计在工具里估算功耗, 再在样机上实测; 1.1V 核心, 2.5V 辅助和 3.3V 接口的电流决定电源和散热, 现在没有实测值.

资源上 44K LUT4 相对 30K 的规划上限多出约 14K, 即芯片总逻辑的约 32%, 或相当于估算上限的约 47%. 这不是宽松余量, 因为以后还要加内存控制器, 调试逻辑和可能的缓存. 如果最终要加大量外设或者时序导致资源膨胀, 这块 QFP 可能不够, 到时应诚实转入球脚封装或其他方案, 而不是硬塞或偷偷删功能.

## 3. 外部主存怎么选: 先点亮, 再接可采购的同步动态内存

### 3.1 先分清容量单位

1 字节等于 8 位. 512Mbit 等于 64MiB, 即约 67.1 百万字节; 厂商标的 512Mb 是每个 32M 字乘 16 位. 以下统一把存储容量写成 MiB 或 KiB.

### 3.2 片内小存储只够点亮

- ECP5-45F 的块存储共 1944Kb, 换算约 243KiB, 另有分布式小存储约 44KiB, 但分布式资源不适合当连续主存整块统计. 这些块存储甚至略少于 256KiB, 放现代 Linux 内核和用户态远远不够.
- 所以 H1 用片内存储只做小测试程序, 时钟分频, LED 和串口心跳, 验证板子活着. 不承诺片内跑完整系统, 更不承诺片内跑 Linux.
- 高云 GW2AR-18 的 828Kb 块存储约 103.5KiB, 更少. 官方宣传的内部集成存储即使某些封装真能买到, 最多 64Mbit 即 8MiB 或 128Mbit 即 16MiB; 8MiB 对现代通用 Linux 也太紧, 且属于同一封装内硬资源, 受厂商控制器和具体型号供货限制, 首版不算它.

### 3.3 带引脚同步动态内存的首选

公开资料可核验的候选是 Alliance Memory 的 AS4C32M16SB 系列: 512Mbit 单倍速率同步动态内存, 组织为 8M x 16 位 x 4 个存储体, 总容量 32M x 16 位即 64MiB; 54 脚 TSOP II 塑料封装, 引脚外露, 0.8mm 引脚间距, 约 400mil 宽. 单颗 3.3V 供电, 允许电压范围约 3.0V 到 3.6V, LVTTL 兼容输入输出, 支持 CAS 延迟 2 或 3, 自动刷新和自刷新. 官方页面列出的型号包括普通商用和工业级, 速度等级有 143MHz 和 166MHz 资料. 另有官方 AS4C32M16SC 页面列 512Mbit, 32M x 16, TSOP II 的型号; 两系列具体料号和供货状态须在采购前向原厂或授权渠道复核.

重要区别: 芯片标称可到 143MHz 或 166MHz 是器件上限, 不是我们首版能达到的速度. 第一版必须从较低频率, 单次读写做起, 最终频率由控制器时序, 板级信号完整性和实测波形共同决定. 本文件不给出的性能数字, 也不拿速度上限当承诺.

为什么暂选它:

- 外露引脚 0.8mm 间距比 0.5mm 四边封装更容易用烙铁和热风处理, 又比球脚内存现实得多.
- 3.3V 单电源和 LVTTL 电平与主流 FPGA 的 3.3V 接口组兼容, 无需电源转换或专用阻抗匹配网络.
- 单颗就提供 64MiB, 不像早期小容量方案只有 8MiB 或 16MiB, 给裁剪后的最小 Linux 留出合理目标空间, 又只用一颗颗粒, 较少布线风险.
- 生命周期而非性能才是最大隐患. 同类过去常见型号已可在原厂页面查到停产标记, 因此选当前官方列表中的在售系列, 并在正式下单时再次核对. 本文件不写库存, 价格, 交期, 具体可买数量; 今天也不能仅凭本文件下单内存.

封装要点: TSOP 的引脚在两侧, 焊接相对容易, 但引脚细而薄, 受热和撬动易翘起焊盘. 练习时应先掌握细间距 QFP 拖焊和焊后吸锡带清理, 再焊内存; 不建议在未练习前拆焊内存.

### 3.4 几种内存路线的取舍

| 路线 | 容量 | 手焊难度 | 控制器和布线 | 结论 |
|---|---|---|---|---|
| 只用 FPGA 片内块存储 | 约 243KiB 以内 | 最低, 无需外部内存 | 现有片上资源即可做小测试 | H1 点亮用; 不能跑实用 Linux |
| 单颗 16 位 512Mbit SDR SDRAM, TSOP54, 3.3V | 64MiB | 中等, 比 QFP144 简单 | 自研或移植并重验 SDR 控制器; 数据线只有 16 位, CPU 每次 32 位访问拆为两个 16 位节拍; 时钟和数据时序要分析 | 推荐 H2 目标路线; 容量和引脚较平衡 |
| 两颗 16 位 512Mbit SDR SDRAM 并联成 32 位 | 128MiB | 较难, 两颗细间距芯片且焊坏一颗损失大 | 一次访问 32 位效率更高, 但数据线多 16 根, 控制掩码和电源去耦更多, 需新的时序分析 | 以后想给更完整 Linux 留更大空间时的升级, 不作首版 |
| 异步静态随机存取内存(SRAM) | 常见单颗只有几 MiB 级, 比 SDRAM 小很多 | 外露引脚也可, 但容量小, 老货难找 | 接口简单, 不需刷新, 但做不了最终主存 | 只可当可选教学桥梁, 不推荐另买, 因不能达到 Linux 目标 |
| 高云封装内自带存储 | 最多 8MiB 或 16MiB 视型号 | 无需另焊内存 | 受具体型号, 厂商存储控制器和使用文档约束 | 容量太紧且可得性未清, 不作首版主存 |
| DDR3L 或更高带宽球脚内存 | 容量大 | BGA 球脚, 不适合自己焊 | 高速布线, 阻抗, 端接, 时序和电源完整性门槛远高于本路线 | 手焊首版排除, 留给以后贴片打样或 Arty 主线 |

### 3.5 地址空间够不够, 和当前 32MB 设定是什么关系

- 32 位 x86 的线性物理地址空间上限是 4GiB. 64MiB 只占其中很小一部分, 地址位宽不是问题; 真正的问题是控制器是否译码正确, 固件是否把可用内存范围告诉内核, 以及 Linux 内核配置能否在这么小的物理内存上工作.
- 按本项目目前公开的 32MiB 主存设定, 64MiB 硬件有足够空间: 初期可以只让固件使用和报告低 32MiB, 或把可用范围限制在 32MiB 做对照, 硬件仍能继续用到更多. 以后扩到 64MiB 需要同时核对内存控制器地址行数, 地址译码, 启动参数和内核配置; 这是后续固件和接口工作. 本结论只面向新整机, 不要求现有 CPU 内核代码绑定 32MiB, 也不拿现有 z86 实现细节当硬件前提.
- 64MiB 是降低首版难度的起点, 不是永远的上限. 若首版内存子系统稳定, 二期可以用两颗同样颗粒扩到 128MiB 和 32 位数据宽, 但要重新评估控制器, 引脚, 电源和信号完整性.

### 3.6 64MiB 能跑 Linux 吗, 必须如实说

- 对主流完整发行版, 结论偏保守: Alpine Linux 社区维护的官方 wiki 要求页把 x86 启动内存列为 96MB, 安装为 128MB; 该页自己标注这些数字仍在整理, 因此只借它看通用发行版的量级, 不当成硬性标准. 该 x86 端口还要求处理器至少有 CMOV 和 SSE2 等较新的指令, 星璃核即使内存足够也未必满足, 所以这里不是说它可以原样安装 Alpine. 常见 32 位桌面或无界面发行版推荐值还更高, 因此 64MiB 不适合直接套用现成通用发行版并期望舒适运行, 更不能指望图形桌面.
- 对专门裁剪的最小系统, 64MiB 是有希望的目标: 只保留必需驱动的小内核, 加 BusyBox 或类似极小用户态, 内嵌只读初始内存盘, 无桌面, 无网络桌面服务, 仅串口控制台. 内核本身可以很小, 但现代内核功能, 调试信息和文件缓存会吃内存; 可行性必须等针对星璃核的真实适配内核跑过后实测, 目前不能对外说已经足够.
- H2 的 Linux 验收不是"看到内核解压"就算成功, 要进入用户态 shell 并运行几条基本命令, 记录内核日志中实际识别到的物理内存, 进程内存和是否频繁内存不足. 如果目标改成"能在普通发行版里日常用", 64MiB 不够, 应直接规划 128MiB 或更高容量路线, 而不是硬撑.

### 3.7 自研 SDR 控制器到底难在哪里

同步动态内存不是接几根线就会用. 控制器至少要做:

1. 上电等待稳定, 预充电所有存储体, 按要求做若干次自动刷新, 配置模式寄存器, 例如 CAS 延迟和突发长度.
2. 把 CPU 的读写请求变换为激活行, 给列地址, 读或写, 预充电命令; 处理行冲突, 不能同时写给多个体.
3. 周期性自动刷新并跟踪刷新间隔; 初始化后, 刷新不能只靠软件记得做.
4. 读写延迟固定, 读数据晚若干拍回来; 写要生成正确的字节掩码; 16 位颗粒要按 CPU 字节选址拆成低半字或高半字, 32 位写要拆两个连续节拍. 对 CPU 的总线接口应保持简单, 等数据处理好再应答.
5. 引脚时序必须满足 tRCD, tRP, tRAS, tRFC, CAS 延迟和建立保持时间; 数据采样要考虑输出延迟, 时钟走线, 板级 skew 和输入延迟. 这些符号和具体数值以 Alliance 数据手册和 ECP5 时序资料为准, 不在这里拍数字.
6. 上板前仿真包含初始化和刷新的完整控制器, 上板后先独立跑内存测试. 出错时先降频, 查焊接和电源, 再用示波器查时钟/控制/数据相对关系. 把错误归因于 CPU 之前先证明内存子系统自身正确.

这是手焊路线新增的主要研发工作量, 可能比焊板更花时间. 现有 Arty 主线不为它停下; 手焊板即使 CPU 尚未完成, 也可以用独立测试图像验证内存.

## 4. 分阶段路线, 工具和验收

### 4.1 H0: 焊接练习和上电习惯

目标是低风险地犯错. 建议两块独立小套件, 通过 5V 或 3.3V 直流输入, 台式可调限流电源供电, 不从市电直接取电, 不选带开关电源或热板的主板套件.

| 练习 | 内容 | 过关门槛 | 失败回退 |
|---|---|---|---|
| H0A 基础焊接 | 一套普通贴片电阻电容, 发光二极管和小外形有引脚芯片的练习板, 有原理图, 丝印和排针测试点; 练贴片, 极性, 助焊剂用量和吸锡带 | 焊点有光泽和合适锡量, 无桥连; 按原理图测通断正确; 焊接面无明显未熔锡珠和烧伤; 限流电源下发光正常, 电流符合套件说明 | 冷焊或桥连用助焊剂和吸锡带返修; 焊盘损坏就换板或换练习件, 不把带疑问的手法带到主芯片 |
| H0B 细间距四边引脚 | 一套真正的 QFP/LQFP, 四边外露引脚, 0.5mm 间距, 常见如 LQFP48 规模, 有 LED, 测试点或可运行测试; 先对四个角和相邻引脚练习对位, 拖焊, 吸锡带清理 | 在 10 倍以上放大或手机微距下相邻引脚无桥连; 按套件原理图测通断和功能; 连续两块可重复做到; 第一块允许失败 | 吸锡带清桥, 热风辅助拆件, 洗板后重检; 连练习片都反复失败时, 先增加练习板数量, 不急着给贵芯片动刀 |

工具底线: 接地温控烙铁, 合适刀头或马蹄头, 无铅焊锡和免清洗助焊剂凝胶, 吸锡带, 防静电手镊, 放大镜, 万用表, 可调限流电源, 通风和活性炭排烟, 防静电手环及台垫. 热风台不是 H0 绝对必需, 但返修方便; 预算允许就选正规数显温控产品. 含铅锡熔点低更好润湿但把铅带进家里, 家用默认无铅, 两种锡的烟都必须排走. 明细见配套采购清单.

### 4.2 H1: 第一块最小点亮板

H1 是真正第一次自己画并焊 FPGA 的自制板, 但不加外部内存, 不要求 CPU 此刻能启动 Linux. 它用一片已完成焊接的 Lattice ECP5 LFE5U-45F TQFP144 作为暂定目标, 最终以下单前闸门结果为准. 如果 ECP5 资源闸门失败或工具无法综合, 先不投 H1, 继续 H0 和 Arty 主线.

板级最小配置建议:

| 模块 | 首版做法 | 为什么 |
|---|---|---|
| FPGA | 一颗 ECP5 LFE5U-45F TQFP144, 0.5mm 四边外露引脚, 直焊 | 暂定资源最稳的外露引脚候选; 第一块板先买可承担失败风险的量, 不堆贵器件 |
| FPGA 电源 | 不先做复杂板载电源; 用多路独立可调限流台式电源提供核心约 1.1V, 辅助约 2.5V, 接口 3.3V; 板上放去耦电容和每轨测试点. 精确容差, 上电时序和复位阈值以 ECP5 数据手册和硬件检查清单为准. | ECP5 是多电源轨 SRAM 型器件, 首次通电用现成限流源便于逐轨限流和排查, 避免一边学画开关电源一边拿唯一 FPGA 试错. H1 不要求脱离实验台独立开机. |
| 去耦 | 每个电源引脚附近放数据手册建议的陶瓷去耦, 每个轨有适当大容量电容; 具体数量和容值按官方推荐与电源完整性复核 | 只凭经验少放电容会造成配置或运行不稳, 但也不必盲抄其他板子的物料清单 |
| 时钟和复位 | 预留有源 3.3V 振荡器位置或 2.54mm 时钟输入排针, 配复位按键或外部复位输入; H1 用已知良好的外部时钟模块也可 | 先确认能产生干净时钟, 再考虑板上晶振和以后 PLL; 时钟频率选型在综合和时序评估后定, 不在 H0 下单晶振 |
| 下载和调试 | 2.54mm JTAG 排针引到可靠支持 ECP5 的下载探头; 不装随机下载芯片; 串口以 3.3V TTL 电平经排针接外部 USB 转串口模块, 共地, 不是 RS-232 电压 | 降低细间距 USB 座和协议芯片风险; 先借或买对应 ECP5 的探针, 具体型号等 FPGA 选型正式锁定再买 |
| 人机观察 | 至少一个电源指示灯和两个用户 LED, 复位/时钟/配置完成/串口 TX 等关键网络的测试点, 四角固定孔; 建议板外形先控制在约 100mm x 80mm 内, 以好焊和好测为先, 最终尺寸待用户定 | 测试点决定能不能安全测, 比堆接口更能提高首次成功率 |
| 非易失配置 | H1 先只经 JTAG 下载到 FPGA 内部易失配置存储; 板上预留 3.3V, SOIC-8 宽体等易焊封装的 SPI NOR 闪存位置和配置电阻, 可先不装; 以后由经验证的配置流程烧写 | 先分离板子是否活着的变量; ECP5 是 SRAM 型, 断电后要重新配置, 真正独立冷启动需要非易失存储 |
| 首版不装 | SDRAM, USB 主机, 视频发送, 以太网物理层, 声卡, 复杂电源和机箱 | 一次只增加一类主要风险 |

H1 上电和验收顺序:

1. 焊完先洗板, 放大镜逐边查桥连和偏移, 补焊可疑点, 不带电测各电压轨对地电阻, 查相邻脚是否短路.
2. 接限流电源前确认每个探头的电压设置, 电流上限先取保守小值, 并以数据手册和电源工具估算为准. 台面上同时使用多路电源时防接错, 标清地线和电压轨颜色, 每路都有限流.
3. 按官方允许的上电顺序或电源管理要求加电, 先空测或低压确认, 再逐轨到正确值, 观察电流是否合理. 不能在 FPGA 未上某些电源时由外部设备向它的输入输出脚灌电.
4. 下载器读芯片身份, 先下载独立于 CPU 的测试图: 内部时钟分频让 LED 闪, 串口持续发心跳. 这证明供电, 配置, 时钟, 管脚和外设基本通路. 需要时用示波器或逻辑分析仪看时钟和串口波形, 不靠猜测.
5. 再下载已适配的星璃核小自检或上板测试镜像, 在片内小存储运行, 串口输出结果. 此时不宣称能跑 Linux.
6. 若装配置闪存, 验证 JTAG 能经 FPGA 间接烧写或直接烧写, 冷启动多次都能自动完成配置并出现心跳; 再进入 H2.

常见 H1 失败与回退:

- 焊桥: 加免清洗助焊剂, 用吸锡带拖走多余锡, 洗后放大复查. QFP 同一处反复烫到焊盘发暗或翘起时停手, 用热风拆下换片, 不在坏焊盘上继续猛烫.
- 某轨短路或电流触限: 立即断电, 先查电源和地去向, 极性电容, 相邻脚桥连, 电容击穿或错件; 不靠增大电流上限硬顶.
- 识别不到芯片: 逐项查 JTAG 线序, 探头和目标电压兼容性, FPGA 各电源, 复位和配置脚上下拉, 先解决基本条件, 不随意改 RTL.
- 能识别但配置不进或 LED 不闪: 用最简单的原厂模板或测试图确认工具链和探头, 再查时钟是否起振, 配置模式脚, 引脚约束; 如果是工具或器件支持问题, 回 Arty 主线, 手焊线暂停, 不把调试失误误判成 CPU 设计失败.
- 板子已损坏到修不好: H1 只装便宜且可替换的基本元件, 不在第一块板上先焊昂贵或不可换的器件; 改版重投前把测试点和封装问题修掉. 失败是这条学习线的预期成本, 不能动用影响主线验证的器件和预算.

### 4.3 H2a/H2b/H2c: 从能亮到能跑最小 Linux

H2 可在 H1 通过后做独立内存子板/新一版主板, 或在 H1 设计时预留焊盘但先不装. 为降低风险, 推荐 H1 的干净基线通过后再投带内存的正式板或装配内存. 首版内存固定为单颗 16 位 512Mbit 3.3V SDR SDRAM TSOP54, 具体型号下单前复核.

| 子阶段 | 目标 | 必要检验门槛 | 失败回退 |
|---|---|---|---|
| H2a 装配和静态检查 | 焊上内存及全部去耦, 时钟, 数据, 控制测试点可测; 仍先用限流电源 | 放大镜检查每个引脚无锡桥和偏位; 断电测各电源对地和邻近脚; 给 3.3V 时先不驱动 FPGA 数据脚或确保 FPGA 已正常上电, 以防反灌; 空载电流无异常. | 用助焊剂和吸锡带修桥; 引脚翘起或焊盘损坏时及时停手, 热风返修或重投, 不带电反复试. |
| H2b 内存专项测试 | 在 FPGA 内做一个最小内存测试图, 能初始化并连续读写; 可先不接 CPU | 上电初始化无挂死; 地址线逐位走 1 和走 0, 数据线逐位模式, 多存储体边界, 低半字和高半字, 字节掩码, 棋盘格和地址值模式等测试全部通过; 刷新运行下重复回读正确; 测试覆盖整片 64MiB 或明确记录已覆盖范围; 记录工作频率和实测信号质量. | 先降时钟, 增加等待周期查时序; 查电源纹波, 去耦, 走线, 引脚焊接; 还不行改内存控制器或重投内存板. 未过此门不接 Linux. |
| H2c CPU 接内存 | 将星璃核的存储接口通过适配逻辑接到自研控制器, 运行内存自检和基础程序 | CPU 能取指和执行, 通过 CPU 发起的内存读写测试和无内存时的仿真结果一致; 能运行自检和基本系统程序, 记录真实资源, 主频, 功耗. | 把 CPU 和内存问题分开: 内存专项图通过时先修适配或 CPU 时序, 必要时降频或暂停合流. |
| H2d 最小 Linux | 用裁剪内核和最小用户态, 串口控制台, 初始可先由调试/加载通道把镜像放入 RAM; 独立冷启动是下一个增量 | 真正完成内核到用户态启动, 得到 shell 提示符, 能运行少量基本命令并稳定一段时间; 记录实际物理内存, 时钟, 电流, 温度和失败日志. | 若卡在内存不足, 先确认是真不足还是配置浪费; 若无法在 64MiB 实用, 改走双颗 128MiB 方案或把 Linux 留在 Arty, 手焊板保留为自制 FPGA 硬件成果. 不以虚假成功口径宣称完成. |

关于启动介质, 需要单独决定: H1 的配置闪存只保存 FPGA 配置, 不等于 x86 Linux 磁盘. CPU 要启动内核, 要么由已实现的固件从串口或其他调试通道接收后再跳到内核, 要么板上有 CPU 能读取并能容纳内核加初始内存盘的非易失介质, 例如足够大的 SPI NOR 或以后加 SD 卡. 现有 CPU 启动路径和固件能力尚未覆盖这一整段, 因此 H2d 可以先用线上下载证明 Linux 可运行, 但"不接电脑自动开机进 Linux"需要另算一个明确阶段, 不能在焊完内存时自动成立.

串口方向也要提醒: 仅输出启动日志只需要发送方向, 但登录后输入命令需要可靠的接收方向和终端软件. 应核对现有核心是否已有可用接收通道; 若目前只做了发送, 补齐接收和中断或轮询处理是额外的软件与 RTL 工作, 不能由焊板自动补齐. 这不改变本文件的板级方案.

### 4.4 以后可加, 但不在首版抢跑

板载电源稳压器, 配置闪存, 大容量数据闪存或 SD 卡, 机箱, PS/2 键盘或 USB, 串口转显示的字模终端等都可以以后做. 若只想要最小可启动 Linux, 串口已够观察, 显示和键盘不是必需. 等 H2 Linux 跑通再按需求逐步加, 不把首版做成不可调试的大整合.

## 5. 板级设计与高风险点

### 5.1 电路板层数和布局

- H0 是现成套件, 不要求自己画高速板.
- H1 和 H2 建议至少四层板, H2 强烈不建议为省事用双面板跑内存. 推荐顶层走主要信号和元件, 相邻完整地平面作回流, 内层电源或分区供电, 底层少量走线或地. 具体板厂叠层和阻抗以实际下单规则为准.
- 0.5mm QFP 和 0.8mm TSOP 焊盘必须用厂商推荐焊盘或经核验的库并打印/放大核对; 不要用来源不明封装. 引脚 1 和芯片极性在丝印上醒目标出.
- FPGA 每个电源脚就近去耦, 不要只在板边放一颗大电容; 电源入口和每个轨留测量点与地夹点. 尽量让测试点可安全钩住, 避免表笔滑到相邻引脚短路.
- 内存放在 FPGA 附近, 时钟, 地址和控制在短距离内按组走, 数据按高字节和低字节配合各自掩码走; 高边沿速率的信号下方不要跨地平面裂缝. 线和过孔数量多时保持回流连续比盲目等长更重要.
- 时钟输出和回读数据需根据 ECP5 引脚能力和数据手册时钟方案选择, 不假设任意普通 IO 都能当时钟. 时钟线尽量避免长支路, 必要时预留串阻位置; 是否贴装由仿真和实测决定.
- 第一块正式板建议约 100mm x 80mm, 放得下 2.54mm 排针和四角安装孔即可, 太大增加布线, 太小难返修; 最终尺寸由用户决定.

### 5.2 电源和上电

- ECP5 核心电压典型约 1.1V, 数据手册推荐范围约 1.045V 到 1.155V; 辅助约 2.5V, 推荐范围约 2.375V 到 2.625V; 各输入输出组按所选标准供电, SDRAM, JTAG 和配置组用兼容 3.3V 的电压. 具体最大值, 上电复位和上下电行为以最新官方数据手册和硬件检查清单为准.
- 不确定多轨先后时不要凭感觉乱序. 首次调试用独立限流电源, 按官方推荐控制上电, 避免在某一轨缺失时向接口灌电流; 所有设备共地但不要把电源输出正负接反.
- 板载稳压器什么时候加: H1 不必先做; H2 若想脱离多路台式电源, 必须在实际功耗估算和测量后选型, 留出电流和散热余量, 加上电使能和电源良好监测. 开关电源纹波和电感布局不好会引入难查的间歇故障, 不要把它当最简单步骤.
- SDRAM 3.3V 和 FPGA 接口组共用同一电压级别不意味着可随意连接, 需确保 FPGA IO 组电压设对且电源时序不产生反灌; 每个颗粒电源脚就地放去耦.

### 5.3 内存时序和信号完整性

- 首版目标不是跑满芯片标称频率. 先选低而稳的时钟, 用工具做静态时序分析, 上板后用示波器验证 SDRAM 时钟到命令和地址的相对时序, 读取时数据采样窗口和建立保持余量. 没有示波器时也可以用自测和降频排查, 但高速边界不能靠猜.
- 输出时钟到 SDRAM 的走线延迟, 数据从 SDRAM 回 FPGA 的往返延迟, 都可能使高速时读错. 时钟初相位调整, 输出延迟单元或降频属于控制器和顶层时序设计内容, 由后续实现和实测确定.
- 数据线不必全部按内存时钟等长, 但同组内偏差应受预算约束; 地址控制也按时钟相对关系约束. 不要从网上照搬 DDR 的长度匹配规则到单倍速率 SDRAM. 用工具和实测.
- 坏内存的典型表现是偶发位翻转, 不同地址随机出错, 升温后出错, 刚刷新附近正确但放久后数据丢失. 测试必须覆盖边界和反复刷新后的回读, 不能只打印一次"内存OK".

### 5.4 下载, 启动和电平

- JTAG 只管下载调试, ECP5 需要外部非易失闪存才能在断电后自己加载配置. 先用 JTAG 证明能配置, 再加闪存; 闪存必须是厂商支持容量和命令集, 3.3V, SOIC-8 等易焊封装, 引脚定义和上拉按要求接. 不让用户先买错闪存.
- 外部 USB 转串口模块一定是 3.3V TTL 电平并确认引脚排列; 传统串口 DB9 的 RS-232 正负高摆幅可能直接损坏 FPGA 管脚, 不能直接接.
- 不要用 FPGA 引脚直接接收按钮或外部长线而没有适当保护; 限流电阻, 去抖, 静电防护按需要添加, 调试口注意防静电.

### 5.5 常见手工焊坑

- 烙铁温度不够或停留过久: 冷焊, 拉尖, 焊盘翘起或芯片热损伤. 用温控, 合适头子, 足够助焊剂和预热练习解决, 不要靠猛压.
- 助焊剂过量或不足: 不足难润湿易拉桥, 过量残渣影响目检且受热冒烟. 洗板后用放大镜复查, 不把未清洗又看不清的桥当通过.
- 热风温度风速过高: 吹移位, 吹飞小阻容, 甚至塑料变形. 固定板子, 小风速, 先练习.
- 轻信万用表通断就上电: 通断检查和观察只能减少风险, 不能保证芯片没焊反或电源没短路; 首次上电仍用限流.
- 忽略静电和工具接地: FPGA 和 DRAM 都是静电敏感器件, 只在良好接地台垫和手环下操作, 不用时放防静电包装.

## 6. 硬件和电子设计自动化工具建议

### 6.1 软件方向, 本次不安装

| 用途 | 建议 | 注意 |
|---|---|---|
| 原理图, 封装, 电路板设计 | KiCad 当前稳定版, 开源免费; H0 不需要 EDA, H1 前再装并练手 | 自己核验封装尺寸和引脚编号; 先做简单板跑通流程; 画完做电气规则和间距检查, 请人或借助清单复核后再打样 |
| 板级电路仿真 | 可用 ngspice, LTspice 等对电源滤波, 上电瞬态或去耦做辅助分析; 厂商 IBIS 模型用于后续信号完整性 | 新手不必一开始做复杂仿真; 仿真模型和板厂叠层为准, 没模型就不假装仿真过 |
| 逻辑仿真 | 沿用项目现有可用的 RTL 仿真方法验证控制器和适配逻辑, 可配 Verilator 或 Icarus 等开源工具, 以现有工程实际支持为准 | 本文件不生成源码, 不安装工具; 先做内存控制器行为模型和自检, 再做带时序的门级/板级验证 |
| 通用 FPGA 开源流程 | ECP5 有 Project Trellis 位流数据库, 配合 Yosys 综合和 nextpnr 布局布线, 工具和器件支持可公开查到 | 开源工具对完整 SystemVerilog 支持有限, 当前项目用 SystemVerilog, 不等于直接可综合; 需实际试编或使用获许可的厂商工具 |
| 厂商 FPGA 工具 | ECP5 对应 Lattice Diamond 流程, 官方产品页和参考设计均列 Diamond; 官方说明有免费许可选项, 同时也要商业许可, 必须核对免费版覆盖的器件和功能以及所选 45F 用途 | 免费许可不是所有功能或所有器件无条件可用; 何时下载, 装哪个版本, 由后续负责人决定, 本方案不安装. 高云标准版许可证和封装支持更需先确认. |

工具选择不花钱买高级仿真器也能开始 H0. 只有当选型闸门要求综合时才装目标厂商工具. 不要先买一堆不兼容的下载器和开发板.

### 6.2 开发板迁移影响

Arty A7-100T 的 AMD Artix-7 是球脚封装, 它的板载 DDR3L 内存和 Vivado 流程不能直接搬到手工 QFP 板. 如果走 ECP5 手焊线, 至少要做:

1. 独立 FPGA 工程: 顶层, 时钟输入, 复位同步, 管脚位置和电平约束, 时序约束, 位流和下载全都重做. 管脚号不能沿用 Arty.
2. 时钟和原语适配: 时钟产生, 锁相环, 复位, 输入输出缓冲和双向外存数据脚的三态缓冲, 可能需要厂商原语或推断. 最好放在单独的板级顶层和封装层, CPU 核心保持厂商无关.
3. 配置重启: Arty 有板载下载电路和管理, 自制板要自己处理 JTAG 排针, 配置模式, 上电顺序, 闪存烧写和自动启动.
4. 存储路径: Arty 是现成板载 DDR3L 配合厂商存储接口方案, 控制器逻辑要占用不少 FPGA 资源; 手焊板 H2 是自研单倍速率 SDR 控制器. 协议, 物理层和工具都不同, 这不算把 Arty 的决定"移植"过来, 而是另一条路线的独立模块. Artix-7 的综合报告也不能当作 ECP5 上新增控制器开销的实测.
5. 资源数据: Vivado 对 Artix-7 的报告是主线真实性的证据, 但不能代替 ECP5 综合和布局布线报告; 两家芯片内部结构不同.
6. 源码兼容: 当前 RTL 只有仿真验证, 尚未综合. 换厂商后第一步是实测语法和工具支持, 可能要为综合改写部分 SystemVerilog 写法, 但本轮不改 RTL, 也不预先断言难度. 如果开源工具不能承载, 再评估免费或正版厂商工具许可.

因此, 换到 ECP5 的影响主要在板级, 工具链和内存控制器; 尽量保持 CPU 核心通用. 不建议为了迁就手焊去改 CPU 内部微架构. 如果用户不愿换离 AMD 或不愿承担另一套工具链, 手焊线就只做到练习板或搁置, Arty 主线照常, 这是可接受的降级, 不是失败.

## 7. 风险台账和回退顺序

| 风险 | 早期识别 | 预防 | 触发后的回退 |
|---|---|---|---|
| 44K LUT4 实际不够或时序过不了 | 2.4 节第一道闸门, 先综合再买片 | 先跑目标器件完整综合和布局布线, 留真实余量 | 不投 H1; 继续 Arty; 评估其他外露引脚方案或以后接受球脚贴片服务 |
| 高云 QFP 或工具许可落空 | 采购前查最新原厂手册和授权渠道, 实测工具许可 | 不选它当首版首选, 不先买片和画封装 | 回 ECP5 路线或暂不换厂商 |
| 开源或厂商工具不能直接综合 SystemVerilog | 综合前先试编现有源码 | 保持核心可移植, 把不兼容写在实测报告 | 用合规厂商工具或小范围语法适配; 不在没测过时改架构 |
| 手焊桥连或焊坏 QFP/TSOP | H0 反复练习, 每板放大检查 | 先练 0.5mm, 准备吸锡带/热风/备用件, H1 先用便宜外围 | 返修, 换芯片, 重投小板; 焊坏练习板不算项目失败 |
| 上电接错, 过压或反灌烧片 | 限流电源, 清楚标注, 上电前测轨, 防反灌 | 多轨独立限流, 不在带电时插拔, 使用防静电 | 立即断电查因, 不反复试; 修板或重投, 记录教训 |
| SDR 控制器或板级时序调不通 | 先仿真再上板, H2b 专项测试 | 低频起步, 测试点齐全, 预留串阻和时钟调整空间 | 降频, 调相位和驱动, 修时序; 仍不行重投或停在 H1 |
| 64MiB 跑不动目标 Linux | 早点用真实候选内核和最小用户态评估, 看实际日志 | 只承诺定制极小系统; 控制内核配置和用户态体积 | 先优化精简; 不达标改双颗 128MiB 或 Linux 留 Arty |
| 时间或预算被手焊线拉长 | 分阶段投入, 不一次买齐贵器件 | H0/H1 可承受失败, 主线和手焊线并行; 下单前二次确认封装 | 手焊线降级为自制 FPGA 学习板, 主线优先, 不因沉没成本继续加码 |

## 8. 需要用户拍板的少数选择

只要下面四项. 前两项决定是否继续往下设计, 第三项决定内存和软件目标, 第四项决定第一批投板和工位花费.

1. 是否同意手焊板暂按 Lattice ECP5 LFE5U-45F TQFP144 评估和准备, 即接受为手焊而改用 AMD 之外的厂商, 但先不买 FPGA 芯片, 等现有 RTL 的目标综合结果出来再决定投板. 如果坚持 AMD 或现在就要押高云, 请直接说明, 路线和风险要改.
2. 是否接受首版"自制主板电路和控制器 + 向原厂或授权渠道购买可采购的 SDR SDRAM 颗粒"; 推荐先单颗 16 位 512Mbit 即 64MiB, 把 128MiB 双颗留给更实用 Linux 的二期. 这是确认自制边界, 不是要求今天下单颗粒.
3. 首版 Linux 的目标是否接受"定制极小内核 + 极小用户态, 无图形, 无桌面, 只走串口, 先允许由电脑加载镜像启动"; 还是要求第一天就能脱机自动启动, 甚至要跑较完整的发行版. 后一种需求需要更高内存和额外启动存储, 路线和周期不同.
4. 明天工具预算选 A 入门够用, B 稳妥推荐还是 C 充裕配置, 以及以后板卡尺寸是否可先按约 100mm x 80mm 的小板做. 推荐 B 档电烙铁/电源/排烟/放大检查, 热风作为返修配置; H0 练习板和工具现在可下单, 所有芯片, 晶振, 闪存和下载器等型号门通过后再说.

推荐默认组合是: 1 接受暂定 ECP5 并等综合闸门; 2 接受商品颗粒和单颗 64MiB 首版; 3 接受定制极小系统, 串口, 启动介质作为明确增量; 4 B 档工具和先买练习板. 用户不改默认也能推进 H0 和资源评估.

## 9. 资料来源和查证边界

查证日期均为 2026-12-18. 官方厂商页面和器件数据为准, 分销页面只作工业级封装仍在售的辅助佐证; 不引用价格, 库存和交期.

1. Lattice 官方 ECP5/ECP5-5G 产品页: 家族 LUT, 存储, 乘法器, 锁相环和封装表, 以及数据手册, 硬件检查清单, 引脚文件, 配置与内存用户指南索引. https://www.latticesemi.com/en/Products/FPGAandCPLD/ECP5
2. DigiKey 的 Lattice LFE5U-45F TQFP144 公开产品列表, 用于核对四边外露 144 脚型号确实列有货并在售, 显示 98 个输入输出, 约 44K 逻辑单元, 约 1.99Mb 总存储. 仅作可得性佐证, 不照抄在线库存或价格. https://www.digikey.sg/zh/products/detail/lattice-semiconductor-corporation/LFE5U-45F-6TG144C/18138924
3. Lattice 官方 Diamond 产品与许可说明页: ECP5 使用的厂商流程, 有免费和商业许可选项, 具体器件与功能覆盖需逐项核对. https://www.latticesemi.com/Products/DesignSoftwareAndIP/FPGAandLDS/LatticeDiamond
4. YosysHQ Project Trellis 开源位流数据库及工具仓库, 可见 LFE5U-45F 数据和数据库含 TQFP144 封装的提交. https://github.com/YosysHQ/prjtrellis 和 https://github.com/YosysHQ/prjtrellis-db
5. 高云官方 Arora II FPGA 产品页: GW2A 和 GW2AR-18 资源与封装列表. https://www.gowinsemi.com/en/product/arora-ii-fpga/
6. 高云官方文档索引: 显示 GW2AR 数据手册 DS226 最新版本 2.7E, 日期 31/07/2026, 以及引脚手册版本; 本次未能读取最新完整正文. https://www.gowinsemi.com/en/document/main/product/38/?support_search=&type=version&order=DESC&page=1
7. 旧版高云 GW2AR 数据手册 DS226 2.3E 的外部托管副本, 本次通过公开检索索引读到修订摘要: 2023-02-27 的 2.2E 版本移除 GW2AR-18 的 LQ144 和 LQ176 封装. 直接下载未成功, 采购前必须以原厂最新版为准. https://alcom.be/uploads/DS226-2.3E_GW2AR-series-of-FPGA-Products-Data-Sheet.pdf
8. 高云 GW2AR-18 引脚手册日文版公开文件, 本次通过检索摘要看到修订记录显示 2023-03-10 的 1.7J 版删除 LQ176 和 LQ144; 未逐页读取全文, 只作封装变动风险佐证. https://www.gowinsemi.com/upload/database_doc/1850/document_ja/64a298b36b9ee.pdf?_file=database_doc%2F1850%2Fdocument_ja%2F64a298b36b9ee.pdf
9. Sipeed 维护的高云 Tang 系列 IDE 安装说明: 标准版需许可证, 教育版免许可但只支持有限型号, 页面注明更新日期. 属厂商合作板卡生态文档, 不是高云许可证法律保证, 仅用于提示风险. https://wiki.sipeed.com/hardware/en/tang/common-doc/get_started/install-the-ide.html
10. Alliance Memory 官方 AS4C32M16SB 产品页: 512Mbit, 32M x 16, TSOP II 54 脚, 列出 -6TIN 等型号. https://www.alliancememory.com/as4c32m16sb/
11. Alliance Memory 官方 AS4C32M16SC 产品页: 512Mbit, 32M x 16, 54 针 TSOP II, 列 -7TIN 等. https://www.alliancememory.com/as4c32m16sc/
12. Alliance Memory 官方同步动态内存产品总览: 列 3.3V 供电的 AS4C32M16SB/SC 等系列, 54 针 TSOP II 封装, 并说明有可替换旧款 Micron SDR SDRAM 的型号. 具体电压容差, CAS 延迟和时序以原厂对应料号最新数据手册为准, 采购前下载完整版本核对. https://www.alliancememory.com/product/synchronous-drams/
13. Micron 旧型号 MT48LC32M16A2P 原厂页面标注 Obsolete, 说明同类旧 SDR SDRAM 有停产风险, 不能随意囤旧型号. https://sg.micron.com/products/obsolete/obsolete-sdram/part-catalog/part-detail/mt48lc32m16a2p-75-c
14. ECP5 官方数据手册公开摘录: 核心 1.1V, 辅助 2.5V, 配置与 JTAG 组在内的输入输出供电和上电复位说明; 采购和画板前须下载官方最新 FPGA-DS-02012 与 FPGA-TN-02038 原版逐条核对. 本文件不替代原厂数据手册.
15. Alpine Linux 社区维护的官方 wiki 硬件要求页, x86 表列启动 96MB, 安装 128MB, 同页注明数字仍在整理, 且 x86 端口要求 CMOV 和 SSE2. 用作说明 64MiB 低于主流发行版的一般量级, 不是对定制 Tiny 内核的否定, 也不代表星璃核满足其指令要求. https://wiki.alpinelinux.org/wiki/Requirements
16. Linux 内核邮件列表 2013 年历史讨论: 开发者在该串讨论中谈到极小 x86 32 位内核的 5MiB, 8MiB 到 16MiB 内存量级. 仅作内核本身可以很小的背景, 不是现代内核测试数据, 更不代表本 CPU 已验证. https://lkml.org/lkml/2013/3/6/523
17. 装配和静电通用参考: IPC J-STD-001 对电气电子焊接组件的要求, ANSI/ESD S20.20 防静电控制方案. 本文件不给标准全文, 操作门槛是工程建议, 不是认证培训.
18. Digilent Arty A7 参考手册: 板载 256MB DDR3L 和 16MB 串行闪存及管脚连接; AMD 7 系列存储接口方案资料显示其为 Vivado 生成的接口核, 需占用可编程逻辑资源, 不能假设 Artix-7 有免逻辑开销的硬控制器可直接照搬到 ECP5. https://digilent.com/reference/programmable-logic/arty-a7/reference-manual 和 https://docs.amd.com/api/khub/documents/7b4Th7H78dnaWvBcej5x4g/content

## 10. 术语小抄

- FPGA: 可编程逻辑芯片, 手焊首版的"处理器芯片"是它内部配置出来的电路, 不是定制流片.
- LUT4: 四输入查找表, 粗略衡量 FPGA 逻辑容量; 4K 即约四千个.
- BRAM/块存储: FPGA 内部专门做存储的小块; 本文件按千比特 Kb 或兆比特 Mb 列, 8 位为一字节.
- PLL: 锁相环, 用来稳定时钟和生成不同频率.
- IO/引脚: 芯片与电路板连接的脚; 用户输入输出指可用于信号的脚, 不含或不同于电源脚, 看表格口径.
- QFP/LQFP/TQFP: 四边都有外露引脚的扁平封装, 本方案只选 0.5mm 间距的实际可焊型号.
- TSOP: 两侧有外露细引脚的内存封装, 本方案候选为 54 脚, 0.8mm 间距.
- JTAG: 下载和边界扫描调试用的接口; 芯片断电后仍要靠非易失闪存恢复配置.
- SDR SDRAM: 单倍速率同步动态内存, 每个时钟沿传一次数据; 需要初始化和周期刷新, 比静态内存复杂但容量大.
- 限流电源: 可同时设定输出电压和最大输出电流的台式电源; 上电异常时把电流限制住, 降低烧板风险.
