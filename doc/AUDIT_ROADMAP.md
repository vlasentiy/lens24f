# Lens24 Wave 2 — implementation roadmap

Actionable backlog **after** [AUDIT_PLAN.md](AUDIT_PLAN.md) (phases 0–21) and optional Wave 2 audits in [AUDIT_PLAN_2.md](AUDIT_PLAN_2.md). Each item links to [AUDIT_LOG.md](AUDIT_LOG.md) IDs. Use **Plan** or **Agent** mode and model tiers as in [AUDIT_PLAN.md](AUDIT_PLAN.md) and [REMEDIATION_NEXT_STEPS.md](REMEDIATION_NEXT_STEPS.md).

**Workflow:** Local-first unless noted. You push, publish Maven, tag lens24f-ios, and run pub publish.

---

## How to use

| Column | Meaning |
|--------|---------|
| **IDs** | Master-table or theme IDs in AUDIT_LOG |
| **Repo** | Primary git project |
| **Mode** | Plan = research only; Agent = implement |
| **Tier** | A / B / C model pick |
| **Verify** | Commands or manual checks |
| **Prompt** | Paste into Cursor |

**Horizons:** **Now** → RC1 · **Pre-GA** → sell-ready · **Post-GA** → hardening · **Growth** → 1.0 product

---

## Now (to RC1)

Ship confidence: device QA, version truth, CI gaps, critical drift.

### N1 — Execute Phase 19 block A

| | |
|--|--|
| **IDs** | P19-002, P19-001, P04-001, P03-001, P03-002, P08-001, P08-006 |
| **Repo** | lens24f (`example/`) |
| **Mode** | Manual (+ Agent for checklist) |
| **Tier** | C |

**Verify:** Fill [PHASE_19_BLOCK_A_CHECKLIST.md](PHASE_19_BLOCK_A_CHECKLIST.md); F1–F10 pass on physical iPhone + Android API 33+.

**Prompt:**

```text
Walk me through PHASE_19_BLOCK_A_CHECKLIST.md for today's lens24f example build:
eval vs --dart-define=LENS24_LICENSE, F7 camera deny (camera_permission_denied), F8/F9 lifecycle (P03-001).
I run on device; you help triage failures against AUDIT_LOG mitigated items.
```

---

### N2 — Maven / README version coherence

| | |
|--|--|
| **IDs** | P07-001, P17-005, P17-004, Wave 2 Phase 22 |
| **Repo** | lens24a, lens24f |
| **Mode** | Plan → Agent |
| **Tier** | A then B |

**Verify:** `sdk/build.gradle` coordinates == `lens24MavenVersion` == README Quick start; `:lens24f:compileDebugKotlin` with `useLocal=false`.

**Prompt:**

```text
Reconcile lens24a Maven version (sdk coordinates, CHANGELOG, README 4.0.0 vs 3.1.0, VERSION_NAME in gradle.properties) with lens24f android/gradle.properties lens24MavenVersion.
Plan first, then minimal edits so customer path compiles and docs match published coordinate.
Do not publish to Maven Central unless I ask.
```

---

### N3 — SPM Package.swift vs customer path

| | |
|--|--|
| **IDs** | P00-002, Phase 22 |
| **Repo** | lens24f |
| **Mode** | Plan → Agent |
| **Tier** | A |

**Verify:** Flutter iOS SPM build either documents binary fetch or disables broken `binaryTarget` path; `dart pub publish --dry-run` unchanged for pub consumers.

**Prompt:**

```text
Audit ios/lens24f/Package.swift binaryTarget ../Frameworks/Lens24.xcframework for Flutter SPM plugin mode.
Compare to podspec prepare_command. Recommend fix: document maintainer-only SPM, align with INTEGRATION, or add fetch step — minimal diff.
```

---

### N4 — Enable Maven-only CI job

| | |
|--|--|
| **IDs** | P12-001, P12-007, P12-008 |
| **Repo** | lens24f |
| **Mode** | Agent |
| **Tier** | B |

**Verify:** Local: `cd example/android && ./gradlew :lens24f:compileDebugKotlin -Plens24.useLocal=false` (or project equivalent); workflow matches.

**Prompt:**

```text
Uncomment or add Maven-only compileDebugKotlin job in .github/workflows/ci.yml per AUDIT_LOG Phase 12.
Add optional dart pub publish --dry-run step. No secrets. Run commands locally and report.
```

---

### N5 — Format and analyze hygiene

| | |
|--|--|
| **IDs** | P13-004, P13-005 |
| **Repo** | lens24f |
| **Mode** | Agent |
| **Tier** | C |

**Verify:** `dart format .`; `dart analyze lib test`; commit analysis_options excludes if intended.

**Prompt:**

```text
Run dart format on lib, test, tool, example. Fix P13-005 analysis_options exclude alignment if still open. flutter test.
```

---

### N6 — iOS bundle ID + lens24f-ios republish

| | |
|--|--|
| **IDs** | P21-002, P06-001, P09-008 |
| **Repo** | lens24i, lens24f-ios, lens24f |
| **Mode** | Plan → Manual build + Agent docs |
| **Tier** | A / B |

**Verify:** `vtool -show` on Lens24; `CFBundleIdentifier` `io.github.vlasentiy.lens24`; `.lens24f-ios-tag` matches pubspec.

**Prompt:**

```text
Plan P21-002 bundle ID rename in lens24i (Lens24.mm, project.pbxproj, error domain).
List BINARY_DISTRIBUTION.md steps to rebuild XCFramework and update lens24f podspec pin locally.
Do not push tags unless I ask.
```

---

## Pre-GA

Commercial, legal hygiene, supply chain basics, small bridge fixes.

### G1 — LICENSE and commercial terms

| | |
|--|--|
| **IDs** | P21-003, P21-010, P21-008, P21-014 |
| **Repo** | lens24f |
| **Mode** | Plan (+ Agent after counsel) |
| **Tier** | A |

**Verify:** LICENSE sections match INTEGRATION eval trial (30-day), scope, termination; pricing decision recorded (Option A/B in Phase 20b).

**Prompt:**

```text
Draft LICENSE additions for term, licensed app IDs, support, termination, refunds vs offline tokens, governing law — audit doc only.
Cross-check P21-010 trial duration in code vs docs. Not legal advice; flag for counsel review.
```

---

### G2 — Issuance ops

| | |
|--|--|
| **IDs** | P21-004, P21-005, P21-009, P04-007 |
| **Repo** | lens24f (`tool/`) |
| **Mode** | Agent |
| **Tier** | B |

**Verify:** `issue_license.dart` default `--days 365`; spreadsheet/template for ledger columns (customer, order, app ids, exp, token id).

**Prompt:**

```text
Change tool/issue_license.dart default to expiring licenses (--days 365 default).
Add doc/ISSUANCE_LEDGER.template.md with columns for P21-005; document manual SLA in INTEGRATION commercial section if I approve edits.
Never commit private seed.
```

---

### G3 — Accepted-risk register sign-off

| | |
|--|--|
| **IDs** | P04-003, P00-007, P06-004 |
| **Repo** | lens24f doc |
| **Mode** | Manual |
| **Tier** | A |

**Verify:** Phase 20b table signed with owner + review date before GA marketing.

---

### G4 — SECURITY.md and issue templates

| | |
|--|--|
| **IDs** | O1 §9, P18-* |
| **Repo** | lens24f |
| **Mode** | Agent |
| **Tier** | B |

**Verify:** SECURITY.md email + scope; bug template fields from O1 (no PAN in tickets).

**Prompt:**

```text
Add SECURITY.md and .github/ISSUE_TEMPLATE/bug_report.md for lens24f per AUDIT_LOG Phase O1 issue hygiene. Commercial license separate template or link to email.
```

---

### G5 — lens24f-ios checksum gate

| | |
|--|--|
| **IDs** | P06-006, P14-005 |
| **Repo** | lens24f |
| **Mode** | Agent |
| **Tier** | B |

**Verify:** prepare_command verifies SHA-256 of downloaded artifacts against pinned manifest in repo or tag release notes.

**Prompt:**

```text
Design SHA-256 checksum verification in ios/lens24f.podspec prepare_command for lens24f-ios artifacts (P06-006).
Minimal implementation + document update in BINARY_DISTRIBUTION.md.
```

---

### G6 — Bridge lifecycle and PII redaction

| | |
|--|--|
| **IDs** | P03-010, P05-003, P05-004, P10-015 |
| **Repo** | lens24f, lens24a |
| **Mode** | Agent |
| **Tier** | B |

**Verify:** Engine detach completes pending scan; release logs no holder name from `Card.toString` / ScanCardCallback.

**Prompt:**

```text
Fix P03-010: Lens24fPlugin.kt onDetachedFromEngine complete pending scan with error.
In lens24a, guard P10-015 Log.i card.toString and P05-003 Card.toString for release builds.
Minimal tests if present.
```

---

### G7 — Copyright / lens24i LICENSE

| | |
|--|--|
| **IDs** | P14-002, P08-011, P10-007, P21-001 |
| **Repo** | lens24i, lens24a |
| **Mode** | Plan → Agent |
| **Tier** | A |

**Verify:** lens24i root LICENSE; no committed header-stripped CrossPlatform diff.

**Prompt:**

```text
Add lens24i root LICENSE consistent with lens24f commercial/MIT lineage (P14-002).
Do not restore lens24a copyright stripping in CrossPlatform without legal review — plan only for P10-007.
```

---

## Post-GA hardening (Q1 2027)

Recognition reliability, native architecture, CI on all repos, benchmarks.

### H1 — Unified CrossPlatform core

| | |
|--|--|
| **IDs** | P08-007, P08-002, P08-003, P08-004, P08-005, P00-006, P14-004 |
| **Repo** | lens24i, lens24a (new shared submodule or monorepo path) |
| **Mode** | Plan → Agent (multi-PR) |
| **Tier** | A |

**Verify:** CI job fails if iOS/Android copies diverge; parity tests green.

**Prompt:**

```text
Phase 27 + P08-007 plan: propose single shared CrossPlatform git submodule consumed by lens24i and lens24a with CI diff gate.
No implementation until I approve layout.
```

---

### H2 — Android recognition hardening

| | |
|--|--|
| **IDs** | P08-002, P08-003, P08-004, P10-001, P10-002, P10-004 |
| **Repo** | lens24a |
| **Mode** | Agent (epics) |
| **Tier** | A |

**Verify:** demo scan after deploy mode change; JNI validates buffer sizes; no worker terminate on bad frame.

**Prompt:**

```text
Implement P10-001 deploy mode bit tracking and P10-002 surfacing native Deploy failure to Java UI.
Then P10-004 JNI GetArrayLength vs YV12 and JNI_ABORT — one PR, tests if feasible.
```

---

### H3 — Model cache atomicity

| | |
|--|--|
| **IDs** | P09-002, P10-003 |
| **Repo** | lens24i, lens24a |
| **Mode** | Agent |
| **Tier** | A |

**Verify:** Kill app mid-decompress; next launch recovers; SDK upgrade invalidates stale cache key.

---

### H4 — lens24a / lens24i CI

| | |
|--|--|
| **IDs** | P00-009, P10-008, P09-005, P12-002, P12-003, P13-002 |
| **Repo** | lens24a, lens24i |
| **Mode** | Agent |
| **Tier** | B |

**Verify:** lens24a `:sdk:test` or lint; lens24i `xcodebuild test` for Lens24LicenseTests on macOS runner.

**Prompt:**

```text
Add lens24a/.github/workflows/ci.yml: sdk lint + unit tests if any.
Add lens24i workflow running Lens24LicenseTests scheme. Minimal YAML.
```

---

### H5 — Wave 2 Phase 27 benchmark harness

| | |
|--|--|
| **IDs** | Phase 27, P08-001, P08-006 |
| **Repo** | lens24a, lens24i |
| **Mode** | Plan → Agent |
| **Tier** | A |

**Verify:** Script outputs CSV of scenario × pass/fail; run before Maven/XCFramework release.

**Prompt:**

```text
Implement maintainer-only offline frame replay harness per AUDIT_PLAN_2 Phase 27 protocol (directory layout + metrics).
No real PAN committed — use synthetic test vectors.
```

---

### H6 — Wave 2 security phases (optional before H1)

| | |
|--|--|
| **IDs** | Phases 24–26 |
| **Repo** | all |
| **Mode** | Plan |
| **Tier** | A |

**Verify:** Findings in AUDIT_LOG **P24-*** … **P26-***; gitleaks clean history (**P24-004**). Phase 26 Plan complete; **P26-001**–**003**, **FrameIngest**, host harness **done** (2026-10-29).

**Agent backlog (Horizon J — native safety):**

1. ~~**P26-001**~~ — **done** (mutex + `NATIVE_LOCK` + snapshot).
2. ~~**P26-003**~~ — **done** (worker self-join detach).
3. ~~**FrameIngest** + host harness~~ — **done** (`sdk/src/test/native/`, `native-safety.yml`).
4. **F3** license fuzz + tri-verifier replay (**P26-009**, **P12-008**).
5. **R2** Android HWASan demo; **F2**–**F4**; port **P26-010** guards to lens24a (**P08-002**, **P08-003**).

**Prompt (Phase 24 — done):**

```text
Run AUDIT_PLAN_2 Phase 24 Plan only: MASVS mapping + gitleaks on lens24f, lens24a, lens24i full history.
Append findings to AUDIT_LOG with P24-xxx IDs.
```

**Prompt (Phase 26 implementation — after Plan):**

```text
Implement AUDIT_LOG Phase 26 Agent backlog items 1–3 only: P26-001, P26-003, FrameIngest + lens24a/sdk/src/test/native host harness with fuzz_frame_ingest (F1).
Do not change license product behavior unless needed for F3.
```

---

## Growth (2027)

API 1.0, integrator DX, modernization, optional SKUs.

### R1 — API v1 and Pigeon

| | |
|--|--|
| **IDs** | Phase 31, P02-005, P18-001 |
| **Repo** | lens24f |
| **Mode** | Plan → Agent |
| **Tier** | A |

**Verify:** `licenseStatus()` API spec; pigeon schema compiles; semver 1.0.0 RFC in doc.

**Prompt:**

```text
AUDIT_PLAN_2 Phase 31 Plan: write doc/API_V1_RFC.md with Pigeon schema draft, licenseStatus(), fake platform for tests, 1.0 freeze list.
No code until I approve RFC.
```

---

### R2 — Fake platform + mock scan

| | |
|--|--|
| **IDs** | P12-005, P06-004, P09-014, Phase 28 |
| **Repo** | lens24f, lens24i |
| **Mode** | Agent |
| **Tier** | B |

**Verify:** `flutter test` runs scan success path without camera via fake platform.

---

### R3 — Card scope and brand metadata

| | |
|--|--|
| **IDs** | P08-008 |
| **Repo** | lens24a, lens24i, lens24f |
| **Mode** | Plan → Agent |
| **Tier** | A |

**Verify:** Document supported lengths; optional `CardBrand` on ScannedCard after accuracy work.

---

### R4 — GPUImage removal / Core ML ADR execution

| | |
|--|--|
| **IDs** | P09-003, P14-003, Phase 30 |
| **Repo** | lens24i |
| **Mode** | Plan then epic |
| **Tier** | A |

**Verify:** Phase 30 ADR accepted; benchmark H5 shows no regression.

---

### R5 — Localization

| | |
|--|--|
| **IDs** | P16-002, P16-003, P16-009 |
| **Repo** | lens24f-ios bridge, lens24a, lens24i |
| **Mode** | Agent |
| **Tier** | B |

**Verify:** VoiceOver reads localized back/torch; eval watermark strings in values-xx.

---

### R6 — License v2 and Paddle automation

| | |
|--|--|
| **IDs** | P04-011, Phase 34, P21-005 |
| **Repo** | lens24f tool + verifiers |
| **Mode** | Plan → Agent |
| **Tier** | A |

**Verify:** L24.2 test vectors in `license_vectors.json`; backward compatible L24.1 verify.

---

### R7 — pub.dev excellence

| | |
|--|--|
| **IDs** | P01-006, Phase 32, P17-008, P17-010 |
| **Repo** | lens24f |
| **Mode** | Agent |
| **Tier** | B |

**Verify:** `pana` score documented; screenshots in pubspec; example/README links INTEGRATION.

**Prompt:**

```text
Run pana locally (or document steps). Fix P17-010 README primary link to lens24f. Add pubspec screenshots field with placeholder paths checklist.
Update example/README.md per P17-008.
```

---

### R8 — Release automation (Phase 33)

| | |
|--|--|
| **IDs** | Phase 33, P14-004, P10-009 |
| **Repo** | all |
| **Mode** | Plan → Agent |
| **Tier** | B |

**Verify:** `scripts/check_version_lockstep.sh` exits non-zero on pin mismatch.

---

### R9 — GTM (Phase 35)

| | |
|--|--|
| **IDs** | P21-008, Phase 35, P16-001 |
| **Repo** | lens24f doc + web |
| **Mode** | Plan |
| **Tier** | A |

**Verify:** Pricing page live or INTEGRATION quote-only consistent; competitor table internal.

---

### R10 — NFC / premium SKU (exploratory)

| | |
|--|--|
| **IDs** | (new backlog) |
| **Repo** | product |
| **Mode** | Plan |
| **Tier** | A |

**Verify:** ADR: EMV NFC read vs camera OCR; license tier implications.

**Prompt:**

```text
Plan-only: feasibility of NFC card PAN read as premium Lens24 SKU — platform APIs, PCI, App Store policy, overlap with camera SDK.
Append summary to AUDIT_LOG as P35-epic or new phase finding.
```

---

## Wave 2 audit execution order

Run Plan-mode prompts from [AUDIT_PLAN_2.md](AUDIT_PLAN_2.md) when implementing **H6** or before large epics:

```text
22 → 23 → 24∥29 → 25∥26 → 27 → 28∥30 → 31 → 32∥33 → 34 → 35
```

Append all findings to [AUDIT_LOG.md](AUDIT_LOG.md) with phase column **22–35**.

---

## Quick reference — horizon × blocker

| Horizon | Must-not-forget IDs |
|---------|---------------------|
| **Now** | P19-002, P21-002, P12-007, Maven/SPM drift |
| **Pre-GA** | P21-003–009, P06-006, P14-002, accepted-risk sign-off |
| **Post-GA** | P08-007, P10-001–004, P09-002, CI all repos, Phase 27 |
| **Growth** | Phase 31–35, P09-003, P16-*, L24.2 |

---

## Related links

- [AUDIT_PLAN_2.md](AUDIT_PLAN_2.md) — Wave 2 Plan prompts (phases 22–35)
- [AUDIT_PLAN.md](AUDIT_PLAN.md) — Wave 1 Plan prompts (phases 0–21)
- [AUDIT_LOG.md](AUDIT_LOG.md) — findings master table
- [REMEDIATION_NEXT_STEPS.md](REMEDIATION_NEXT_STEPS.md) — Wave 1 Agent steps 0–10

*Generated from Lens24 Wave 2 plan. Maintainer-only; excluded from pub.dev via `.pubignore`.*
