# Batch 4B S1 Result and Acceptance Appendix (2026-12-19 04:30) (English)

**[English](batch4b_s1_result.en.md) | [中文](batch4b_s1_result.zh.md)**

---

# Batch 4B S1 Result and Acceptance Appendix (2026-12-19 04:30) (English)

## 1. Status and boundary

- **Status**: S1 paging minimal vertical slice implemented in isolated directory and frozen as read-only candidate `snapshots/xianli32_s1_c4120401`; design lead self-test, design-side independent peer verification (independent reference model and testbench), read-only static review all completed. Pending verification lead/root formal independent rerun and verdict. **Main tree `rtl/` not merged with S1**, still sealed baseline `251c67c5`; old snapshot and `snapshots/xianli32_b4a_cmp8_19e7b351` read-only untouched.
- **Scope**: Ring0 paging only (flat segment, CPL0), non-PAE 4KB two-level page table, walker-only (re-walk PDE/PTE on every access, no TLB/translation cache), CR0.PG/WP, CR3, CR2, CR0 exact reserved-bit rules, unified fetch/data/probe translation, write staging and exact rollback, first `#PF` and `#PG` error code/CR2/saved EIP, data read forwarding, INS/OUTS page pre-check.
- **Explicitly not in S1**: No Ring3 U/S, no R/W user page protection (MMU internal `S1_RING0_ONLY=1`, error code U always 0); no TLB/PGE, no set or writeback page-table A/D, no PSE/PAE/NX/PAT/PCID/COW/demand paging, no hardware task switch, no wakeable HLT, no ring3 clock preemption; INVLPG remains original check-then-no-op; `PDE.PS=1`, `PTE.bit7=1` (and reserved-bit positions) reported as RSVD `#PF` per this core's device choice, not claimed as complete i386 all configurations. S1 candidate is **not** M3 fully complete, much less Linux boot evidence.

## 2. Candidate and evidence location

- Read-only frozen archive: `C:\Tools\x86_cpu_from_scratch\snapshots\xianli32_s1_c4120401`
  - `rtl/xianli32_core.sv` SHA256 `41a44fc931e66ab71e392bda792fe20c338e401c2d4bc18d20218061178202f1`
  - `rtl/xianli32_mmu.sv` (new) SHA256 `c41204010360199d0929254d135e4f1c79620142341f3cc2f9560f9ebbf50bc0`
  - `rtl/xianli32_mem.sv` SHA256 `406bfd6b0f2c07c5551f56f626598c8bd9edb006e76aab286a38180551b8e135`
  - `rtl/xianli32_pkg.sv` unchanged SHA256 `1d0a3a1d09f2c28d634328a293dfdfd3adbce3bf0f76f89d6163844cb174779c`
