# Xingli Core Precise Exception Semantics: Contract Boundary and External Semantics Cross-Check (English)

**[English](exception_semantics_deviations.en.md) | [中文](exception_semantics_deviations.zh.md)**

---

# Xingli Core Precise Exception Semantics: Contract Boundary and External Semantics Cross-Check (English)

Status: 2026-12-19 05:55 +08:00, revised per read-only research report. Research archive [2026-12-19_exception_cr2_multiwrite.md](research/2026-12-19_exception_cr2_multiwrite.md) (SHA256 `2BE1E37A34EA612A7BAFF3D7FB92D5515EDF65A96B595CD44F6351A02B6D7BFC`). This document is contract disclosure after spec/source research, does not modify any frozen snapshot; research did not run experiments on real x86 hardware, Linux, or this core, below does not fake measured conclusions.

## 1. Internal precise transaction contract (scope of implemented and design self-test)

For non-REP ordinary/stack/multi-write instructions, this core adopts all-or-nothing snapshot rollback: when any required data access triggers `#PF`, revoke the instruction's architectural writes and write buffer, restore GPR/EFLAGS/ESP/segment/CPL etc. architectural state at instruction entry, write `CR2`, and deliver `#PF` with that instruction start as saved EIP. Completed REP iterations are preserved and committed per public contract, failed iteration zero-write; after page fix, re-executing REP only does remaining count.

This internal contract is self-consistent, convenient for hardware serial state machine and software page-fault retry; multi-write stack instruction fault scene is this core's self-chosen contract, see section 2. Design-side self-test proves this core conforms to its own contract; official acceptance results for specific snapshots see respective README/logs, not replaced by this document.

## 2. Multi-write stack instruction partial completion fault scene: this core transaction rollback

- Scene: Multi-write stack instruction (high-nesting `ENTER`, `PUSHA/PUSHAD`, consecutive push `CALL`/`PUSH` etc.) has completed several pushes before crossing into non-present/restricted page, then triggers `#PF` or `#NP` class fault.
- This core behavior: After snapshot rollback, ESP restored to instruction entry value, completed push bytes not preserved; then `#PF` delivered on rolled-back ESP constructs error code/return frame. `saved EIP` still that instruction start, processor has no partial register/memory commit; after page fix, re-execute entire instruction.
- `ENTER`: Intel SDM only states final ESP write probe may also trigger `#PF`, does not specify item-by-item which bytes/EBP/ESP committed on mid-nested-push fault. LKML 2006-05-12 email thread (https://lkml.iu.edu/hypermail/linux/kernel/0605.1/1392.html) relays Tomasz Malesinski's i386 hardware measurement: `For ENTER the CPU undoes the change before raising the fault.` This only clearly covers reported large-allocation path; mid-nested push fault, other vendor/generation consistency not independently checked. This core lists that evidence as strong secondary relay not SDM explicit text; this core's ESP rollback gets strong support for that path, but does not claim to replicate all ENTER fault paths.
