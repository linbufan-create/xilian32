**[English](#xianli-32-instruction-pipeline-and-parallel-regression-english) | [中文](#星璃核指令流水线与并行回归-中文)**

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

## 星璃核指令流水线与并行回归 (中文)

## 执行顺序

`xilian32_core` 与 `xilian32_soc` 的 `PIPELINE` 参数默认开启。设置为 `1'b0` 可以对照逐条取指的时序。单发射后端保留多周期状态机，按程序顺序读取操作数、执行和提交，任一时刻最多有一条指令执行，一条指令提前译码。寄存器、标志、访存、端口操作和异常交付仍由后端控制。

译码完成时，后端锁存控制信息。对允许重叠的指令，前端同时从现有的 16 字节指令行启动下一条译码，独立保存起始 EIP、取字节位置、长度、原始字节和完成标志。前端不写架构状态，不改变在执行指令的提交轨迹，也不在后台发出总线请求。长等待时，完成标志会保持到指令边界。

- 同一行还有字节时，译码可与上一条的执行、读内存和提交重叠。跨行时前端暂停，等到指令边界后再按需取下一行。
- 顺序地址匹配且没有接受外部中断时，后端接收下一条指令。若只译了一部分，正常取指逻辑接续该指令。发生跳转、异常或中断时丢弃无效的提前译码。
- 写内存、隐式压栈、控制寄存器和段状态更新、字符串、I/O 等指令保留顺序处理。启用分页时每条指令照常经 MMU 做取指和权限检查，避免提前改变翻译候选、缺页顺序或自修改代码可见性。
- 加速会改变计时器、RDTSC 和外设相对指令边界的时刻。依赖固定周期注入的测试需要检查实际命中位置。仿真周期数不代表 FPGA 频率。

## 如何复测

从项目根目录用 PowerShell 7 运行。仿真沿用本项目的 Verilator 和 NASM 工具链。

```powershell
pwsh -NoProfile -File scripts/run_pipeline_test.ps1
pwsh -NoProfile -File scripts/test_regression.ps1
pwsh -NoProfile -File scripts/run_regression.ps1 -Jobs 4
pwsh -NoProfile -File scripts/run_regression.ps1 -Jobs 1 -NamePattern 'run_*smoke.ps1'
```

流水线测试使用相同指令流分别运行两种配置，逐条比较完整提交轨迹，并独立检查寄存器、写次数和异常返回位置。计数输出中，前一个数为串行模式，后一个为流水线模式。调度测试用两个需要相互确认的进程检查并发，再检查非零退出、无通过标志、空输出、过滤和排序。

回归入口保留 lint，按文件名筛选测试。默认并发数取逻辑处理器数的一半，最少 1，最多 4。可用 `-Jobs 1` 顺序执行。每个脚本单独启动 pwsh，日志写到 `build/regress_<脚本名>.log`，汇总按发现顺序输出。脚本退出码为零且日志带有原有通过标志才计为通过。嵌套的 Batch 1 套件只占用一个外层名额，独立调用时也可传入 `-Jobs`。并发数控制同时运行的脚本数，各编译器仍可启动自己的编译进程。请为同时启动的不同轮次使用不同工作副本，以免原有构建目录相互覆盖。

Batch 4A 正向与负向自测可在同一工作副本并行运行：负向自测的汇编产物使用 `batch4a_neg_` 前缀，与正向自测的 `ring3`、`tss` 产物分开，避免同时写同名文件。已记录的旧架构回归项仍按原测试结果报告，不在并行适配中删改断言。
