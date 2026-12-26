# 星璃32 S4a 核心可唤醒 HLT 切片自测报告

状态: 2026-12-19 设计侧自测通过, 待独立验证。只是 S4a 的第一小片"核心可唤醒 HLT", 不等于完整 S4a 契约, 更不等于完整 x86 或 Linux 可启动。独立验证前不对外称 S4a 通过。

## 1. 基线与改动范围

- 只读基线: `snapshots/xianli32_s3a1_draft_dc5aeadb` (RTL 16 个文件, 未改动)。
- 隔离实验目录: `build/c190_s4a/proj`。未修改 `snapshots/` 下任何已有快照, 未修改 `verification/`, 未触碰 `C:\Tools\z86_pc_minimal`。
- 相对基线仅两个 RTL 文件变化: `rtl/xianli32_core.sv`, `rtl/xianli32_soc.sv`。其余 14 个 RTL 文件字节一致(清单哈希见快照)。
- 新增测试: `sim/tests/s4a_smoke.asm`, `sim/tb_xianli32_s4a.sv`, `scripts/run_s4a_selftest.ps1`。
- 从冻结基线补回测试夹具 `hotfix1_snapshot/` 到实验目录, 仅用于运行既有 hotfix1 定向, 不计入 RTL 改动。

## 2. RTL 改动摘要

### 2.1 核心

- 新增参数 `WAKEABLE_HLT` (bit, 默认 0)。默认 0 完全保留旧终结 HLT 路径, 避免旧测试和行为在未适配时改变。
- 新增只读输出 `wakeable_hlt_o` (等于参数) 和 `sleeping_o` (仅 `S_SLEEP` 状态为 1)。
- 新增状态 `S_SLEEP` (4'd15)。`WAKEABLE_HLT=1` 且保护模式 CPL0、HLT 提交时 IF=1, 则产生一条普通提交 trace (`trace.halt=0`), 进入 `S_SLEEP`。IF=0 仍进入 `S_HALT` parked (`halted_o=1`, `sleeping_o=0`), 不被可屏蔽中断唤醒。
- 非法 HLT 判定仍沿用既有路径: 保护模式 CPL!=0 在开始即精确 #GP(0), 不提交, 不置睡眠/停机。本次没有新写 ring3 HLT 定向台, 该性质只由现有异常逻辑与回归间接覆盖。
- `S_SLEEP` 接受条件: `cr0_q[0] && IF && !shadow && irq_i && int_vec_valid_i`。接受当拍锁存向量, `int_ack_o` 脉冲、`saved_eip/intr_ret` 取 `pc_q` (HLT 之后下一条线性地址), 转入既有 `S_INTR` 门权限/TSS/压栈路径; 不重复执行 HLT。
- 睡眠时无取指、无数据写、无 trace。保护模式 CPL0 判定沿用门交付路径。
- 新增 `trace_sleep_q` 仅在 S_TRACE/S_COMMIT 消费, 其他完成路径清零, 防止泄漏到后续指令。
- 未改中断门规则, 未改 ALU/译码/乘除/MMU/TLB/外设, 未加流水线或多指令重叠。

### 2.2 SoC

- `xianli32_soc` 增加同名参数 `WAKEABLE_HLT` 默认 0, 透传给核心。
- 新增输出 `sleeping_o`, `wakeable_hlt_o` 从核心引出。未改 PIT/PIC/UART 地址、参数和连线逻辑。
- 注意: 本切片没有新增使用真实 PIT0/PIC IRQ0 驱动可唤醒 HLT 的 SoC 定向程序; 既有 SoC 回归全是默认 legacy 配置。真实 SoC 时钟唤醒仍待下一小步验证。

## 3. 新增核心直连定向自测 (s4a_selftest)

配置: `tb_xianli32_s4a` 直接实例化核心, `WAKEABLE_HLT=1`, 自带 1MiB RAM 与 F0000 地址的测试台 doorbell。TB 监视 `wakeable_hlt_o`, `sleeping_o`, `halted_o`, `int_ack_o`, 记录每次 ack 的 saved EIP/向量, 检测 ack 多拍/睡眠与终结重叠, 并对 IRQ 延迟自动拉起(仅当检测到 sleeping 且无 IRQ 时等 8 拍再拉 irq, 用于无外部 PIT 的核心唤醒)。

实跑命令: `build/c190_s4a/proj/scripts/run_s4a_selftest.ps1`。原始日志: `proj/build/s4a_selftest.log`。

| 场景 | 汇编行为 | 实测关键点 |
|---|---|---|
| S1 基本睡眠唤醒 | IF=1, 无 pending, `hlt`; TB 检测睡眠后自动拉 IRQ | 进入睡眠后由 IRQ 唤醒; 第一次且唯一 ack saved EIP=0x106b (`s1_next`), 返回后 marker 置位, handler 保存 CS=0x8, EFLAGS.IF=1 |
| S2 STI 阴影后 HLT | pending 已在 STI 前挂起, `sti; hlt` | HLT 先执行, ack saved EIP=0x10ff (`s2_next`), handler 返回 `s2_next`, h_count=1, marker=1 |
| S3 MOV SS 阴影后 HLT | pending 在 MOV SS 的 S_DESC 期间由 TB 拉起, `mov ss,ax; hlt` | HLT 先执行, ack saved EIP=0x117d (`s3_next`), 返回后 marker=1, h_count=1 |
| S4 POP SS 阴影后 HLT | pending 在 POP SS 的 S_DESC 期间由 TB 拉起, `pop ss; hlt` | HLT 先执行, ack saved EIP=0x11f8 (`s4_next`), 返回后 marker=1, h_count=1 |
| S5 普通边界先交付, 后真睡眠再二次唤醒 | IF=1, 无阴影, pending 已置, `hlt`; 第一次 handler 返回后自动拉第二次 IRQ | 两次 ack: 第一次 saved EIP=0x1279 (`s5_hlt` 起点, HLT 未执行); handler 返回后从头执行 HLT 才睡眠; 第二次 saved EIP=0x127a (`s5_next`), 返回后 h_count=2, marker=1 |
| S6 IF=0 负控 | `cli`, 置 pending, `nop; nop; hlt` | 不停留于睡眠, 不 ack, 不返回; 最终 `halted_o=1`, `sleeping_o=0`, s6_marker 未写成 0xBAD |

最终汇总 (原始日志):

```
RESULT SUMMARY: cycles=5367 acks=6 auto_raises=2 sleep_seen=19 parked=32 ack_bad=0 sleep_halt_overlap=0 irq=1 vec_valid=1 halted=1 sleeping=0 traces=212
RESULT PASS: S4a wakeable HLT shadow/sleep/wake/park directed test
S4A SELFTEST PASS
```

其中 acks=6 的分配是 S1..S4 各 1 次加 S5 2 次; `sleep_seen=19` 为周期计数(两次自动唤醒前各约 8 拍睡眠), 不是额外 ack。S6 在 parked 32 拍后由 TB 判完成, 没有任何标签被误触发。

## 4. 回归结果 (隔离副本)

全量脚本: `proj/scripts/run_regression.ps1` (依次运行 lint 与全部 run_*.ps1)。它不具备跳过旧原始测试的过滤, 故第一次运行出现 3 个非本切片引起的问题:

1. `run_hotfix1_test.ps1`: 实验副本准备脚本只复制了 rtl/sim/scripts/tools, 未复制 hotfix1 夹具。补回复制只读基线夹具 `hotfix1_snapshot/` 后单独重跑: `RESULT PASS: EAX=5a5a1234 traces=394 exceptions=6 last_eip=00001575`, `HOTFIX1 DIRECTED PASS`。这不是 RTL 改动, 但报告保留首次失败事实。
2. `run_s2v2_cpu_directed.ps1`: 51/52, 失败项 `PT0[0x80] read count >= 3`。同一失败也出现在基线副本的既有全量日志 `build/c190_s3a1_lead_check2/logs_s3a1/regression_full_final.log` 第 185-192 行; 已由 s2v2 验收的兼容版本 `run_s3a1_s2v2_cpu_compat.ps1`(本快照 PASS)和 `run_s3a1_s2_tlb_adapt.ps1`(本快照 PASS)替代。
3. `run_batch4b_s2_selftest.ps1`: `OBS_SIG success expected=5a5a1234 actual=bad0f00d`。同一失败也在上述基线全量日志第 81-88 行; 其正式适配版 `run_s3a1_s2_tlb_adapt.ps1` PASS。

除上述两项已被基线确认的过期原始台与一次夹具缺失外, 其余 35 个脚本全部 PASS, 含:

- `lint.ps1`: `LINT PASS` (核心与 SoC 零错误)。
- `run_core_smoke.ps1`: 169 条提交, EAX=600d600d。
- `run_batch1_selftest.ps1`: 708 条提交, EAX=600d0001; `run_batch1_regression.ps1`: 11 项全过。
- `run_batch2_selftest/neg`, `run_batch3_selftest`: 全过。
- `run_batch4a_selftest/neg`, `run_batch4b_s1_selftest`: 特权/TSS/ENTER 等旧功能全过。
- `run_s2v2_mmu_directed`, `run_s3a1_cpu_directed`, `run_s3a1_mmu_directed`, `run_s3a1_s2v2_cpu_compat`, `run_s3a1_s2_tlb_adapt`, `run_s3a1_tlb_unit`: 全过。
- `run_ext_irq_test.ps1`, `run_far_flags_test.ps1`: 旧中断/DF/远标志行为全过 (这些台默认 WAKEABLE_HLT=0)。
- `run_soc_irq_test.ps1`: PASS, timer_irqs=39, uart_irqs=10, PASS_COUNT=31 (旧模式); `run_soc_smoke`, `run_soc_uart_test`, `run_soc_uart_bootrom_test`, `run_uart_test`, `run_pic8259_test`, `run_pit8254_test`: 全过。
- `run_s4a_selftest.ps1`: PASS。

结论: 在默认 legacy 模式下未观察到旧功能回归; 新 S4a 模式仅核心直连台自测通过。

## 5. 对照 docs/s4a_hlt_plan.md 的已覆盖与未覆盖

已覆盖或部分覆盖:
- 参数开关默认兼容、wakeable/sleeping 观察口定义与接线 (核心台实际观测到参数为 1 时功能生效); 未专门断言 legacy 台的 wakeable_hlt_o==0。
- 核心保护模式 CPL0 IF=1 的睡眠、IRQ 唤醒、向量/ack 单拍、saved EIP=HLT 之后、IRETD 返回继续、EOI 无关(核心台 handler 不操作 PIC)。
- IF=0 HLT parked 负控 (核心级)。
- 普通边界 pending 先交付且不执行 HLT; STI 0->1 / MOV SS / POP SS 阴影后 HLT 先退休再被唤醒 (核心级, 使用 TB doorbell 而非真实 8259 IRQ0)。
- 既有默认模式回归维持。

明确未覆盖, 不得写成已通过:
- 真实 `xianli32_soc` 下 `WAKEABLE_HLT=1` 的 PIT0->8259 IRQ0->核心唤醒->EOI->第二次 tick 完整硬件路径 (A2 的 SoC 版本)。
- 非 HLT 路径上 IF=0 期间挂起 IRQ, 之后 STI/POPF/IRET 开中断才交付一次 (A4 后半)。
- 用户态 CPL3 执行 HLT 的精确 #GP(0)、TSS 异常栈帧与重定向负控 (A5/A5b)。
- 用户态多 tick 时钟抢占与现场保存 (A6)。
- CALL/push/REP/页故障附近 tick 的边界保持 (A7)。
- 真机/FPGA 综合实现与上板; 仍未选板。
- real-mode `WAKEABLE_HLT=1` 当前实现为 parked 而非可唤醒睡眠; 与计划第 3 条开头"实模式或保护模式 CPL0"的表述存在口径差, 请验证按实际实现边界记录或由用户裁定是否要求实模式睡眠。
- 内核态的 per-instruction shadow 保留策略未改: 任意已提交 STI (含 IF 已为1) 以及令 IF 0->1 的 POPF/IRET 也置 shadow, 属于计划已注明的近似, 不是本次新增标准保证。

## 6. 复现入口

- 新定向: `powershell -NoProfile -File build/c190_s4a/proj/scripts/run_s4a_selftest.ps1`
- 单个旧回归: 在各脚本前用 `pwsh -NoProfile -File ...`。
- 独立验证请以冻结的只读候选快照为准, 不要以本可写实验目录作最终对象。
