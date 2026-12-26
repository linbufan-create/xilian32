# 4A Target Code-Segment Check Verdict Matrix and Limitation Proposal (English)

**[English](batch4a_target_checks_matrix.en.md) | [中文](batch4a_target_checks_matrix.zh.md)**

---

# 4A Target Code-Segment Check Verdict Matrix and Limitation Proposal (English)

Status: 2026-12-19 lead read-only verdict; target is the read-only candidate `snapshots/xianli32_b4a_cmp8_19e7b351`'s `rtl/xianli32_core.sv` (SHA256 `FFEB6DAF...427DA6`). This document does not modify the snapshot, testbench, or golden model.
Verdict pending lead and verification-side ruling. 4A has not yet passed independent acceptance, and no "accept" below can be treated as 4B/Linux complete.

## 1. Board contract and RTL current state

- [batch4_plan.md](batch4_plan.md) 3.3 board text updated 2026-12-19 02:50 clearly states:
  "4A only supports target selector.RPL = target DPL = newCPL of (0,0) or (3,3) combinations; combinations other than these..."
