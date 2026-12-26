**[English](#xianli-32-instruction-pipeline-and-parallel-regression-english) | [中文](#星璃核指令流水线与并行回归-中文)**

**[English](pipeline.en.md) | [中文](pipeline.zh.md)**

---

## Xianli-32 Instruction Pipeline and Parallel Regression (English)

## Execution Order

`xilian32_core` and `xilian32_soc` `PIPELINE` parameter defaults to on. Setting to `1'b0` allows comparison with per-instruction fetch timing. The single-issue backend retains the multi-cycle state machine, reading operands, executing and committing in program order, with at most one instruction executing at any time, one instruction decoded ahead. Registers, flags, memory access, port operations and exception delivery are still controlled by the backend.

When decode completes, the backend latches control information. For instructions allowed to overlap, the frontend simultaneously starts decoding the next instruction from the existing 16-byte instruction line, independently saving start EIP, byte fetch position, length, original bytes and completion flag. The frontend does not write architectural state, does not change the commit trajectory of the executing instruction, and does not issue bus requests in the background. On long waits, the completion flag is held until the instruction boundary.

- When there are still bytes in the same line, decode can overlap with the previous instruction's execution, memory read and commit. When crossing lines, the frontend pauses, waiting until the instruction boundary then fetching the next line as needed.
- When sequential address matches and no external interrupt is accepted, the backend receives the next instruction. If only partially decoded, normal fetch logic continues that instruction. On jump, exception or interrupt, discard the invalid early decode.
- Instructions like memory write, implicit push, control register and segment state update, string, I/O etc. retain sequential processing. When paging is enabled, each instruction goes through MMU for fetch and permission check as usual, avoiding premature change to translation candidate, page fault order or self-modifying code visibility.
- Acceleration changes the timing of timer, RDTSC and peripherals relative to instruction boundaries. Tests relying on fixed-cycle injection need to check actual hit position. Simulation cycle count does not represent FPGA frequency.

## How to Rerun

Run from project root with PowerShell 7. Simulation uses this project's Verilator and NASM toolchain.

```powershell
pwsh -NoProfile -File scripts/run_pipeline_test.ps1
pwsh -NoProfile -File scripts/test_regression.ps1
pwsh -NoProfile -File scripts/run_regression.ps1 -Jobs 4
pwsh -NoProfile -File scripts/run_regression.ps1 -Jobs 1 -NamePattern 'run_*smoke.ps1'
```

Pipeline test runs two configurations with the same instruction stream, compares complete commit trajectory instruction by instruction, and independently checks registers, write counts and exception return position. In count output, the first number is serial mode, the second is pipeline mode. Scheduling test uses two processes that need to mutually confirm to check concurrency, then checks non-zero exit, no pass flag, empty output, filtering and sorting.

Regression entry retains lint, filters tests by filename. Default concurrency is half the logical processor count, minimum 1, maximum 4. Can use `-Jobs 1` for sequential execution. Each script separately starts pwsh, logs written to `build/regress_<script_name>.log`, summary output in discovery order. Script exit code zero and log containing original pass flag counts as pass. Nested Batch 1 suite only occupies one outer slot, can also pass `-Jobs` when called independently. Concurrency controls number of simultaneously running scripts, each compiler can still start its own compile process. Please use different working copies for simultaneously started different rounds, to avoid original build directories overwriting each other.

Batch 4A positive and negative self-test can run in parallel in the same working copy: negative self-test assembly products use `batch4a_neg_` prefix, separate from positive self-test's `ring3`, `tss` products, avoiding simultaneously writing same-named files. Recorded old architecture regression items still reported per original test results, not deleted or modified in parallel adaptation.

---
