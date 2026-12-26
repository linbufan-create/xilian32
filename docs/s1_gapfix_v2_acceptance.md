# Batch 4B S1 Gap-Fix Package v2: Official Independent Acceptance Filing (English)

**[English](s1_gapfix_v2_acceptance.en.md) | [中文](s1_gapfix_v2_acceptance.zh.md)**

---

# Batch 4B S1 Gap-Fix Package v2: Official Independent Acceptance Filing (English)

Record time: 2026-12-19 05:39 +08:00. Below only writes verification-side independent actual run and lead personal verification evidence, does not extrapolate targeted checks as complete S1/S2/4B or Linux compatibility conclusion.

## 1. Frozen object and conclusion

- Read-only snapshot: `snapshots/xianli32_s1_gapfix_v2_562abda6`, 50 files, self-contained, does not depend on old bundle/external project.
- Package `SHA256SUMS.txt`: `562abda69d7fa37b59efaa92b4a649dba949abad5c53f69ccf749e877a97ac54`, 48 payloads; `hash_package.ps1 -Check` passed.
- RTL byte-identical to old c4120401 snapshot 15 files; core `41a44fc931e66ab71e392bda792fe20c338e401c2d4bc18d20218061178202f1`, mmu `c41204010360199d0929254d135e4f1c79620142341f3cc2f9560f9ebbf50bc0`. Assembly, checker, expected values unchanged. v2 only fixes two testbench trigger gates, and completes include, independent checker, self-contained reproduction script, raw evidence and documentation.
- Official independent acceptance report: `verification/prep/batch4b/s1/official_v2/README.md`; results `verification/results/s1_gapfix_v2_562abda6_official/`; manifest `verification/results/s1_gapfix_v2_562abda6_independent_manifest.txt`. Scope limited to S1 gapfix five targeted categories.

## 2. Old v1 non-reproducible cause (confirmed, not RTL defect)

Old `xianli32_s1_gapfix_c4120401` after archiving, testbench had appended two address-only-judgment hooks:
1. `cmp8.asm` at startup uses `rep stosd` to clear `0xB000..0xB9FC` observation area, including `0xB0F0`. Old testbench treated any `0xB0F0` write as halt signal, first clear falsely stopped.
