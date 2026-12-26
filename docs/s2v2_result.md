# S2-v2 Paging First-Request P0 Fix Candidate Delivery Description (English)

**[English](s2v2_result.en.md) | [中文](s2v2_result.zh.md)**

---

# S2-v2 Paging First-Request P0 Fix Candidate Delivery Description (English)

Status (updated 2026-12-19 06:46 +08:00): **root has reviewed and accepted official independent re-verification limited sign-off**. Sign-off scope only `xianli32_s2_v2_930ea9af`'s fix for paging first-request stale translation P0 (S2 walk-only scope), not equal to complete 4B/Linux sign-off. Official verification snapshot hashes 67/67 consistent and only `xianli32_mmu.sv` differs; official independent newly-written non-identity probe new RTL 33/33 pass, same probe old RTL 26/33 fail; frozen package design-side MMU targeted 223/223 and CPU-level targeted 52/52 recorded by official; official supplementary test its old independent matrix rerun on new isolated candidate copy 73/73 all green (M1 12, M2 37, PM 14, IRQ 10). **Design-side 31 script full regression and old 725-item full suite still only design-side self-reported results, official did not full-rerun those two sets, not written as official re-check.** Old S2 candidate `xianli32_s2_candidate_6ea72c32` not modified, not signed off. All evidence per [read-only snapshot](../snapshots/xianli32_s2_v2_930ea9af/SHA256SUMS.txt) internal original files and official independent report.

## 1. Frozen artifacts and hashes

- Read-only snapshot: `C:\Tools\x86_cpu_from_scratch\snapshots\xianli32_s2_v2_930ea9af` (68 files: 15 RTL + evidence directory + top-level SHA256SUMS.txt, all read-only).
- Top-level `SHA256SUMS.txt` SHA256: `930ea9af6a42a3bcec1b5800ebaaf4c3f122a394162978444c668e68455769bd3` (i.e. freeze prefix 930ea9af).
- `rtl/xianli32_mmu.sv` SHA256: `85c4d9fad9badf79625b0be87ad0e99291a1a2caf9491b560f048b5f2213a059`; old S2 candidate was `7e3b1b93d6b5ef79123df0ca0590e6218b405ca06e0fc91b082226e9ef555189`. Other 14 RTL hashes consistent with old S2 candidate.
- Implementer report: `build/c190_s2v2_work/S2V2_REPORT.md`, SHA256 `2760f1e60288435a86a92d57ba2c1add4ae152d2bcd29e9c8edc5ef952f796cd`. Report and raw logs kept in working directory; frozen evidence copy in snapshot `evidence/`.

## 2. Root cause and sole RTL fix (full diff see evidence/s2v2_mmu.diff)

Old `xianli32_mmu.sv`'s `M_IDLE` for fetch/prb/ld three request types first non-blocking assigns `pg_q <= cr0_pg_i`, `byp_q <= ...`, then same cycle calls `start_walk_f(...)`; task reads `pg_q/byp_q` gets old value, therefore this cycle decided pass-through or page-table walk used previous request's old paging/bypass state. Result: reset后首次置 CR0.PG 的首取指/首数据 may bypass page table pass-through, bypass后紧接普通请求 may erroneously continue bypass. Old self-test 725 items mostly relied on identity mapping etc. scenarios and did not hit first-request/alternating combinations, cannot prove that path correct.
