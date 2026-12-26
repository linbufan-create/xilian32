## Hand-Solder Route First Order: Tools, Consumables and Practice Boards (English)

**[English](hand_solder_shopping_list.en.md) | [中文](hand_solder_shopping_list.zh.md)**

---

## Hand-Solder Route First Order: Tools, Consumables and Practice Boards (English)

Version: v0.1, 2026-12-18. Purpose: First buy general tools and practice materials. Doesn't list inventory and price, doesn't bind specific shop. Spec tiers are purchase thresholds, not already ordered or verified list.

## Conclusion First

- Can order tomorrow: Temperature-controlled iron and suitable iron tips, lead-free solder wire, no-clean flux, desoldering braid, tweezers, magnifier, ESD wrist strap and mat, digital multimeter, adjustable current-limited power supply, smoke extraction and cleaning supplies, two practice boards.
- Must wait for model determined then buy: FPGA/processor chip, its decoupling capacitors and power devices, oscillator, config memory, downloader/JTAG probe, SDRAM chips and matching adapter board. These can't be ordered based on today's info.
- Don't buy first round: Ball grid array (BGA) and kits expecting hot air gun direct-solder BGA, QFN practice kit, non-temperature-controlled iron, unknown-source power supply and hot air station, plumbing acid flux. This route only practices exposed-pin packages: QFP/LQFP with four-side exposed pins, TSOP and normal small-outline chips with two-side exposed pins.
- Safety default: Home首选 lead-free solder; flux smoke must be exhausted nearby and ventilation strengthened; before power-on use current-limited supply for first power-up, don't directly connect high-current adapter.

## Budget Tiers

Three tiers are cumulative, only indicate relative cost. A can start work, B recommended for people preparing to do boards long-term, C is comfortable or high-frequency rework config. Doesn't list specific price, doesn't infer inventory.

| Item | Tier A: Entry sufficient | Tier B: Solid recommended | Tier C: Ample config | When to buy |
|---|---|---|---|---|
| Soldering iron | Regular brand, grounded and ESD-safe, temperature adjustable with temperature display; ~60W class; at least one 1.0-2.0mm马蹄/knife tip suitable for drag soldering, one pointed or small knife tip | More stable brand solder station, fast heat-up, have original or reliable replacement tips; spare one马蹄 tip and small knife tip | High-end brand solder station or professional rework station, tips complete | Now |
| Hot air gun | Optional, first use iron to practice exposed pins; can start without buying | Have digital temp control and airflow independent hot air rework station, with small-diameter nozzle, ESD-safe | Brand rework station, iron and hot air can coordinate, accessories complete | A can delay; B/C now |
| Solder wire | 0.6mm or 0.8mm lead-free grade like SAC305, core no-clean, small roll; 0.5mm fine wire as needed | Same left, choose brand with checkable datasheet and batch, spare one fine one coarse | Same left, can also spare ultra-fine solder paste or wire for rework | Now |
| Flux | No-clean flux gel or pen, package has ingredients and usage; don't buy acid plumbing flux | Same left, spare one gel and one pen | Same left, can spare rework flux paste | Now |
| Desoldering braid, cleaning | ~1.5mm and 2.5mm flux-containing desoldering braid; brass wire cleaning ball; 99% isopropyl or dedicated cleaner, dust-free swabs/small brush | Spare desoldering braid and replacement tips; lidded solvent bottle | Same left, spare different-width braid and rework consumables | Now |
| Tweezers, cutters and辅料 | ESD-safe fine-tip tweezers one, heat-resistant silicone mat or high-temp mat, few high-temp tapes | Also spare bent tweezers, diagonal cutters, spare iron tips | Same left, add vacuum nozzle pickup pen, tweezers complete | Now |
| Inspection magnification | Lamp magnifier or head-mounted magnifier, ~10x, combined with phone macro photography | Better binocular stereo microscope, see clearly 0.5mm pin bridges and cold joints | Professional stereo microscope and good lighting | A now; upgrade later |
| Digital multimeter | Regular brand, DC voltage, resistance, continuity beep, diode range; probes intact | Same left, higher digits and faster continuity response, finer probes | Brand true RMS meter, spare fine-pin probes | Now |
| Programmable or adjustable current-limited supply | Single-channel adjustable CV/CC or current-limited supply, have short-circuit protection, output can be disabled; sufficient for 5V practice board and low-power verification | Dual-channel independent adjustable current-limited supply, each channel can independently set current limit, voltage current display clear | Three-channel or dual-channel higher-spec linear supply, better precision | Now; if only buy single-channel, later verify core board multi-rail power needs另配 |
| Smoke ventilation | Work by window or ventilated place, use exhaust fan to抽 smoke away from face and out, near solder joint; don't directly blow smoke at face | Desktop smoke absorber with activated carbon, suction port near workpiece, combined with ventilation | Better extraction arm or external-exhaust smoke extraction, activated carbon filter replaceable | Now |
| ESD protection | ESD wrist strap, connect reliable ground terminal; ESD table mat尽量配齐 | Wrist strap plus table mat plus ground wire, regular check | Complete ESD workstation | Now |
| Basic practice board | Set low-voltage DC input, include 0805 or similar SMD and SOIC small chips, LED visible, with test points or header soldering kit | Same left, add purchase one spare set | Same left, buy one or two extra sets for failure re-practice | Now |
| 0.5mm QFP practice board | Set four-side exposed pins, 0.5mm pitch QFP/LQFP kit, with schematic, test points, LED or measurable signal; common LQFP48 or so | Same left, two sets plus spare practice chips | Same left, multiple sets or higher-difficulty 0.5mm multi-pin board | Now |
| Soldering辅助 | None | Good wire cutters, desoldering helper optional, small tool tray | Rework nozzles, preheater station etc. add as needed | Later |

## How to Distinguish When Ordering

1. Iron: Ask clearly whether 220V local plug, have ground pin, have temp control and replaceable heating element. Only indicator light no temp control普通 iron don't buy. Drag-soldering four-side pins mainly rely on马蹄 or knife tip, don't only buy needle-pointed tip. Brand only as search direction, e.g. Hakko, Weller, Quick, JBC etc. all have different tiers, don't lock model, per authenticity, local voltage, after-sales and replacement tip supply.
2. Solder: Prefer lead-free. SAC305 melting point ~217°C, slightly harder to wet than traditional leaded eutectic ~183°C, but home doesn't introduce lead contamination. Don't suggest beginner secretly use leaded solder for easier soldering; if明确坚持 leaded, must have separate set of iron tips and mat, wear gloves, no eating/drinking, wash hands, waste collected separately, keep children/pets away. Ventilation necessary for both types, because harmful is flux smoke and particles, not only determined by lead.
3. Flux: Rosin and no-clean gel also need smoke extraction, repeated heating produces irritating substances. Ventilation and nearby suction more important than whether smells fragrant. Don't use hydrochloric acid, zinc chloride, plumbing acid wash paste.
4. Hot air: For普通 QFP/TSOP, after proficiency iron plus flux and desoldering braid can drag-solder and rework; hot air convenient for removing old parts and fixing bridges, but not first-day necessary. If buy, choose model with digital temp control, adjustable airflow, have suitable small nozzle; when hot air blowing board fix board well, avoid blowing away small capacitors, don't blow at people and face, turn off after use and wait nozzle cool.
5. Adjustable current-limited supply: First distinguish CV and CC. Before first power-up set correct voltage no-load, set very small current limit, connect wires then turn on output, observe whether hits current limit. Fixed adapter without CC or current limit knob can't replace. Single-channel first for practice board can; later core board has multiple voltage rails, multi-channel independent current limit safer.
6. Multimeter: Buy one with reliable continuity beep, before power-up measure power-to-ground resistance, after soldering check adjacent pin continuity, after power-up measure each rail voltage. Don't use its current range to measure voltage.
7. Practice board: Prefer DC low-voltage powered, have silkscreen and schematic, have LED or header test points, can first check bridges without power then power to see effect. 4-side QFP practice must mark 0.5mm pitch and chip pins exposed, not QFN bottom pads, not BGA. If can only find 0.8mm LQFP, first use it to enter, then补一套 0.5mm; don't directly use final FPGA chip as first practice board.
8. ESD: Wrist strap must connect reliable ground terminal via ground wire, not wearing on hand makes it useful. Before taking FPGA and memory first touch grounded table mat, chips stay in ESD packaging until use; don't wear sweater on synthetic carpet rubbing then take chips.

## Must Buy After Chip and Memory Selection

| Postponed item | Why wait | What threshold to buy by then |
|---|---|---|
| FPGA/processor chip | Currently not yet synthesized, whether resources sufficient, package stable on sale all undetermined; can't first buy expensive then solder坏 | First get target vendor synthesis report, then check on-sale package, materials and supply |
| Core power chips and inductors/capacitors | Voltage, current and power-on sequence determined by final FPGA | Per final device datasheet recommended circuit and power estimate |
| Active crystal oscillator or crystal | Frequency, output level and load capacitance determined by final clock scheme | First confirm board需求, don't guess |
| SPI config Flash | Supported capacity, command set, package and vendor tool绑定 | Use final FPGA vendor compatibility list wide-body SOIC etc. easy-solder packages |
| USB-to-JTAG downloader | Two FPGA vendors' download protocol, voltage and software support differ | First decide ECP5 or Gowin or other, then buy corresponding download cable; external USB-to-serial 3.3V module more universal, can also wait for interface determined |
| SDRAM storage chips | Capacity, width, package and lifecycle待最后核验; don't suggest stockpile first | Prefer 3.3V exposed-pin SDR SDRAM TSOP, first look at official datasheet and on-sale status |
| TSOP adapter/practice board and test clip | Depends on final storage package and pin pitch | Wait storage model determined then buy matching test socket or adapter board |
| Oscilloscope or high-speed probe | Not practice board necessary; wait确定要调 SDRAM timing then select | At least can see clearly target clock rise edge and setup/hold margin; bandwidth and probe load must match, entry can first borrow or use later |
| Prototype PCB and stencil | Can't use practice board replace formal core board, but formal board must wait schematic, package and checklist finalized | First draw and have someone review, then order; don't blind-buy off-the-shelf PCIe BGA core board |

## Safe Usage of First Practice Board

- Before soldering: Ventilation, clear desk, wrist strap grounded, only keep needed parts. After eating full and drinking water leave work area before eating again.
- During soldering: Iron back to metal stand, don't rest hot tip on wire; flux smoke exhausted upward. Rework failure suck solder clean and redo, don't rely on猛压猛烫; multiple heating hurts pads.
- After soldering: First power off cool, visual inspection and magnifier check bridges, multimeter check power and ground, then check adjacent pins. First power-up use current-limited supply, start from low-voltage correct value and conservative current limit; if焦味, smoke, current hits limit immediately shut off and disconnect load check, don't repeatedly power on碰运气.
- After use: Iron tip tin for protection, turn off hot air and cool, clean, wash hands. Leaded and lead-free materials never mix tools and mats.

## Sources and Boundaries

- Tools and tiers are general electronic assembly engineering suggestions, not purchased, not measured, don't claim any brand or shop definitely has stock.
- Candidate packages and chip resources see main plan hand_solder_board_plan.md; this list only solves first practice and first配齐 safe workstation. Formal core board BOM not in this list.

---
