# Xilian-32 Microarchitecture Proposal

**[English](#xilian-32-microarchitecture-proposal-english) | [中文](#星璃核-xilian-32-微架构建议-中文)**

---

## Xilian-32 Microarchitecture Proposal (English)

> **Current release baseline (D2a doc unification complete, awaiting root overall ruling; main tree RTL not promoted, not officially released; 2026-12-19; overrides all historical status paragraphs below)**: The sole canonical accepted RTL is the read-only snapshot [xianli32_s4a5_callret_4a977ced3acb](../snapshots/xianli32_s4a5_callret_4a977ced3acb/) 16 RTL files, aggregate SHA256 `4a977ced3acb9018e08d462e26570717ff8d9dd1038eea10f927bd525a9fca9c`, core `f26d18f7...2976501`; latest accepted software slice is D1 real C bare-metal smoke test on that RTL (official independent 123 PASS / 0 FAIL, root 2026-12-19 14:30 only accepted that functional slice, not signing strict UART cycle). Authoritative index and boundaries see [release_baseline.md](release_baseline.md), official record see [verification.md](verification.md) v3.16 (UART independent timing audit section 0.13p real-run 6760 entries 0 anomalies: first frame start low width T-r, r measured 0..D-1, two frames 16 data bits exact T, but first stop gap T+1 and queued second start T-1 etc. make first start to second start 10T-r+1, not per-bit/per-byte fixed cycle; not signing strict constant bit/byte guarantee). Main tree rtl still old final_251c67c5 14 module baseline; D2a only unifies docs, doesn't change RTL/frozen snapshot/official evidence, D2b read-only candidate submitted for independent review, not accepted not promoted.
> Current sole execution model is still serial multi-cycle hardwired FSM, completing and committing one instruction at a time; not changed to pipeline/microcode engine, original blueprint's pipeline/prefetch/cache/store buffer etc. are long-term optimization reference. Canonical S4a5 RTL relative to old final baseline has added protected mode privilege/ring3/TSS, multi-cycle PIT interrupt wake, paging walker prototype and TLB draft, o32 CALL/RET family etc. verified slices; but **not complete implementation** of above advanced features, no complete paging/recoverable page fault, complete ISA, RTOS, real Linux or FPGA/synthesis timing conclusion. Below v0.7 and earlier "current status/current implementation" all downgraded to historical record, cannot override this paragraph; specific verified scope per release_baseline and contract/official record.
>
> **v0.7 historical record (2026-12-19 01:20, old final_251c67c5 merge record, not canonical; superseded by top D2a current release baseline; original text below)**: Final merge read-only snapshot [xianli32_final_251c67c5](../snapshots/xianli32_final_251c67c5/SNAPSHOT_INFO.txt), aggregate SHA256 `251c67c52f5c9aa715da43dc4e82397f772af92247d53b9482d73a69bf809e6b`, `core=cfb82008edc647626466af700cdd06bc5a39908f8de5af377ce71b32d19c7ef5`, `decoder=847135719043c6594959b7bc2c3e9c180641b44d4899494804d9498f044e5f2c`, `dec_pkg=bd0dd4b4424a85463bf82e0ebf70cf746520a84e82e410489fb4f5c93c5ab2ac`; main tree rtl synced. Sole execution model still user-decided serial multi-cycle hardwired FSM, executing/committing one instruction at a time, no microcode engine, no pipeline, no prefetch overlap, no cache/TLB/store buffer; first ensure functional correctness, synthesizable, with measured evidence, optimization postposed, not prematurely changing combinational muldiv for area/timing. hotfix1 + batch2 + batch3 merged, post-merge isolated real-run 23/23 scripts PASS (log build/final_251c67c5/full_regression.log, snapshot logs): covering lint, M1 169, M2 slice 300, batch1 708, hotfix1 directed 394 commits 6 exceptions, batch2 positive 805 and negative 5554 commits/66 exceptions, batch3 73 protected mode exceptions/9 real-mode stages/6456 commits/signature 600d3b03, protected, far_flags, ext_irq, moffs, muldiv 438336 vectors, UART, PIC/PIT and SoC four scenarios; all self-test/directed coverage, final snapshot independent rerun awaiting verification side return. New hardware still serial execution: CPUID only reads fixed leaf/fixed feature (only CMOV+CX8); F0 LOCK only whitelist legality no bus lock; XADD/CMPXCHG/CMPXCHG8B/LSS/LFS/LGS/INS/OUTS per original serial micro-op extension; CMPXCHG8B high dword write fault may have written low dword and ZF unchanged (not precise rollback); batch3 added shared S_SYS system descriptor read table state machine and real 64-bit free-running TSC (can be reloaded by WRMSR, not retired/not serialized); INVLPG is architectural no-op after translation check, CR2/3/4 and DR only checked storage, LLDT/LTR write hidden cache but normal segment transfer still only checks GDT, no CPL state/ring3 switch. Still missing ring3/TSS/paging/TLB/#PF/real CR3 switch/wakeable HLT/C/RTOS/real Linux boot/FPGA synthesis; details see docs/isa_gap_audit.md section 9.
> v0.6 historical record (2026-12-18 23:52, superseded by paragraph above): `rtl/xianli32_core.sv` SHA256 `e102c0755efcfe6cc70365596869d5e03fef02a485b9b7fa7704e9902a1859e6` (unchanged this time); `rtl/xianli32_decoder.sv` SHA256 `d87900b3555cf746171ce808c6da85bd1c2eebc4c8e948241dd71de6cb01719a`. Sole execution model is serial multi-cycle hardwired FSM, one at a time, no microcode engine, no pipeline, no prefetch overlap, no cache/TLB/store buffer; user chose to complete function first then optimize, not prematurely changing combinational muldiv. This version only changed decoder, filled traditional direct-address transfer A0-A3: added `D_MOFFS` state reading 2/4 byte literal address (determined by 67 and CS default width), `moffs_q` selects direct-address path, default DS and allows segment override; A0/A1 load AL/EAX, A2/A3 write AL/EAX, without prefix A0/A2 always byte width, 66 only narrows A1/A3 from 32-bit to 16-bit (real mode without 66 A1/A3 default 16-bit), bad prefix still #UD; 16-bit address offset zero-extended. `scripts/run_moffs_selftest.ps1` real-run 71 commits PASS (covering real/protected mode), full 16 items scripts PASS, summary `build/regression_moffs_fix.log`. Previous version's existing external IRQ and one-instruction shadow, far CALL/RETF, flags write mask, two-stage #DF, SoC polling/ROM/IRQ self-test and independent old snapshot results retained see README. Still missing ring3/TSS, complete cross-privilege gate rules, paging/TLB/PTW, wakeable HLT/NMI, real-mode IVT, complete ISA, final main memory and FPGA timing resource data; new decoder snapshot awaiting independent verification rerun. Below v0.5/v0.4 version lines and section 8 old title are historical record.
>
> v0.5 historical record (superseded by paragraph above): external interrupt and one-instruction shadow connected, e102 in-core 15 items scripts all PASS, independent verification M1 12/12, M2 23/23, PM 14/14, IRQ 10/10 total 59/59 PASS.

> Version 0.4 (2026-12-18 evening: protected mode first version, UART/ROM connected to SoC then synced current status; serial model unchanged). **Current route (user 2026-12-18 22:20 decided): serial multi-cycle FSM, first complete function, get it running, then optimize.** This document's original 0.1 blueprint recommended "classic in-order pipeline + microcode backend + small instruction cache + precise commit boundary" downgraded to **long-term optimization reference**, not current microarchitecture to implement or promise; no throughput target, not prematurely changing existing combinational muldiv implementation for area/timing. Below all module names prefixed `xianli32_`.

**v0.4 historical status note (outdated, current see top v0.6):** At that time landed was serial multi-cycle FSM, byte-serial variable-length decode, 16B line fetch frontend, `xianli32_mem` data engine, ALU, register file, decoder, iterative muldiv and 16550 UART, initialization ROM; then regression was 10 items, far CALL/RETF, complete flags write mask, external interrupt and 8259/8254 connection not yet landed. Subsequently v0.5 completed these slices (in-core 15 items), v0.6 fixed A0-A3 (in-core 16 items). ring3/TSS, paging/TLB/PTW, wakeable HLT/NMI, complete security permission matrix, final main memory, C/RTOS/Linux, FPGA synthesis still not landed. Below sections 2-9 retained as design material for future optimization selection, cannot be read as current implementation; any performance/resource numbers are estimates, not measured.

## 1. Scheme Comparison (retained as long-term optimization reference; current selection is serial multi-cycle FSM)

| Dimension | Scheme A: Multi-cycle state machine (current landed form is hardwired FSM, not pure microcode) | Scheme B: Classic in-order pipeline + microcode extension (original blueprint recommendation, now listed as long-term optimization option after functional baseline) |
|---|---|---|
| Structure | Fetch one instruction, state machine executes each micro-op per cycle; usually 3-10+ cycles/instruction | Frontend prefetch/decode, backend 1 uop/cycle pass-through; complex instructions enter microcode sequence at ID, continue through EX/MEM/WB |
| Simple instruction throughput | Low; each instruction must establish/tear down cycles | Ideal 1 IPC part; branch, cache/TLB miss and bus wait have stalls |
| Implementation difficulty | Control centralized but state explosion; all instructions (including MOV) must occupy microcode steps | Frontend/pipeline registers/hazard logic workload larger, but simple instruction path unified, debug waveform clear |
| Precise definition | Easy to do "commit only when entire instruction completes", but interrupt response point sparse; implemented with in-order commit + temporary registers + store buffer; microcode rules must be strict |
| Verifiability | Cycle-by-cycle equivalent to reference model hard; microcode jumps many | trace defined at architectural commit boundary; uop sequence can be compared with assembly-level reference model; can unit test by module |
| FPGA timing | Control path long, combinational logic expands with state | Each stage logic shallower; critical path in EX (ALU/AGU/addition) and RF read/write |
| Extensibility | Add instruction = add microcode, but frontend still needs redo | New instruction mainly adds microcode table entry or decode entry; later can switch to wider/cache backend |

Select B as **target microarchitecture**. To control risk, v1 does following **restricted design**: single-issue, strictly in-order, no data cache, no speculative fetch across branch (see section 3), microcode expands only one macro instruction at a time. It sacrifices MIPS for correctness and debuggability, targeting M1-M6. Engineering order first uses M1 multi-cycle FSM baseline to get through real fetch/decode/memory access and independent acceptance, then gradually evolves to this scheme; M1 baseline itself is not Scheme B's finished product.

## 2. Top-level Datapath and Module Boundaries

```
            +--------------------+     16B line     +--------------------+
  imem <----| xilian32_icache /  |<-----------------| xilian32_prefetch  |
  (valid/   | line fill + tags   |                  |  queue (32B)       |
   ready)   +---------+----------+                  +---------+----------+
                      |                                      | bytes
                      v                                      v
             +--------------------------------------------------------+
             |                  xilian32_decode                        |
             | length scan (<=15B) -> decode -> uop / microcode entry  |
             +--------------------------+-----------------------------+
                                        | uop (or UCODE_ENTRY + macro PC)
                                        v
                              +---------+----------+       +------------------+
                              |  uop issue / regs  |<------| xilian32_ucode   |
                              |  xilian32_pipe_regs|------>|  ROM (512 x ~96) |
                              +---------+----------+       +------------------+
                                        v
       +----------------+     +--------------------+     +--------------------+
       | xilian32_regfile|<--->| xilian32_alu       |     | xilian32_shifter   |
       | 16 x 32, 3R1W  |     | (basic ALU + flags)|     | / xilian32_muldiv  |
       +----------------+     +---------+----------+     +--------------------+
                                        v
                              +---------+----------+
                              |  xilian32_agu +    |  linear addr, seg checks
                              |  seg check         |
                              +---------+----------+
                                        v
                       +----------------+----------------+
                       | xilian32_tlb + page walker      |<-- dmem bypass port
                       | 32-entry FA, 4KB pages          |
                       +----------------+----------------+
                                        v
                              +---------+----------+
                              | xilian32_lsu /     |<---> dmem (valid/ready)
                              | store buffer (8)   |
                              +---------+----------+
                                        v
                              +---------+----------+
                              |  commit / WB stage |---> trace, GPR/flags/CR write
                              +--------------------+
```

Peripheral and system integration (later milestones): `xilian32_soc` connects `xilian32_core`, RAM, boot ROM, `xilian32_pic8259` (two-chip package), `xilian32_pit8254`, `xilian32_uart16550`, optional `xilian32_sdram` controller and board-level top `xilian32_board_top`. Simulation uses behavioral memory model; FPGA uses same core RTL + synchronous SRAM/SDRAM peripherals; doesn't change core interface semantics.

Existing skeleton modules:
- `xilian32_pkg`: all enums, uop, trace, bus structures, exception constants, reset constants; `EXC_MC=18` added.
- `xilian32_alu`: combinational 8/16/32-bit ADD/ADC/SUB/SBB/AND/OR/XOR/PASS/NOT/NEG/INC/DEC, output `{cf,pf,af,zf,sf,of}`; INC/DEC CF retains input, controlled by flags mask whether to write back CF. Already smoke 19 cases.
- `xilian32_regfile`: 16x32 (EAX..EDI, T0..T6, NONE position), 3 combinational read ports A/B/C, 1 synchronous write port; reset clear; already smoke.

## 3. Frontend: Fetch, Small Instruction Cache, Length Decode

### 3.1 Fetch Interface

- `imem` in 16B aligned line units; core issues only one outstanding request at a time, valid held until `req_ready_i`; response `rsp_i.valid` gives 128-bit data and `err`. Simulation memory can be zero-wait or fixed delay.
- Planned `xilian32_prefetch` maintains 32B (2 lines) circular/shift buffer, saving each byte's corresponding physical line number and valid bit. Bytes consumed from buffer head; less than 15B and not yet at known instruction end requests next 16B aligned line. Cross-page/cross-line assembled by frontend, doesn't send unaligned request to imem.
- Request physical address from current fetch linear address `fetch_linear = CS.base + EIP` (32-bit wraparound) translation; `imem_req.bypass` is 1 during page table walk or CR0.CD=1, normal cache fetch is 0.
- Bad line marking: when response `err=1` don't treat garbage bytes as valid instruction; buffer entry has `bad` bit. Only when decoder truly needs to fetch instruction start byte from bad line report #MC(18), saved_eip=that instruction start EIP; if bad line only prefetched or instruction actually all within good line, don't report.

### 3.2 Small Instruction Cache

- v1 config: 4KB, direct-mapped, 16B line, total 256 lines, physical index/physical tag; only cache fetch lines; no parity/ECC. Data array 256x128 bits, write and read in 16B line units; byte slice selected from line by offset. Layout targets FPGA BRAM (single/simple dual-port, synchronous read), specific Bank splitting adjusted by synthesis results during M1/M3 implementation.
- Parameter `ICACHE_ENABLE` (default synthesis=1, minimal simulation can disable) and `ICACHE_BYPASS_ON_CD`; when CR0.CD=1 or bypass request, bypass lookup and allocation, directly send imem. Reset, write CR0 CD/NW bits, INVD/WBINVD (if implemented) clear all cache.
- Physical tag comparison after imem returns; pseudo-hit/miss doesn't commit wrong bytes. SMC coherence: data side no cache, all stores when actually writing dmem do associative comparison with cache's 256 tags by physical address; hit invalidates that line (if one write crosses two lines, both checked). After hit invalidation, if frontend already prefetched that line's bytes flush together. Since checking physical address, same physical page's different virtual aliases can also be correctly invalidated. INVLPG/CR3 write only affects TLB; I-cache tagged by physical address, doesn't need and doesn't clear entirely due to INVLPG (if M3 chooses full clear for simplification also correct, only affects performance).

### 3.3 Length Decode and Decode

- x86 variable-length 1-15 bytes. Length decoder does bounded scan on buffer head byte stream: traditional prefixes (66/67/F0/F2/F3, segment prefixes 2E/36/3E/26/64/65), single-byte/double-byte (0F) opcode, ModRM/SIB, displacement and immediate length (determined by opcode table, address/operand size). Prefixes per IA-32 rules later overrides earlier within group selection; repeated prefix F2/F3 with F0 simultaneously or exceeding 15 bytes -> #UD (specific illegal combination table frozen in M2).
- If complete instruction in buffer less than 15B and instruction end not yet seen, continue fetch; crossing 15B still no end -> #UD. Fetch page fault: only report when instruction start byte's page unreadable or subsequent bytes cross to unreadable page and truly belong to that instruction; if instruction actually ends at page boundary, shouldn't report #PF for prefetching next page (verification scheme T-M3-006).
- Decode outputs two types:
  1. **Single uop instruction**: decoder directly produces one `xilian32_uop_t` and macro instruction metadata (EIP, length, original bytes, next EIP, whether control flow/serialization/string REP), enters backend.
  2. **Microcode entry**: decoder gives `UOP_MICROCODE` or microcode start address `ucode_pc`, micro-op width, prefix modifiers, ModRM parsed addressing mode/register number, subsequent uops issued one by one from ROM.
- Microcode internal format: see section 4. Decode table implemented with SystemVerilog `case`/combinational lookup, instruction length and semantic flags in table entry, avoiding 15-layer nested if; compile-time constant ROM uses `case` for easy synthesis to BRAM/ROM.
- Prefix/register width: M1 only requires 32-bit default and 66/67 basic support; M2 complete coverage 8/16/32-bit register mapping (AH/CH/DH/BH and REX-independent x86 rules: with 66 prefix AH..BH cannot be directly encoded, corresponding SP/BP/SI/DI low bytes need unified handling).

## 4. uop and Microcode Format

`xilian32_pkg::xilian32_uop_t` (logical layout, ~94 bits, tool pads to 96 bits) field semantics:

| Field | Meaning |
|---|---|
| `op` | `xilian32_uop_op_e`: NOP, ALU, MOV, LOAD, STORE, LEA, JMP, JCC, CALL, RET, PUSH, POP, SHIFT, MULDIV, SYSTEM, IRET, INT, HLT, MICROCODE, COMMIT |
| `alu_sel` | ALU/shift/condition sub-op number; reused under different op, constants defined in ucode macro |
| `width` | WIDTH_8/16/32 |
| `dst, src_a, src_b, src_c` | 4-bit register index: 0-7 for EAX..EDI, 8-14 for T0..T6, 15 for NONE |
| `dst_kind, a_kind, b_kind, c_kind` | K_REG (use register index), K_IMM (use imm), K_SPECIAL (use imm low bits to select CR/DR/segment/GDTR etc.), K_ZERO (always 0) |
| `imm` | Immediate, displacement, or special register number (`xilian32_special_e` 6-bit encoding) |
| `flags_r, flags_w` | 5-bit CF/PF/AF/ZF/SF/OF read/write mask; DF/IF etc. updated by dedicated uop |
| `seq` | Microcode sequencing mode (draft): 0=next (sequential), 1=goto ucode_pc, 2=if cond true goto else next, 3=if cond true next else goto, 4=repeat/end by microcode loop counter, 5=end and commit. M2 freeze specific encoding |
| `last` | This uop is last of macro instruction/REP iteration; only commit point with last allows writing architecturally visible result, emit trace, sample interrupt |
| `serialize` | This macro instruction requires flushing frontend after end (like MOV CR, LGDT, IRET, INVLPG, CPUID etc.) |
| `ucode_pc` | Next microcode address/entry (9 bits, 512 entries) |
| `cond` | Microcode condition select (3 bits): like ZF, CF, count zero, privilege/mode bit, test result etc., constants defined in M2 |

- **Microcode ROM**: 512 entries x ~96 bits, synthesized as synchronous ROM (BRAM/ROM primitive inference), async read usable in simulation but FPGA recommends registered output; actual read completed at microcode issue stage, allowing one pipeline delay. Each complex instruction is a microcode sequence, ending with `last=1` commit uop. `UOP_MICROCODE` mainly serves as marker from decode to microcode entry, doesn't re-trigger infinite expansion in backend.
- **Dual-track convention**: simple instructions 1 uop pass-through; instructions needing multiple steps use microcode with temporary registers T0..T6 to save intermediate values, all possible faulting fetch/address check/write check upfront, architectural register/flags write placed at tail uop confirmed no longer faulting, memory write into store buffer and drained at final commit. Microcode author (and later generation tool) must obey "faultable steps must not prematurely change architectural state".
- **Sequencing and control**: `seq/cond` only driven by microcode ROM fields, not dependent on variable-length hardwired sequence; condition codes generated at EX by ALU flags or count/mode and fed back to next microcode address fetch cycle. Loop (REP/shift iteration/muldiv) can use `seq=4` loop counter (independent of ECX internal counter, or microcode directly tests ECX), specific choice in M2 and fixed.

## 5. Register File, ALU, Shift, MulDiv

### 5.1 Register File

- `xilian32_regfile`: 16x32, 3 combinational read ports (raddr_a/b/c -> rdata_a/b/c), 1 synchronous write port. Three read ports sufficient for ALU to get two sources, store to get data, or microcode to simultaneously read three temporary values; write port occupied at WB stage. Index 15 (NONE) convention read out 0, write discard; reset clears T and GPR (reset clear only for simulation determinism, not IA-32 semantics; can be synthesized as register reset).
- Architectural EFLAGS and temporary flags: EFLAGS register CF/PF/AF/ZF/SF/OF/TF/IF/DF/IOPL/NT/RF/VM/AC/VIF/VIP/ID readable/writable subset (unimplemented bits per IA-32 fixed value: bit1=1, VM/VIF/VIP can store but produce no function); ALU output flags merged at WB per `flags_w`, INC/DEC don't write CF, shift/muldiv use units outside ALU then also merged per mask.

### 5.2 ALU and Barrel Shifter

- `xilian32_alu` already has basic integer operations; width 8/16 operates on low valid bits, high result bits output as 32-bit zero-extended, flags only take corresponding width.
- `xilian32_shifter` (M2 plan): 32-bit barrel shifter, supports SHL/SHR/SAR/ROL/ROR/RCL/RCR/SHLD/SHRD 8/16/32-bit variants. Count low 5 bits valid (8-bit operand per IA-32 rules mod 32 then mod 8 for rotate); count 0 doesn't change flags. Shifter can be combinational (32-bit barrel ~5 stages of 32:1 mux, not bottleneck for 50MHz-class FPGA), RCL/RCR and SHLD/SHRD split by microcode into two passes through ALU/shifter carrying carry; double-precision shift can be combinational or use microcode extra cycle, prioritize simple correct. DF bit maintained by CLD/STD and POPF, affects string operation address increment/decrement.

### 5.3 Multiplication and Division

- `xilian32_muldiv` (M2 plan): iterative radix-2 (or radix-4) shift add/subtract muldiv, multi-cycle start/busy/done, doesn't use DSP primitives (DSP can be omitted; if later pursuing frequency/throughput re-evaluate using DSP for faster multiply).
  - MUL r/m8: AX = AL * src; MUL r/m16/32: DX:AX or EDX:EAX; IMUL one/two/three operand forms per 8/16/32-bit sign-extended to double width; overflow sets CF=OF=1 (high bits not sign-extended), other flags undefined (retain or clear fixed as one).
  - DIV/IDIV: dividend 16/32/64-bit divided by 8/16/32-bit; quotient overflow or divisor 0 -> #DE, and don't write EAX/EDX. 32-bit division max ~32-33 iteration cycles, after start microcode waits for done; during which interrupt not sampled (until instruction boundary).
  - Area for time: single iteration datapath can be reused by add/subtract/shifter. If M2 progress tight, first do correct but slower bit-by-bit implementation.

## 6. AGU, Load/Store, Paging and TLB

### 6.1 Address Generation and Segment Check

- Effective address `EA = base_reg + index_reg << scale + disp` (project width 16-bit takes low 16 bits), 32-bit wraparound. Linear address `LA = seg.base + EA` wraparound 32-bit. Linear address doesn't generate carry exception.
- 16-bit addressing mode ModRM/SIB uses BX/BP/SI/DI combinations, handled by decoder/microcode; M2 supports common forms.
- Segment check: per segment register hidden cache base/limit/attributes and access type (read/write/execute, whether stack) check limit and permission, error converted to #GP(0)/#SS(0)/#NP at EX/AGU stage; I/O access separately via io channel not through paging.

### 6.2 TLB and Page Table Walk

- Unified TLB 32 entries fully associative, compares linear page number `LA[31:12]`; hit entry has physical page frame, permission (R/W, U/S), D bit etc. Hit and permission passes (or currently ring0 and WP allows write) directly gets physical address; permission fails enters page table walk as "miss" re-judges and produces precise #PF (doesn't trust old permission in TLB as sole basis; CR3/INVLPG maintains invalidation).
- Page table walker (PTW) is independent small state machine: read CR3 page directory entry (`dmem.bypass=1`, 4B) -> check P/U/S/RW/PS -> read PTE -> check and get physical page frame -> if needed set A/D bits and write back PTE/PDE (via dmem bypass write) -> fill TLB -> re-check. Walker and instruction/data access share dmem port, need arbitration and only one outstanding allowed at a time; TLB miss pipeline stalls, operand side prioritized over fetch side (avoid fetch starving data), walker has one of highest priorities; when mem port occupied by store buffer drain, drain first then do walker. Write back A/D encountering rsp.err -> #MC.
- Two TLB query ports (one fetch side, one data side) or time-shared: recommend single physical TLB array with 2 combinational read ports (or 1R1W synchronous read registered output), M3 compromise per timing and BRAM inference; logically fetch and data can query in parallel. Simple scheme is ITLB/DTLB each 16 entries separate, but §4 specifies unified 32 entries; implementation can use unified array two reads. If area tight, can parameterize 64 entries two reads, doesn't change semantics.
- TLB granularity 4KB (one page per entry), no large pages; INVLPG clears matching linear page entry (others retained), write CR3 full clear, write CR0 changing PG full clear, CR0.TS doesn't produce #NM. TLB content not directly readable by programmer (no PGE/PGE TLB dump).

### 6.3 LSU, Store Buffer and Atomicity

- dmem only accepts naturally aligned 1/2/4B units. Unaligned access (load or store) split by microcode/hardware into 1-3 aligned accesses "not crossing 4B aligned unit" then assembled (read) or written in batches (write), e.g. 4B@0xFFE split into 0xFFE 2B + 0x1000 2B (crossing page needs two translations, any page fault handled per precise rules, writes already in store buffer uncommitted can be discarded). Each address segment separately does segment/page check. If implemented as split into byte-by-byte access simplest but more cycles, recommend 1+2+1 combination.
- **Store buffer**: 8-entry small FIFO, each entry saves physical address, write data (right-aligned), byte enable/size, and whether belongs to REP iteration. All store uops at MEM stage complete translation, permission and limit check then only write to buffer (don't immediately send dmem); same macro instruction max 8 stores (PUSHA/PUSHAD 8 dwords, far CALL 2, INT/exception frame max 3 but exception frame uses dedicated path, not exceeding 8). Any synchronous fault discards all buffer entries of current uncommitted instruction, thus PUSHA/POPA/FAR CALL etc. won't leave half-write.
- **Commit drain**: when macro instruction's final commit point reaches WB, and no pending fault, store buffer sends writes to dmem in program order; during write interrupt not sampled (maintains architectural instruction atomicity); all success completes that instruction's architectural commit and trace (or commit registers first then drain, need ensure semantic consistency on exception; recommend unified announce commit after drain success, if rsp.err during drain then per #MC, already successful writes retained). During drain fetch frontend can continue waiting, doesn't issue younger store. Drain hitting I-cache line needs invalidation and flush frontend prefetch (§7).
- Single simple store (MOV [mem],reg) also goes through buffer and drains at WB; to reduce latency can let WB drain overlap with next instruction frontend prefetch, but doesn't allow next instruction's store or fault visible side effect cross current store. No data cache, so load directly reads dmem; if load address overlaps with undrained write in buffer, handled by "load only issued when buffer empty or forward latest value"; v1 simplest rule: **load waits for store buffer drain before issuing** (only encountered within same instruction write-then-read, e.g. XADD read happens before write, doesn't trigger), ensures read consistency.
- **Interrupt atomicity**: REP iteration boundary, normal macro instruction commit boundary are only interrupt sample points; user-mode unmaskable LOCK prefix used for XADD/CMPXCHG/CMPXCHG8B and explicit LOCK RMW: implemented as read-modify-write completed within single macro instruction (microcode, during which interrupt not sampled), since single-core no DMA rewrite, sufficient to provide atomicity against interrupt and process switch; bus needs no real lock signal. XCHG implicit lock semantics handled per same boundary.
- String operations (MOVS/STOS/LODS/SCAS/CMPS and REP*): decoded into microcode loop; each iteration completes 1/2/4B access and pointer/count/flags update then emits one trace and allows interrupt. Fast string optimization (multi-byte at once) not part of v1; if performance insufficient optimize after M6. DF determines ESI/EDI/ECX direction; segment prefix for source/destination selection per IA-32 rules.

## 7. Pipeline Stages, Stalls and Precise Exception Strategy

### 7.1 Pipeline Stages

| Stage | Work |
|---|---|
| IF | Fetch queue head bytes needed for length decode; request line, check I-cache, TLB (fetch); manage prefetch buffer and bad line marking |
| ID | Complete length decode/decode, produce uop or microcode entry; source register number read from RF or travels with uop to EX; detect hazards |
| EX | RF read (or already read previous cycle), ALU/shift, branch condition and target calculation, AGU+segment check+data TLB query; muldiv starts here and waits; produces result and flags, fault info |
| MEM | Issue dmem load/store buffer write, wait for dmem response, walker interaction; store buffer allocation; load data return |
| WB | flags/register writeback, store buffer drain (only last uop), trace commit event, interrupt/exception judgment; update architectural state |

- Pipeline registers save uop, macro EIP/len/instr bytes, last/serialize, exception tag. Control flow instructions decide direction/target at EX; **v1 doesn't predict branch**: after decoding control flow uop pause subsequent fetch/decode (allow older uops before that instruction to continue through), wait until it reaches EX to resolve target then redirect frontend; taken flushes already prefetched but uncommitted younger bytes. This ensures no wrong-path memory access or fault. Later if need speedup can add static prediction, not in v1 scope.
- Since at most one macro instruction's uop sequence in flight (frontend stalls when microcode issues), backend at any time has only one macro instruction's uop sequence; simplifies hazards: register dependencies between adjacent microcode uops inserted by microcode author or stalled by scoreboard. Recommend implementing small scoreboard detecting EX/WB writeback vs ID read source RAW, stall if needed; WB->ID forwarding or direct write-then-read (regfile synchronous write, combinational read same-cycle visibility needs clear convention, usually WB cycle write, next cycle ID read, if adjacent uop needs forwarding add bypass).
- Hazard and stall sources: RF RAW (1-2 cycles), imem wait/I-cache miss (several cycles), TLB miss/PTW (~4+ cycles plus bus), dmem wait, store buffer drain (each entry >=1 cycle, max 8), muldiv (8/16/32-bit respectively ~8-33 cycles), shift/RCL/SHLD multi-cycle, serialization instruction flush frontend, branch redirect, HLT wait for interrupt. Exact cycle count not promised across implementations, verification only looks at architectural trace and handshake protocol.

### 7.2 Precise Exception and Flush Rules

- All operations that can produce synchronous fault complete check at EX/MEM; if fault produced, mark that uop as faulting, flush it and all younger uops (including unissued microcode, fetch queue), revoke this macro instruction's store buffer entries (TLB A/D bit writeback is allowed exception), clear this macro instruction's uncommitted writes to architectural GPR/EFLAGS. Since architectural writes only happen at last commit uop and its preceding faultable steps don't touch architecturally visible state, only need rollback temporary registers (can directly discard/initialized by next microcode) and drain wrong path.
- Fault delivery completed by dedicated exception entry microcode/state machine after pipeline drains: per vector read IDT gate, check gate type/privilege, calculate new CPL, switch stack if needed (read TSS SS0:ESP0), push EFLAGS/CS/EIP/error code, clear IF (interrupt gate), TF/NT/RF etc., load CS:EIP and SS:ESP hidden cache, emit `xilian32_exc_trace_t`, then fetch from handler. If delivery process itself faults again, per section 3.2 convert to #DF or terminate. Exception entry not affected by STI/MOV SS shadow; when pushing EFLAGS, IF value should be value before clearing IF (IA-32 semantics), M4 bit-by-bit check against reference model.
- Interrupt injected at accept point (one macro instruction commit complete and no older pending instruction in pipeline) as pseudo-exception event (vector from external), `saved_eip` is EIP of next unexecuted instruction; interrupt is between instructions, doesn't need rollback of completed instructions. If next instruction not yet fetched/decoded, must first set `saved_eip` to correct boundary value (CS:EIP updated to current boundary), don't use EIP of already prefetched younger uop.
- Serialization instructions (MOV CR/DR, LGDT/LIDT/LLDT/LTR/LMSW/SMSW, IRET, INVLPG, CPUID, RDTSC as needed, WBINVD if implemented, write CR0 PE/PG/WP, MOV SS/POP SS partial effects) after commit flush frontend fetch/decode pipeline and restart; MOV CR0 changing PG/CD or CR3 simultaneously clears TLB, changing CD/NW clears I-cache. Page table modification relies on software executing INVLPG or writing CR3, this is x86 software contract (Linux obeys).
- HLT at WB/commit point enters halted: stop fetch, wait for acceptable interrupt; after woken by interrupt starts from instruction after HLT; trace emits once on entry eip=next instruction. shutdown (#DF delivery fail or #MC delivery fail) enters non-wakeable halted, only reset exits, can output halted status for SoC LED.

## 8. Peripheral Controllers and SoC Integration (partially implemented: COM1 polling TX and initialization ROM connected to SoC and can self-test; PIC/PIT/interrupt, DMA/block device and final main memory still planned)

- **Interrupt controller protocol (planned, M4)**: `xilian32_pic8259` externally is two-chip cascaded 8259A compatible register set (master 0x20/0x21, slave 0xA0/0xA1). CPU existing actual ports are `irq_i`, `int_vec_valid_i`, `int_vec_i[7:0]`, `nmi_i`, `int_ack_o`; M1 doesn't service interrupt, minimal SoC all tied inactive. M4 will clarify `irq_i` (serviceable request), `int_vec_i` (external given vector) and `int_ack_o` (accept interrupt ack) protocol and PIC updating IRR/ISR on ack cycle, software writing OCW2 EOI clearing ISR timing; if need INTA pulse/read ISR handshake, update `xilian32_pkg.sv` and this document then both sides sync. spurious IRQ7/15 handled per 8259A way, specific Linux mask_and_ack_8259A measured pass as standard, tests include OCW3 read IRR/ISR, special mask/priority rotation as needed. Edge/level trigger fixed in M4 and verified through Linux timer interrupt.
- **8254 PIT**: three channel counters; channel 0 mode 2 (rate generator) or mode 3 (square wave) connected to IRQ0; supports read/write count latch/status; input clock parameterized (default 1.193182MHz), simulation can scale but doesn't change software divide semantics. Linux uses channel 0 for timekeeping/producing tick; channel 2 can be buzzer/gate not required.
- **16550A UART**: register set per 16550 standard; 16B TX/RX FIFO; THRE interrupt, receive data interrupt; baud rate divide 115200@base clock (parameterized); loopback mode for self-test. Simulation backend writes TX bytes to log/console, can inject RX; FPGA backend connects onboard/external USB-TTL or corresponding pins, baud rate fixed. Linux 8250 driver should recognize as 16550A (read IIR/FCR capability bits and scratch readback).
- **SoC address decode and handshake (current status note)**: `xilian32_soc` currently connects real core, 256KiB `xilian32_bringup_ram` (simulation only, not final Linux main memory), COM1 `0x3F8-0x3FF` real `xilian32_uart16550` (8-bit port access, single-beat io response, other ports read 0) and parameter `BOOT_ROM_ENABLE=1` mapped above `0xFFFF0000` `xilian32_boot_rom`. RAM write and fetch both can reach bring-up RAM; reset vector `0xFFFFFFF0` fetch when ROM not enabled preloaded by testbench and goes through existing fetch path. Core's `irq_i/int_vec_valid_i/int_vec_i/nmi_i` still tied 0, `int_ack_o` not connected to peripherals. Final main memory uses off-the-shelf memory stick/DRAM hard controller scheme, connected off-core via replaceable bus adapter layer, specific TBD after board selection; board-level top only instantiates generic RTL, off-the-shelf hard controller/vendor memory IP and clock/PLL/pin primitives, core RTL contains no vendor IP. Below PIC/PIT/interrupt routing is planned.

## 9. Resource and Frequency Rough Estimate (not synthesized, only engineering order-of-magnitude)

| Block | LUT4 equivalent (rough estimate) | FF | BRAM (36Kb equivalent) | DSP |
|---|---|---|---|---|
| Frontend (prefetch/decode/I-cache 4KB) | 3k-6k | 0.6k-1.2k | 3-6 | 0 |
| Microcode ROM (512x~96) | 0-0.5k (ROM mapping) | small | 2 | 0 |
| Register file+ALU+shift+muldiv | 2k-4k | 0.8k-1.4k | 0 | 0 |
| AGU/LSU/store buffer/TLB+PTW | 3k-6k | 0.8k-1.5k | 1-2 (if TLB/cam uses LUTRAM/FF) | 0 |
| Control/commit/exception/interrupt/trace | 2k-4k | 0.5k-1k | 0 | 0 |
| **Core subtotal** | **~10k-21k** | **~2.7k-5k** | **~6-10** | **0** |
| Basic SoC (ROM/RAM interface, PIC, PIT, UART, glue) | 2k-5k | 0.5k-1k | 1-3 (small FIFO/ROM stub) | 0 |
| **Total (core + basic SoC, excluding main memory hard controller)** | **~12k-26k** | **~3.2k-6k** | **~7-13** | **0** |
| Main memory hard controller/PHY (board-level integration, not self-developed RTL) | per device and IP | per device and IP | per device or hard block | 0 (may occupy on-chip hard controller or logic resources) |

- Conclusion caliber: core+basic peripherals landing at **~20k-30k LUT4 equivalent, 4k-6k FF, 8-12 36Kb BRAM** order-of-magnitude is still engineering target with margin; 50k LE class device (DE10-Lite 10M50) tight, recommend at least 60k-80k LUT4 margin FPGA to accommodate logic, debug and later peripherals, but board selection also needs to simultaneously satisfy "off-the-shelf memory stick/DRAM hard controller" requirement (see `docs/fpga_board_requirements.md`). Integrated hard controller IP LUT/FF/BRAM overhead must be separately synthesized per actual scheme. Above **not synthesis results**, current also not selected board; M2/M5 or after board selection produce synthesis report then update.
- Frequency target: on generic FPGA first seek 25-50MHz stable light up serial and timer; after optimization hope 50-80MHz (Artix-7/ECP5 higher speed grade), not as v1 acceptance threshold. Simulation performance: Verilator on pure RTL expected can reach MHz-class equivalent instruction throughput (not measured, depends on microcode cycle count); real kernel boot time per M5/M6 measured, not pre-promising seconds. Critical path expected in EX RF->ALU/AGU->TLB compare and flags feedback, and store buffer/TLB large multiplexer; if timing tight can split TLB query/page table check into two cycles, register I-cache read one cycle, both don't change architectural semantics.
- Area control knobs: `ICACHE_ENABLE` disable (pure prefetch buffer), TLB entries, store buffer depth (8 not reducible), trace wide snapshot only generated in simulation (synthesis can tie-off or compact); on FPGA trace doesn't implement 256-bit GPR snapshot per-cycle export.

## 10. First Batch Files and Later Module List

Already landed (2026-12-18 M0/M1 baseline):
- Docs: `docs/architecture.md`, `docs/microarchitecture.md`, `docs/milestones.md`, `docs/fpga_board_requirements.md`, `README.md`.
- RTL: `rtl/xilian32_pkg.sv`, `xilian32_dec_pkg.sv`, `xilian32_alu.sv`, `xilian32_regfile.sv`, `xilian32_decoder.sv`, `xilian32_mem.sv`, `xilian32_muldiv.sv` (iterative muldiv, already connected to core), `xilian32_uart16550.sv` (16550, already connected SoC COM1 for polling TX, interrupt not connected to core), `xilian32_boot_rom.sv` (synthesizable initialization boot ROM, contains reset stub, already instantiated by SoC), `xilian32_core.sv` (serial multi-cycle FSM, contains M1, M2 integer/bit/muldiv/string/IN/OUT and protected mode first version), `xilian32_bringup_ram.sv` (256KiB simulation RAM), `xilian32_soc.sv` (core + bring-up RAM + COM1 UART + optional initialization ROM). All passed Verilator lint (9 lint top-levels).
- Simulation and scripts: `sim/tb_xilian32_smoke.sv`, `sim/tb_xilian32_core.sv`, `sim/tb_xilian32_soc_smoke.sv`; `scripts/lint.ps1`, `scripts/run_smoke.ps1`, `scripts/run_core_smoke.ps1`, `scripts/run_soc_smoke.ps1`. In-core smoke 169 commits passed, SoC smoke 20 commits passed; independent golden (T2 verification side maintained, 12/12) aligned with M1 RTL. Details see README real-run evidence.

Later (gradually added per milestone, currently all not implemented, not existing deliverables): protected mode/segment check and GDT/IDT/exception entry, ring3/system call, `xilian32_tlb.sv`, `xilian32_ptw.sv`, `xilian32_pic8259.sv`, `xilian32_pit8254.sv`, core/SoC UART port I/O and serial output connection, ROM boot stub, main memory hard controller adapter layer, and C/RTOS/Linux needed instructions. Prefetch queue, `xilian32_icache.sv`, microcode ROM/microsequencer, pipeline registers, store buffer etc. are optimization options after functional baseline runs through, whether to introduce decided by measurement. Naming maintains `xilian32_` prefix; final module split per evolution review.

---

## 星璃核 Xilian-32 微架构建议 (中文)

> **当前发布基线 (D2a 文档统一已完成, 等待 root 整体裁定; 主树 RTL 未提升, 未正式发布; 2026-12-19; 优先于下方所有历史现状段)**: 唯一 canonical 已验收 RTL 是只读快照 [xianli32_s4a5_callret_4a977ced3acb](../snapshots/xianli32_s4a5_callret_4a977ced3acb/) 的 16 个 RTL 文件, 聚合 SHA256 `4a977ced3acb9018e08d462e26570717ff8d9dd1038eea10f927bd525a9fca9c`, core `f26d18f7...2976501`; 最新已接受软件切片是该 RTL 上的 D1 真实 C 裸机烟测 (官方独立 123 PASS / 0 FAIL, root 2026-12-19 14:30 仅接受该功能切片, 不签严格 UART 周期). 权威索引与边界见 [release_baseline.md](release_baseline.md), 官方记录见 [verification.md](verification.md) v3.16 (UART 独立时序审查第 0.13p 节实跑 6760 条 0 异常: 首帧 start 低宽 T-r, r 实测 0..D-1, 两帧 16 数据位精确 T, 但首 stop 间隙 T+1 与排队第二 start T-1 等使首 start 到第二 start 为 10T-r+1, 不是每位/每字节固定周期; 不签严格恒定 bit/byte 保证). 主树 rtl 仍是旧 final_251c67c5 14 模块基线; D2a 只统一文档, 不改 RTL/冻结快照/官方证据, D2b 只读候选已提交独立复核, 未验收未提升.
> 当前唯一执行模型仍是串行多周期硬连线 FSM, 一次只完成并提交一条指令; 未改成流水线/微码引擎, 原蓝图中的流水线/预取/cache/store buffer 等是远期优化参考. Canonical S4a5 RTL 相对旧 final 基线已加入保护模式特权/ring3/TSS、多周期 PIT 中断唤醒、分页 walker 原型与 TLB 草案、o32 CALL/RET 族等已验证切片; 但**不是完整实现**上述高级特性, 未完成完整分页/可恢复缺页、完整 ISA、RTOS、真实 Linux 或 FPGA/综合时序结论. 下方 v0.7 及更早“当前状态/现行实现”均降为历史记录, 不能覆盖本段; 具体已验范围以 release_baseline 与契约/官方记录为准.
>
> **v0.7 历史记录(2026-12-19 01:20,旧 final_251c67c5 合并记录, 非 canonical; 已被顶部 D2a 当前发布基线取代; 当时原文如下)**::最终合并只读快照 [xianli32_final_251c67c5](../snapshots/xianli32_final_251c67c5/SNAPSHOT_INFO.txt),聚合SHA256 `251c67c52f5c9aa715da43dc4e82397f772af92247d53b9482d73a69bf809e6b`,`core=cfb82008edc647626466af700cdd06bc5a39908f8de5af377ce71b32d19c7ef5`,`decoder=847135719043c6594959b7bc2c3e9c180641b44d4899494804d9498f044e5f2c`,`dec_pkg=bd0dd4b4424a85463bf82e0ebf70cf746520a84e82e410489fb4f5c93c5ab2ac`;主树rtl已同步。唯一执行模型仍是用户拍板的串行多周期硬连线FSM,一次只执行/提交一条指令,无微码引擎、无流水线、无预取重叠、无cache/TLB/store buffer;先保证功能正确、可综合、有实测证据,优化后置,不提前为面积/时序改组合乘除。hotfix1 + 批次2 + 批次3已合并,合并后隔离实跑23/23脚本PASS(日志build/final_251c67c5/full_regression.log,快照logs):覆盖lint、M1 169、M2切片300、batch1 708、hotfix1定向394提交6异常、batch2正向805与负向5554提交/66异常、batch3 73个保护模式异常/9个实模式阶段/6456提交/签名600d3b03、protected、far_flags、ext_irq、moffs、muldiv438336向量、UART、PIC/PIT与SoC四场景;均为自测/有向覆盖,最终快照独立复跑待验证侧返回。新增硬件仍串行执行:CPUID只读固定叶/固定特征(仅CMOV+CX8);F0 LOCK仅白名单合法性无总线锁;XADD/CMPXCHG/CMPXCHG8B/LSS/LFS/LGS/INS/OUTS按原串行微操作扩展;CMPXCHG8B高双字写故障可能已写低双字且ZF不变(非精确回滚);批次3新增共享S_SYS系统描述符读表状态机与真实64位自由运行TSC(可被WRMSR重载,非retired/非串行化);INVLPG为翻译检查后架构no-op,CR2/3/4与DR仅受检存储,LLDT/LTR写隐藏缓存但普通段转移仍只查GDT,无CPL状态/ring3切换。仍缺ring3/TSS/分页/TLB/#PF/真实CR3切换/可唤醒HLT/C/RTOS/真实Linux启动/FPGA综合;详见docs/isa_gap_audit.md第9节。
> v0.6 历史记录(2026-12-18 23:52,已被上段v0.7取代):`rtl/xianli32_core.sv` SHA256 `e102c0755efcfe6cc70365596869d5e03fef02a485b9b7fa7704e9902a1859e6`(本次未改);`rtl/xianli32_decoder.sv` SHA256 `d87900b3555cf746171ce808c6da85bd1c2eebc4c8e948241dd71de6cb01719a`。唯一执行模型是串行多周期硬连线 FSM,一次一条,无微码引擎、无流水线、无预取重叠、无 cache/TLB/store buffer;用户选择先完成功能再优化,不提前改组合乘除。本版只动译码器,补齐传统直址传送 A0-A3:新增 `D_MOFFS` 状态读取 2/4 字节字面地址(由 67 与 CS 默认位宽决定),`moffs_q` 选择直址通路,默认 DS 且允许段覆盖;A0/A1 装载 AL/EAX,A2/A3 写 AL/EAX,无前缀时 A0/A2 恒为字节宽度,66 仅把 A1/A3 从 32 位收窄为 16 位(实模式无 66 的 A1/A3 默认 16 位),坏前缀仍 #UD;16 位地址偏移零扩展。`scripts/run_moffs_selftest.ps1` 实跑 71 提交 PASS(覆盖实/保护模式),全量 16 项脚本 PASS,汇总 `build/regression_moffs_fix.log`。前版已有的外部 IRQ 与一指令阴影、far CALL/RETF、标志写掩码、两阶段 #DF、SoC 轮询/ROM/IRQ 自检与独立旧快照结果保持见 README。仍缺 ring3/TSS、完整跨特权门规则、分页/TLB/PTW、可唤醒 HLT/NMI、实模式 IVT、完整 ISA、最终主存与 FPGA 时序资源数据;新译码器快照待独立验证重跑。下文 v0.5/v0.4 版本行及第 8 节旧标题为历史记录。
>
> v0.5 历史记录(已被上段取代):外部中断与一指令阴影接入,e102 上核内 15 项脚本全 PASS,独立验证 M1 12/12、M2 23/23、PM 14/14、IRQ 10/10 共 59/59 PASS。

> 版本 0.4 (2026-12-18 晚:保护模式首版、UART/ROM 接入 SoC 后同步现状;串行模型不变)。**当前路线(用户 2026-12-18 22:20 拍板):串行多周期 FSM,先完成功能、跑起来,之后再优化。** 本文原 0.1 蓝图推荐的"经典 in-order 流水线 + 微码后端 + 小指令 cache + 精确提交边界"降级为**远期优化参考**,不是当前要实现或承诺的微架构;不设吞吐目标,不提前为面积/时序改现有组合乘除实现。以下所有模块名以 `xianli32_` 为前缀。

**v0.4 历史现状说明(已过时,当前见顶部 v0.6):** 当时已落地的是串行多周期 FSM、字节串行变长译码、16B 行取指前端、`xianli32_mem` 数据引擎、ALU、寄存器堆、译码器、迭代乘除与 16550 UART、初始化 ROM;当时回归为 10 项,far CALL/RETF、完整标志写掩码、外部中断和 8259/8254 接入尚未落地。随后 v0.5 完成这些切片(核内 15 项),v0.6 再修复 A0-A3(核内 16 项)。ring3/TSS、分页/TLB/PTW、可唤醒 HLT/NMI、完整安全权限矩阵、最终主存、C/RTOS/Linux、FPGA 综合仍未落地。下文第 2-9 节保留作未来优化选型时的设计资料,不能读成当前实现;任何性能/资源数字都是估算,不是实测。

## 1. 方案对比(保留为远期优化参考;当前选用串行多周期 FSM)

| 维度 | 方案 A:多周期状态机(当前落地形态为硬连线 FSM,非纯微码) | 方案 B:经典 in-order 流水线 + 微码扩展(原蓝图建议,现列为功能基线后的远期优化选项) |
|---|---|---|
| 结构 | 取一条指令,状态机按周期执行每个微操作;通常 3-10+ 周期/指令 | 前端预取/译码,后端 1 uop/周期直通;复杂指令在 ID 进入微码序列,继续经 EX/MEM/WB |
| 简单指令吞吐 | 低;每条指令都要建立/拆除周期 | 理想 1 IPC 的一部分;分支、cache/TLB 缺失与总线等待有停顿 |
| 实现难度 | 控制集中但状态爆炸;所有指令(包括 MOV)都要占微码步骤 | 前端/流水寄存器/冒险逻辑工作量更大,但简单指令路径统一、调试波形清楚 |
| 精确定义 | 容易做"整条指令完成才提交",但中断响应点稀疏 | 用 in-order 提交 + 临时寄存器 + store buffer 实现;微码规则需严格 |
| 可验证性 | 逐周期等价于参考模型难;微码跳转多 | trace 定义在架构提交边界;uop 序列可由汇编级参考模型对照;能分模块单测 |
| FPGA 时序 | 控制路径长、组合逻辑随状态膨胀 | 每级逻辑较浅;关键路径在 EX(ALU/AGU/加法)与 RF 读写 |
| 扩展性 | 加指令=加微码,但前端仍要重做 | 新指令主要加微码表项或译码项;后续可换更宽/带 cache 的后端 |

选 B 作为**目标微架构**。为控制风险,v1 做如下**限制性设计**:单发射、严格按序、无数据 cache、无投机取指跨分支(见第 3 节)、微码一次只展开一条宏指令。它牺牲 MIPS 换正确性与可调试性,面向 M1-M6 的目标。工程顺序上先用 M1 多周期 FSM 基线打通真实取指/译码/访存与独立验收,再逐步演进到本方案;M1 基线本身不是方案 B 的成品。

## 2. 顶层数据通路与模块边界

```
            +--------------------+     16B line     +--------------------+
  imem <----| xilian32_icache /  |<-----------------| xilian32_prefetch  |
  (valid/   | line fill + tags   |                  |  queue (32B)       |
   ready)   +---------+----------+                  +---------+----------+
                      |                                      | bytes
                      v                                      v
             +--------------------------------------------------------+
             |                  xilian32_decode                        |
             | length scan (<=15B) -> decode -> uop / microcode entry  |
             +--------------------------+-----------------------------+
                                        | uop (or UCODE_ENTRY + macro PC)
                                        v
                              +---------+----------+       +------------------+
                              |  uop issue / regs  |<------| xilian32_ucode   |
                              |  xilian32_pipe_regs|------>|  ROM (512 x ~96) |
                              +---------+----------+       +------------------+
                                        v
       +----------------+     +--------------------+     +--------------------+
       | xilian32_regfile|<--->| xilian32_alu       |     | xilian32_shifter   |
       | 16 x 32, 3R1W  |     | (basic ALU + flags)|     | / xilian32_muldiv  |
       +----------------+     +---------+----------+     +--------------------+
                                        v
                              +---------+----------+
                              |  xilian32_agu +    |  linear addr, seg checks
                              |  seg check         |
                              +---------+----------+
                                        v
                       +----------------+----------------+
                       | xilian32_tlb + page walker      |<-- dmem bypass port
                       | 32-entry FA, 4KB pages          |
                       +----------------+----------------+
                                        v
                              +---------+----------+
                              | xilian32_lsu /     |<---> dmem (valid/ready)
                              | store buffer (8)   |
                              +---------+----------+
                                        v
                              +---------+----------+
                              |  commit / WB stage |---> trace, GPR/flags/CR write
                              +--------------------+
```

外设与系统集成(后续里程碑):`xilian32_soc` 连接 `xilian32_core`、RAM、启动 ROM、`xilian32_pic8259`(两片封装)、`xilian32_pit8254`、`xilian32_uart16550`、可选 `xilian32_sdram` 控制器与板级顶层 `xilian32_board_top`。仿真用行为级内存模型;FPGA 用同一核心 RTL + 同步 SRAM/SDRAM 外设;不改变核心接口语义。

已有骨架模块:
- `xilian32_pkg`:全部枚举、uop、trace、总线结构、异常常量、复位常量;`EXC_MC=18` 已加入。
- `xilian32_alu`:组合 8/16/32 位 ADD/ADC/SUB/SBB/AND/OR/XOR/PASS/NOT/NEG/INC/DEC,输出 `{cf,pf,af,zf,sf,of}`;INC/DEC 的 CF 保持输入,由 flags mask 控制是否写回 CF。已 smoke 19 例。
- `xilian32_regfile`:16x32(EAX..EDI,T0..T6,NONE 位置),3 组合读口 A/B/C,1 同步写口;复位清零;已 smoke。

## 3. 前端:取指、小指令 cache、长度解码

### 3.1 取指接口

- `imem` 以 16B 对齐行为单位;核心同一时刻只发一个 outstanding 请求,valid 保持到 `req_ready_i`;响应 `rsp_i.valid` 给 128 位数据与 `err`。仿真内存可零等待或固定延迟。
- 计划中 `xilian32_prefetch` 维护 32B(2 行)循环/移位缓冲,保存每字节对应的物理行号与有效位。字节从缓冲头部消费;不足 15B 且未到已知指令末尾时请求下一 16B 对齐行。跨页/跨行由前端拼装,不向 imem 发非对齐请求。
- 请求的物理地址来自当前取指线性地址 `fetch_linear = CS.base + EIP`(32 位回绕)的翻译;`imem_req.bypass` 在页表遍历或 CR0.CD=1 时为 1,正常缓存取指为 0。
- 坏行标记:响应 `err=1` 时不把垃圾字节当有效指令;缓冲项带 `bad` 位。仅当译码器真正需要从 bad 行取指令起始字节时报告 #MC(18),saved_eip=该指令起始 EIP;若坏行只是预取到或指令实际全部在好行内,不报。

### 3.2 小指令 cache

- v1 配置:4KB、直接映射、16B 行、共 256 行、物理索引/物理 tag;仅缓存取自行;无奇偶/ECC。数据阵列 256x128 位,按 16B 行为单位写与读;字节切片从行内按偏移选出。布局以适应 FPGA BRAM(单/简单双口,同步读)为目标,具体切 Bank 在 M1/M3 实现时按综合结果调整。
- 参数 `ICACHE_ENABLE`(默认综合=1,最小仿真可关)与 `ICACHE_BYPASS_ON_CD`;当 CR0.CD=1 或 bypass 请求时绕过查找与分配,直接发 imem。复位、写 CR0 的 CD/NW 位、INVD/WBINVD(若实现)清空全部 cache。
- 物理 tag 比较在 imem 返回后进行;伪命中/未命中不提交错误字节。SMC 一致性:数据侧无 cache,所有 store 在真正写 dmem 时以物理地址与 cache 的 256 个 tag 做相联比较;命中则使该行无效(若一次写跨两行,两行都查)。命中失效后,前端若已预取该行字节一并冲刷。由于核对物理地址,同一物理页的不同虚拟别名也能被正确失效。INVLPG/CR3 写只影响 TLB;I-cache 以物理地址标记,不需要也不因 INVLPG 整体清空(若 M3 为简化选择全清也正确,只影响性能)。

### 3.3 长度解码与译码

- x86 变长 1-15 字节。长度解码器对缓冲头部的字节流做有界扫描:传统前缀(66/67/F0/F2/F3,段前缀 2E/36/3E/26/64/65),单字节/双字节(0F)操作码,ModRM/SIB,位移与立即数长度(由 opcode 表、地址/操作数大小决定)。前缀按 IA-32 规则后者覆盖前者组内选择;重复前缀 F2/F3 与 F0 同时出现或超过 15 字节 -> #UD(具体非法组合表在 M2 冻结)。
- 若缓冲内完整指令不足 15B 且尚未见指令结束,继续取指;越过 15B 仍无结束 -> #UD。取指缺页:只有当指令起始字节所在页不可读或后续字节跨越到不可读页且确属该指令时才报;若指令实际在页尾结束,不应为预取下一页而报 #PF(验证方案 T-M3-006)。
- 译码输出两类:
  1. **单 uop 指令**:译码器直接产生一个 `xilian32_uop_t` 与宏指令元数据(EIP、长度、原始字节、下一条 EIP、是否控制流/串行化/字符串 REP),进入后端。
  2. **微码入口**:译码器给出 `UOP_MICROCODE` 或微码起始地址 `ucode_pc`、微操作数宽度、前缀修饰、ModRM 已解析出的寻址模式/寄存器号,后续 uop 从 ROM 逐个发出。
- 微码内部格式:见第 4 节。译码表用 SystemVerilog `case`/组合查找实现,指令长度与语义标志放在表项中,避免 15 层嵌套 if;编译期常量 ROM 用 `case` 便于综合成 BRAM/ROM。
- 前缀/寄存器宽度:M1 只要求 32 位默认与 66/67 基本支持;M2 完整覆盖 8/16/32 位寄存器映射(AH/CH/DH/BH 与 REX 无关的 x86 规则:有 66 前缀时 AH..BH 不可直接编码,对应 SP/BP/SI/DI 低字节需统一处理)。

## 4. uop 与微码格式

`xilian32_pkg::xilian32_uop_t`(逻辑布局,约 94 位,工具补到 96 位)字段语义:

| 字段 | 含义 |
|---|---|
| `op` | `xilian32_uop_op_e`:NOP, ALU, MOV, LOAD, STORE, LEA, JMP, JCC, CALL, RET, PUSH, POP, SHIFT, MULDIV, SYSTEM, IRET, INT, HLT, MICROCODE, COMMIT |
| `alu_sel` | ALU/shift/条件子操作编号;不同 op 下复用,在 ucode 宏里定义常量 |
| `width` | WIDTH_8/16/32 |
| `dst, src_a, src_b, src_c` | 4 位寄存器索引:0-7 为 EAX..EDI,8-14 为 T0..T6,15 为 NONE |
| `dst_kind, a_kind, b_kind, c_kind` | K_REG(用寄存器索引)、K_IMM(用 imm)、K_SPECIAL(用 imm 低位选 CR/DR/段/GDTR 等)、K_ZERO(恒 0) |
| `imm` | 立即数、位移、或特殊寄存器编号(`xilian32_special_e` 的 6 位编码) |
| `flags_r, flags_w` | 5 位 CF/PF/AF/ZF/SF/OF 读/写掩码;DF/IF 等由专门 uop 更新 |
| `seq` | 微码定序模式(草案):0=next(顺序),1=goto ucode_pc,2=若 cond 真 goto 否则 next,3=若 cond 真 next 否则 goto,4=按微码循环计数器重复/结束,5=结束并提交。M2 冻结具体编码 |
| `last` | 本条 uop 是宏指令/REP 迭代的最后一个;只有带 last 的提交点才允许写架构可见结果、发 trace、采样中断 |
| `serialize` | 本宏指令结束后要求冲刷前端的串行化指令(如 MOV CR、LGDT、IRET、INVLPG、CPUID 等) |
| `ucode_pc` | 下一个微码地址/入口(9 位,512 项) |
| `cond` | 微码条件选择(3 位):如 ZF、CF、计数为 0、特权/模式位、测试结果等,常量在 M2 定义 |

- **微码 ROM**:512 项 x 约 96 位,综合为同步 ROM(BRAM/ROM 原语推断),异步读在仿真可用但 FPGA 建议寄存输出;实际读取在微码发出级完成,允许一级流水延迟。每条复杂指令是一段微码序列,以 `last=1` 的提交 uop 收尾。`UOP_MICROCODE` 主要作译码到微码入口的标记,不在后端再次触发无限展开。
- **双轨约定**:简单指令 1 uop 直通;需要多步的指令由微码用临时寄存器 T0..T6 保存中间值,所有可能 fault 的取数/地址检查/写检查在前,架构寄存器/标志写入放在确认不再 fault 的尾部 uop,内存写放入 store buffer 并在最后提交时排空。微码作者(和后续生成工具)必须遵守"faultable 步骤不得提前改架构状态"。
- **定序与控制**:`seq/cond` 只由微码 ROM 字段驱动,不依赖可变长硬连线序列;条件码在 EX 由 ALU flags 或计数/模式产生并反馈到取微码地址的下一拍。循环(REP/移位迭代/乘除)可用 `seq=4` 的循环计数器(独立于 ECX 的内部计数器,或微码直接测试 ECX)实现,具体在 M2 选择一种并固定。

## 5. 寄存器堆、ALU、移位、乘除

### 5.1 寄存器堆

- `xilian32_regfile`:16x32,3 个组合读口(raddr_a/b/c -> rdata_a/b/c),1 个同步写口。三读口足以让 ALU 取两个源、store 取数据、或微码同时读三个临时值;写口在 WB 级占用。索引 15(NONE)约定读出 0、写入丢弃;复位清零 T 与 GPR(复位清零仅为仿真确定性,不属 IA-32 语义;可综合为寄存器复位)。
- 架构 EFLAGS 与临时标志:EFLAGS 寄存 CF/PF/AF/ZF/SF/OF/TF/IF/DF/IOPL/NT/RF/VM/AC/VIF/VIP/ID 的可读写子集(不实现的位按 IA-32 固定值:bit1=1,VM/VIF/VIP 可存但不产生功能);ALU 输出 flags 在 WB 按 `flags_w` 合并,INC/DEC 不写 CF,移位/乘除用 ALU 之外单元产生后同样按 mask 合并。

### 5.2 ALU 与桶形移位

- `xilian32_alu` 已有基本整数运算;位宽 8/16 时对低有效位运算,高位结果按 32 位零扩展输出,标志只取对应宽度。
- `xilian32_shifter`(M2 计划):32 位桶形移位器,支持 SHL/SHR/SAR/ROL/ROR/RCL/RCR/SHLD/SHRD 的 8/16/32 位变体。计数低 5 位有效(8 位操作按 IA-32 规则对 32 取模后对 8 位旋转取模);计数为 0 不改标志。移位器可组合实现(32 位桶形约 5 级 32:1 mux,对 50MHz 级 FPGA 不是瓶颈),RCL/RCR 和 SHLD/SHRD 由微码拆成两次通过 ALU/移位器传进位;双精度移位可组合实现或用微码多用一拍,优先简单正确。DF 位由 CLD/STD 与 POPF 维护,影响串操作地址递增/递减。

### 5.3 乘法与除法

- `xilian32_muldiv`(M2 计划):迭代式 radix-2(或 radix-4)移位加/减乘除,多周期启动/忙/完成,不使用 DSP 原语(DSP 可省略;若后续追求频率/吞吐再评估用 DSP 做更快乘法)。
  - MUL r/m8:AX = AL * src;MUL r/m16/32:DX:AX 或 EDX:EAX;IMUL 一/二/三操作数形式按 8/16/32 位符号扩到双倍宽;溢出设置 CF=OF=1(高位非符号扩展),其余标志未定义(保持或清零固定为一种)。
  - DIV/IDIV:被除数 16/32/64 位除以 8/16/32 位;商溢出或除数为 0 -> #DE,且不写 EAX/EDX。32 位除法最多约 32-33 个迭代周期,启动后微码等待 done;期间中断不采样(到指令边界)。
  - 面积换时间:单个迭代数据通路可由加减/移位器复用。若 M2 进度紧,先做正确但较慢的逐位实现。

## 6. AGU、加载/存储、分页与 TLB

### 6.1 地址生成与段检查

- 有效地址 `EA = base_reg + index_reg << scale + disp`(项目宽度 16 位时取低 16 位),32 位回绕。线性地址 `LA = seg.base + EA` 回绕 32 位。线性地址不产生进位异常。
- 16 位寻址模式下 ModRM/SIB 使用 BX/BP/SI/DI 组合,由译码器/微码处理;M2 支持常用形式。
- 段检查:根据段寄存器隐藏缓存的 base/limit/属性与访问类型(读/写/执行、是否栈)检查 limit 与权限,出错在 EX/AGU 阶段转为 #GP(0)/#SS(0)/#NP;I/O 访问另经 io 通道不经过分页。

### 6.2 TLB 与页表遍历

- 统一 TLB 32 项全相联,比较线性页号 `LA[31:12]`;命中项带物理页框、权限(R/W、U/S)、D 位等。命中且权限通过(或当前为 ring0 且 WP 允许的写)直接得到物理地址;权限不通过按"未命中"进入页表遍历重新判定并产生精确 #PF(不信任 TLB 中旧权限作为唯一依据;CR3/INVLPG 维护失效)。
- 页表遍历器(PTW)是独立小状态机:读 CR3 页目录项(`dmem.bypass=1`,4B)→ 检查 P/U/S/RW/PS → 读 PTE → 检查并得到物理页框 → 需要时置 A/D 位并回写 PTE/PDE(经 dmem bypass 写)→ 填 TLB → 重查。walker 与指令/数据访问共用 dmem 口,需仲裁且一次只允许一个 outstanding;TLB miss 时流水线停顿,操作数侧优先于取指侧(避免取指饿死数据),walker 有最高优先级之一;mem 口被 store buffer 排空占用时先排空再做 walker。回写 A/D 遇到 rsp.err -> #MC。
- 两个 TLB 查询端口(取指侧一个、数据侧一个)还是分时共享:建议单物理 TLB 阵列带 2 个组合读端口(或 1R1W 同步读寄存输出),M3 按时序与 BRAM 推断折中;逻辑上取指与数据可并行查。简单方案是 ITLB/DTLB 各 16 项分离,但 §4 规定统一 32 项;实现可用统一阵列两读。若面积紧张,可参数化 64 项两读,不改变语义。
- TLB 粒度 4KB(一页一项),不做大页;INVLPG 清匹配线性页项(其余保留),写 CR3 全清,写 CR0 改变 PG 全清,CR0.TS 不产生 #NM。TLB 内容不可被程序员直接读取(无 PGE/PGE TLB 转储)。

### 6.3 LSU、store buffer 与原子性

- dmem 只接受自然对齐 1/2/4B 单元。非对齐访问(加载或存储)由微码/硬件拆成按"不跨越 4B 对齐单元"的 1-3 个对齐访问再拼装(读)或分次写(写),例如 4B@0xFFE 拆成 0xFFE 的 2B + 0x1000 的 2B(跨页需要两次翻译,任何一页 fault 都按精确规则处理,已入 store buffer 的写未提交可丢弃)。每段地址单独做段/页检查。若实现为拆成逐字节访问最简单但周期多,建议 1+2+1 组合。
- **store buffer**:8 项小 FIFO,每项保存物理地址、写数据(右对齐)、字节使能/大小、以及是否所属 REP 迭代。所有 store uop 在 MEM 阶段完成翻译、权限与 limit 检查后只写入 buffer(不立刻发 dmem);同一宏指令最多 8 次存储(PUSHA/PUSHAD 8 个双字、far CALL 2 个、INT/异常帧最多 3 个但异常帧走专用路径,不超过 8)。任何同步 fault 发生时丢弃当前未提交指令的全部 buffer 项,因此 PUSHA/POPA/FAR CALL 等不会留下半写。
- **提交排空**:当宏指令最后提交点到达 WB、且没有未决 fault 时,store buffer 按程序顺序向 dmem 发写;写期间不采样中断(保持架构指令原子性);全部成功即完成该指令的架构提交与 trace(或先提交寄存器再排空,需保证异常时语义一致;推荐排空成功后统一宣布提交,若排空中 rsp.err 则按 #MC,已成功写保留)。排空期间取指前端可继续等待,不发起更年轻 store。排空命中 I-cache 行需失效并冲刷前端预取(§7)。
- 单条简单 store(MOV [mem],reg)也走 buffer 并在 WB 排空;为降低延迟可让 WB 排空与下一条指令前端预取重叠,但不允许下一条指令的 store 或 fault 可见副作用越过当前 store。无数据 cache,所以 load 直接读 dmem;若 load 地址与 buffer 中未排空写重叠,由"load 只在 buffer 空时发起或前递最新值"处理;v1 最简单规则:**load 发出前先等待 store buffer 排空**(只有同指令内先写后读才会遇到,例如 XADD 读发生在写前,不触发),保证读一致。
- **中断原子性**:REP 迭代边界、普通宏指令提交边界是仅有的中断采样点;用户态不可屏蔽的 LOCK 前缀用于 XADD/CMPXCHG/CMPXCHG8B 及显式 LOCK 的 RMW:实现为单宏指令内完成读-改-写(微码,期间不采样中断),因单核无 DMA 改写,足够提供对中断和进程切换的原子性;总线无需真正锁信号。XCHG 隐式带锁语义按同样边界处理。
- 串操作(MOVS/STOS/LODS/SCAS/CMPS 及 REP*):译码成微码循环;每次迭代完成 1/2/4B 访问与指针/计数/标志更新后发一次 trace 并允许中断。快速字符串优化(一次多字节)不属于 v1;性能不足时再在 M6 后优化。DF 决定 ESI/EDI/ECX 方向;段前缀对源/目的选择按 IA-32 规则。

## 7. 流水级、停顿与精确异常策略

### 7.1 流水级

| 级 | 工作 |
|---|---|
| IF | 取指队列头部长度解码所需的字节;请求行、查 I-cache、TLB(取指);管理预取缓冲与坏行标记 |
| ID | 完整长度解码/译码,产生 uop 或微码入口;源寄存器号由 RF 读出或随 uop 到 EX;检测冒险 |
| EX | RF 读(或上拍已读)、ALU/移位、分支条件与目标计算、AGU+段检查+数据 TLB 查询;乘除在此启动并等待;产生结果与 flags、fault 信息 |
| MEM | 发起 dmem load/store buffer 写入、等待 dmem 响应、walker 交互;store buffer 分配;load 数据返回 |
| WB | flags/寄存器写回、store buffer 排空(仅 last uop)、trace 提交事件、中断/异常判定;更新架构状态 |

- 流水线寄存器保存 uop、宏 EIP/len/instr 字节、last/serialize、异常标签。控制流指令在 EX 决定方向/目标;**v1 不预测分支**:译码到控制流 uop 后暂停后续取指/译码(允许该指令之前的旧 uop 继续走完),等它到 EX 解析完目标再重定向前端;taken 时冲刷已经预取但未提交的年轻字节。这保证不存在错误路径访存或故障。后续若要提速可加静态预测,不在 v1 范围。
- 由于最多一个宏指令的 uop 序列在飞(微码发出时前端停顿),后端在任一时刻只有一个宏指令的 uop 序列;简化了冒险:相邻微码 uop 之间的寄存器依赖由微码作者插入间隔或由 scoreboard 停顿。建议实现一个小 scoreboard 检测 EX/WB 写回与 ID 读源的 RAW,必要时停顿;WB->ID 前递或直接先写后读(regfile 同步写、组合读在同一拍可见性需明确约定,通常 WB 拍写、下一拍 ID 读,若相邻 uop 需前递则加 bypass)。
- 冒险与停顿源:RF RAW(1-2 拍)、imem 等待/I-cache 未命中(若干拍)、TLB miss/PTW(~4+ 拍加总线)、dmem 等待、store buffer 排空(每项≥1 拍,最多 8)、乘除(8/16/32 位分别约 8-33 拍)、移位/RCL/SHLD 多拍、串行化指令冲刷前端、分支重定向、HLT 等中断。精确周期数不作跨实现承诺,验证只看架构 trace 与握手协议。

### 7.2 精确异常与冲刷规则

- 所有可能产生同步 fault 的操作在 EX/MEM 完成检查;若产生 fault,把该 uop 标记为 faulting,冲刷它和所有更年轻的 uop(含未发完的微码、取指队列),撤销本宏指令的 store buffer 项(TLB A/D 位回写是允许的例外),清除本宏指令对架构 GPR/EFLAGS 的未提交写。由于架构写只发生在 last 提交 uop 且其前的 faultable 步骤不会触及架构可见状态,只需回滚临时寄存器(可直接丢弃/由下一次微码初始化)并排空错误路径。
- fault 的交付在流水线排空后由专门的异常入口微码/状态机完成:根据向量读 IDT 门、检查门类型/特权、计算新 CPL、按需切栈(读取 TSS 的 SS0:ESP0)、压 EFLAGS/CS/EIP/错误码、清 IF(中断门)、TF/NT/RF 等、装入 CS:EIP 与 SS:ESP 隐藏缓存、发出 `xilian32_exc_trace_t`,然后从 handler 取指。交付过程自身若再次 fault,按第 3.2 节转 #DF 或终止。异常入口不受 STI/MOV SS 阴影影响;压入 EFLAGS 时 IF 值应为清 IF 前的值(IA-32 语义),M4 时按参考模型逐位核对。
- 中断在接受点(一条宏指令提交完成且流水线中无更老未决指令)注入一个伪异常事件(向量来自外部),`saved_eip` 是下一条未执行指令的 EIP;中断在指令之间,不需要回滚已完成指令。若下一条指令尚未取指/译码,须先把 `saved_eip` 定为正确边界值(CS:EIP 更新到当前边界),不要用已预取的年轻 uop 的 EIP。
- 串行化指令(MOV CR/DR、LGDT/LIDT/LLDT/LTR/LMSW/SMSW、IRET、INVLPG、CPUID、RDTSC 按需、WBINVD 若实现、写 CR0 的 PE/PG/WP、MOV SS/POP SS 的部分效果)在提交后冲刷前端取指/译码管线并重新开始;MOV CR0 改 PG/CD 或 CR3 时同时清 TLB,改 CD/NW 清 I-cache。页表修改后依赖软件执行 INVLPG 或写 CR3,这是 x86 软件契约(Linux 遵守)。
- HLT 在 WB/提交点进入 halted:停取指,等可接受中断;被中断唤醒后从 HLT 的下一条开始;trace 在进入时发一次 eip=下一条。shutdown(#DF 交付失败或 #MC 交付失败)进入不可唤醒的 halted,仅复位退出,可输出 halted 状态供 SoC 点灯。

## 8. 外设控制器与 SoC 集成(部分实现:COM1 轮询 TX 与初始化 ROM 已接入 SoC 并可自检;PIC/PIT/中断、DMA/块设备与最终主存仍是计划)

- **中断控制器协议(计划,M4)**:`xilian32_pic8259` 对外是两片级联的 8259A 兼容寄存器组(主 0x20/0x21,从 0xA0/0xA1)。CPU 现有实际端口为 `irq_i`、`int_vec_valid_i`、`int_vec_i[7:0]`、`nmi_i`、`int_ack_o`;M1 未服务中断,最小 SoC 全绑为非活动。M4 将明确 `irq_i`(可服务请求)、`int_vec_i`(外部给出的向量)与 `int_ack_o`(接受中断应答)的协议以及 PIC 在应答拍更新 IRR/ISR、软件写 OCW2 EOI 清 ISR 的时序;若需 INTA 脉冲/读 ISR 的握手,在 M4 更新 `xilian32_pkg.sv` 与本文后双方同步。spurious IRQ7/15 按 8259A 方式处理,具体让 Linux 的 mask_and_ack_8259A 实测通过为准,测试包括 OCW3 读 IRR/ISR、特殊屏蔽/优先级轮转按需。边沿/电平触发在 M4 固定并通过 Linux 定时器中断验证。
- **8254 PIT**:三通道计数;通道 0 方式 2(速率发生器)或方式 3(方波)接 IRQ0;支持读写计数锁存/状态;输入时钟参数化(默认 1.193182MHz),仿真可缩放但不改变软件分频语义。Linux 用通道 0 校时/产生节拍;通道 2 可作蜂鸣器/门控不做要求。
- **16550A UART**:寄存器组按 16550 标准;16B 收发 FIFO;THRE 中断、接收数据中断;波特率分频 115200@基准时钟(参数化);环回模式用于自检。仿真后端把 TX 字节写到日志/控制台,可注入 RX;FPGA 后端接板载/外接 USB-TTL 或对应引脚,波特率固定。Linux 8250 驱动应识别为 16550A(读 IIR/FCR 能力位与 scratch 回读)。
- **SoC 地址译码与握手(现状说明)**:`xilian32_soc` 当前接真实核心、256KiB `xilian32_bringup_ram`(仅仿真,不是最终 Linux 主存)、COM1 `0x3F8-0x3FF` 的真实 `xilian32_uart16550`(8 位端口访问,单拍 io 应答,其余端口读 0)以及参数 `BOOT_ROM_ENABLE=1` 时映射到 `0xFFFF0000` 以上的 `xilian32_boot_rom`。RAM 写入与取指均可到 bring-up RAM;复位向量 `0xFFFFFFF0` 取指在未开 ROM 时由测试台预载并走既有取指路径。核心的 `irq_i/int_vec_valid_i/int_vec_i/nmi_i` 仍绑定 0,`int_ack_o` 未连接外设。最终主存采用现成内存条/带 DRAM 硬控方案,核外经可替换总线适配层接入,具体待选板后定;板级顶层只例化通用 RTL、现成硬控/厂商存储 IP 与时钟/PLL/引脚原语,核心 RTL 不含厂商 IP。下文 PIC/PIT/中断路由为计划。

## 9. 资源与频率粗估(未综合,仅工程量级)

| 块 | LUT4 当量(粗估) | FF | BRAM(36Kb 当量) | DSP |
|---|---|---|---|---|
| 前端(预取/译码/I-cache 4KB) | 3k-6k | 0.6k-1.2k | 3-6 | 0 |
| 微码 ROM (512x~96) | 0-0.5k(ROM 映射) | 少量 | 2 | 0 |
| 寄存器堆+ALU+移位+乘除 | 2k-4k | 0.8k-1.4k | 0 | 0 |
| AGU/LSU/store buffer/TLB+PTW | 3k-6k | 0.8k-1.5k | 1-2(若 TLB/cam 用 LUTRAM/FF) | 0 |
| 控制/提交/异常/中断/trace | 2k-4k | 0.5k-1k | 0 | 0 |
| **核心小计** | **约 10k-21k** | **约 2.7k-5k** | **约 6-10** | **0** |
| 基础 SoC(ROM/RAM 接口、PIC、PIT、UART、胶合) | 2k-5k | 0.5k-1k | 1-3(小 FIFO/ROM 桩) | 0 |
| **合计(核心 + 基础 SoC,不含主存硬控)** | **约 12k-26k** | **约 3.2k-6k** | **约 7-13** | **0** |
| 主存硬控/PHY(板级集成,不是自研 RTL) | 按器件与 IP 另计 | 按器件与 IP 另计 | 按器件或硬块另计 | 0(可能占用片上硬控或逻辑资源) |

- 结论口径:核心+基础外设落在 **约 20k-30k LUT4 当量、4k-6k FF、8-12 个 36Kb BRAM** 的量级仍是带余量的工程目标;50k LE 级器件(DE10-Lite 10M50)偏紧,建议至少 60k-80k LUT4 余量的 FPGA 以容纳逻辑、调试和后续外设,但选板还需同时满足"现成内存条/DRAM 硬控"要求(见 `docs/fpga_board_requirements.md`)。集成硬控 IP 的 LUT/FF/BRAM 开销必须另按实际方案综合计入。以上**不是综合结果**,当前也未选定板卡;M2/M5 或选板后出综合报告再更新。
- 频率目标:通用 FPGA 上先求 25-50MHz 稳定点亮串口与定时器;优化后希望 50-80MHz(Artix-7/ECP5 较高速等级),不作为 v1 验收门槛。仿真性能:Verilator 上纯 RTL 预期可达 MHz 级等效指令吞吐(未实测,取决于微码周期数);真实内核启动时间按 M5/M6 实测,不预先承诺秒数。关键路径预计在 EX 的 RF->ALU/AGU->TLB 比较与 flags 反馈、以及 store buffer/TLB 的大型多路选择;如时序紧可把 TLB 查询/页表检查拆成两拍、把 I-cache 读寄存一拍,均不改变架构语义。
- 面积控制旋钮:`ICACHE_ENABLE` 关闭(纯预取缓冲)、TLB 项数、store buffer 深度(8 不可少)、trace 宽快照仅在仿真生成(综合可 tie-off 或 compact);FPGA 上 trace 不实现 256 位 GPR 快照每拍导出。

## 10. 首批文件与后续模块清单

已落盘(2026-12-18 M0/M1 基线):
- 文档:`docs/architecture.md`, `docs/microarchitecture.md`, `docs/milestones.md`, `docs/fpga_board_requirements.md`, `README.md`。
- RTL:`rtl/xilian32_pkg.sv`, `xilian32_dec_pkg.sv`, `xilian32_alu.sv`, `xilian32_regfile.sv`, `xilian32_decoder.sv`, `xilian32_mem.sv`, `xilian32_muldiv.sv`(迭代式乘除,已接入核心), `xilian32_uart16550.sv`(16550,已接 SoC COM1 做轮询 TX,中断未接核心), `xilian32_boot_rom.sv`(可综合初始化引导 ROM,含复位桩,已由 SoC 例化), `xilian32_core.sv`(串行多周期 FSM,含 M1、M2 整数/位/乘除/字符串/IN/OUT 与保护模式首版), `xilian32_bringup_ram.sv`(256KiB 仿真 RAM), `xilian32_soc.sv`(core + bring-up RAM + COM1 UART + 可选初始化 ROM)。全部通过 Verilator lint(9 个 lint 顶层)。
- 仿真与脚本:`sim/tb_xilian32_smoke.sv`, `sim/tb_xilian32_core.sv`, `sim/tb_xilian32_soc_smoke.sv`;`scripts/lint.ps1`, `scripts/run_smoke.ps1`, `scripts/run_core_smoke.ps1`, `scripts/run_soc_smoke.ps1`。核内 smoke 169 条提交通过,SoC smoke 20 条提交通过;独立 golden(T2 验证侧维护,12/12)与 M1 RTL 对齐。详见 README 实跑证据。

后续(按里程碑逐步添加,当前均未实现,不是已有交付):保护模式/分段检查与 GDT/IDT/异常入口、ring3/系统调用、`xilian32_tlb.sv`, `xilian32_ptw.sv`、`xilian32_pic8259.sv`, `xilian32_pit8254.sv`、核心/SoC 中 UART 的端口 I/O 与串口输出接入、ROM 引导桩、主存硬控适配层,以及 C/RTOS/Linux 所需指令。预取队列、`xilian32_icache.sv`、微码 ROM/微序列器、流水寄存器、store buffer 等属于功能基线跑通后的优化选项,是否引入按实测决定。命名维持 `xilian32_` 前缀;最终模块拆分以演进时评审为准。
