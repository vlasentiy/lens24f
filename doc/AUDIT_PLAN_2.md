# Lens24 Wave 2 audit plan

Structured **Plan-mode** prompts for a **second audit wave** after [AUDIT_PLAN.md](AUDIT_PLAN.md) phases 0–21, Phase 20b, and optional **O1**. Use one phase at a time in Cursor Plan mode; append findings to [AUDIT_LOG.md](AUDIT_LOG.md) with IDs **`P22-001`** and up. **Do not implement fixes during Plan phases** unless you explicitly switch to Agent mode afterward.

For **implementation order and paste-ready Agent prompts**, see [AUDIT_ROADMAP.md](AUDIT_ROADMAP.md).

## Scope

Same three repos and customer vs maintainer lanes as Wave 1 ([AUDIT_PLAN.md](AUDIT_PLAN.md) scope table). Wave 2 assumes Wave 1 is **complete as documentation** but many master-table rows remain **open**, **mitigated**, or **post-GA**.

**Wave 2 focus:**

| Area | Wave 1 covered | Wave 2 adds |
|------|----------------|-------------|
| Ship readiness | Phases 0–21, 20b | **Delta** since last remediation (Phase 22); **clean-room** integrator repro (23) |
| Security | License crypto, PCI, misuse (4, 5, 18) | MASVS mapping, scanners, red-team, native fuzzing (24–26) |
| Recognition | Parity matrix (8) | **Benchmark dataset**, regression metrics, device E2E (27–28) |
| Platform | Maven / XCFramework (6, 7) | Store policy, toolchain currency, ML/camera ADR (29–30) |
| Product | Dart API review (2) | **API v1**, Pigeon, fake platform, pub.dev quality (31–32) |
| Ops | Phase 12 CI outline | Release automation, SBOM, provenance, lockstep checks (33) |
| Commercial | Phase 21 | License v2, fulfillment automation, GTM/compliance (34–35) |

**Key docs:** [AUDIT_LOG.md](AUDIT_LOG.md), [REMEDIATION_NEXT_STEPS.md](REMEDIATION_NEXT_STEPS.md), [PHASE_19_BLOCK_A_CHECKLIST.md](PHASE_19_BLOCK_A_CHECKLIST.md), [INTEGRATION.md](INTEGRATION.md).

---

## How to run

1. Read **[Execution roadmap](#execution-roadmap)** — canonical order and groups.
2. Optionally run **Phase 22** first if code changed since 2026-10-19 (Maven 4.0.0 README drift, SPM `Package.swift`, AGP 9, `Lens24LicenseTests`).
3. Add findings to **`AUDIT_LOG.md`** using the same table template; ID scheme **`P22-001`** = Phase 22, finding 1.
4. After Plan: implement via [AUDIT_ROADMAP.md](AUDIT_ROADMAP.md) horizons; re-run the relevant Wave 2 phase to close findings.

### Model tiers

Same as Wave 1 ([AUDIT_PLAN.md](AUDIT_PLAN.md)): **A — Deep**, **B — Balanced**, **C — Fast**.

### Rules (every phase)

- **Plan only** — no code edits unless you leave Plan mode on purpose.
- Cap **~30 new findings** per phase; dedupe against Wave 1 IDs and prior Wave 2 rows.
- Tag severity: **P0** (ship blocker), **P1** (before marketing/GA), **P2** (backlog).
- Deliverable: findings table + short summary + exit criteria met/not met.

---

## Execution roadmap

Phases **22–35** (fixed numbers for stable log IDs). Run in **canonical order** below — not numeric order where dependencies apply.

### Canonical sequence

```text
22 → 23 → (24 ∥ 29) → 25 → 26 → 27 → (28 ∥ 30) → 31 → (32 ∥ 33) → 34 → 35
```

**Optional:** Re-run **Phase 19 block A** on devices before closing **22** if RC1 is still the goal.

### Groups

| Group | Phases | Purpose | Depends on |
|-------|--------|---------|------------|
| **I — Delta & repro** | 22, 23 | Mitigated-row truth; clean-machine integrator path | Wave 1 log |
| **J — Security depth** | 24, 25, 26 | MASVS, red-team, native safety | 23 |
| **K — Recognition quality** | 27, 28 | Benchmark + automated E2E | 23; 26 helps 27 |
| **L — Platform & ML** | 29, 30 | Store/toolchain; modernization ADR | 23 |
| **M — DX & API v1** | 31, 32 | Pigeon, diagnostics, pub.dev | 29 |
| **N — Release engineering** | 33 | CI all repos, SBOM, lockstep | 28, 32 (parallel OK) |
| **O — Commercial v2** | 34, 35 | L24.2, ops automation, GTM | 33 recommended |

### Parallel runs

| Window | Run together | Notes |
|--------|----------------|-------|
| After **23** | **24** + **29** | Security scanners vs policy research |
| After **24** | **25** + **26** | Red-team vs fuzzing (different machines OK) |
| After **27** | **28** + **30** | E2E vs ADR |
| Late | **32** + **33** | Docs vs CI/release |

### Milestones

| Gate | After | Goal |
|------|--------|------|
| **W2-M1 — Truth** | 22 | Master table reflects current git; version pins coherent |
| **W2-M2 — Repro** | 23 | Clean-room customer path documented with evidence |
| **W2-M3 — Trust+** | 24–26 | No new P0 from scanners/red-team; fuzz backlog ranked |
| **W2-M4 — Quality bar** | 27–28 | Benchmark harness exists; E2E plan for scan path |
| **W2-M5 — Product** | 31–32 | API v1 RFC + pub.dev score targets |
| **W2-M6 — Ops** | 33–35 | Release train + license v2 + GTM checklist |

### Phase index

| Phase | Title | Group | Tier |
|-------|--------|-------|------|
| 22 | Post-remediation delta audit | I | A |
| 23 | Clean-room integrator build | I | B |
| 24 | OWASP MASVS + automated scanners | J | A |
| 25 | Binary hardening red-team | J | A |
| 26 | Native memory safety and fuzzing | J | A |
| 27 | Accuracy benchmark and dataset | K | A |
| 28 | Automated device E2E | K | B |
| 29 | Store policy and toolchain currency | L | B |
| 30 | ML and camera modernization ADR | L | A |
| 31 | Plugin API v1 design | M | A |
| 32 | pub.dev score and documentation | M | B |
| 33 | Release automation and provenance | N | B |
| 34 | License system v2 and operations | O | A |
| 35 | Go-to-market and compliance | O | A |

---

## Group I — Delta and reproducibility

## Phase 22 — Post-remediation delta audit

**Tier:** A

```text
MODE: Plan only. Do not edit files.

Goal: Reconcile AUDIT_LOG master table with repository state after Wave 1 remediation (commits since 2026-10-19).

Repos: lens24f, lens24i, lens24a (three-repo workspace).

Tasks:
1. List every master-table row with Status mitigated, open, or fixed since Step 9 — verify against current code (not audit prose only).
2. Version coherence: pubspec/podspec, lens24f-ios tag stamp, lens24MavenVersion, lens24a sdk coordinates, README/CHANGELOG claims (e.g. 3.1.0 vs 4.0.0 vs VERSION_NAME 1.1.8).
3. New surfaces since Wave 1: ios/lens24f/Package.swift (SPM binaryTarget + Frameworks path), relaxed environment.sdk/flutter constraints, AGP 9.x, lens24i Lens24LicenseTests.
4. Re-check P04-001, P06-001, P07-001, P03-001/002 as mitigated — cite file paths and commits.
5. Propose Status updates (open → fixed/mitigated) only with evidence; do not bulk-close without proof.
6. Flag new P0/P1 drift (e.g. SPM without prepare_command populating Frameworks — relate to P00-002).

Deliverable: Delta table (ID × was × now × evidence × recommended Status) + W2-M1 exit summary.
Exit: No undocumented version pin contradictions on customer path; every mitigated P0/P1 has verify command or reopened finding.
```

---

## Phase 23 — Clean-room integrator build

**Tier:** B

```text
MODE: Plan.

Goal: Prove customer integration without sibling lens24a/lens24i — including release artifacts and store-adjacent checks.

Setup (document commands; run if environment allows):
- Fresh directory: flutter create lens24_clean_test --org com.example
- Add lens24f via git ref or path simulating pub consumer (no lens24_include local override unless testing maintainer path separately)
- Android: useLocal=false, Maven io.github.vlasentiy:lens24 at plugin pin
- iOS: pod install / SPM per INTEGRATION; no pre-vendored ios/Frameworks unless prepare_command ran

Checklist:
- flutter build apk --release and flutter build ipa (or archive steps)
- zipalign -c -P 16 on release APK (16 KB page size)
- vtool -show minos on embedded Lens24.framework
- Privacy manifest merged in archive (PrivacyInfo.xcprivacy)
- R8/minify release APK: scan + initLicense still work (P18-007)
- Optional: second lane SPM-only Flutter iOS build if supported in current Flutter version

Deliverable: Clean-room runbook (step × pass/fail × log snippet) + gap list vs INTEGRATION.md.
Exit: Customer path documented with at least one successful release build per platform or P0/P1 gaps logged.
```

---

## Group J — Security depth

## Phase 24 — OWASP MASVS and automated scanners

**Tier:** A

```text
MODE: Plan. Security-focused.

Goal: Map Lens24 stack to MASVS L1/L2 relevant controls and run automated scanners where feasible.

Scope:
- Example app release APK/IPA (lens24f/example)
- Plugin surfaces: Kotlin/Swift bridge, license verifiers, no PAN in logs (re-verify P05-*)

Tasks:
1. MASVS/MASTG mapping table: control ID × lens24f/lens24a/lens24i evidence × gap.
2. MobSF (or equivalent) static analysis on release APK/IPA — summarize crypto, permissions, exported components.
3. Semgrep or CodeQL ruleset on android/src, ios/lens24f/Sources, sdk/src/main/java, Lens24/ (exclude bulk vendor trees).
4. Secret scan: gitleaks/trufflehog on full git history — all three repos; lens24a keys/, private.properties, my-public-key.asc history.
5. Dependency audit: pub, Gradle, CocoaPods transitive (qualitative; tie to P14-003).

Deliverable: MASVS gap table + scanner findings (P0/P1/P2) + recommended CI jobs.
Exit: No P0 secret in git history; no new P0 PAN/logging regression vs Phase 5.
```

---

## Phase 25 — Binary hardening red-team

**Tier:** A

```text
MODE: Plan. Adversarial engineering view (not legal advice).

Goal: Estimate cost to bypass commercial controls on each platform.

Scenarios:
- iOS: patch closed Lens24 binary (license gate), swap Ed25519 public key in plugin, repoint SPM/pod to tampered XCFramework
- Android: strip Lens24LicenseGate via forked Kotlin; MIT lens24 without plugin; R8 on release plugin AAR
- Symbol surface: nm/exported symbols on Lens24 (~P09-008); recommend -fvisibility=hidden / exports list
- Ed25519 verify-only in open source — document residual risk (P04-003, P00-007)

Deliverable: Cost-to-bypass matrix (platform × attack × skill × time × detection) + hardening backlog (code vs contract).
Exit: Top 5 attacks ranked; no surprise P0 bypass easier than documented in Phase 4/18.
```

---

## Phase 26 — Native memory safety and fuzzing

**Tier:** A

```text
MODE: Plan.

Goal: Identify crash and memory safety gaps in CrossPlatform recognition and JNI (not full OpenCV/Caffe audit).

Paths:
- lens24a: sdk/src/main/cpp/crossplatform/CrossPlatform/**, CardRecognizer-jni.cpp, RecognitionCore*
- lens24i: Lens24/CrossPlatform/** (compare)
- License token parser (shared test vectors)

Tasks:
1. Propose host-side unit test harness compiling CrossPlatform recognizer pieces (or subset) on desktop.
2. ASan/UBSan/TSan build recipe for maintainer; known JNI issues P10-004, P08-002, P08-003.
3. libFuzzer targets: YUV/frame buffer bounds, token parser edge cases.
4. clang-tidy/cppcheck on changed files only (scope limit).

Deliverable: Fuzz/harness plan + ranked crash themes linked to P08-002, P10-004.
Exit: At least one concrete fuzz target spec and one ASan repro recipe documented.
```

---

## Group K — Recognition quality

## Phase 27 — Accuracy benchmark and dataset

**Tier:** A

```text
MODE: Plan.

Goal: Repeatable recognition quality metrics for iOS vs Android CrossPlatform trees (P08-007).

Tasks:
1. Dataset spec: card brands (Visa, MC 2-series, Amex 15-digit, Discover/UnionPay per P08-001), lighting, skew, motion blur — synthetic + controlled physical captures (no full PAN in git).
2. Offline replay harness: feed frames to recognizer without live camera (both platforms or shared core future).
3. Metrics: PAN exact match rate, expiry, name, time-to-first-result, false positive rate on non-cards.
4. Baseline run procedure; store results in maintainer-only artifact (not pub).
5. Tie pass/fail gates to Maven/iOS release (regression blocker for P08-001, P08-006 fixes).

Deliverable: Benchmark protocol markdown + directory layout proposal + initial gap vs Phase 8 parity matrix.
Exit: Protocol ready for Agent implementation; metrics defined for at least 6 card scenarios.
```

---

## Phase 28 — Automated device E2E

**Tier:** B

```text
MODE: Plan.

Goal: Reduce reliance on Phase 19 manual-only QA for regressions (P12-005, P19-*).

Options to evaluate:
- Android: CameraX virtual scene / debug FrameSource injection in demo or test build
- iOS: CMSampleBuffer injection in Lens24Example debug; Lens24Sim improvements (P09-014)
- Flutter: integration_test scanCard with injected native mock (depends Phase 31 fake platform)
- Cloud: Firebase Test Lab / BrowserStack matrix (cost, secrets, license tokens)

Deliverable: E2E architecture diagram + phased rollout (mock → injected frames → device farm) + CI cost estimate.
Exit: Recommended path for first automatable scan success/fail without manual camera for CI.
```

---

## Group L — Platform and ML

## Phase 29 — Store policy and toolchain currency

**Tier:** B

```text
MODE: Plan.

Goal: Integrator-facing compliance with current Apple/Google and Flutter toolchain requirements.

Research (cite official docs + repo pins):
- App Store: minimum Xcode/iOS SDK; Privacy Nutrition Labels; ITSAppUsesNonExemptEncryption guidance
- Play: targetSdk timeline; 16 KB page size; edge-to-edge / predictive back (ScanCardActivity)
- Flutter: SPM plugin migration; CocoaPods trunk sunset impact on lens24f.podspec
- Swift 6 concurrency on bridge; Kotlin 2.x; AGP 9 built-in Kotlin (lens24a fee1336)
- Play Data safety form + App Store privacy answers for offline camera SDK

Deliverable: Policy checklist × lens24f doc gap × recommended INTEGRATION § additions.
Exit: No P1 doc contradiction with compileSdk/targetSdk/minSdk actually used in plugin + SDK.
```

---

## Phase 30 — ML and camera modernization ADR

**Tier:** A

```text
MODE: Plan.

Goal: Architecture decision record for replacing or wrapping legacy stack (P14-003, P09-003, P08-009, P08-010).

Compare (qualitative + Phase 27 metrics if available):
- Status quo: Caffe, OpenCV 3.0, protobuf 2.x, GPUImage preview (iOS)
- Alternatives: Core ML, LiteRT/TFLite, Apple Vision / ML Kit OCR as fallback, AVFoundation+Metal preview
- Camera: dynamic resolution vs fixed 1280×720 (P08-009)

Deliverable: ADR with options scored (accuracy, size, latency, IP, license, effort); recommendation and phased migration.
Exit: Single recommended direction for post-GA epic or explicit "defer" with review date.
```

---

## Group M — Developer experience and API v1

## Phase 31 — Plugin API v1 design

**Tier:** A

```text
MODE: Plan.

Goal: RFC for stable 1.0 Dart API and channel — beyond Wave 1 API freeze list.

Topics (prioritize, do not implement):
- Pigeon-generated typed channel vs current MethodChannel
- licenseStatus() / diagnostics (P18-001 backlog)
- Fake platform + mock scan for widget tests
- Simulator mock scan (P06-004, P09-014)
- Optional embedded PlatformView scanner vs full-screen only
- ScannedCard: brand enum, Luhn validation; 15/19-digit cards (P08-008)
- Web/desktop: UnsupportedError with clear message
- Harden ScannedCard.fromMap (P02-005)
- Deprecation path from 0.x; semver 1.0 freeze list

Deliverable: API v1 RFC (symbols, breaking list, migration snippets) + channel schema draft.
Exit: RFC reviewable by integrators; conflicts with INTEGRATION flagged as P1.
```

---

## Phase 32 — pub.dev score and documentation

**Tier:** B

```text
MODE: Plan.

Goal: Maximize pub.dev quality and support hygiene without leaking license keys.

Tasks:
1. Run pana (or document expected score blockers): description, topics, example, dartdoc coverage.
2. public_member_api_docs on lib/ — gap list.
3. Hosted dartdoc / docs site structure; troubleshooting FAQ (pod install, Maven, ProGuard, wrong bundle id).
4. Screenshots P01-006; example/README P17-008; README hero link P17-010.
5. SECURITY.md scope; GitHub issue templates (bug, license commercial); CODEOWNERS.

Deliverable: pub.dev improvement table (item × finding × effort) + doc file list to create/update.
Exit: Clear path to "100" pub points excluding intentional commercial license limitations.
```

---

## Group N — Release engineering

## Phase 33 — Release automation and provenance

**Tier:** B

```text
MODE: Plan.

Goal: Repeatable release train across four artifacts (Maven, lens24f-ios, lens24f pub, docs pins).

Tasks:
1. CI gaps: lens24a/lens24i workflows (P00-009, P10-008, P09-005); extend lens24f ci.yml (Maven-only P12-007, dry-run publish P12-008).
2. Tag-driven pipeline design: build XCFramework → checksum in prepare_command P06-006 → Maven publish → pub.dev (OIDC).
3. SBOM: CycloneDX/syft for AAR and XCFramework (P14-004).
4. Dependabot/Renovate for pub, Gradle, GitHub Actions.
5. API diff gates: japicmp/metalava (lens24a P10-009); dart_apitool for lens24f.
6. Script: lockstep check pubspec == podspec == .lens24f-ios-tag == lens24MavenVersion == INTEGRATION §6.

Deliverable: Release pipeline diagram + workflow YAML outline + lockstep script spec.
Exit: Maintainer can run one checklist command before tag; no manual-only version drift (Phase 22 theme).
```

---

## Group O — Commercial v2

## Phase 34 — License system v2 and operations

**Tier:** A (not legal advice)

```text
MODE: Plan.

Goal: Evolve offline licensing and fulfillment (builds on Phase 4, 21).

Topics:
- L24.2 format: kid + multiple embedded public keys (P04-011)
- Default expiring licenses; grace-period UX before exp (P21-004)
- Issuer seed: KMS/HSM or sops/age outside repo (P04-007)
- Key compromise runbook; rotation without revoking all L24.1 tokens
- Paddle webhook → mint → ledger row (P21-005, P21-009)
- Mapping order metadata to token claims (tiers, extra app IDs P21-013)

Deliverable: License v2 spec outline + ops runbook + migration plan for outstanding L24.1 keys.
Exit: No P0 contradiction with current verifiers; v2 scoped as optional upgrade path.
```

---

## Phase 35 — Go-to-market and compliance

**Tier:** A (not legal advice)

```text
MODE: Plan.

Goal: Market readiness beyond engineering GA checklist (Phase 20b).

Topics:
- European Accessibility Act: integrator obligations; manual entry path; relation to P16-001 waiver
- Export compliance: ENC classification for app integrators using Lens24
- Privacy policy, pricing page, refund/chargeback story (P21-008, P21-014, P21-003)
- Competitive positioning: card.io legacy, ML Kit, Stripe Card Scan, BlinkCard — honest differentiation (offline, PAN on-device, commercial license)
- Enterprise vs self-serve (P21-008 decision)

Deliverable: GTM checklist + claims matrix (marketing × code × legal review column) + competitor table.
Exit: Pricing decision recorded; no public claim without code or doc anchor.
```

---

## After Plan: Agent mode handoff

Use [AUDIT_ROADMAP.md](AUDIT_ROADMAP.md) for horizon-prioritized prompts. Example:

```text
Implement Wave 2 Phase 22 recommendations only: update AUDIT_LOG Status column with evidence.
Do not change product code unless I ask.
```

---

## Related links

- [Wave 1 audit plan](AUDIT_PLAN.md)
- [Wave 2 implementation roadmap](AUDIT_ROADMAP.md)
- [Audit log](AUDIT_LOG.md)
- [Remediation steps (Wave 1)](REMEDIATION_NEXT_STEPS.md)
- [Integrating lens24f](INTEGRATION.md)
- [iOS binary distribution](../ios/BINARY_DISTRIBUTION.md)
