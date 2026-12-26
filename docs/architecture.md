**[English](#xilian-32-architecture-blueprint-english) | [中文](#星璃核-xilian-32-架构蓝图-中文)**

---

## Xilian-32 Architecture Blueprint (English)

> **Current release baseline (D2a doc unification complete, awaiting root overall ruling; main tree RTL not promoted, not officially released; 2026-12-19; overrides all historical status paragraphs below)**: The sole canonical accepted RTL is the read-only snapshot [xianli32_s4a5_callret_4a977ced3acb](../snapshots/xianli32_s4a5_callret_4a977ced3acb/) with 16 RTL files, aggregate SHA256 `4a977ced3acb9018e08d462e26570717ff8d9dd1038eea10f927bd525a9fca9c`, core `f26d18f7...2976501`; the latest accepted software slice is the D1 real C bare-metal smoke test on that RTL (official 123 PASS / 0 FAIL, root 2026-12-19 14:30 accepted only that functional slice). Full index and strict boundaries see [release_baseline.md](release_baseline.md), official records see [verification.md](verification.md) v3.17 (UART independent timing audit section 0.13p, D2b independent read-only review section 0.13q). Main tree rtl is still the old final_251c67c5 14-module baseline; D2a only unified docs, did not change RTL/frozen snapshots/official evidence, D2b isolated read-only candidate submitted for independent review, not accepted not promoted. The sole execution model is still serial multi-cycle FSM; paging prototype/TLB draft/ring3/PIT wake/CALL-RET interrupt delivery and other stage slices exist, but full i386/RTOS/real Linux/FPGA not complete. All v0.9 and earlier "current status" below are demoted to historical records; from Section 1 onward the v1 blueprint's unimplemented parts are still long-term design, must not be read as current status.
>
> Version history: 0.9 (2026-12-19 01:20, old final_251c67c5 merge record; from Section 1 onward retains full v1 blueprint, unimplemented parts must not be treated as current status)
>
> **v0.9 historical record (old final_251c67c5 baseline, non-canonical; superseded by top D2a current release baseline)**: Execution model is still the user-decided serial multi-cycle state machine, executing and committing one instruction at a time, no overlapping execution, no pipelining; first functional correctness, synthesizable, with real-run evidence, then post-hoc optimization. hotfix1 + batch2 + batch3 merged and accepted as read-only snapshot [xianli32_final_251c67c5](../snapshots/xianli32_final_251c67c5/SNAPSHOT_INFO.txt), aggregate SHA256 `251c67c52f5c9aa715da43dc4e82397f772af92247d53b9482d73a69bf809e6b`, `core=cfb82008edc647626466af700cdd06bc5a39908f8de5af377ce71b32d19c7ef5`, `decoder=847135719043c6594959b7bc2c3e9c180641b44d4899494804d9498f044e5f2c`, `dec_pkg=bd0dd4b4424a85463bf82e0ebf70cf746520a84e82e410489fb4f5c93c5ab2ac`; main tree rtl synced. Batch1 and hotfix1 content retained; batch2 implemented CPUID (leaf 0 vendor string Xianli32RTL, non-zero leaves only claim CMOV+CX8), conservative F0 LOCK whitelist, XADD/CMPXCHG/CMPXCHG8B (memory 64-bit only, high doubleword write fault may not roll back), FS/GS push/pop, LSS/LFS/LGS, INS/OUTS; batch3 implemented 0F00 system group (SLDT/STR/LLDT/LTR/VERR/VERW), SGDT/SIDT, INVLPG (post-check architectural no-op), LAR/LSL, CR2/3/4, MOV DR, CLTS, RDTSC (real 64-bit free-running counter, non-retired non-serialized) and RDMSR/WRMSR for MSR 0x10 only. Post-merge isolated regression 23/23 scripts PASS (log build/final_251c67c5/full_regression.log), covering lint/M1 169/M2 slice 300/batch1 708/hotfix1 394 commits 6 exceptions/batch2 positive-negative/batch3 73 exceptions 6456 commits/protected/far_flags/ext_irq/muldiv438336/UART/PIC/PIT/SoC four scenarios; this is self-test evidence, final snapshot independent rerun awaiting verification side return. Still no ring3/CPL, TSS task switch, paging/TLB/PTW/page fault, real CR3/INVLPG effect, wakeable HLT, C/RTOS and real Linux boot, no FPGA synthesis on board; M2 full milestone not exited, M3-M6 incomplete. Simplified contracts, SMSW/8C/8E width, batch2/3 boundaries see docs/isa_gap_audit.md section 9.
>
> v0.8 historical record (2026-12-19 00:10, batch1 delivery and width contract check; superseded by v0.9)
>
> **v0.8 current status (overrides v0.7 historical paragraph below)**: Execution model is still serial multi-cycle FSM, one instruction at a time, first complete functional correctness, synthesizable, with measured evidence, then talk optimization. Batch1 completed and entered current tree: 0F 40-4F CMOVcc; FF /2 CALL r/m, FF /4 JMP r/m; C9 LEAVE; C8 ENTER (including nesting level and allocation); 60/61 PUSHA/POPA; E0-E2 LOOPcc, E3 JECXZ (including address width); 0F 1F /0 multi-byte NOP; D7 XLAT. Lead self-test `scripts/run_batch1_selftest.ps1` 708 commits PASS, final EAX=600d0001, 0 exceptions (`build/c190_batch1/run9_lahf.log`); isolated copy regression 11/11 PASS (`build/c190_batch1/regress_core1.log`), RTL manifest `build/c190_batch1/SNAPSHOT.sha256`, merge summary `fa69af97709640351191ac4d4208a9bb2b17991aabba4eb58b68e63873a47444`, `rtl/xianli32_core.sv` SHA256 `8be022b7ce3e187c0512787f6a4a11ba9f4ef3766d6a6b4331e7fd2ff3feb499`, decoder `1c218ba697f7...`. Verification side confirmed that core hash and independently reran M2 30/30; batch1 new instructions' independent golden and rerun by verification side, cannot treat lead self-test as independent verification. Batch2 (CPUID, legal F0 LOCK, XADD/CMPXCHG/CMPXCHG8B, FS/GS push, LSS/LFS/LGS, INS/OUTS etc.) separately assigned to dedicated implementation, not yet merged into this snapshot, unimplemented ones still recorded as #UD/unsupported; batch3 (0F00 system group, SGDT/SIDT/INVLPG, LAR/LSL/VERR/VERW, CR2-4/MOV DR, MSR/TSC policy) incomplete. SMSW and 8C/8E width check see `docs/isa_gap_audit.md` section 8.1: fixed 16-bit read-write is current modern Intel semantic snapshot, SMSW register destination high 16 undefined, only low 16 bits are independent golden assertable contract. Still missing ring3/CPL3, TSS/TR, paging/TLB/PTW/CR2-4/INVLPG/#PF, complete cross-privilege gate rules, real-mode IVT/NMI/wakeable HLT, C/RTOS, real Linux, final memory controller and FPGA synthesis/on-board; M2 not fully exited, M3-M6 incomplete.
>
> **v0.7 current status (overrides v0.6/v0.5 historical status paragraphs below)**: Execution model is still serial multi-cycle FSM, one at a time, first complete function then optimize. `rtl/xianli32_core.sv` SHA256 `e102c0755efcfe6cc70365596869d5e03fef02a485b9b7fa7704e9902a1859e6`; `rtl/xianli32_decoder.sv` SHA256 `d87900b3555cf746171ce808c6da85bd1c2eebc4c8e948241dd71de6cb01719a`. This version fixed real defects caught by verification side: legal traditional direct-address transfers A0-A3 were originally undecoded and reported #UD; now decoded by address/operand width, supporting A0/A2 byte, A1/A3 and 66/67 prefixes, segment override and default DS, bad prefix still #UD, only decoder changed not core. In-core `scripts/run_moffs_selftest.ps1` real-run 71 commits PASS (covering real mode and flat 32-bit protected mode); `pwsh -NoProfile -File scripts/run_regression.ps1` 16 items all PASS, summary `build/regression_moffs_fix.log`. Protected mode/external IRQ/SoC self-test scope same as v0.6. Independent verification on old snapshot M1 12/12, M2 23/23, PM 14/14, IRQ 10/10, SoC B three scenarios all passed, while retaining A3 expected failure evidence; new decoder snapshot independent rerun awaiting verification side completion. **Still unimplemented**: ring3/CPL3 and TSS/privilege switch, real-mode IVT/NMI/wakeable HLT, paging/TLB/PTW/CR2/CR3/CR4/INVLPG/#PF, complete cross-privilege gate rules, LOCK/CMPXCHG/CMOV etc. instructions filled by compilation measurement, final DRAM main memory, C/RTOS, real Linux, FPGA synthesis/on-board. M2 full milestone not exited, M3-M6 incomplete; see README for boundaries and evidence.
>
> v0.6 historical record (superseded by paragraph above): frozen core e102 15 scripts all PASS, independent verification M1 12/12, M2 23/23, PM 14/14, IRQ 10/10 total 59/59, SoC three independent peripheral scenarios passed.
>
> v0.5 historical record (superseded by paragraph above):
> Status: **Architecture blueprint + landed M0/M1 and several M2 vertical slices**. Currently truly runnable and passing real-run checks are: `xilian32_pkg`, `xilian32_alu`, `xilian32_regfile`, multi-cycle execution core `xilian32_core` (M1 real-mode integer; M2 shift/muldiv/string/port I/O; protected mode first version: segment cache, GDT/IDT, CR0.PE, far JMP, INT/IRETD, exception delivery), `xilian32_mem`, `xilian32_muldiv`, `xilian32_boot_rom`, `xilian32_uart16550` (SoC COM1 polling TX), `xilian32_bringup_ram` and `xilian32_soc`. Paging/TLB/PTW, ring3/TSS, far CALL/RETF, external hardware interrupt, 8259/8254, C/RTOS, Linux boot, final main memory and FPGA synthesis not yet implemented. Any performance/resource numbers in this document are estimates or targets, not measured conclusions; measured commands and logs see README.

Xilian-32 (prefix `xilian32_`, RTL top `xilian32_core`) is a from-scratch designed, simulation-first and synthesizable 32-bit IA-32 soft core. The goal is to boot a real 32-bit Linux kernel on a custom SoC and enter a BusyBox shell; near-term landing point is pure RTL simulation outside QEMU, long-term is synthesizing the same RTL to FPGA. Implementation route per user decision: **execution model chooses serial, first complete the serial version's functionality, get it running, then optimize**.

**Relationship between implementation status and blueprint (must distinguish):** The sole execution model is **serial multi-cycle FSM**: executing one instruction at a time, completing and committing before fetching/executing the next, no overlapping execution of multiple instructions, no pipelining for throughput. It consists of byte-serial variable-length decode, 16B line fetch frontend and data engine; this is not a defect, but the user's 2026-12-18 22:20 explicit v1 baseline route: "processor execution model chooses serial, first let the serial version's functionality complete, get it running, then optimize." No premature area/timing overhaul of existing combinational muldiv etc. **M0/M1 closed loop**: in-core smoke 169 commits, SoC 20 commits smoke, verification side M1 independent golden 12/12. **M2 vertical slices passed real-run**: integer/bit/muldiv/string/port I/O and A0-A3 direct-address transfers (`scripts/run_m2_selftest.ps1` 300 commits, `run_moffs_selftest.ps1` 71 commits; verification side old snapshot M2 23/23, new snapshot awaiting rerun), protected mode first version (`scripts/run_protected_smoke.ps1` 1135 commits, 17 exceptions, verification side T-PM 14/14), far CALL/RETF/flag write mask/external IRQ directed (`run_far_flags_test.ps1`, `run_ext_irq_test.ps1`, verification side old snapshot IRQ 10/10), and real 16550/8259/8254 with SoC polling/ROM cold-boot/IRQ self-test (see README). ring3/TSS, paging/TLB/PTW, real-mode IVT/NMI/wakeable HLT, final main memory, C/RTOS, FPGA synthesis and real Linux still unimplemented. Pipeline, microcode, TLB, store buffer etc. in this document are long-term references, not current RTL status.

## 1. Scope and Non-Goals

### 1.1 v1 Must Achieve

| Domain | v1 Scope |
|---|---|
| Execution mode | Reset enters 16-bit real mode (only for custom ROM boot code); switch to 32-bit protected mode; ring 0 and ring 3 |
| Segmentation | GDT/IDT basic support; CS/DS/ES/SS/FS/GS descriptor base/limit/DPL/P/A/W etc. basic bits; flat 4GB segment as primary, and support FS/GS non-zero base (Linux TLS needs) |
| Paging | 32-bit non-PAE two-level page table, 4KB pages; CR0.PE/PG/WP/CD/NW; CR3; CR2; TLB and INVLPG |
| Privilege and system | Interrupt gate/trap gate (32-bit), software INT n/INT3/IRET, CLI/STI, PUSHF/POPF, LGDT/LIDT/LLDT/LTR/LMSW/SMSW/SLDT/STR, MOV CR/DR, CPUID (minimal feature set), RDTSC, HLT wake |
| Exceptions | #DE #UD #GP #SS #NP #PF #BP #OF #DF and bus error #MC, precise definition see section 4; #DB/#NM/#MF/#AC not generated |
| Peripherals | 8259A (master-slave two chips, IA-32 compatible), 8254 PIT, 16550A UART (COM1, can loopback); no other peripherals |
| Boot | Reset vector ROM small boot stub + memory-mapped image; load real 32-bit Linux + embedded initramfs; serial console |

### 1.2 Non-Goals (v1 explicitly not doing)

- **Not doing** x87/MMX/SSE/SSE2/AVX, 3DNow!, VME, VM86, SMM, long mode/64-bit, NX/PAE/PSE/PGE/PCID, SMAP/SMEP, hardware virtualization VMX/SVM, multi-core/SMP/atomic bus lock, APIC/x2APIC/IOAPIC, ACPI/PCI/USB/PS2/display devices. x87 and SSE instructions handled as #UD (see 1.4).
- **Not doing** hardware task switch, call gate/task gate, 16-bit protected mode code segment, ring 1/2 actual use (descriptor DPL allows but tests only cover ring 0/3).
- **Not doing** performance-level features: branch predictor, out-of-order, register renaming, data cache, non-blocking memory access, multi-issue. v1 correctness takes priority over IPC.
- **Not doing** BIOS-based boot, disk/ATA/filesystem boot; initramfs embedded in kernel, no block device dependency.
- Not modifying existing `z86` project in this directory, not depending on any vendor FPGA IP or private primitives.

### 1.3 Instruction Subset Phasing (Why These Are Enough)

The complete i386 instruction set has about 300+ encoding variants. Real Linux boot does not use them uniformly: kernel boot early stage only uses a very small integer subset; after entering `init`, BusyBox and libc expand the range. Baseline takes **i686 compatible integer set, removing x87/MMX/SSE**, generated by compiler with `-march=i386 -mno-sse -msoft-float` (or `-march=i586 -mno-sse -mno-mmx -msoft-float`).

| Stage | Instruction Range | Description |
|---|---|---|
| M1 direct single uop | MOV r/m basic form, ADD/ADC/SUB/SBB/AND/OR/XOR/CMP/TEST, INC/DEC/NEG/NOT, JMP short/near, Jcc rel8/rel32, CALL/RET near, PUSH/POP r32/imm32, NOP, HLT | Enough for hand-written real-mode small programs and self-test loops |
| M2 microcode engine extension | All 8/16/32-bit shift/rotate/double-precision shift, MUL/IMUL all forms, DIV/IDIV, LEA, MOVZX/MOVSX, CBW/CWDE/CDQ, XCHG, SETcc, BT/BTS/BTR/BTC, BSF/BSR, PUSHA/POPA, PUSHF/POPF, LAHF/SAHF, LOOP/LOOPE/LOOPNE/JECXZ, near CALL/RET 16-bit form, operand/address size prefix 66/67, segment prefix, far JMP/CALL/RET, LGDT/LIDT/LLDT/LTR/LMSW/SMSW/SLDT/STR, MOV CR/DR, segment register load, CLI/STI/CLD/STD/STC/CLC/CMC, INT/INTO/IRET, MOVS/STOS/LODS/SCAS/CMPS + REP/REPE/REPNE, IN/OUT | M2 end can self-test real mode -> protected mode; REP as architectural commit/interruptible boundary |
| M3 | BSWAP, XADD, CMPXCHG, CMPXCHG8B, LOCK prefix, INVLPG, CR2/CR3/CR4 runtime access, page fault and privilege fault completion, ring3 entry and INT 0x80 return | Covers Linux process creation and copy-on-write needed basic operations |
| M4 | No new integer main body; HLT wake, STI one-instruction IF shadow, complete interrupt/exception priority, #DF; 8259/8254/UART interrupt path | Timer tick and preempt |
| M5 | Simple C program/RTOS; fill CMOVcc, UD2, multi-byte NOP (0F 1F /x), PAUSE, LEAVE, ENTER (if needed), SETcc all conditions per compiler measurement; optional CPUID/RDTSC | First run RTOS-style self-test, expose ABI-related gaps |
| M6 | Only fill gaps exposed by real Linux; focus on CPUID leaf, RDTSC, SYSENTER (prefer not enabling, rely on int 0x80), CMOV, CMPXCHG8B, LOCK, BSWAP, string operation performance | Acceptance criteria see `docs/milestones.md` |

**Reasons for not requiring SSE/PAE (needs verification with specific kernel config):**
- 32-bit x86 Linux kernel can be configured to not support floating-point/SIMD save (`CONFIG_X86_32` without enabling `CONFIG_X86_USE_3DNOW` etc.), kernel mode itself does not do SSE; user-mode BusyBox if statically linked and compiled with `-mno-sse -msoft-float`, does not need SSE. If using distribution precompiled i686 binaries, may implicitly contain SSE or i686 instructions, this is a toolchain constraint, not an IA-32 hard requirement.
- PAE only necessary when needing >4GB physical memory or NX bit. v1 does not depend on PAE/NX, non-PAE two-level page table suffices; physical memory capacity determined by final memory chip/hard controller scheme and FPGA resources (without PAE, limit 4GB). Accordingly kernel cannot enable `CONFIG_X86_PAE` (or equivalent 64-bit page table entry), also no NX, kernel needs to be configured as non-NX target.
- No SMP support, kernel should be configured `CONFIG_SMP=n`; no APIC/ACPI/PCI, boot parameters disable ACPI/APIC, use traditional 8259 + 8254 + 8250 serial port. Final configuration matrix fixed to build script before M6, avoiding "instruction set sufficient but kernel config didn't disable some feature" false problem.
- No x87: kernel `CONFIG_MATH_EMULATION` can handle user-mode floating point, or user mode completely avoids floating point. v1 returns #UD for ESC-prefixed x87/MMX/SSE encodings; if Linux kernel in early probe executes CPUID then tries to save FPU state, as long as CR0.EM/TS/MP settings and CPUID feature bits are correct (reporting no FPU, no SSE), kernel will not execute them. CR0.EM recommended set to 1 after reset (software can clear); CR0.TS does not generate #NM, because v1 does not generate #NM, kernel also will not do lazy FPU switch when CPUID reports no FPU.
- Instruction length limit 15 bytes, consistent with IA-32; exceeding 15 bytes or illegal prefix combination treated as #UD.

Final "Linux required instruction checklist" falls to independent list in `verification/isa/` (verification lead maintains), architecture only gives phasing; during M6 any new encoding filled in per "compiler/kernel actually generates", not expanding to all 386 protected mode extensions (such as ARPL, BOUND, ENTER multi-level, LAR/LSL, VERR/VERW, SLDT and other protected mode test instructions) in blueprint stage.

### 1.4 Privileged Instructions and Behaviors Not Implemented in v1

- `ARPL`, `LAR`, `LSL`, `LAR`/`VERW`, `BOUND`, `SMSW` reserved bit semantics per simplified implementation; #UD or #GP determined by decode table and frozen in M2 ISA table. Linux boot path does not depend on them; if M6 finds dependency, fill per gap.
- `#DB` (single-step, hardware breakpoint), `#NM`, `#MF`, `#AC` not generated. TF bit can be saved as EFLAGS read-write bit, but does not trigger trap; CR0.AM does not generate alignment check; debug registers DR0-DR7 only save/return MOV DR written value, do not generate breakpoints. M6 acceptance does not include ptrace single-step.
- NMI pin tied to 0 in v1; exception vector 2 not generated.
- I/O permission bits saved in EFLAGS, but ring3 IN/OUT/CLI/STI check uses IOPL; Linux user mode does not directly access ports, that check still implemented per rules and triggers #GP after TLB check.

## 2. Privilege Model, Segmentation and Paging

### 2.1 Reset State

After reset CR0=0x60000010 (ET=1, CD=1, NW=1, PE=0), EFLAGS=0x00000002, CS hidden base=0xFFFF0000, EIP=0x0000FFF0, physical fetch starts from 0xFFFFFFF0; other segment base=0, limit=0xFFFF (real mode writable). `xilian32_pkg` `RESET_*` constants are the sole source. After reset, first execute ROM top 16-byte near jump, jumping to 16-bit boot stub in high 64KB ROM window (see section 6).

### 2.2 CPL and Descriptor Cache

- CPL stored in CS selector RPL; v1 only produces 0 and 3. Each segment register has 32-bit base, 20-bit limit (already converted to byte granularity per G bit), access permission and attribute cache. Real-mode hidden cache consistent with protected mode, maintained by load rules.
- GDT/IDT base and limit stored in internal registers, loaded by LGDT/LIDT; GDTR/IDTR not writable in ring3. LDT supports only one, loaded by LLDT into LDTR selector and base/limit; GDT table entry format supports code/data segment descriptors. Call gate/task gate/16-bit gate rejected as #GP when looking up interrupt gate or far jump target.
- Code/data segment descriptors support P, DPL, S, Type, G, D/B, AVL; Accessed bit set by hardware on load/use and written back to descriptor table (writeback when needed; implementation method fixed in M2 microcode). v1 does not implement expand-down data segment; if Linux needs stack expanding-down segment then unsupported, flat stack segment as constraint.
- Segment check order: first selector/existence/type/privilege (#GP or #NP), then limit (#GP, stack segment uses #SS), finally paging #PF. Stack-class access (PUSH/POP/CALL/RET/INT/exception push) segment errors unified #SS(0).
- far jump/call/return only supports same-privilege near form and ring0 internal far direct jump; ring3 -> ring0 via interrupt gate/trap gate/INT n, return via IRET. far JMP/CALL to lower DPL non-gate descriptor, or ring0 via RETF demotion complex cases handled by simplified rules, not used in Linux boot main path.

### 2.3 Paging

- Only enabled when CR0.PE=1 and CR0.PG=1; MOV CR0 turning on PG is serialization point. Non-PAE: CR3 bit 31:12 is page directory physical base, low 12 bits ignored (PWT/PCD readback not functional). CR4.PAE fixed read 0, write PSE/PAE/PGE bits ignored (implementation optionally checks reserved bits on CR4 write, not required).
- Translation: linear address `[31:22]` indexes page directory entry PDE, `[21:12]` indexes page table entry PTE, low 12 bits page offset. PDE/PTE P, R/W, U/S, A, D used by hardware; setting A (access), D (write) requires memory writeback via dmem walker channel; writeback failure handled as #MC. PDE PS=1 (4MB page) and PAT bit not enabled, encountering PS=1 should be treated as reserved bit and explicitly handled as #PF(RSV=1) in M3; this point frozen in ISA table together with whether PSE is supported.
- Permissions: ring3 accessing U/S=0 page -> #PF(U=1); write read-only page with CR0.WP=1 (or user-mode write) -> #PF(W=1); P=0 -> #PF(P=0); reserved bit violation -> RSV=1; fetch access to non-executable page on non-NX machine only needs P=1 to be readable, so fetch page fault only caused by P=0 or permission. Error code per IA-32 format: P/W/U/RSV/ID, when P=0 other bits still filled per cause; fetch page fault does not set W, D not applicable.
- TLB: unified 32-entry fully associative, page granularity 4KB, entry contains VPN, PPN, permission bits, D bit, valid bit. Table lookup done by hardware page table walker: two-level read (page walk uses dmem `bypass=1`, does not pollute cache), fill TLB on hit. Write CR3 flushes all TLB; INVLPG invalidates TLB entry matching linear page; if INVLPG operand is not canonical linear address, clearing that entry or full flush both legal, blueprint is "invalidate if match, otherwise full flush". CR0.PG off bypasses TLB. No ASID/PCID used.
- A/D bit hardware update required by Linux (kernel usually depends on hardware setting Accessed/Dirty; not setting causes reclaim algorithm misjudgment). After writing CR0.PG or CR3, due to TLB flush, subsequent walks will re-check and writeback.
- Self-modifying code and aliasing: see microarchitecture document section 6, core is no data cache, stores sniff small instruction cache and prefetch buffer by physical address, write hitting fetch path flushes, guaranteeing write-then-fetch visibility.

## 3. Exceptions and Precision

### 3.1 Precise Definition

For a normal macro instruction:
- If it produces a synchronous fault during execution (#DE/#UD/#GP/#SS/#NP/#PF or data-side #MC), it produces no architectural commit: no destination register/flag write, no normal `xilian32_trace_t.valid`, only produces one `xilian32_exc_trace_t.valid`, where `saved_eip` is the pushed return address (faulting instruction start EIP), pushed error code is that exception's defined error code. Already committed older instructions remain unchanged; younger instructions must not produce visible side effects.
- trap class (#BP, #OF from INTO, software INT n) pushed return address is next instruction EIP, `saved_eip` same as that.
- External maskable interrupt accepted at instruction boundary, `saved_eip` is next not-yet-executed instruction EIP; no new instruction partial commit.
- REP string instruction is the only case allowing partial completion: each completed iteration counts as one architectural commit and emits normal trace (`rep=1`, non-last iteration `iter_last=0,eip` points back to REP; last iteration `iter_last=1,eip` is next instruction). Interrupt can be accepted between iterations or page fault on first memory access of next iteration; at that point `saved_eip` points to REP instruction, completed iterations (register and memory results) retained, re-executing REP only does remaining count.
- Bus error `rsp.err=1`: imem side only marks that 16B line as bad, only when execution actually reaches an instruction starting on that line does it report as #MC(18, no error code), `saved_eip` is that instruction's start EIP; merely prefetching bad line does not report exception. dmem side reports #MC on response beat, saved_eip points to macro instruction initiating that access, that failed access must not emit valid write data; if same instruction previously had successful write landed (multi-store instruction or REP previous iteration), those committed results retained. When delivering #MC, always emit one exception trace; if IDT/gate/push unavailable causing delivery failure (or error during delivery), core enters halted termination state and stops fetching, does not implement IA32_MCG_STATUS. I/O response has no err field, does not generate machine check.

### 3.2 Error Code and Priority

- Vectors with error code given by `xilian32_pkg::exc_has_error`: #DF(0), #TS(selector), #NP(selector), #SS(selector or 0), #GP(selector or 0), #PF(page fault code), #AC(0, not generated). #DE/#UD/#BP/#OF/#MC no error code.
- When multiple faults coexist on same instruction, report by "earlier stage first": fetch #UD and #PF order per IA-32 practice fetch page fault precedes decode #UD (cannot determine illegal if instruction not fetchable); decode #UD precedes any execution-time check; privilege/segment check precedes its operand's #PF; for instructions with memory source operand, #PF precedes destination-side arithmetic exception (#DE etc.); access targeting destination memory completes source operand read first, then destination write check. Complete priority table frozen in M4 ISA test, any "modify first then fault" implementation counts as unqualified.
- #DF: when delivering first exception, if contributory-class exception arises during saving old state/looking up gate/pushing, convert to #DF(8), error code 0; if #DF itself delivery fails then shutdown, core set halted and wait for reset. Normal synchronous fault combined with subsequent exception only fully implemented in M4. Exception delivery itself done by dedicated state machine/microcode, not reusing normal user stack write path commit semantics.

### 3.3 Interrupts and Shadow

- 8259 two chips cascaded to CPU maskable interrupt input; interrupt vector remapped to 0x20-0x2F during PIC initialization. CPU samples interrupt request at macro instruction commit boundary, requires IF=1, not in halt or other special blocking state, current instruction not the one prohibited by STI shadow rule, not the instruction after MOV SS/POP SS.
- STI setting IF, next instruction must complete execution before sampling interrupts; MOV SS/POP SS also delays one instruction. CLI immediately clears IF; IRET/POPF restoring IF also handled by delay-one-instruction rule (or bound to instruction boundary, per IA-32 shadow rule).
- Interrupt gate entry clears IF, trap gate keeps IF; far return IRET restores EFLAGS from stack, if returning to lower privilege level, switches stack and restores SS:ESP per IA-32 rules. NT bit does not support task return, IRET detecting NT=1 handled as #GP(0) (or simplified to not set NT, Linux does not depend).
- HLT: IF=1 and interrupt not masked enters halted; can respond to interrupt and return to instruction after HLT; reset exits halted. Without interrupt, stays forever, simulator can timeout. TRACE emits one event with eip=after HLT when entering halted.
- Software INT n gate DPL check: target is interrupt gate/trap gate requires numerically CPL <= gate's DPL (i.e. gate's DPL not lower than current privilege level), otherwise #GP(n*8+2); hardware interrupt does no DPL check. INT3(#BP) and INTO(#OF) per IA-32 rules.
- Exception/interrupt delivery (frame switch) defaults to using current TSS's SS0:ESP0 to support ring3 -> ring0; since no hardware task switch, v1 needs a minimal TSS data block (base from TR descriptor) and TR hidden base cache. Linux depends on ESP0 when switching between ring3 and kernel; M3 needs to implement that path; specific field offsets fixed in M3.

## 4. Peripherals, Address Space and Boot Image Scheme

### 4.1 Physical Address and I/O Planning (Shared by Simulation and FPGA)

| Region | Address | Description |
|---|---|---|
| RAM | Starting 0x0000_0000, capacity parameterized | Final main memory uses off-the-shelf memory chip/DRAM hard memory controller scheme, capacity and model determined after board selection, not presetting 64MiB or specific DRAM. M0/M1 simulation skeleton temporarily uses 256KiB parameterized on-chip bring-up RAM (default `MEM_AW=16`, only for verifying core and RAM wiring, not final Linux main memory). Low end 0x0-0x9FBFF for boot_params/boot data; kernel physically loaded to 0x0010_0000 |
| Debug exit | I/O 0x00F4 (write 32-bit) | Simulation testbench use: 0x10 ends simulation and reports custom code; FPGA can ignore or light LED |
| Debug character port | I/O 0x00E9 (write 8-bit) | Debug output mirrored to simulation log; Linux does not depend |
| 8259 master/slave | I/O 0x20/0x21, 0xA0/0xA1 | IRQ0 connected to 8254 channel 0, IRQ4 connected to COM1; others can connect test source/floating |
| 8254 PIT | I/O 0x40-0x43 | Channel 0 mode 2/3 connected to IRQ0; base 1.193182MHz (simulation/board can parameterize) |
| 16550A COM1 | I/O 0x3F8-0x3FF | 115200 8N1 default; THR/RBR/IER/IIR/FCR/LCR/MCR/LSR/MSR/SCR/DLL/DLM; 16B FIFO; IRQ4 |
| Boot ROM | Physical 0xFFF0_0000 - 0xFFFF_FFFF (1MB or per board parameter) | Only top 64KB visible to real mode: 0xFFFF_0000-0xFFFF_FFFF window contains boot stub; reset vector 0xFFFF_FFF0 |
| Test device (optional) | I/O 0x80 | Simulation port write can serve as progress indicator |

I/O ports only accessed via CPU's independent io channel; MMIO peripheral window if needed later placed above 0xFE00_0000 and explicitly reserved, not overlapping RAM/ROM. FPGA side if ROM uses BRAM, can shrink to 64KB window (0xFFFF_0000-0xFFFF_FFFF), boot stub placed in window suffices; 1MB only meaningful for simulation/Flash mapping. Since after reset CS.base=0xFFFF0000, real-mode fetch only active within 64KB window, no low-end ROM alias needed.

### 4.2 Boot Image and Boot Chain

1. **ROM boot stub** (custom-built, built with RTL, 16-bit real-mode code, running in 0xFFFF0000 window; part of M2+ delivery; M1 SoC skeleton only writes bring-up RAM via simulation-only `boot_we_i/boot_waddr_i/boot_wdata_i` preload port): after reset near-jump to stub code, set up minimal GDT (code32/data32 flat) and IDTR placeholder, set CR0.PE=1, far jump to 32-bit flat code, clear CR0.CD/NW (as needed), establish temporary 32-bit stack, then load from boot image source (simulation: preloaded in RAM low end or high-address ROM window image; FPGA: QSPI/BRAM packed image):
   - Scheme A (preferred, convenient for early milestones): image entirely preloaded by external/testbench to RAM specified physical address, ROM stub only fills boot_params, sets registers and jumps. Simulation testbench can directly `$readmemh` kernel image, no need to implement block device in RTL.
   - Scheme B (FPGA standalone operation): boot stub copies compressed "kernel + boot_params + initramfs" from ROM to RAM (simple decompression if needed; v1 prefers uncompressed image to simplify), then jumps. Image packing script part of M6 delivery; size must match ROM/Flash capacity.
2. **Linux entry**: per selected kernel version's `Documentation/x86/boot.rst` 32-bit boot protocol, place `boot_params` (zero page) at same physical address, %esi points to its physical address, enter kernel 32-bit entry; kernel runs above 0x0010_0000, initramfs embedded via `CONFIG_INITRAMFS_SOURCE` (or provided address/size via boot_params initrd field). Entry offset and required fields checked after M6 kernel version selection, not hardcoded from memory.
3. **Boot parameters**: `console=ttyS0,115200 earlyprintk=serial,ttyS0,115200 acpi=off noapic nolapic` (or kernel config directly disables ACPI/APIC), can add `lpj=` to avoid early calibration issue but should prioritize fixing PIT/RDTSC. Kernel config disables PAE, SMP, PCI, ACPI, APIC, x86_64, FPU-related SIMD, module loading (can all be built-in), enables 8250 serial, 8259, 8254, initramfs, devtmpfs (optional), procfs/sysfs, ELF, BusyBox needed basic syscall.
4. **User mode**: statically linked BusyBox as `/init` (or `/bin/sh` + boot script), script mounts proc/sysfs, starts shell, executes acceptance script (prints fixed marker and outputs PASS), then infinite loop or shutdown. Acceptance based on serial output and simulation exit code.

### 4.3 Kernel/Toolchain Configuration Constraints (Frozen to Script Before M6)

- Target architecture 32-bit x86, non-PAE, non-SMP (single-core UP), no ACPI/APIC, no PCI, no block device, initramfs embedded, serial headless, no x87/SIMD user code; acceptance script first adopts self-written shell self-test.
- Material source decided: M6 prioritizes **read-only verification and reuse** of `C:\Tools\z86_pc_minimal` existing open-source 32-bit non-PAE kernel, BusyBox/initramfs and toolchain, verifying whether it satisfies Xilian-32 v1; only if insufficient, separately download or supplement, not rewriting existing material, not modifying `z86_pc_minimal` directory. Toolchain, kernel and BusyBox versions recorded during reuse verification.
- **Configuration options not equal source patches (user's explicit acceptance bottom line):** M6 PASS based on directly booting **unmodified source upstream 32-bit non-PAE kernel**. Allowed are kernel Kconfig configuration and compile options (such as 32-bit, non-PAE, non-SMP, no module/APIC/ACPI, serial/initramfs config, `-march` and no-SSE floating-point ABI etc.) and self-written BusyBox initramfs/acceptance script; must not treat modifying Linux kernel source or adding bypass patches as routine means to make kernel pass. If boot fails, prioritize locating and fixing CPU RTL defects; if reused material itself contains non-upstream patches, must first explain to user and obtain confirmation, cannot default to zero-patch acceptance.
- If kernel boot accesses unimplemented MSR/privileged instruction/chipset register, record as M6 gap, prioritize filling RTL; any workaround via configuration needs justification (that feature is non-essential for v1) and must be documented, not silently skipped.

## 5. Interface Contract with Verification

- `rtl/xilian32_pkg.sv` is core and verification shared type/constant source; field names not changed, new fields must be synchronized by both sides. `rtl/xilian32_alu.sv` is combinational ALU; `rtl/xilian32_regfile.sv` is 16x32 register file (8 architectural GPR + T0-T6 temporary registers + NONE). Current lint, module smoke, in-core smoke and verification-side golden all passed (evidence see README); `rtl/xilian32_regfile.sv` and `rtl/xilian32_dec_pkg.sv` are landed files since M1, final microarchitecture can continue reusing. `rtl/xilian32_mem.sv` is 8/16/32-bit data access engine (unaligned split into byte requests), 16B line fetch engine currently located in `xilian32_core`.
- Core boundary bus (`xilian32_core` actual ports): `clk_i`, `rst_ni` (active-low reset); fetch `imem_req_o` (`valid/addr/bypass`) to `imem_req_ready_i`, response `imem_rsp_i` (`valid/data[127:0]/err`); data `dmem_req_o` (`valid/write/size/be/addr/wdata/bypass`) to `dmem_req_ready_i`, response `dmem_rsp_i` (`valid/rdata/err`). Independent 16B line fetch port and 32-bit data port each allow only one outstanding, request valid held until ready; response can be same-beat or delayed. dmem only accepts naturally aligned 1/2/4B units, unaligned access split by core into byte requests; write data right-aligned, be marks in-word bytes. Port I/O uses independent io channel (`io_req_o.valid/write/addr/size/wdata`, `io_req_ready_i`, `io_rsp_i.done/rdata`, no err), M1 does not initiate I/O. Fetch/data bypass bit reserved for page table walk, CR0.CD=1 or uncached access.
- Commit trace: `xilian32_trace_t` once per architectural commit, containing EIP, original instruction bytes (max 15B), length, GPR/EFLAGS snapshot, CR, segment selector/CS/SS base, rep/iter_last; `xilian32_exc_trace_t` emitted once when exception or external interrupt accepted, containing vector, error code, has_error, saved_eip. Their valid mutually exclusive. TRACE_LEVEL=0 all constant 0; =1 only retains compact fields and exceptions; =2 full snapshot. M0/M1 trace connection and register reset values per pkg and verification scheme.
- Interrupt and halt actual ports: `irq_i` (level), `int_vec_valid_i`, `int_vec_i[7:0]` (externally provided vector), `nmi_i`, `int_ack_o` (acknowledge when accepting interrupt), `halted_o`, debug read-only port `dbg_reg_i[5:0]`/`dbg_data_o[31:0]`. M1 does not service interrupts and I/O, these inputs tied inactive in minimal SoC skeleton; PIC INTA/vector protocol detailed in M4 and per this document/`xilian32_pkg.sv`.
- SoC skeleton boundary (early blueprint record; current integration status see top v0.7): `xilian32_soc` instantiates real `xilian32_core` and `xilian32_bringup_ram`. The latter is 4-bank synthesizable array, imem returns 16B line in one beat, can receive external or debug boot write to word address. Early skeleton only core and RAM; now also has 16550/8259/8254 and synthesizable initialization ROM connected and real-run, but final DDR main memory controller not implemented, must not treat 256KiB bring-up RAM as Linux main memory or advertise as verified synthesis result.

## 6. Trade-offs with Modifying Existing z86

- Modifying z86: reusing existing fetch/execute/bus framework, reaching bootable state may be faster, but precise exceptions, paging/SMC, peripheral semantics and verification boundaries constrained by original microarchitecture; each patch for Linux may introduce "looks like it runs, breaks in another scenario" hidden state. z86 line still independently wrapped up by another subagent, not blocking each other, can serve as reference and contrast (architecture side does not modify its directory).
- Custom Xilian-32: initially slower, but architecture designed from day one around verifiable interfaces (trace, microcode, store buffer, TLB/page table rules); ISA scope clear and checkable, long-term maintainable, can go on FPGA, can serve as independent asset. Risk is engineering volume and verification cost high, so milestones cut by "each step has runnable acceptance", and limiting microarchitecture complexity.
- Conclusion: two lines in parallel is reasonable hedge; Xilian-32 does not promise "immediately replace z86", but uses M0-M6 step-by-step acceptance as basis for whether to continue investment.

## 7. Decision Record and Pending User Ruling

**Decided (2026-12-18, including 22:11, 22:20 updates):**
- **Execution model (22:20 final ruling): serial.** User's words: "processor execution model chooses serial, first let the serial version's functionality complete, get it running, then optimize." Current stage continues to maintain "execute one instruction at a time, complete then fetch/commit next" multi-cycle state machine, no overlapping execution of multiple instructions, no pipelining for throughput, no premature area/timing overhaul of existing combinational muldiv etc. functional implementation; subagent parallelism is only development division, does not change hardware serial model. Optimization (pipeline, cache/TLB, timing area, throughput) listed as stage after functional baseline runs through, not M2 precondition.
- Landing order: on verified `xilian32_core` with serial multi-cycle FSM and clear synthesizable RTL continue filling integer/string/system instructions, protected mode, GDT/IDT, exception entry, 16550 wiring and ROM boot stub; microcode/microsequencer only locally introduced when complex instructions or precise exceptions truly need it, not tearing down and redoing. Original "classic in-order pipeline + microcode" only retained as long-term optimization reference, not current promised implementation route.
- v1 boundary: no FPU/SIMD, no PAE/NX, single-core UP, no block device, initramfs embedded, serial headless; acceptance first self-written shell self-test; user has not raised counterexample.
- M6 material: prioritize read-only verification and reuse of `C:\Tools\z86_pc_minimal` open-source 32-bit non-PAE kernel/BusyBox/initramfs/toolchain, supplement if insufficient, not rewriting existing material; acceptance based on directly booting unmodified source upstream kernel, only allowing configuration/compile options and initramfs, not treating modifying kernel source as routine means to bypass CPU defects.
- Main memory: user abandoned first-version custom SDRAM controller, chip parallel and custom DRAM PHY, adopting onboard off-the-shelf memory/DRAM hard controller scheme; CPU retains clear replaceable memory bus boundary, not assuming 64MiB or specific DRAM. Previous custom 64MiB SDRAM scheme only historical record, now void.
- **Target board decided: Arty A7-100T (AMD Artix-7 XC7A100T).** User accepts Vivado and vendor MIG/DDR3L hard memory controller, toolchain and budget both fine; main memory uses onboard DDR3L (off-the-shelf MIG hard controller), core RTL contains no vendor IP, board-level top integrates MIG only. Board-level UART per Arty A7's USB-UART and constraints, official pins/constraints checked against official manual when implementing board peripherals. Currently still not run Vivado synthesis/implementation, not providing resource, timing or on-board success claims.

**Still pending verification/freeze (not route divergence):**
1. **M6 reuse verification result**: whether existing kernel source read-only reused remains upstream unmodified, configuration is non-PAE/non-SMP/no SIMD dependency, BusyBox/initramfs is static and no SSE/x87 dependency; determined by verification whether to directly reuse or supplement small amount of missing material. Acceptance based on unmodified source upstream kernel, not modifying kernel source to bypass CPU defects.
2. **Acceptance script details**: first execute per self-written shell self-test; if user later has specified use cases or fixed PASS marker, freeze in M6.
3. **M2 vertical slice progression order**: first integer/string operations/muldiv etc. real-mode extension and keep golden all green, then protected mode/system instructions, GDT/IDT/exceptions and serial boot stub; each slice real-run regression and distinguish verified from unimplemented.

---

## 星璃核 Xilian-32 架构蓝图 (中文)

> **当前发布基线 (D2a 文档统一已完成, 等待 root 整体裁定; 主树 RTL 未提升, 未正式发布; 2026-12-19; 优先于下方所有历史现状段)**: 唯一 canonical 已验收 RTL 是只读快照 [xianli32_s4a5_callret_4a977ced3acb](../snapshots/xianli32_s4a5_callret_4a977ced3acb/) 的 16 个 RTL 文件, 聚合 SHA256 `4a977ced3acb9018e08d462e26570717ff8d9dd1038eea10f927bd525a9fca9c`, core `f26d18f7...2976501`; 最新已接受软件切片是该 RTL 上的 D1 真实 C 裸机烟测 (官方 123 PASS / 0 FAIL, root 2026-12-19 14:30 仅接受该功能切片). 完整索引与严格边界见 [release_baseline.md](release_baseline.md), 官方记录见 [verification.md](verification.md) v3.17 (UART 独立时序审查第 0.13p 节, D2b 独立只读复核第 0.13q 节). 主树 rtl 仍是旧 final_251c67c5 14 模块基线; D2a 只统一文档, 不改 RTL/冻结快照/官方证据, D2b 隔离只读候选已提交独立复核, 未验收未提升. 当前唯一执行模型仍是串行多周期 FSM; 已具分页原型/TLB 草案/ring3/PIT 唤醒/CALL-RET 中断交付等阶段切片, 但未完成完整 i386/RTOS/真实 Linux/FPGA. 下方 v0.9 及更早的“当前状态”全部降为历史记录; 第 1 节起 v1 蓝图中未实现部分仍是远期设计, 不得读成现状.
>
> 版本历史: 0.9 (2026-12-19 01:20,旧 final_251c67c5 合并记录;第 1 节起保留完整 v1 蓝图,未实现部分不得当作现状)
>
> **v0.9 历史记录(旧 final_251c67c5 基线, 非 canonical; 已被顶部 D2a 当前发布基线取代)**:执行模型仍是用户拍板的串行多周期状态机,一次只执行并提交一条指令,不重叠执行、不做流水线;先功能正确、可综合、有实跑证据,再后置优化。hotfix1 + 批次2 + 批次3已合并并验收为只读快照 [xianli32_final_251c67c5](../snapshots/xianli32_final_251c67c5/SNAPSHOT_INFO.txt),聚合SHA256 `251c67c52f5c9aa715da43dc4e82397f772af92247d53b9482d73a69bf809e6b`,`core=cfb82008edc647626466af700cdd06bc5a39908f8de5af377ce71b32d19c7ef5`,`decoder=847135719043c6594959b7bc2c3e9c180641b44d4899494804d9498f044e5f2c`,`dec_pkg=bd0dd4b4424a85463bf82e0ebf70cf746520a84e82e410489fb4f5c93c5ab2ac`;主树rtl已同步。批次1与hotfix1内容保留;批次2已实装CPUID(叶0厂商串Xianli32RTL,非0叶仅宣称CMOV+CX8)、保守F0 LOCK白名单、XADD/CMPXCHG/CMPXCHG8B(仅内存64位,高双字写故障可能不回滚)、FS/GS push/pop、LSS/LFS/LGS、INS/OUTS;批次3已实装0F00系统组(SLDT/STR/LLDT/LTR/VERR/VERW)、SGDT/SIDT、INVLPG(检查后架构no-op)、LAR/LSL、CR2/3/4、MOV DR、CLTS、RDTSC(真实64位自由运行计数器,非retired非串行化)及仅MSR 0x10的RDMSR/WRMSR。合并后隔离回归23/23脚本PASS(日志build/final_251c67c5/full_regression.log),覆盖lint/M1 169/M2切片300/batch1 708/hotfix1 394提交6异常/batch2正负向/batch3 73异常6456提交/protected/far_flags/ext_irq/muldiv438336/UART/PIC/PIT/SoC四场景;这是自测证据,最终快照独立复跑待验证侧返回。仍无ring3/CPL、TSS任务切换、分页/TLB/PTW/页错误、真实CR3/INVLPG效果、可唤醒HLT、C/RTOS与真实Linux启动,未做FPGA综合上板;M2整里程碑未退出,M3-M6未完成。简化契约、SMSW/8C/8E宽度、批次2/3边界见docs/isa_gap_audit.md第9节。
>
> v0.8 历史记录(2026-12-19 00:10,批次1交付与宽度契约核对;已被v0.9取代)
>
> **v0.8 当前状态(优先于下文 v0.7 历史段)**:执行模型仍是串行多周期 FSM,一次一条,先完成功能正确、可综合、有实测证据,再谈优化。批次1已完成并进当前树:0F 40-4F CMOVcc;FF /2 CALL r/m、FF /4 JMP r/m;C9 LEAVE;C8 ENTER(含嵌套层级与分配);60/61 PUSHA/POPA;E0-E2 LOOPcc、E3 JECXZ(含地址宽度);0F 1F /0 多字节 NOP;D7 XLAT。负责人自测 `scripts/run_batch1_selftest.ps1` 708 提交 PASS、最终 EAX=600d0001、0 异常(`build/c190_batch1/run9_lahf.log`);隔离副本回归 11/11 PASS(`build/c190_batch1/regress_core1.log`),RTL 清单 `build/c190_batch1/SNAPSHOT.sha256`,合并摘要 `fa69af97709640351191ac4d4208a9bb2b17991aabba4eb58b68e63873a47444`,`rtl/xianli32_core.sv` SHA256 `8be022b7ce3e187c0512787f6a4a11ba9f4ef3766d6a6b4331e7fd2ff3feb499`,decoder `1c218ba697f7...`。验证侧确认该 core 哈希并独立重跑 M2 30/30;批次1新指令的独立 golden 与复跑由验证侧进行,不能把负责人自测当独立验证。批次2(CPUID、合法 F0 LOCK、XADD/CMPXCHG/CMPXCHG8B、FS/GS 压栈、LSS/LFS/LGS、INS/OUTS 等)已另派专责实现中,尚未并入本快照,未实现的一律仍按 #UD/不支持记录;批次3(0F00 系统组、SGDT/SIDT/INVLPG、LAR/LSL/VERR/VERW、CR2-4/MOV DR、MSR/TSC 策略)未完成。SMSW 与 8C/8E 宽度核对见 `docs/isa_gap_audit.md` 第8.1节:固定16位读写是当前现代Intel语义快照, SMSW寄存器目的高16未定义, 只有低16位是独立golden可断言契约。仍缺 ring3/CPL3、TSS/TR、分页/TLB/PTW/CR2-4/INVLPG/#PF、完整跨特权门规则、实模式IVT/NMI/可唤醒HLT、C/RTOS、真实Linux、最终内存控制器与FPGA综合/上板;M2未整体退出,M3-M6未完成。
>
> **v0.7 当前状态(优先于下文 v0.6/v0.5 历史现状段)**:执行模型仍是串行多周期 FSM,一次一条,先完成功能再优化。`rtl/xianli32_core.sv` SHA256 `e102c0755efcfe6cc70365596869d5e03fef02a485b9b7fa7704e9902a1859e6`;`rtl/xianli32_decoder.sv` SHA256 `d87900b3555cf746171ce808c6da85bd1c2eebc4c8e948241dd71de6cb01719a`。本版修复验证侧抓到的真实缺陷:合法传统直址传送 A0-A3 原先未译码而报 #UD;现按地址/操作数宽度解码,支持 A0/A2 字节、A1/A3 及 66/67 前缀、段覆盖与默认 DS,坏前缀仍 #UD,仅改译码器未改核心。核内 `scripts/run_moffs_selftest.ps1` 实跑 71 提交 PASS(覆盖实模式与平展 32 位保护模式);`pwsh -NoProfile -File scripts/run_regression.ps1` 16 项全 PASS,汇总 `build/regression_moffs_fix.log`。保护模式/外部 IRQ/SoC 自检范围同 v0.6。独立验证旧快照上 M1 12/12、M2 23/23、PM 14/14、IRQ 10/10、SoC B 三场景全过,同时保留 A3 预期失败证据;新译码器快照的独立重跑待验证侧完成。**仍未实现**:ring3/CPL3 与 TSS/特权切换、实模式 IVT/NMI/可唤醒 HLT、分页/TLB/PTW/CR2/CR3/CR4/INVLPG/#PF、完整跨特权门规则、LOCK/CMPXCHG/CMOV 等按编译实测补齐的指令、最终 DRAM 主存、C/RTOS、真实 Linux、FPGA 综合/上板。M2 整里程碑未退出,M3-M6 未完成;详见 README 的边界与证据。
>
> v0.6 历史记录(已被上段取代):冻结核心 e102 上 15 项脚本全 PASS,独立验证 M1 12/12、M2 23/23、PM 14/14、IRQ 10/10 共 59/59,SoC 三个独立外设场景通过。
>
> v0.5 历史记录(已被上段取代):
> 状态: **架构蓝图 + 已落地的 M0/M1 与 M2 若干纵切片**。当前真实可运行并通过实跑检查的是:`xilian32_pkg`、`xilian32_alu`、`xilian32_regfile`、多周期执行核心 `xilian32_core`(M1 实模式整数;M2 移位/乘除/字符串/端口 I/O;保护模式首版:段缓存、GDT/IDT、CR0.PE、远 JMP、INT/IRETD、异常交付)、`xilian32_mem`、`xilian32_muldiv`、`xilian32_boot_rom`、`xilian32_uart16550`(SoC COM1 轮询 TX)、`xilian32_bringup_ram` 与 `xilian32_soc`。分页/TLB/PTW、ring3/TSS、far CALL/RETF、外部硬件中断、8259/8254、C/RTOS、Linux 启动、最终主存与 FPGA 综合尚未实现。本文任何性能/资源数字都是估算或目标,不是实测结论;已实测命令与日志见 README。

星璃核 Xilian-32(前缀 `xilian32_`, RTL 顶层 `xilian32_core`)是一个从零设计的、仿真优先且可综合的 32 位 IA-32 软核。目标是让它在自研 SoC 上启动真实的 32 位 Linux 内核并进入 BusyBox shell;近期落点是 QEMU 之外的纯 RTL 仿真,远期是把同一份 RTL 综合到 FPGA。实现路线按用户拍板:**执行模型选择串行,先把串行版功能做完、能跑起来,之后再优化**。

**实现现状与蓝图的关系(务必分清):** 当前唯一的执行模型是**串行多周期 FSM**:一次只执行一条指令,做完并提交后再取/执行下一条,不引入多条指令重叠执行,不为吞吐做流水线。它由字节串行变长译码、16B 行取指前端和数据引擎组成;这不是缺陷,而是用户 2026-12-18 22:20 明确的 v1 基线路线:"处理器执行模型选串行,先让串行版功能做完、能跑起来,之后再优化"。不提前为面积/时序大改现有组合乘除等功能实现。**M0/M1 已闭环**:核内 smoke 169 条提交、SoC 20 条提交 smoke、验证侧 M1 独立 golden 12/12。**M2 已实跑通过的纵切片**:整数/位/乘除/字符串/端口 I/O 与 A0-A3 直址传送(`scripts/run_m2_selftest.ps1` 300 提交、`run_moffs_selftest.ps1` 71 提交;验证侧旧快照 M2 23/23,新快照待复跑),保护模式首版(`scripts/run_protected_smoke.ps1` 1135 提交、17 异常、验证侧 T-PM 14/14),far CALL/RETF/标志写掩码/外部 IRQ 定向(`run_far_flags_test.ps1`、`run_ext_irq_test.ps1`,验证侧旧快照 IRQ 10/10),以及真实 16550/8259/8254 与 SoC 的轮询/ROM 冷启动/IRQ 自检(见 README)。ring3/TSS、分页/TLB/PTW、实模式 IVT/NMI/可唤醒 HLT、最终主存、C/RTOS、FPGA 综合与真实 Linux 仍未实现。本文中流水线、微码、TLB、store buffer 等是远期参考,不是当前 RTL 现状。

## 1. 范围与非目标

### 1.1 v1 必须做到

| 领域 | v1 范围 |
|---|---|
| 执行模式 | 复位进入 16 位实模式(仅用于自研 ROM 引导代码);切到 32 位保护模式;ring 0 与 ring 3 |
| 分段 | GDT/IDT 基本支持;CS/DS/ES/SS/FS/GS 描述符 base/limit/DPL/P/A/W 等基本位;flat 4GB 段为主,并支持 FS/GS 非零基址(Linux TLS 需要) |
| 分页 | 32 位非 PAE 两级页表、4KB 页;CR0.PE/PG/WP/CD/NW;CR3;CR2;TLB 与 INVLPG |
| 特权与系统 | 中断门/陷阱门(32 位)、软件 INT n/INT3/IRET、CLI/STI、PUSHF/POPF、LGDT/LIDT/LLDT/LTR/LMSW/SMSW/SLDT/STR、MOV CR/DR、CPUID(最小功能集)、RDTSC、HLT 唤醒 |
| 异常 | #DE #UD #GP #SS #NP #PF #BP #OF #DF 及总线错误的 #MC,精确定义见第 4 节;#DB/#NM/#MF/#AC 不生成 |
| 外设 | 8259A(主从两片,IA-32 兼容)、8254 PIT、16550A UART(COM1,可回环);无其他外设 |
| 启动 | 复位向量 ROM 小型引导桩 + 内存映射镜像;加载真实 32 位 Linux + 内嵌 initramfs;串口控制台 |

### 1.2 非目标(v1 明确不做)

- **不做** x87/MMX/SSE/SSE2/AVX、3DNow!、VME、VM86、SMM、长模式/64 位、NX/PAE/PSE/PGE/PCID、SMAP/SMEP、硬件虚拟化 VMX/SVM、多核/SMP/原子总线锁、APIC/x2APIC/IOAPIC、ACPI/PCI/USB/PS2/显示设备。x87 指令与 SSE 指令按 #UD 处理(见 1.4)。
- **不做** 硬件任务切换、调用门/任务门、16 位保护模式代码段、ring 1/2 的实际使用(描述符 DPL 允许但测试只覆盖 ring 0/3)。
- **不做** 性能级特性:分支预测器、乱序、寄存器重命名、数据 cache、非阻塞访存、多发射。v1 的正确性优先于 IPC。
- **不做** 基于 BIOS 的启动、磁盘/ATA/文件系统引导;initramfs 内嵌进内核,不依赖块设备。
- 不在本目录内改现有 `z86` 项目、不依赖任何厂商 FPGA IP 或私有原语。

### 1.3 指令子集分期(为什么这些足够)

完整的 i386 指令集约 300 余条编码变体。真实 Linux 启动并不均匀用到它们:内核启动早期只用很小的整数子集;进入 `init` 后 BusyBox 和 libc 会扩大范围。基线取 **i686 兼容整数集,去掉 x87/MMX/SSE**,由编译器用 `-march=i386 -mno-sse -msoft-float`(或 `-march=i586 -mno-sse -mno-mmx -msoft-float`)生成。

| 阶段 | 指令范围 | 说明 |
|---|---|---|
| M1 直接单 uop | MOV r/m 基本型、ADD/ADC/SUB/SBB/AND/OR/XOR/CMP/TEST、INC/DEC/NEG/NOT、JMP short/near、Jcc rel8/rel32、CALL/RET near、PUSH/POP r32/imm32、NOP、HLT | 足以手写实模式小程序和自检循环 |
| M2 微码引擎扩展 | 全部 8/16/32 位移/循环/双精度移位、MUL/IMUL 各形式、DIV/IDIV、LEA、MOVZX/MOVSX、CBW/CWDE/CDQ、XCHG、SETcc、BT/BTS/BTR/BTC、BSF/BSR、PUSHA/POPA、PUSHF/POPF、LAHF/SAHF、LOOP/LOOPE/LOOPNE/JECXZ、near CALL/RET 的 16 位形式、操作数/地址大小前缀 66/67、段前缀、far JMP/CALL/RET、LGDT/LIDT/LLDT/LTR/LMSW/SMSW/SLDT/STR、MOV CR/DR、段寄存器加载、CLI/STI/CLD/STD/STC/CLC/CMC、INT/INTO/IRET、MOVS/STOS/LODS/SCAS/CMPS + REP/REPE/REPNE、IN/OUT | M2 末能自检实模式 -> 保护模式;REP 作为架构提交/可中断边界 |
| M3 | BSWAP、XADD、CMPXCHG、CMPXCHG8B、LOCK 前缀、INVLPG、CR2/CR3/CR4 运行期访问、缺页与越权故障完整化、ring3 入口与 INT 0x80 返回 | 覆盖 Linux 进程建立与 copy-on-write 所需基本操作 |
| M4 | 无新的整数主体;HLT 唤醒、STI 后一条指令的 IF 阴影、完整中断/异常优先级、#DF;8259/8254/UART 中断路径 | 定时器节拍和抢占 |
| M5 | 简单 C 程序/RTOS;按编译器实测补 CMOVcc、UD2、多字节 NOP(0F 1F /x)、PAUSE、LEAVE、ENTER(若需要)、SETcc 全条件;可选 CPUID/RDTSC | 先跑 RTOS 风格自检,暴露 ABI 相关缺口 |
| M6 | 只补真实 Linux 暴露出的缺口;重点核对 CPUID 叶、RDTSC、SYSENTER(优先不启用,靠 int 0x80)、CMOV、CMPXCHG8B、LOCK、BSWAP、串操作性能 | 验收标准见 `docs/milestones.md` |

**不要求 SSE/PAE 的理由(需与具体内核配置一起验证):**
- 32 位 x86 Linux 内核可配置为不支持浮点/SIMD 保存(`CONFIG_X86_32` 下不启用 `CONFIG_X86_USE_3DNOW` 等),内核态自身不做 SSE;用户态 BusyBox 若为静态链接且用 `-mno-sse -msoft-float` 编译,不需要 SSE。若使用发行版预编译 i686 二进制,可能隐含 SSE 或 i686 指令,这属于工具链约束,不是 IA-32 硬性要求。
- PAE 只在需要 >4GB 物理内存或 NX 位时必要。v1 不依赖 PAE/NX,用非 PAE 的两级页表即可;物理内存容量由最终内存条/硬控方案与 FPGA 资源决定(不使用 PAE 时上限 4GB)。相应地内核不能启用 `CONFIG_X86_PAE`(或等价 64 位分页项),也没有 NX,内核需按非 NX 目标配置。
- 不支持 SMP,内核应配置 `CONFIG_SMP=n`;没有 APIC/ACPI/PCI,启动参数禁用 ACPI/APIC,使用传统 8259 + 8254 + 8250 串口。最终配置矩阵在 M6 之前固定到构建脚本,避免"指令集够了但内核配置没关某特性"的假问题。
- 没有 x87:内核 `CONFIG_MATH_EMULATION` 可以处理用户态浮点,或用户态完全不用浮点。v1 对 ESC 开头的 x87/MMX/SSE 编码返回 #UD;若 Linux 内核在早期探测执行 CPUID 后尝试保存 FPU 状态,只要 CR0.EM/TS/MP 设置与 CPUID 特性位正确(报告无 FPU、无 SSE),内核就不会执行它们。CR0.EM 建议复位后置 1(软件可清);CR0.TS 不产生 #NM,因为 v1 不生成 #NM,内核也不会做惰性 FPU 切换当 CPUID 报告无 FPU。
- 指令长度上限 15 字节,与 IA-32 一致;超过 15 字节或非法前缀组合按 #UD。

最终"Linux 所需指令核对表"以独立清单落到 `verification/isa/`(验证负责人维护),架构只给分期;M6 期间任何新编码以"编译器/内核实际生成"为准补入,不在蓝图阶段凭空扩到全部 386 保护模式扩展(如 ARPL、BOUND、ENTER 多级、LAR/LSL、VERR/VERW、SLDT 以外保护模式测试指令)。

### 1.4 v1 不实现的特权指令与行为

- `ARPL`、`LAR`、`LSL`、`LAR`/`VERW`、`BOUND`、`SMSW` 的保留位语义按简化实现;#UD 或 #GP 由译码表决定并在 M2 的 ISA 表冻结。Linux 启动路径不依赖它们;若 M6 发现依赖,按缺口补。
- `#DB`(单步、硬件断点)、`#NM`、`#MF`、`#AC` 不生成。TF 位可作为 EFLAGS 可读写位保存,但不触发陷阱;CR0.AM 不产生对齐检查;调试寄存器 DR0-DR7 只保存/返回 MOV DR 写入的值,不产生断点。M6 验收不包含 ptrace 单步。
- NMI 引脚在 v1 绑 0;异常向量 2 不生成。
- I/O 权限位在 EFLAGS 中保存,但 ring3 的 IN/OUT/CLI/STI 检查使用 IOPL;Linux 用户态不直接访问端口,该检查仍按规则实现并在 TLB 检查后触发 #GP。

## 2. 特权模型、分段与分页

### 2.1 复位状态

复位后 CR0=0x60000010(ET=1,CD=1,NW=1,PE=0),EFLAGS=0x00000002,CS 隐藏基址=0xFFFF0000,EIP=0x0000FFF0,物理取指从 0xFFFFFFF0 开始;其余段基址=0、limit=0xFFFF(实模式可写)。`xilian32_pkg` 的 `RESET_*` 常量是唯一来源。复位后先执行 ROM 顶端 16 字节的近跳转,跳到高 64KB ROM 窗口内的 16 位引导桩(见第 6 节)。

### 2.2 CPL 与描述符缓存

- CPL 存于 CS 选择子 RPL;v1 只产生 0 和 3。每个段寄存器有 32 位 base、20 位 limit(已按 G 位换算成字节粒度)、访问权限与属性缓存。实模式下的隐藏缓存与保护模式一致,由加载规则维护。
- GDT/IDT 基址与限长存内部寄存器,由 LGDT/LIDT 装入;GDTR/IDTR 在 ring3 不可写。LDT 只支持一个,由 LLDT 装入 LDTR 选择子与 base/limit;GDT 表项格式支持 code/data 段描述符。调用门/任务门/16 位门在查找中断门或 far 跳转目标时按 #GP 拒绝。
- 代码/数据段描述符支持 P、DPL、S、Type、G、D/B、AVL;Accessed 位在加载/使用时由硬件置位并写回描述符表(需要时可回写;实现方式在 M2 微码里固定)。v1 不实现 expand-down 数据段;Linux 若需要栈扩展向下段则不支持,以 flat 栈段作为约束。
- 段检查顺序:先选择子/存在/类型/特权(#GP 或 #NP),再 limit(#GP,栈段用 #SS),最后分页 #PF。栈类访问(PUSH/POP/CALL/RET/INT/异常压栈)的段错误统一 #SS(0)。
- far 跳转/调用/返回只支持同特权级 near 形式以及 ring0 内 far 直接跳转;ring3 -> ring0 通过中断门/陷阱门/INT n 实现,返回通过 IRET。far JMP/CALL 到更低 DPL 的非门描述符、或 ring0 通过 RETF 降权的复杂情形按简化规则处理,不用于 Linux 启动主路径。

### 2.3 分页

- 只在 CR0.PE=1 且 CR0.PG=1 时启用;打开 PG 的 MOV CR0 是串行化点。非 PAE:CR3 的 bit 31:12 为页目录物理基址,低 12 位忽略(PWT/PCD 读回不作为功能)。CR4.PAE 固定读 0,写 PSE/PAE/PGE 的位被忽略(实现可选在写 CR4 时检查保留位,不要求)。
- 翻译:线性地址 `[31:22]` 索引页目录项 PDE,`[21:12]` 索引页表项 PTE,低 12 位页内偏移。PDE/PTE 的 P、R/W、U/S、A、D 由硬件使用;设置 A(访问)、D(写入)需要回写内存并经过 dmem 的 walker 通道;回写失败按 #MC 处理。PDE 的 PS=1(4MB 页)与 PAT 位不启用,遇到 PS=1 应视为保留位并在 M3 明确按 #PF(RSV=1)处理;这一点与是否支持 PSE 一起在 ISA 表冻结。
- 权限:ring3 访问 U/S=0 页 -> #PF(U=1);写只读页且 CR0.WP=1(或用户态写) -> #PF(W=1);P=0 -> #PF(P=0);保留位违规 -> RSV=1;取指访问不可执行页在非 NX 机器上只要 P=1 即可读,故取指缺页仅由 P=0 或权限导致。错误码按 IA-32 格式:P/W/U/RSV/ID,P=0 时其余位仍按原因填;取指缺页不置 W,D 不适用。
- TLB:统一 32 项全相联,页粒度 4KB,项内含 VPN、PPN、权限位、D 位、有效位。查表由硬件页表遍历器完成:两级读(page walk 用 dmem `bypass=1`,不污染 cache),命中后填 TLB。写 CR3 清空全部 TLB;INVLPG 使匹配线性页的 TLB 项失效;若 INVLPG 操作数不是规范线性地址,仅清该项或全清均合法,蓝图为"匹配则失效,否则全清"。CR0.PG 关闭时旁路 TLB。不使用 ASID/PCID。
- A/D 位硬件更新是 Linux 所需(内核通常依赖硬件设置 Accessed/Dirty;不设置会导致回收算法误判)。写 CR0.PG 或 CR3 后由于 TLB 清空,后续遍历会重新检查并回写。
- 自修改代码与别名:见微架构文档第 6 节,核心是不设数据 cache、存储按物理地址嗅探小指令 cache 与预取缓冲,写入命中取指路径时冲刷,保证写后取指可见。

## 3. 异常与精确性

### 3.1 精确定义

对一条普通宏指令:
- 若它在执行中产生同步 fault(#DE/#UD/#GP/#SS/#NP/#PF 或 data 侧 #MC),它不产生任何架构提交:不写目的寄存器/标志,不发普通 `xilian32_trace_t.valid`,只产生一次 `xilian32_exc_trace_t.valid`,其中 `saved_eip` 为压栈返回地址(故障指令起始 EIP),压栈错误码为该异常定义的错误码。已提交的更老指令保持不变;更年轻的指令不得产生可见副作用。
- trap 类(#BP、#OF 的 INTO、软件 INT n)压入的返回地址是下一条指令 EIP,`saved_eip` 与之相同。
- 外部可屏蔽中断在指令边界被接受,`saved_eip` 是下一条尚未执行的指令 EIP;不开新指令的部分提交。
- REP 字符串指令是唯一允许部分完成的情形:每完成一个迭代算一次架构提交并发出普通 trace(`rep=1`,非最后迭代 `iter_last=0,eip` 指回 REP;最后迭代 `iter_last=1,eip` 为下一条)。迭代之间可接受中断或在下一次迭代的首个内存访问发生缺页;此时 `saved_eip` 指向 REP 指令,已完成的迭代(寄存器与内存结果)保留,重新执行 REP 只做剩余计数。
- 总线错误 `rsp.err=1`:imem 侧只把该 16B 行标记为坏,只有执行真正到达起始于该行的指令时才以 #MC(18,无错误码)报告,`saved_eip` 为该指令起始 EIP;仅仅预取到坏行不报异常。dmem 侧在响应当拍报 #MC,saved_eip 指向发起该访问的宏指令,该失败访问不得发出有效写数据;若同一指令之前已有成功写落地(多存储指令或 REP 先前迭代),那些已提交结果保留。交付 #MC 时总是发一次异常 trace;若 IDT/门/压栈不可用导致无法交付(或交付过程中再出错),核心进入 halted 终止状态并不再取指,不实现 IA32_MCG_STATUS。I/O 响应没有 err 字段,不产生机器检查。

### 3.2 错误码与优先级

- 有错误码的向量由 `xilian32_pkg::exc_has_error` 给出:#DF(0)、#TS(selector)、#NP(selector)、#SS(selector 或 0)、#GP(selector 或 0)、#PF(页错误码)、#AC(0,不生成)。#DE/#UD/#BP/#OF/#MC 无错误码。
- 同一指令多故障并存时按"越早的阶段越先报":取指 #UD 与 #PF 的顺序按 IA-32 实践取指缺页先于译码 #UD(取不到指令无法判定非法);译码 #UD 先于任何执行期检查;特权/段检查先于其操作数的 #PF;对于有内存源操作数的指令,#PF 先于目的端算术异常(#DE 等);以目的内存为目标的访问先完成源操作数读取,再做目的写检查。完整优先级表在 M4 的 ISA 测试中冻结,任何"先修改后故障"的实现都算不合格。
- #DF:交付第一个异常时,若在保存旧状态/查门/压栈过程中又产生 contributory 类异常,则转为 #DF(8),错误码 0;若 #DF 自身交付失败则停机(shutdown),核心置 halted 并等复位。普通同步 fault 与后续异常的组合只在 M4 完整实现。异常交付本身由专门的状态机/微码完成,不复用普通用户栈写路径的提交语义。

### 3.3 中断与阴影

- 8259 两片级联到 CPU 的可屏蔽中断输入;中断向量在 PIC 初始化时重映射到 0x20-0x2F。CPU 在一条宏指令的提交边界采样中断请求,要求 IF=1、不在 halt 之外的特殊阻塞态、当前指令不是 STI 后允许阴影规则所禁止的那一条、不是 MOV SS/POP SS 的下一条。
- STI 置 IF 后的下一条指令执行完之前不采样中断;MOV SS/POP SS 之后同样延迟一条指令。CLI 立即清 IF;IRET/POPF 恢复 IF 后同样按延迟一条的规则处理(或与指令边界绑定,按 IA-32 阴影规则)。
- 中断门进入时清 IF,陷阱门保持 IF;远返回 IRET 从栈恢复 EFLAGS,若返回到较低特权级,按 IA-32 规则切换栈并恢复 SS:ESP。NT 位不支持任务返回,IRET 检测到 NT=1 按 #GP(0) 处理(或简化为不置 NT,Linux 不依赖)。
- HLT:IF=1 且中断未屏蔽时进入 halted;可响应中断并返回到 HLT 的下一条指令;复位退出 halted。无中断时一直保持,仿真器可超时。TRACE 在进入 halted 时发一条 eip=HLT 之后的事件。
- 软件 INT n 的门 DPL 检查:目标为中断门/陷阱门时要求数值上 CPL <= 门的 DPL(即门的 DPL 不低于当前特权级),否则 #GP(n*8+2);硬件中断不做 DPL 检查。INT3(#BP)与 INTO(#OF)按 IA-32 规则。
- 异常/中断交付(帧切换)默认使用当前 TSS 的 SS0:ESP0 以支持 ring3 -> ring0;由于不做硬件任务切换,v1 需要一个极简的 TSS 数据块(base 来自 TR 描述符)以及 TR 的隐藏 base 缓存。Linux 在 ring3 与内核切换时依赖 ESP0;M3 需要实现该路径;具体字段偏移在 M3 固定。

## 4. 外设、地址空间与启动镜像方案

### 4.1 物理地址与 I/O 规划(仿真与 FPGA 共用)

| 区域 | 地址 | 说明 |
|---|---|---|
| RAM | 0x0000_0000 起,容量参数化 | 最终主存采用现成内存条/带 DRAM 硬内存控制器的方案,容量与型号待选板后定,不预设 64MiB 或特定 DRAM。M0/M1 仿真骨架暂用 256KiB 参数化片上 bring-up RAM(默认 `MEM_AW=16`,仅用于验证核与 RAM 接线,不是最终 Linux 主存)。低端 0x0-0x9FBFF 给 boot_params/引导数据;内核物理加载到 0x0010_0000 |
| 调试退出口 | I/O 0x00F4 (写 32 位) | 仿真测试台用:0x10 结束仿真并报告自定义码;FPGA 可忽略或点灯 |
| 调试字符口 | I/O 0x00E9 (写 8 位) | 调试输出镜像到仿真日志;Linux 不依赖 |
| 8259 主/从 | I/O 0x20/0x21, 0xA0/0xA1 | IRQ0 接 8254 通道 0,IRQ4 接 COM1;其余可接测试源/悬空 |
| 8254 PIT | I/O 0x40-0x43 | 通道 0 模式 2/3 接 IRQ0;基准 1.193182MHz(仿真/板卡可参数化) |
| 16550A COM1 | I/O 0x3F8-0x3FF | 115200 8N1 默认;THR/RBR/IER/IIR/FCR/LCR/MCR/LSR/MSR/SCR/DLL/DLM;16B FIFO;IRQ4 |
| 启动 ROM | 物理 0xFFF0_0000 - 0xFFFF_FFFF (1MB 或按板卡参数) | 仅需顶端 64KB 对实模式可见:0xFFFF_0000-0xFFFF_FFFF 窗口含引导桩;复位向量 0xFFFF_FFF0 |
| 测试设备(可选) | I/O 0x80 | 仿真端口写入可作进度指示 |

I/O 端口只通过 CPU 的独立 io 通道访问;MMIO 外设窗口如后续需要放在 0xFE00_0000 以上并显式预留,不与 RAM/ROM 重叠。FPGA 侧若 ROM 用 BRAM,可缩小到 64KB 窗口(0xFFFF_0000-0xFFFF_FFFF),引导桩放在窗口内即可;1MB 只对仿真/Flash 映射有意义。由于复位后 CS.base=0xFFFF0000,实模式取指只在 64KB 窗口内活动,不需要低端 ROM 别名。

### 4.2 启动镜像与引导链

1. **ROM 引导桩**(自研、随 RTL 一起构建,16 位实模式代码,运行在 0xFFFF0000 窗口;属于 M2+ 交付;M1 SoC 骨架只通过仅供仿真的 `boot_we_i/boot_waddr_i/boot_wdata_i` 预载口写 bring-up RAM):复位近跳转到桩代码后,设置最小 GDT(code32/data32 flat)与 IDTR 占位,设置 CR0.PE=1,远跳转到 32 位 flat 代码,清 CR0.CD/NW(按需),建立临时 32 位栈,然后从启动镜像源(仿真:预载在 RAM 低端或高地址 ROM 窗口的镜像;FPGA:QSPI/BRAM 中打包的镜像)装载:
   - 方案 A(首选,便于早期里程碑):镜像整体已由外部/测试台预载到 RAM 指定物理地址,ROM 桩只填充 boot_params、设置寄存器并跳转。仿真测试台可以直接 `$readmemh` 内核镜像,无需在 RTL 中实现块设备。
   - 方案 B(FPGA 独立运行):引导桩把 ROM 中压缩的"内核 + boot_params + initramfs"复制到 RAM(必要时简单解压;v1 首选不压缩镜像以简化),再跳转。镜像打包脚本属于 M6 交付;大小需匹配 ROM/Flash 容量。
2. **Linux 入口**:按所选内核版本的 `Documentation/x86/boot.rst` 32 位启动协议,在同一物理地址放好 `boot_params`(零页),%esi 指向其物理地址,进入内核 32 位入口;内核在 0x0010_0000 以上运行,initramfs 以 `CONFIG_INITRAMFS_SOURCE` 内嵌(或由 boot_params 的 initrd 字段提供地址/大小)。入口偏移和必需字段在 M6 选内核版本后核对,不凭记忆写死。
3. **启动参数**:`console=ttyS0,115200 earlyprintk=serial,ttyS0,115200 acpi=off noapic nolapic`(或内核配置直接关 ACPI/APIC),可加 `lpj=` 规避早期校准问题但应优先修好 PIT/RDTSC。内核配置关闭 PAE、SMP、PCI、ACPI、APIC、x86_64、FPU 相关 SIMD、模块加载(可全部内建),启用 8250 串口、8259、8254、initramfs、devtmpfs(可选)、procfs/sysfs、ELF、BusyBox 所需基本 syscall。
4. **用户态**:静态链接 BusyBox 作为 `/init`(或 `/bin/sh` + 启动脚本),脚本挂载 proc/sysfs、启动 shell、执行验收脚本(打印固定标记并输出 PASS),然后死循环或关机。验收以串口输出和仿真退出码为准。

### 4.3 内核/工具链配置约束(进 M6 前冻结为脚本)

- 目标架构 32 位 x86,非 PAE,非 SMP(单核 UP),无 ACPI/APIC,无 PCI,无块设备,initramfs 内嵌,串口 headless,无 x87/SIMD 用户代码;验收脚本先采用自写 shell 自检。
- 材料来源已定:M6 优先**只读核验并复用** `C:\Tools\z86_pc_minimal` 现有的开源 32 位非 PAE 内核、BusyBox/initramfs 与工具链,核验是否满足星璃核 v1;只有不足时才另行下载或补齐,不重写已有材料、不改 `z86_pc_minimal` 目录。工具链、内核与 BusyBox 版本在复用核验时记录。
- **配置选项不等于源码补丁(用户明确的验收底线):** M6 的 PASS 以直接启动**未修改源码的上游 32 位非 PAE 内核**为准。允许的是内核 Kconfig 配置与编译选项(如 32 位、非 PAE、非 SMP、无模块/APIC/ACPI、串口/initramfs 配置、`-march` 与无 SSE 浮点 ABI 等)以及自写 BusyBox initramfs/验收脚本;不得把修改 Linux 内核源码或加绕过补丁当成让内核通过的常规手段。若启动失败,优先定位并修复 CPU RTL 缺陷;若复用材料本身含非上游补丁,须先向用户说明并取得确认,不能默认为零补丁验收。
- 如果内核启动访问未实现的 MSR/特权指令/芯片组寄存器,记录为 M6 缺口,优先补 RTL;任何通过配置规避都需要有依据(该特性对 v1 是非必需)并留档,不默默跳过。

## 5. 与验证的接口契约

- `rtl/xilian32_pkg.sv` 是核心与验证共享的类型/常量来源;字段名不改,新增字段须双方同步。`rtl/xilian32_alu.sv` 为组合 ALU;`rtl/xilian32_regfile.sv` 为 16x32 寄存器堆(8 个架构 GPR + T0-T6 临时寄存器 + NONE)。当前 lint、模块 smoke、核内 smoke 与验证侧 golden 均通过(证据见 README);`rtl/xilian32_regfile.sv` 与 `rtl/xilian32_dec_pkg.sv` 是 M1 以来的落地文件,最终微架构可继续复用。`rtl/xilian32_mem.sv` 是 8/16/32 位数据访存引擎(非对齐拆成字节请求),16B 行取指引擎当前位于 `xilian32_core` 内。
- 核心边界总线(`xilian32_core` 实际端口):`clk_i`、`rst_ni`(低有效复位);取指 `imem_req_o`(`valid/addr/bypass`) 对 `imem_req_ready_i`,响应 `imem_rsp_i`(`valid/data[127:0]/err`);数据 `dmem_req_o`(`valid/write/size/be/addr/wdata/bypass`) 对 `dmem_req_ready_i`,响应 `dmem_rsp_i`(`valid/rdata/err`)。独立的 16B 行取指口与 32 位数据口各只允许一个 outstanding,请求 valid 保持到 ready;响应可同拍或延后。dmem 只接受自然对齐的 1/2/4B 单元,非对齐访问由核心拆成字节请求;写数据右对齐,be 标出字内字节。端口 I/O 用独立 io 通道(`io_req_o.valid/write/addr/size/wdata`、`io_req_ready_i`、`io_rsp_i.done/rdata`,无 err),M1 不发起 I/O。取指/数据的 bypass 位预留给页表遍历、CR0.CD=1 或 uncached 访问。
- 提交 trace:`xilian32_trace_t` 每次架构提交一次,包含 EIP、原始指令字节(最多 15B)、长度、GPR/EFLAGS 快照、CR、段选择子/CS/SS 基址、rep/iter_last;`xilian32_exc_trace_t` 在异常或外部中断被接受时发一次,含向量、错误码、has_error、saved_eip。二者 valid 互斥。TRACE_LEVEL=0 全部恒 0;=1 只保留紧凑字段与异常;=2 完整快照。M0/M1 的 trace 连接与寄存器复位值按 pkg 和验证方案执行。
- 中断与停机实际端口:`irq_i`(电平)、`int_vec_valid_i`、`int_vec_i[7:0]`(外部给出向量)、`nmi_i`、`int_ack_o`(接受中断时的应答)、`halted_o`、调试只读口 `dbg_reg_i[5:0]`/`dbg_data_o[31:0]`。M1 未服务中断与 I/O,这些输入在最小 SoC 骨架中绑为非活动;PIC 的 INTA/向量协议在 M4 细化并以本文/p`xilian32_pkg.sv` 为准。
- SoC 骨架边界(早期蓝图记录;当前集成状态见顶部 v0.7):`xilian32_soc` 实例化真实 `xilian32_core` 与 `xilian32_bringup_ram`。后者是 4 bank 可综合数组,imem 一拍返回 16B 行,可接收外部或调试引导写入字地址。早期骨架只有核心与 RAM;现已另有 16550/8259/8254 与可综合初始化 ROM 接入并实跑,但最终 DDR 主存控制器未实现,不得把 256KiB bring-up RAM 当 Linux 主存或宣传为已验证的综合结果。

## 6. 与改现有 z86 的取舍

- 改 z86:复用已有取指/执行/总线框架,达到可启动状态可能更快,但精确异常、分页/SMC、外设语义和验证边界受原有微架构约束;每次为 Linux 打补丁都可能引入"看起来能跑、换个场景就坏"的隐性状态。z86 线仍由另一子代理独立收尾,互不阻塞,可作为参考与对照(架构侧不修改其目录)。
- 自研 Xilian-32:初期慢,但架构从第一天就围绕可验证接口(trace、微码、store buffer、TLB/页表规则)设计;ISA 范围明确可核对,长期可维护、可上 FPGA、可作为独立资产。风险是工程量与验证成本高,所以里程碑按"每步有可运行验收"切分,并限制微架构复杂度。
- 结论:两条线并行是合理对冲;Xilian-32 不以"马上替代 z86"为承诺,而以 M0-M6 的逐级验收作为是否继续投入的依据。

## 7. 决策记录与待用户拍板

**已拍板(2026-12-18,含 22:11、22:20 更新):**
- **执行模型(22:20 最终定调):串行。** 用户原话:"处理器执行模型选串行,先让串行版功能做完、能跑起来,之后再优化。" 当前阶段继续保持"一次只执行一条指令、做完再取/提交下一条"的多周期状态机,不引入多条指令重叠执行,不为吞吐做流水线,不提前为面积/时序大改现有组合乘除等功能实现;子代理并行只是开发分工,不改硬件串行模型。优化(流水线、cache/TLB、时序面积、吞吐)列为功能基线跑通之后的阶段,不是 M2 前置条件。
- 落地顺序:在已验证的 `xilian32_core` 上以串行多周期 FSM 和清晰可综合 RTL 继续补整数/字符串/系统指令、保护模式、GDT/IDT、异常入口、16550 接线与 ROM 引导桩;微码/微序列器只在复杂指令或精确异常确实需要时局部引入,不推倒重来。原"经典顺序流水线 + 微码"仅保留为远期优化参考,不是当前承诺的实现路线。
- v1 边界:无 FPU/SIMD、无 PAE/NX、单核 UP、无块设备、initramfs 内嵌、串口 headless;验收先自写 shell 自检;用户未另提反例。
- M6 材料:优先只读核验并复用 `C:\Tools\z86_pc_minimal` 的开源 32 位非 PAE 内核/BusyBox/initramfs/工具链,不足再补齐,不重写已有材料;验收以直接启动未修改源码的上游内核为准,只允许配置/编译选项与 initramfs,不把改内核源码当绕过 CPU 缺陷的常规手段。
- 主存:用户放弃首版自研 SDRAM 控制器、颗粒并联与自研 DRAM PHY,采用板载现成内存/带 DRAM 硬控制器的方案;CPU 保留清晰可替换的存储器总线边界,不假定 64MiB 或特定 DRAM。此前自研 64MiB SDRAM 方案仅作历史记录,已作废。
- **目标板已定:Arty A7-100T(AMD Artix-7 XC7A100T)。** 用户接受 Vivado 与厂商 MIG/DDR3L 硬内存控制器,工具链与预算均无问题;主存用板载 DDR3L(现成 MIG 硬控),核心 RTL 不含厂商 IP,板级顶层才集成 MIG。板级 UART 以 Arty A7 的 USB-UART 与约束为准,正式引脚/约束在实现板上外设时核对官方手册。当前仍未跑 Vivado 综合/实现,不提供资源、时序或上板成功声明。

**尚待核验/冻结(非路线分歧):**
1. **M6 复用核验结果**:对只读复用的现有内核源码是否保持上游未修改、配置是否非 PAE/非 SMP/无 SIMD 依赖、BusyBox/initramfs 是否静态且无 SSE/x87 依赖;由核验决定直接复用还是补齐少量缺失材料。验收以未修改源码上游内核为准,不改内核源码绕过 CPU 缺陷。
2. **验收脚本细节**:先按自写 shell 自检执行;若用户后续有指定用例或固定 PASS 标记,再在 M6 冻结。
3. **M2 垂直切片推进顺序**:先整数/串操作/乘除等实模式扩展并保持 golden 全绿,再保护模式/系统指令、GDT/IDT/异常与串口引导桩;每片实跑回归并区分已验证与未实现。
