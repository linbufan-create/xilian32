# Xingli Core Xilian-32 FPGA Development Board Selection Threshold and Candidates (English)

**[English](fpga_board_requirements.en.md) | [中文](fpga_board_requirements.zh.md)**

---

# Xingli Core Xilian-32 FPGA Development Board Selection Threshold and Candidates (English)

> Version 0.3 (2026-12-18 22:11 final update). **User has decided: target board is Arty A7-100T (AMD Artix-7 XC7A100T), accepts Vivado and vendor MIG/DDR3L hard memory controller, toolchain and budget no issue; main memory uses onboard ready-made DDR3L memory, connected by board-level MIG hard controller, does not self-develop SDRAM controller or DRAM PHY.** Core RTL remains vendor-IP-free, board-level top integrates MIG; specific clock/reset/pin constraints and UART model checked against official manual when implementing board-level top. Have not run Vivado synthesis/implementation or board run, **no measured resource/timing/frequency conclusions**. Below historical initial screening and estimates only kept as background.

## 1. Decided premises (user decided)

- First use **ready-made FPGA development board** to verify CPU and boot chain; core interface and resource usage frozen then consider custom motherboard.
- **Main memory route decided by user (2026-12-18): abandon first-version self-developed SDRAM controller, chip parallel and self-developed DRAM PHY, switch to ready-made memory stick/ready-made solution with DRAM hard memory controller.** Therefore original v0.1 "parallel SDR SDRAM easiest to write controller" recommendation logic voided; core does not integrate DRAM controller, only keeps clear replaceable memory bus boundary, does not assume 64MiB or specific DRAM model. Board-level using ready-made hard controller/vendor memory IP is allowed board-level integration, but must verify specific board/module availability, resource usage, tool support and interface, currently not selected.
- First version is **serial headless console** (16550 UART, typical 115200 8N1), does not treat VGA/HDMI, USB, PS/2, case as v1 prerequisite; display/USB/PS/case are subsequent stages.
- Core RTL remains general, synthesizable, vendor-IP-free; board-level top handles clock/PLL/pins and ready-made hard memory controller integration.
- Target board decided Arty A7-100T; DE10-Lite/ULX3S-85F no longer selection candidates, only kept as historical background. Budget and toolchain confirmed acceptable Vivado.

## 2. Resource threshold (based on current rough estimate)

Core + basic SoC engineering scale rough estimate (see `docs/microarchitecture.md` section 9, not synthesized; does not include DRAM hard controller/PHY resources, latter must be counted per selected solution's actual synthesis report):
