## Xilian-32 Microarchitecture Proposal (English)

**[English](microarchitecture.en.md) | [中文](microarchitecture.zh.md)**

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
