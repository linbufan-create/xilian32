# Xingli Core Batch 4B S3a Draft: Real TLB, INVLPG, Self-Modifying Code Coherence (English)

**[English](batch4b_s3a_plan.en.md) | [中文](batch4b_s3a_plan.zh.md)**

---

# Xingli Core Batch 4B S3a Draft: Real TLB, INVLPG, Self-Modifying Code Coherence (English)

> Status (updated 2026-12-19 08:25 +08:00): **S3a-1 draft accepted by root at draft stage**, formal verdict in section 11, sections 1-10 preserved as review and pre-implementation contract/pending record. Review-passed Q1-Q4 and S3a-1 frozen implementation are 16-entry fully-associative TLB, selective INVLPG, commit-boundary fill etc., see read-only evidence snapshot `snapshots/xianli32_s3a1_draft_dc5aeadb` and `docs/verification.md`. **This verdict does not equal complete S3a/4B/Linux, does not promote to defect-free final silicon; subsequent new RTL work requires separate root approval.** Below "not started/not frozen/pending official acceptance" etc. are all 2026-12-19 05:42 historical review-time expressions.

## 1. Goal, baseline, and boundary

Goal: On top of S2's paging/permission/precise page-fault, add real snapshot-style translation cache, so the following software responsibilities match real x86 non-PAE 32-bit semantics: after changing page table, must INVLPG or reload CR3 to guarantee new mapping visible; changing PTE without flush allows seeing old mapping; after flush immediately takes new mapping; self-modifying code fetches new bytes after control transfer. S3a only does translation cache and coherence, no throughput optimization, no instruction overlap, out-of-order, multi-core, or hardware page-table walker.

After S3a delivery still must not claim: hardware A/D implemented, 4B complete, can run Linux. Hardware A/D is S3b independent slice; clock/wakeable HLT is subsequent S4. Current S2 official pass status per verification-side report.

Baseline assumptions (per S2 RTL): serial multi-cycle state machine; 32-bit non-PAE two-level page table, 4KB page, CR0.PG/WP; S1/S2 walker-only every access walks, no TLB entries; S3a replaces walker-only translation entry without changing paging permission formula. Real TLB must be observable real cache, must not just keep old behavior and pretend to invalidate.

## 2. TLB structure and ASID/Global tradeoff

Recommendation: `xianli32_tlb.sv` independent module, 16-entry fully-associative (at least 8), only 4KB granularity, at most one valid entry per VPN.
