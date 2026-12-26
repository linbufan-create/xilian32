# D2 Release Candidate Root Verdict and Local Promotion Record (English)

**[English](d2_release_acceptance.en.md) | [中文](d2_release_acceptance.zh.md)**

---

# D2 Release Candidate Root Verdict and Local Promotion Record (English)

Date: 2026-12-19. This file recorded by root for final verdict on D2b/D2c release candidate evidence and local main-tree promotion fact, does not replace official independent verification report, nor does it rename candidate self-test as independent acceptance.

## 1. Accepted object and evidence

Root accepts `release_candidates/d2c_clean/` as D2 clean release candidate. Basis is official verification lead's independent re-check of original D2b read-only candidate, and independent re-check verdict on D2c incremental remediation `PASS_WITH_DISCLOSED_RESIDUALS`, plus root's verdict on manifest and two residuals.

- Clean candidate total 151 regular files, 14 directories, 2,072,225 bytes, all candidate files read-only; does not contain logs, compile cache or `D2B_VALIDATION/`.
- Clean manifest `build/d2c_remediation/D2C_CLEAN_MANIFEST.json` SHA256: `5a11505033585127150ab611675dfda1634d6259c9ec7024aa4d7da4593d2da2`. Root recomputed manifest hash before and after promotion consistent, did not change any candidate byte.
- D2c relative to original D2b payload only revised two Markdown descriptions: 150 original payload items 149 byte-identical, plus candidate root report total 151 items; RTL, testbench, executable, frozen ELF, expected data and check logic all unchanged by D2c.
- Release RTL byte-identical to S4a5 accepted baseline: 16 SystemVerilog sources plus `SHA256SUMS.txt`, aggregate manifest SHA256 `4a977ced3acb9018e08d462e26570717ff8d9dd1038eea10f927bd525a9fca9c`.
- Official independent evidence per `verification/results/d2c_clean_5a115050_independent_summary.json`, `..._independent_check.log`, `..._independent_evidence_manifest.json` and `docs/verification.md` v3.18.

## 2. Verdict on disclosed residuals
