# S4a Precise Preemption Boundary Proposal: CALL / RET / REP / Page Fault (English)

**[English](s4a_boundary_plan.en.md) | [中文](s4a_boundary_plan.zh.md)**

---

# S4a Precise Preemption Boundary Proposal: CALL / RET / REP / Page Fault (English)

Date: 2026-12-19. Status: **Test contract draft, not yet implemented or run, not accepted behavior**. Applicable object: serial multi-cycle Xingli core and its real `xianli32_soc` (PIT channel 0 mode 2 -> master 8259 IRQ0 -> vector 0x20). This draft only targets maskable hardware interrupts during user/kernel normal execution when IF=1, does not expand to complete x86 exception model. Specific RTL behavior must undergo independent targeted verification, cannot treat table below as current fact.

## 1. General principles

1. This core executes one instruction at a time, instruction internally multi-cycle. Maskable hardware interrupts sampled/delivered at instruction boundary: previous instruction's architectural effects all committed, next instruction not yet executed.
2. If interrupt arrives mid-CALL/RET instruction execution (master IRR set, CPU has acknowledged but not delivered), serial core should deliver at next boundary after that instruction fully commits, must not switch from instruction middle, must not execute same instruction twice.
3. Synchronous exceptions (especially page fault) bound to that instruction: page fault is fault, saved EIP points to triggering instruction, scene and GPR side effects per that instruction fault restart semantics; pending IRQ stays in 8259 IRR, must not replace, swallow, or duplicate synchronous exception. #PF during instruction fetch/data fetch phase takes priority over IRQ checked only after that instruction ends.
4. Each test at least records: PIT rising cycle, PIC IRR, CPU ACK/vector, saved frame (EIP/CS/EFLAGS/ESP/SS/error code/CR2), GPR/memory/ESP before/after values, EOI/ISR, IRETD target, interrupt delivery count, whether entered S_SLEEP/HLT. Main acceptance evidence uses real SoC top-level pin/UART sampling; hierarchy read-only only as corroboration, no force, no internal drive.
5. Each targeted test has program-embedded identifiable signature and UART progress, TB decodes TX pin bit-by-bit, frame error 0; only judge PASS after externally seeing expected success flag. Not relying on design self-reported count.

## 2. CALL/RET boundary contract (instruction atomic commit, must-satisfy standard boundary)

| Item | Expected contract | Observation/assertion | Possible non-defect phenomenon |
