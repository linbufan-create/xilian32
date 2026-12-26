# S4a Candidate Contract: Wakeable HLT and PIT0 IRQ0 Clock Interrupt (Define Contract First, Then Touch RTL) (English)

**[English](s4a_hlt_plan.en.md) | [中文](s4a_hlt_plan.zh.md)**

---

# S4a Candidate Contract: Wakeable HLT and PIT0 IRQ0 Clock Interrupt (Define Contract First, Then Touch RTL) (English)

Status: Updated 2026-12-19 11:35, **S4a first slice, S4a2, S4a3, S4a4 each passed independent verification and root stage slice acceptance; full S4a contract incomplete, not passed**. **S4a4 IF=0 pending then IF enabled delivery + STI shadow condition fix** has obtained independent verification and accepted by root as S4a4 this increment stage acceptance, see section 11; limited to that increment, not equal to complete S4a/S4b/M4/Linux. This page defines slice falsifiable scope and acceptance checklist; does not represent complete x86/Linux timer subsystem. Earliest baseline is stage sign-off snapshot `snapshots/xianli32_s3a1_draft_dc5aeadb` (read-only, not changed); experimental project was built in `build/c190_s4a/proj`, measured records see section 7. Only recognize respective read-only candidate snapshots, do not treat writable experimental directory as final object; subsequent increments develop from new isolated directory.

## 1. Scope and non-goals

In scope: core HLT under protected mode ring0 enters sleep wakeable by external maskable interrupt; PIT channel 0 periodic tick via 8259 master IRQ0 to core interrupt entry; ring0/ring3 clock preemption targeted; IF=0 pending not wake; CPL3 HLT precise #GP(0) and no side effects.

Non-goals: not expand to complete timer subsystem; not change PIT/PIC/UART peripheral function and default parameters; no DMA, S3b, APIC, NMI/SMI/debug wake, multi-core; not change original interrupt gate privilege rules; not claim complete i386 or real Linux running.

## 2. Compatibility switch and observable interface

Old tests mostly treat `hlt` as terminal halt (wait for `halted_o`). To not change frozen tests and old semantics, add static parameter `WAKEABLE_HLT` (bit, default 0). **It is only transitional compatibility switch**: all S4a conclusions only hold for explicit `WAKEABLE_HLT=1` configuration; default 0 only called legacy configuration preserving old terminal halt behavior, does not mean complete HLT semantics default implementation. Before final Linux integration must switch production/synthesis top to 1, and complete adaptation regression, prevent forgetting to enable.

- `xianli32_core #(.WAKEABLE_HLT(1'b0))`: old behavior unchanged, `hlt` commits then enters `S_HALT`, `halted_o=1`, does not sleep nor accept wake.
