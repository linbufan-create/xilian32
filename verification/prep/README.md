# 后续批次独立预研资产与模型自测入口

状态：2026-12-19 02:06（本地 UTC+8）。负责人：cpu-verify-planner。下方纯 Python 自测汇总仍是 01:01 的实跑记录；之后新增的 CMPXCHG8B 定向硬件探针见本文件末尾，不属于那六个纯模型套件。

**证据级别声明。** 本目录是批次2/批次3的独立参考模型、手算向量与探针草案。下面的自测全部是纯 Python 模型自身的一致性/判别能力检查，**不是 RTL 实跑，不是被测 CPU 通过，不是支持声明，也不是整项 M2 或 Linux 完成**。当前冻结硬件的验收到 v2.3 为止仅限 `verification/results/hotfix1_*` 与 `soc_b_hotfix1_*` 所列定向范围；CPUID 自测使用虚构夹具，批次3系统策略默认全部未冻结。

## 一键运行

在仓库根目录 `C:\Tools\x86_cpu_from_scratch` 执行：

```powershell
python -B -X utf8 verification\prep\run_model_selftests.py
```

脚本用当前 Python 解释器（本次 `Python 3.15.2`，`C:\Python315\python.exe`）在各自子目录运行每个自测；`-B` 阻止写入 `.pyc`，每个套件超时上限 120 秒。本次全部完成不足 1 秒，不调用 Verilator、NASM、仿真器、网络或 RTL 源码。完整标准输出/错误合并写入 `_selftest_logs/<套件>.log`，机器可读汇总为 `_selftest_logs/latest.json`（时间、解释器、返回码、耗时、日志路径）。每项原始证据在本目录的 `README.md`、手算向量、蓝图或草稿中；脚本只在当前目录保存自测输出，不改模型、期望或冻结快照。

## 本次实跑结果

运行时刻：`2026-12-18T17:01:26Z`（本地 2026-12-19 01:01:26）。六个独立套件全部返回码 0：**6/6 PASS**。

| 套件 | 独立模型与自测文件（相对本目录） | 本次结果 | 能说明什么 | 不能说明什么 |
|---|---|---|---|---|
| 原子指令 | `batch2/atomic/atomic_ref.py`；`test_atomic_ref.py`；另含 `hand_vectors.json`、`asm_probes_draft.json` | `RESULT: 5/5 test groups passed, 2055 individual checks, failures=0`；分类 120 条中 65 LEGAL、55 UD | XADD/CMPXCHG/CMPXCHG8B/LOCK 的手算向量、编码分类、可配置语义和失败不写回边界 | 120 条机器码草案未逐条经外部汇编器复核；LOCK/标志/写回策略是候选契约，批次2是否实现、如何总线动作未验证 |
| CPUID | `batch2/cpuid/cpuid_contract_ref.py`；`test_cpuid_ref.py`；`golden_test_blueprint.md` | `Ran 56 tests` / `OK` | 自测检查器能拒绝错误厂商字节序、保留位脏、禁止特性位、寄存器/标志被改、单比特变异等 | 夹具厂商串、叶号、功能位是合成 fixture；真实核的 CPUID 应答/未知叶/扩展叶/线程拓扑契约未冻结，不能直接当 golden |
| 端口 I/O | `batch2/io/io_ref.py`；`test_io_ref.py` | `test_io_ref: 29/29 tests passed, 657 checks, 0 failed` | IN/INS/OUT/OUTS 的端口/寄存器形态、逐次迭代、故障精确性、地址16回绕/跨界与可选权限策略 | 端口权限/IOPL、访存失败优先级等选项是草案；没有对实际 UART/PIC 或 RTL 端口时序做此自测 |
| XLAT | `batch2/io/xlat_ref.py`；`test_xlat_ref.py`（复用 io_ref 状态容器） | `test_xlat_ref: 18/18 tests passed, 300 checks, 0 failed` | XLAT/XLATB 旧 AL 索引、地址宽/段覆盖、单次读、读故障不写回与 32 位回绕 | 仅模型，不代表核已支持 XLAT |
| 段指令预研 | `batch2/segments/segments_ref.py`；`test_segments_ref.py`；`goldens_blueprint.md` | `Ran 35 tests` / `OK` | LLDT/LTR/VERR/VERW/LAR/LSL、LFS/LGS/LSS、POP FS/GS/SS 阴影等手算向量、失败不半写回与模型策略 | 很多点是模型选择而非已冻结设计语义（如空选择子清零、LSS 原子提交）；不得直接实例化为真实期望 |
| 批次3系统策略 | `batch3/system/system_policy_ref.py`；`test_system_policy_ref.py`；`SELF_TEST_REPORT.md` | `Ran 47 tests` / `OK` | 策略未冻结阻断、未知 MSR、TSC 原子 EDX:EAX/回绕、CR/DR/描述符手算与 TLB 合成反例 | 默认 `coverage` 全部 unresolved，`SyntheticPageTables` 不是 32 位分页或真实 TLB；没有 RDTSC/CPUID/PIT 同步或内核支持结论 |

`atomic/io/xlat` 为自带计数输出的自测脚本，没有 unittest 的 `Ran N tests` 行；以返回码 0 和日志末尾计数为准。`cpuid/segments/system` 三种共 **56+35+47=138 个 unittest 方法**通过。统计只表示测试方法/断言数，不是硬件覆盖率。各子目录 `README.md` 记录 API、手算依据、未决契约问题和禁止外推，与本次结果一致。`batch2/width_rt`、`batch2/d3_probe`、`batch2/o1o2_rt`、`batch2/hotfix1_rerun` 是已执行的 Verilator 黑盒探针及原始日志，属于历史/定向硬件证据，不由此纯 Python 自测入口重跑。

## 目录与何时能变成硬件测试

- `batch2/cmp8_rt/`（2026-12-19 02:06 首轮，历史结论）：只读快照 `snapshots/xianli32_cmp8_e9f38ba5` 的 CMPXCHG8B 定向复核。独立手写六探针经修正后的验证探针台实跑 **6/6 PASS**，自动断言日志 `verification/results/cmp8_e9f38ba5_independent.log`、原始 stdout `verification/results/cmp8_e9f38ba5_raw/`、快照核对 `cmp8_e9f38ba5_snapshot_check.log`。覆盖对齐相等单笔 `size=3` 8字节写与回读、高字响应 `err` 单次尝试/#MC零架构提交/两旧双字保持、未对齐相等/不等、4GiB 规格回绕 `#GP` 且零总线、对齐不等零写清 ZF 并 EDX:EAX 装旧内存。当时仅算六条定向，**后续已由下条在该候选独立重跑旧核心/SoC/定向54/旧探针26；仍不表示 4A 合入、设计侧自测或上板/Linux 通过**。初始台未识别 `size=3`、错误注入误中 setup、探针 hex 格式与检查器手算错误均留过程说明在子目录 README，最终红均属验证侧并已纠正。
- `batch2/cmp8_rerun/` 与 `batch2/cmp8_new/`（新增，2026-12-19 02:08）：分别复制旧 hotfix 定向台（width/O1O2/D3）与 final_new 台，只改副本绑定到只读 cmp8 快照并重跑。原始元数据与结果在各副本 `raw/run_meta.txt`、`results/`；证据摘要与全部文件 hash 在 `verification/results/cmp8_e9f38ba5_*_rerun.log` 和 `cmp8_e9f38ba5_independent_manifest.txt`，生成器 `batch2/make_cmp8_manifest.py`。旧台兼容性：`cmp8_new/tb_width_rt.sv` 的旧观察逻辑漏写 `size=3` 的高双字 `wdata_hi`，导致首轮 `new_08` 25/26 假红；按新契约在同一沿写高低双字后26/26，RTL未改；其余54项未触发成功 `size=3` 数据写，原观察台即可通过。该目录仅支撑候选独立验收，4A合入及最终冻结状态另行确认。

- `batch4a/rt/`（2026-12-19 02:26–02:33 新增实跑）：纯4A只读中间候选 `snapshots/xianli32_batch4a_62d83e2f` 的独立观察台与定向。**真实缺陷红项**：外层 IRETD 目标 CS=0x33 指仅执行不可读代码段仍被提交并执行，obs_sig=0xBAD4A001、exc_trace=0；控制实验只改可读位后成功，静态定位 `S_IRET` 外层与 `S_INTR` 目标校验漏 `acc[1]`，设计已确认真实并标为不作最终合并的中间候选。**坏TSS栈7/7 PASS**：正向有效TSS切栈/IRETD回ring3/新栈帧正确；六个坏SS0或ESP0都 #TS→#DF 精确无半写。详见 `batch4a/rt/README.md` 与 `verification/results/batch4a_62d83e2f_independent_manifest.txt`；不称4A通过。`ref4a.py` 独立决策核自测14项仍是模型，不等于RTL实跑。
- `batch2/atomic/`、`cpuid/`、`io/`、`segments/`：批次2预研。先向设计确认公开契约（原子性/写回/LOCK/标志、CPUID 真实厂商和叶、端口权限与串元素故障语义、段检查/LSS 等），再由独立模型生成/手算 golden、汇编探针和 runner；当前没有把候选默认值冒充已冻结期望。`batch2/width_rt/` 等已有探针的 README 保留当时红证据与修复复验副本说明。
- `batch3/system/`：批次3系统预研。设计明确覆盖项/未实现项/特权与复位姿态后，新建显式策略实例；默认 unresolved 不得改默认值来冒充确认。
- `batch4b/s1/`（2026-12-19 03:20 新增，随后对齐设计修订 v2，仅模型自测）：批次4B v2 合同的独立 S1 walker-only 分页预言机 `paging_s1_ref.py` 与手算自测 `test_paging_s1_ref.py`。`python -B verification\prep\batch4b\s1\test_paging_s1_ref.py` 实跑 **44 tests OK**，日志 `batch4b/s1/selftest.log`。覆盖非 PAE 两级页表重映射、PDE/PTE not-present 与权限/RSVD 优先级、读写取指与 CPL0/3 的 #PF 错误码、WP、CR0 精确位图/CR3 约束、CR2 更新边界、页表总线错 #MC 等；不实现 TLB/A-D/回滚/交付层。模型已对齐 v2 的 `MASK=0xE001003F` 与 PG/PE 判定式，仍是 **纯模型自测，不代表4B RTL已存在或通过**。详见该目录 `README.md`。
- `PLAN.md`、`batch2/width_audit.md`、`batch2/io/blueprints.md` 等为问题清单与待确认项；`d3_probe/` 为已经跑过的 RPL/LDT/null 选择子定向。
- 任何新设计哈希/冻结归档到位后，验证侧仍先核快照 SHA-256，再对原 M1/M2/PM/IRQ/批次1定向/SoC 与新增批次2向量独立实跑并单独归档。未实跑内容只称“模型自测通过/待契约/待实跑”，不写进硬件通过清单。
