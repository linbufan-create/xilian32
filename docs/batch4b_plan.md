# Batch 4B Plan and Falsifiable Contract: Paging, Page-Fault Recovery, and Ring3 Async Preemption (English)

**[English](batch4b_plan.en.md) | [中文](batch4b_plan.zh.md)**

---

# Batch 4B Plan and Falsifiable Contract: Paging, Page-Fault Recovery, and Ring3 Async Preemption (English)

> Status: Written plan after 2026-12-19 03:10; revised to v2 at 03:20 per lead/verification review: transactional pending A/D (including fetch transaction), CR0 exact legal bitmap and decision expression, INVLPG invalidates all matching entries, per-instruction/path migration coverage list as S1/S2 deliverables, explicit PDE.PS/PTE.PAT RSVD judgment is this device's choice, S1 strictly forbids pre-doing TLB/A-D.
> **Not yet implemented, no 4B RTL frozen, no 4B test passed**.
> 4A+CMPXCHG8B merge candidate `snapshots/xianli32_b4a_cmp8_19e7b351` remains read-only, independent acceptance verdict pending from verification side.
> This file is a 4B contract draft for lead, implementation, and independent verification review; no functional RTL written before review freeze. After approval to open new isolated directory, implement,
> do not modify old snapshot, main-tree sealed RTL, `verification/`, or verification-side golden model. Execution model remains user-decided serial multi-cycle state machine:
> one instruction at a time, no pipeline for throughput, no pre-rewrite of existing multiply/divide modules for area/timing.

## 1. Scope, basis, and non-goals

Final goal is to boot real 32-bit non-PAE Linux to BusyBox shell on self-developed SoC. 4B only solves **address translation under protected mode, page-level protection, recoverable page fault, and user-mode preempted/awakened by clock interrupt** layer; does not deliver Linux itself.
