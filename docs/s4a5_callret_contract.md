# S4a5 Short Contract: CALL / RET Boundary Atomic Commit (English)

**[English](s4a5_callret_contract.en.md) | [中文](s4a5_callret_contract.zh.md)**

---

# S4a5 Short Contract: CALL / RET Boundary Atomic Commit (English)

Date: 2026-12-19. Latest status: **Read-only candidate `xianli32_s4a5_callret_4a977ced3acb` has passed official independent verification, and formally accepted by root at stage (only this slice's proven scope), not complete S4a5/i386/Linux; main tree RTL not merged, frozen package not changed.**

## 0. Independent verification and stage acceptance verdict (takes priority over below candidate self-test records)

- Official verifier `cpu-verify-planner` using self-written probe/guest/checker, in independent isolated directory recompiled and ran read-only snapshot: 605 checks passed, 0 failed; read-only integrity audit 17/17; zero diff with S4a4 RTL. Report in `verification/results/` `s4a5_4a977ced_independent_*`, `docs/verification.md` has recorded formal stage acceptance note.
- Independently proven scope: 12 positive cases covering E8, FF /2 reg, FF /2 mem32 (internal and one boundary), 9A (internal and one boundary), C3, C2 imm16 (small immediate and boundary), CB, CA imm16 (small immediate and boundary); all via real PIT ch0 -> master 8259 IRQ0 -> CPU, handler writes EOI then IRETD returns. Plus two no-interrupt negative controls. Only promises section 1 listed o32 protected mode flat form, does not extrapolate to other encodings/bad stack/page fault/nesting/FPGA/Linux.
- Candidate evidence: read-only package 254 files, candidate authoritative manifest `S4A5_MANIFEST.json` SHA256 `90a6f42a7d72693c110bfdbbf705373592fa62d10a65ce044cfce3299b7306a4`; RTL 16 files byte-identical to S4a4, aggregate SHA256 `4a977ced3acb9018e08d462e26570717ff8d9dd1038eea10f927bd525a9fca9c`. Design-side self-test 697 checks 0 fail, old regression 38 PASS + 2 known historical baseline red, still design-side evidence, superseded by independent 605/0 verdict for its candidate status.
- Subsequent still needs per-item independent verification and new candidate; this file section 1 onwards preserves original contract and self-test records, for audit comparison. Stage acceptance does not equal completing entire S4a5 milestone, nor represents real Linux already started.

Historical status (covered by above verdict): isolated candidate `xianli32_s4a5_callret_4a977ced3acb` landed and completed design-side self-test and old regression, pending official independent verification. Baseline is S4a4 stage-accepted read-only snapshot `snapshots/xianli32_s4a4_sti_4a977ced3acb` (`core=f26d18f7...2976501`, RTL aggregate `4a977ced...fca9c`); candidate developed in brand new isolated directory, old frozen package and main tree RTL untouched, 16 RTL files byte-identical to S4a4 baseline (zero-change evidence candidate). Execution model continues user-decided serial multi-cycle state machine, no overlap, pipeline, or performance retrofit.

## 1. First slice only promises instruction forms already in current decoder
