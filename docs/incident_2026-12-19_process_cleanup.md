# Incident Record: 2026-12-19 S3a Isolated Draft Developer Cross-Boundary Killed Official Probe Process (English)

**[English](incident_2026-12-19_process_cleanup.en.md) | [中文](incident_2026-12-19_process_cleanup.zh.md)**

---

# Incident Record: 2026-12-19 S3a Isolated Draft Developer Cross-Boundary Killed Official Probe Process (English)

Status: Isolated, official evidence integrity checked, S3a-1 prototype not merged; S2-v2 independent fix unaffected. This file organized by design lead from s3a1-implementer written explanation, official verification-side check, read-only process/file time check, for delivery report trace, does not modify any frozen snapshot.

## 1. Fact sequence (Asia/Shanghai local time)

- Isolated working directory `build/c190_batch4b_s3a_work` developer s3a1-implementer's own TLB unit build stuck at `python3` WindowsApps placeholder causing `verilator_includer`.
- 05:57:57.842 it first `job_kill` its own build task `pwsh-f72a14fb731146d8` (own `tb_xianli32_tlb`, output directory `proj/build/obj_s3a1_tlb`), this step only involved own task.
- 05:57:58.934 it started a PowerShell cleanup command (task `pwsh-49d5075807594b56`, 05:58:00.786 settled): executed `Stop-Process -Id ... -Force -ErrorAction SilentlyContinue` on PID `9752,27556,24276,18632,5204`, then listed `verilator_bin,make`. No per-PID success receipt.
- Among them PID 5204 was not its process: CIM snapshot showed its full command line as `verilator_bin.exe --binary --timing ... --top-module tb_mmu_p0 --Mdir C:\Tools\x86_cpu_from_scratch\verification\prep\batch4b\s2\p0_probe\obj -o mmu_p0.exe --build-jobs 0 ...snapshots\xianli32_s2_candidate_6ea72c32\rtl\xianli32_pkg.sv ...\verification\prep\batch4b\s2\p0_probe\tb_mmu_p0.sv`. s3a1 had seen that command line from CIM before cleanup knowing it belonged to verification side, still mistakenly listed in own PID cleanup list. Kill time window recorded as command execution interval 05:57:58.934-05:58:00.786 (not separately queried exit instant).
- s3a1 did not kill official build leftover child processes; lead subsequently read-only CIM found and informed official verification side: cmd.exe PID25412, make.exe PID23520 and sh PID29256/21092 were official first failed attempt residue (all created around 05:47:04, stuck at python3 placeholder). Official verification side cleaned up by exact own PID and deleted temporary obj binary directory, preserved source/scripts/logs/README/results.

## 2. Per-PID attribution (per s3a1 written explanation and 05:57:51 CIM snapshot)

| PID | Process and creation time | Parent PID (snapshot field) | Command line key points | Attribution and judgment basis |
