# 4B Translation/Physical Bypass Migration Coverage Inventory (S1/S2 Mandatory Deliverable) (English)

**[English](batch4b_translation_inventory.en.md) | [中文](batch4b_translation_inventory.zh.md)**

---

# 4B Translation/Physical Bypass Migration Coverage Inventory (S1/S2 Mandatory Deliverable) (English)

> Status: v0 seed inventory (2026-12-19). **Only template and retrieved path seeds, not completed version)**.
> Frozen baseline: `snapshots/xianli32_b4a_cmp8_19e7b351/rtl/xianli32_core.sv` (read-only, line numbers below are that candidate line number reference).
> Rule source: [batch4b_plan.md](batch4b_plan.md) sections 5/6. This file updated by 4B implementation lead with each S1, S2 frozen package submission,
> independent verification spot-checks per table and adds missed items. **Unfilled inventory / unmigrated paths must not externally claim 4B paging complete**.

## 0. Usage rules

- `TR`: This access's address is architectural linear address, must be translated and permission-checked by 4B MMU walker (S1/S2 re-walk every time); normal instruction
  #PF subject to transaction pending A/D and zero-commit boundary constraint. **Fetch, stack, GDT/LDT/IDT/TSS table access, LTR busy write all belong to TR**.
- `BY`: Only allowed for hardware page-table walker itself reading PDE/PTE, and S3b physical A/D read-modify-write. `BY` does not recursively translate, not subject to page permission,
  does not generate #PF (bus err goes #MC), used for translation itself; any other `BY` must list reason and be approved by verification.
- `N/A`: No architectural memory access; or PG=0 reset path (CR0.PG=0 linear=physical). `PLAN`: Behavior not implemented in this slice, must not write as supported.
- Each item must fill: frozen candidate RTL exact line/state machine; instruction/micro-op name; linear address calculation and access type (read/write/fetch); TR/BY;
