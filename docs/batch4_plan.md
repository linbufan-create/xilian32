# Batch 4 Plan: From Ring0 Self-Test to Real Ring3 and Paging (Design Contract, Pending Implementation) (English)

**[English](batch4_plan.en.md) | [中文](batch4_plan.zh.md)**

---

# Batch 4 Plan: From Ring0 Self-Test to Real Ring3 and Paging (Design Contract, Pending Implementation) (English)

> Status: Updated 2026-12-19 02:45. 4A has been landed by an isolated implementation subagent and self-tested by the lead, frozen together with the CMPXCHG8B exact atomic fix in read-only candidate `snapshots/xianli32_b4a_cmp8_19e7b351`; evidence in its `README_CANDIDATE.md`/`CONTRACT_ADDENDUM.md`/`logs/`, main-tree RTL not yet merged, awaiting independent verification rerun. 4B paging/address translation only has the plan below, not yet implemented; do not treat this plan or 4A targeted self-test as complete protected-mode/Linux pass. Final merge snapshot `snapshots/xianli32_final_251c67c5` and old snapshots remain read-only, new code only developed in isolated copies.

## 1. Direction and basis

Final goal is to get real 32-bit non-PAE Linux to boot to BusyBox shell. Current snapshot is a true serial multi-cycle FSM, protected-mode ring0 kernel with 23/23 self-test scripts passing; audit confirms no CPL state, IRETD only pops three slots, INT gate does not check DPL and only uses current stack, LTR only caches descriptor without reading TSS, CLI/STI/POPF/HLT/IN/OUT and MOV CR etc. have no CPL/IOPL gate. Therefore the biggest structural gap now is not adding a few more integer instructions, but **privilege levels themselves**. First do a minimal falsifiable ring3 closed loop, verify the commit and rollback boundary of "drop privilege - syscall - raise privilege handling - return", then attach paging.

There is also an independent P0 precision gap with documented evidence: CMPXCHG8B success path high doubleword write failure may have already written low doubleword and ZF not updated. It can be reproduced/fixed in a separate isolated directory first, not sharing core copy with 4A, not blocking main line.

## 2. Batched route (each batch separate directory, separate acceptance)

### 4A Privilege foundation first vertical slice: ring3 + TSS stack switch + INT n + IRETD

Deliver a minimal runnable closed loop: ring0 prepares 32-bit TSS and LTR, IDT places 32-bit interrupt/trap gates, constructs five-doubleword frame IRETD enters ring3; user code executes int 0x80, CPU uses TSS.ss0/esp0 to switch to ring0 kernel stack and pushes five-slot frame; kernel IRETD returns to ring3; user code and kernel can both continue execution. Simultaneously implement CPL/IOPL gates for CLI/STI/POPF/POPFD/IRETD/HLT/IN/OUT/privileged system instructions, and ring3 segment load permission checks. See section 3 for details.
