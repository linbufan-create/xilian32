# Xingli Core RTL Lead Stage Delivery Report (as of 2026-12-19 08:25 +08:00) (English)

**[English](cpu_design_lead_final_report.en.md) | [中文](cpu_design_lead_final_report.zh.md)**

---

# Xingli Core RTL Lead Stage Delivery Report (as of 2026-12-19 08:25 +08:00) (English)

This report is design-side stage handoff and evidence index, does not replace official independent verification report. **Currently no real Linux boot completed, no FPGA synthesis/board run, main tree `rtl/` not merged with subsequent 4A/4B candidates. S3a-1 draft `snapshots/xianli32_s3a1_draft_dc5aeadb` accepted by root at draft stage (stage sign-off), scope strictly limited to frozen package listed assumptions and vectors, no unexplained RTL functional red; does not equal complete S3a/4B/Linux, does not promote to defect-free final silicon. S2-v2 limited sign-off only first-request stale translation P0 fix (walk-only), not complete S2/S1 or 4B/Linux sign-off. Subsequent RTL stages require separate root approval before starting, currently only updating docs, not touching frozen package/main tree/RTL.**

## 1. Task boundary and progress overview

- Work only in `C:\Tools\x86_cpu_from_scratch`, did not touch `C:\Tools\z86_pc_minimal`. User has set processor to serial execution model: multi-cycle state machine completes current instruction fetch/execute/commit before fetching next; no instruction overlap, no pre-rewrite for throughput/area; multiply/divide changed to iterative sequencer still belongs to serial multi-cycle baseline internal implementation, serial constraint and exception notes see `README.md`/architecture docs.
- v1 boundary default: 32-bit IA-32, no FPU/SIMD, no PAE/NX, single core, initramfs, serial headless; Linux materials prefer reusing z86_pc_minimal existing open-source 32-bit non-PAE kernel/BusyBox/toolchain, download if insufficient, M6 not yet entered real kernel boot.
- Advanced from architecture blueprint to compilable/runnable multi-version RTL candidates: basic integer/real mode/protected mode/batch instructions/software interrupt/minimal protected exception/serial and SoC self-test, then to 32-bit paging minimal model. Each step has lint, targeted self-test or regression evidence; but targeted green cannot be written as complete i386 or M2/M3 full item independent pass.

## 2. Main frozen artifacts and evidence entry

| Snapshot/work directory (read-only evidence not modified) | Design-side status and evidence entry |
|---|---|
| `snapshots/xianli32_final_251c67c5` | Basic final merge version (main tree `rtl/` same source); old core and SoC/peripheral regression, hotfix and new real-mode instruction targeted independently verified by official/verification side, see lead archive and official record. |
