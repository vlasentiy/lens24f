# Lens24 pre-release audit plan

Structured **Plan-mode** prompts for auditing the Lens24 stack before publishing
the **lens24f** Flutter plugin. Use one phase at a time in Cursor Plan mode; append
findings to the shared audit log. **Do not implement fixes during Plan phases**
unless you explicitly switch to Agent mode afterward.

## Scope

| Repo | Path (local) | Role |
|------|----------------|------|
| **lens24f** | `flutter/lens24f` | Dart API, method channel, Android/iOS plugin shims, example app, tests |
| **lens24i** | `ios/lens24i` | **Maintainer / audit only** — iOS SDK source to build XCFrameworks; not part of customer integration |
| **lens24a** | `android/lens24a` | **Maintainer / audit only** — Android SDK source to publish Maven + local dev; not part of customer integration |

**Customer integration (production path — what licensees ship):**

| Platform | Native recognizer source | Plugin repo delivers |
|----------|--------------------------|----------------------|
| **Android** | Maven Central **`io.github.vlasentiy:lens24`** (version pinned in plugin `gradle.properties`) | Kotlin bridge + license gate; **no** sibling `lens24a` checkout required |
| **iOS** | **Closed XCFrameworks** from [lens24f-ios](https://github.com/vlasentiy/lens24f-ios) on `pod install` | Thin Swift bridge; **no** Lens24 source compile in default pod path |

**Maintainer monorepo (faster development only):**

Local wiring exists so you can iterate without publishing every native change:

- **Android:** `android/lens24_include.gradle` — if sibling `android/lens24a/sdk` exists (or `lens24.properties` `dir` / `useLocal`), Gradle uses **project `:lens24-sdk`**; otherwise it falls back to **Maven** (same as customers).
- **iOS:** `LENS24F_IOS_SOURCE=1 pod install` — builds bridge from source and can use local **lens24i** / `Frameworks/Lens24.xcframework` (see [BINARY_DISTRIBUTION.md](../ios/BINARY_DISTRIBUTION.md)).

Audits must **not** treat the monorepo layout as the integrator story. Groups **D** and **F** verify docs, CI, and release artifacts match **Maven + closed XCFramework** defaults; flag any doc or example that implies customers must clone **lens24i** or **lens24a**. See [Execution roadmap](#execution-roadmap).

**Product context:** **Paid commercial product**, not a free/open SDK. The plugin
may be listed on pub.dev for discovery and integration, but **production use
requires a purchased license** under [LICENSE](../LICENSE). Integrators receive
per-app **offline Ed25519 license strings** (`L24.1…`) bound to bundle ID /
`applicationId`. **Evaluation mode** (trial/watermark) is for technical assessment
only and must not substitute for a production license.

**IP protection model (important for audits):**

| Layer | What is public | What is protected |
|-------|----------------|-------------------|
| **lens24f** (Git) | Dart API, plugin bridge source, license *verification* (public key only), docs | No license *signing* keys; no iOS recognizer sources in the default pod path |
| **iOS recognizer** | Thin Swift bridge in `ios/lens24f/Sources` when maintained | **Closed prebuilt XCFrameworks** in [lens24f-ios](https://github.com/vlasentiy/lens24f-ios) — default `pod install` does **not** compile Lens24 from source, so ML/UI IP is not shipped as open source in the customer path |
| **Android recognizer** | Standalone `lens24` on Maven can remain **MIT** when used outside the plugin | **lens24f** still enforces commercial license at the plugin boundary (`initLicense` / scan gate) |

Audits must treat **license enforcement** and **closed iOS distribution** as
**deliberate product decisions** (reduce SDK “stealing” and unpaid use), not as
accidental packaging. Phases **4, 6, 14, and 18** explicitly test that unpaid or
tampered clients cannot get production scanning on iOS without authorized
binaries + valid token, and that open-repo code does not leak what the binary
protects. Phases **4** (technical license security) and **21** (commercial
license product, docs, and sales ops) are complementary — run both before GA.

**Key docs to cross-check:** [INTEGRATION.md](INTEGRATION.md), [README.md](../README.md),
[CHANGELOG.md](../CHANGELOG.md), [ios/BINARY_DISTRIBUTION.md](../ios/BINARY_DISTRIBUTION.md).

---

## How to run

1. Read **[Execution roadmap](#execution-roadmap)** — canonical order and groups (below).
2. Add all three repos to one Cursor workspace **when auditing parity and native SDK quality**; customer releases are validated against **lens24f + Maven + lens24f-ios** only.
3. Create **`AUDIT_LOG.md`** (any repo root or `lens24f/doc/`) using the template below.
4. For each phase: open Plan mode, paste the phase prompt verbatim, attach prior log if needed.
5. After Plan: fix **P0** in Agent mode one epic at a time; re-run the relevant phase.

### Model tiers

| Tier | Use for | Suggested models |
|------|---------|------------------|
| **A — Deep** | Security, crypto, architecture, PCI/data flow, cross-repo parity | Opus thinking-high, Sonnet thinking-high |
| **B — Balanced** | API, tests, docs, Gradle/Pod compliance | Composer 2.5, GPT Terra/Sol medium |
| **C — Fast** | Lint, format, checklist grep, dead code | Composer 2.5 Fast |

### Rules (every phase)

- **Plan only** — no code edits unless you leave Plan mode on purpose.
- Cap **~30 new findings** per phase; dedupe against existing log IDs.
- Tag severity: **P0** (ship blocker), **P1** (before marketing/GA), **P2** (backlog).
- Deliverable format: findings table + short summary + exit criteria met/not met.

### Audit log template

Copy into `AUDIT_LOG.md` and append after each phase:

```markdown
# Lens24 pre-release audit log

| ID | Phase | Severity | Repo | Location | Finding | Recommendation | Status |
|----|-------|----------|------|----------|---------|----------------|--------|
```

Suggested ID scheme: `P04-001` = Phase 4, finding 1.

---

## Execution roadmap

Phases keep **fixed numbers** (0–21, plus **20** = final consolidation) so log IDs
stay stable. Run them in the **canonical order** below — not numeric order (e.g.
**21** before **20**).

### Canonical sequence

```text
0 → 1 → 2 → 3 → 11 → 4 → 5 → 18 → 6 → 7 → 8 → 9 → 10 → 17 → 21 → 14 → 12 → 13 → 15 → 16 → 19 → 20
```

**Optional:** **O1** after **1** (maintainer playbook) or anytime before GA.

### Groups (why this order)

| Group | Phases | Purpose | Depends on |
|-------|--------|---------|------------|
| **A — Map & package** | 0, 1 | Scope, customer vs maintainer paths, pub.dev ship shape | — |
| **B — Plugin contract** | 2, 3, 11 | Dart API, channel protocol, example as integrator truth | A |
| **C — Security & trust** | 4, 5, 18 | License crypto, card data/PCI, adversarial misuse | B |
| **D — Customer native path** | 6, 7 | Maven Android + closed iOS XCFramework (not local repos) | B, C |
| **E — Native SDK (maintainer)** | 8, 9, 10 | iOS↔Android parity, then per-platform clean architecture | D |
| **F — Docs & commercial** | 17, 21, 14 | Integrator docs, Paddle/Payoneer + license product, third-party notices | C, B; **21** needs **4** + **17** |
| **G — Quality bar** | 12, 13, 15, 16, 19 | Tests, lint, perf, a11y, manual QA script | D–F (most context) |
| **H — Ship decision** | 20 | Dedupe log, roadmap, go/no-go | All groups (or all **P0**-relevant phases) |

### Parallel runs (save time)

| Window | Run together | Same workspace? |
|--------|----------------|-----------------|
| After Group C | **6** (iOS) + **7** (Android) | lens24f only; Maven path for 7 |
| After **8** | **9** (lens24i) + **10** (lens24a) | Three-repo workspace |
| Late Group G | **15** + **16** | Any |

Do **not** parallelize **4** with **21** — finish **4** first; **21** builds on it.

### Milestones (suggested gates)

| Gate | After | Goal |
|------|--------|------|
| **M1 — Contract frozen** | Group B (through 11) | API + channel + example aligned; doc anchors exist |
| **M2 — Trust** | Group C (through 18) | No P0 license bypass or card-data logging gaps |
| **M3 — Integrator path** | Group D (6, 7) | Clean-machine build: Maven + lens24f-ios only |
| **M4 — Ready to sell** | Group F (through 21) | Commercial story matches code; sales checklist |
| **M5 — RC** | Group G (through 19) | Tests + QA script; lint clean on plugin surfaces |
| **GA** | **20** | Explicit go/no-go |

### Model tier by group

| Group | Default tier |
|-------|----------------|
| A, B | B (0 = A) |
| C, D, E, F | A (13, 16 = C) |
| G | B/C mix |
| H | A |

### Quick tips

- **Fix P0 in Agent mode** before starting the next **group** when M1–M3 failed.
- **Phase 13** stays late so refactors from earlier groups are settled.
- **Phase 19** last in Group G so the QA script reflects final behavior.
- **Phase 20** only with a populated `AUDIT_LOG.md`.

### Phase index (numeric — for lookup only)

| Phase | Title | Group |
|-------|--------|-------|
| 0 | Scope and dependency graph | A |
| 1 | Release and packaging | A |
| 2 | Public Dart API | B |
| 3 | Method channel contract | B |
| 11 | Example app & integrator UX | B |
| 4 | License cryptography | C |
| 5 | Card data, PCI, privacy | C |
| 18 | Threat modeling (misuse) | C |
| 6 | iOS shim & binary distribution | D |
| 7 | Android shim & Maven | D |
| 8 | Cross-platform parity | E |
| 9 | Native clean architecture (iOS) | E |
| 10 | Native clean architecture (Android) | E |
| 17 | Documentation coherence | F |
| 21 | License product & commercial sales | F |
| 14 | Dependencies & supply chain | F |
| 12 | Testing strategy | G |
| 13 | Static analysis & style | G |
| 15 | Performance budgets | G |
| 16 | Accessibility & localization | G |
| 19 | Manual QA script | G |
| 20 | Consolidation & roadmap | H |
| O1 | Plugin develop & support *(optional)* | — |

---

## Group A — Map & package

## Phase 0 — Scope and dependency graph

**Tier:** A

```text
MODE: Plan only. Do not edit files.

Goal: Define audit scope and dependency graph for Lens24 Flutter plugin release.

Repos:
- lens24f: Flutter plugin + example + plugin native shims (android/, ios/)
- lens24i: iOS Lens24 SDK source + Lens24Example (maintainer / audit — not shipped to customers)
- lens24a: Android Lens24 SDK (sdk/, demo/) (maintainer / audit — customers use Maven)

Tasks:
1. Map how lens24f consumes native SDKs in **production**: Maven coordinate on Android; vendored XCFrameworks from lens24f-ios on iOS; method channel methods.
2. Map **maintainer-only** dev paths: lens24_include.gradle local `:lens24-sdk`, LENS24F_IOS_SOURCE=1, sibling repo layout — confirm they are optional and documented as maintainer-only.
3. List all public integration surfaces: Dart public API, Android manifest/permissions, iOS Info.plist keys, ProGuard, PrivacyInfo.xcprivacy.
4. Identify shared recognition logic paths (CrossPlatform in lens24i vs lens24a) for parity audits — note customers never compile those trees via the plugin.
5. Produce a mermaid diagram with two lanes: **Customer** (App → lens24f → Maven / XCFramework) vs **Maintainer dev** (optional local lens24a / lens24i).
6. Confirm ordered audit phases match doc/AUDIT_PLAN.md; note any repo-specific gaps.

Deliverable: Scope section + phase checklist with estimated effort (S/M/L).
Exit: Scope confirmed before Phase 1.
```

---

## Phase 1 — Release and packaging (lens24f)

**Tier:** B

```text
MODE: Plan. No code changes.

Goal: pub.dev and GitHub release readiness for lens24f (see pubspec.yaml version).

Focus paths:
- pubspec.yaml, LICENSE, CHANGELOG.md, README.md, doc/INTEGRATION.md
- .pubignore, analysis_options.yaml
- example/pubspec.yaml (must not leak secrets)

Checklist:
- pub.dev: description, homepage, repository, issue_tracker, documentation URL, license field (LicenseRef), topics, min SDK/flutter constraint realism
- CHANGELOG follows Keep a Changelog; version matches pubspec
- README promises match implementation (evaluation mode, commercial license, MIT Android SDK note)
- Example app is clearly non-production; license placeholders documented
- Breaking change policy for 0.x
- Whether example/ should be excluded from published package (pub layout)

Run (report outputs): `dart pub publish --dry-run` from lens24f root (if environment allows).

Deliverable: Release blockers table P0/P1/P2 + suggested version bump notes.
Exit: Zero P0 in packaging/metadata.
```

---

## Group B — Plugin contract

## Phase 2 — Public Dart API and plugin architecture (lens24f)

**Tier:** A

```text
MODE: Plan.

Goal: Clean architecture and Flutter plugin best practices for the Dart layer.

Read: lib/*.dart, test/*.dart, lib/lens24f_platform_interface.dart, lib/lens24f_method_channel.dart

Evaluate:
- Federated plugin pattern (platform interface vs method channel)
- Public API surface minimalism: options, results, errors — stable for semver
- Error model: typed failures vs string codes; parity with native `license_required`
- Async lifecycle: initLicense idempotency, scan cancellation, memory leaks from pending callbacks
- Thread/isolate assumptions
- Documentation comments on every public symbol (dart doc)
- Effective Dart + flutter_lints alignment (analysis_options.yaml)

Deliverable: API review + proposed API freeze list + deprecation strategy.
Exit: Documented contract for integrators matches doc/INTEGRATION.md.
```

---

## Phase 3 — Method channel and platform bridge contract

**Tier:** A

```text
MODE: Plan.

Goal: Single source of truth for Flutter ↔ native protocol.

Compare across:
- Dart: method names and argument maps
- android/src/main/kotlin/.../Lens24fPlugin.kt (+ license package)
- ios/lens24f/Sources/lens24f/Lens24fPlugin.swift, ScanCardViewController.swift
- example/integration_test/plugin_integration_test.dart
- example/ios/RunnerTests, android/src/test

Check:
- Method name drift (initLicense, scan, etc.)
- Argument keys and null handling identical on both platforms
- Error codes and user-visible messages consistency
- Threading: UI must run on main; camera on native side only
- PlatformView / Activity / UIViewController presentation and result delivery
- Behavior if scan invoked before initLicense

Deliverable: Protocol matrix (method × platform × test coverage × gap).
Exit: Every protocol row has test or documented gap with P0/P1 assigned.
```

---

## Phase 11 — Flutter example app and integrator UX

**Tier:** B

```text
MODE: Plan.

Goal: Example app teaches correct integration without misleading shortcuts.

Paths: example/lib/**, demo_home_page, plugin_guide_section, integration/example_lens24.dart

Check:
- License handling pattern safe to copy-paste
- Permission request flow
- Error UX mirrors production recommendations
- Widget tests / integration_test coverage gaps
- iOS Runner / Android manifest parity with doc

Deliverable: "Golden path" integration script (numbered steps) vs current UI gaps.
Exit: Golden path documented; P0 doc/UI mismatches logged.
```

---

## Group C — Security & trust

## Phase 4 — License and cryptography security

**Tier:** A

```text
MODE: Plan. Security-focused.

Goal: Offline license verification is sound; no bypass or key leakage.

Paths:
- tool/keys/license_public_key.dart, tool/license/
- android/.../Lens24LicenseVerifier.kt, Lens24LicenseGate.kt, tests
- ios/.../Lens24LicenseVerifier.swift, Lens24LicenseGate.swift, Lens24LicensePublicKey.swift
- test/license_token_test.dart, example/lib/integration/example_lens24.dart

Threat model (commercial / anti-piracy):
- Unpaid production use: bypass `initLicense`, patch Dart-only checks, or use plugin without valid `L24.1…` token
- Forged/expired/wrong-bundle-id tokens
- Evaluation mode abuse (watermark only vs hard limits; eval must not equal licensed production)
- Public key integrity (embedded hex); attacker swapping key in a forked plugin
- Clock skew / expiry parsing
- Logging of license strings or PII in debug builds
- **Enforcement location:** license gate and scan block must hold on **native** paths (Android + iOS bridge), not only Dart — open plugin source must not make bypass trivial
- **iOS binary path:** attacker substituting XCFramework, repointing pod to build from leaked sources, or using bridge without matching closed Lens24 binary

Deliverable: STRIDE-style table + P0 security findings.
Exit: No P0; P1 items have mitigation plan. (Doc, sales flow, LICENSE marketing — Phase 21.)
```

---

## Phase 5 — Card data, PCI, and privacy

**Tier:** A

```text
MODE: Plan.

Goal: Payment card scanning compliance posture (engineering controls, not legal advice).

Questions to answer with code evidence:
- What fields are returned (PAN, expiry, name, CVV)? CVV must not be stored/scanned if policy forbids it.
- Are frames/bitmap buffers retained after scan? Cleared in memory?
- Logging: NSLog, Log.d, Flutter debugPrint of card numbers?
- Network: any telemetry off-device? (expect none for offline SDK)
- Secure display: screenshot prevention on result screens?
- Data at rest: SharedPreferences, files, crash reports

Repos: lens24f example widgets (e.g. scan_result_panel), lens24i Lens24Result, lens24a scan intents/results.

Deliverable: Data flow diagram + retention table + integrator guidance gaps in INTEGRATION.md.
Exit: Outline for "integrator responsibilities" section to reduce PCI scope.
```

---

## Phase 18 — Threat modeling: integrator misuse

**Tier:** A

```text
MODE: Plan.

Goal: What integrators (or adversaries) can do wrong — including **circumventing
paid licensing** — and how the product responds.

Scenarios:
- Hard-coded license in repo; sharing one key across apps/bundle IDs
- Publishing an app store build with eval mode or no `initLicense`
- Forking open lens24f sources while swapping in unlicensed native binaries
- Calling scan from background isolate
- Multiple concurrent scans
- Wrong bundle id / applicationId
- ProGuard/R8 stripping license checks (Android)
- Redistributing lens24f-ios binaries outside license terms

Deliverable: Misuse catalog + hardening recommendations (docs vs code).
Exit: Top misuse scenarios covered in INTEGRATION.md outline or P1 tasks.
```

---

## Group D — Customer native integration

## Phase 6 — iOS plugin shim and binary distribution

**Tier:** A

```text
MODE: Plan.

Goal: iOS integration is reproducible, App Store compliant, maintainable — and
**preserves closed-distribution policy** (recognizer IP stays in vendored
XCFrameworks for customers; source-build path is maintainer-only).

Paths:
- lens24f: ios/lens24f.podspec, Package.swift, PrivacyInfo.xcprivacy, ios/BINARY_DISTRIBUTION.md, scripts/
- lens24i: Lens24/PrivacyInfo.xcprivacy, Lens24.xcframework, public headers Lens24.h

Check:
- Pod vs SPM story for plugin consumers
- Architectures (arm64), simulator vs device constraints
- Required Info.plist: camera usage description (example + doc for hosts)
- Apple Privacy Manifest required-reason APIs
- Vendored models: size, export compliance
- Version pinning between lens24f and lens24f-ios release tags
- Symbol visibility: minimal public API
- Customer path: `prepare_command` / vendored frameworks only — document that this is **intentional** (not a pub.dev packaging bug)
- Maintainer path: `LENS24F_IOS_SOURCE=1` and sibling lens24i — ensure docs do not encourage customers to rely on it for production
- What must never be published: Lens24 recognizer sources or unsigned “full SDK” drops that bypass licensing

Deliverable: iOS integrator checklist + maintainer release runbook gaps.
Exit: Customer can integrate with **lens24f + pod install + lens24f-ios** only (no lens24i clone). Maintainer path lens24i → XCFramework → publish documented separately.
```

---

## Phase 7 — Android plugin shim and Maven SDK

**Tier:** B

```text
MODE: Plan.

Goal: Android integration via Gradle/Maven is correct and shrinker-safe for
**customers** (Maven artifact only). Separately verify **maintainer** local SDK
override in `lens24_include.gradle` does not change customer behavior.

Paths:
- lens24f: android/build.gradle, lens24_include.gradle, Lens24.properties (if any), Lens24fPlugin.kt, manifest merges
- lens24a: sdk/build.gradle, publishing, ProGuard/R8 rules, demo/ (source of Maven artifact, not customer checkout)

Check:
- Default path when sibling lens24a is absent: resolves **Maven** `io.github.vlasentiy:lens24` (version in gradle.properties)
- `useLocal=false` / missing sdk forces Maven — matches CI and licensee machines
- Namespace, minSdk, compileSdk alignment with Flutter defaults
- Consumer ProGuard rules shipped?
- Permission model: CAMERA, features
- Activity/Fragment lifecycle for scan UI
- Maven coordinates match README and published artifact
- 16 KB page size / NDK / AGP compatibility (current Google requirements)

Run if possible: Gradle assemble/tests with **no** local lens24a (Maven path) and plugin android tests.

Deliverable: Android integrator checklist (Maven-only) + maintainer local-dev notes + R8 risk list.
Exit: No P0 on **customer** release build path (Maven).
```

---

## Group E — Native SDK (maintainer)

## Phase 8 — Cross-platform recognition parity (lens24i ↔ lens24a)

**Tier:** A

```text
MODE: Plan.

Goal: Same card semantics on iOS and Android (accuracy and API behavior).

Compare (public/crossplatform code; skip bulk vendor trees):
- lens24i: Lens24/CrossPlatform/Recognizer/*, CardRecognizer/Lens24.mm
- lens24a: sdk/src/main/cpp/crossplatform/CrossPlatform/Recognizer/*
- Public result types: Lens24Result.h vs Java/Kotlin result objects
- Model assets: prototxt/caffemodel pairing, gzip, missing files
- Torch/flash, edge detection, expiry/name pipelines

Deliverable: Parity matrix (feature × iOS × Android × notes) + drift risks (forked copies).
Exit: Intentional differences documented; unintentional drift flagged P1+.
```

---

## Phase 9 — Native SDK clean architecture (lens24i)

**Tier:** A

```text
MODE: Plan.

Goal: Maintainability of iOS SDK excluding third-party vendored code.

Scope: Lens24/** excluding Vendors/GPUImage and bulk Caffe unless boundaries touch them.

Evaluate:
- Layering: UI (WO* views) vs CardRecognizer vs CrossPlatform vs public API
- Obj-C++ / Swift interop boundaries
- Memory management (CVPixelBuffer, GPUImage pipeline)
- Singletons vs injectable services (e.g. ServiceContainer.h)
- Lens24Example as integration reference

Deliverable: Top ~15 refactor themes (no implementation) ranked by risk.
Exit: Themes mapped to P1/P2 in audit log.
```

---

## Phase 10 — Native SDK clean architecture (lens24a)

**Tier:** A

```text
MODE: Plan.

Goal: Android SDK structure and JNI safety.

Scope: sdk/src/main/java/lens24/**, jniImpl, CrossPlatform — skip eigen/opencv bulk.

Evaluate:
- UI layer vs recognition core boundary
- JNI exception handling, global ref leaks
- Threading: camera callbacks vs UI
- Public API stability (ScanCardIntent, fragments)
- demo/ as integration reference quality

Deliverable: Top ~15 refactor themes (no implementation) ranked by risk.
Exit: Themes mapped to P1/P2 in audit log.
```

---

## Group F — Docs & commercial

## Phase 17 — Documentation coherence

**Tier:** B

```text
MODE: Plan.

Goal: Single truth across README, INTEGRATION.md, CHANGELOG, example in-app guide, lens24i/lens24a READMEs.

Method: Cross-link every integrator step to implementing code; flag stale commands (pod URLs, Maven pins). **Reject** any integrator doc that requires cloning lens24i or lens24a — only optional maintainer sections may mention local paths (`lens24_include.gradle`, `LENS24F_IOS_SOURCE`, BINARY_DISTRIBUTION).

Deliverable: Doc defect list + proposed TOC for INTEGRATION.md revisions.
Exit: Every integration step in INTEGRATION.md has a verified code/doc anchor or P1 gap. (Commercial licensing & checkout — Phase 21.)
```

---

## Phase 21 — License product, documentation, and commercial sales

**Tier:** A (legal/commercial judgment — Plan outputs recommendations, not legal advice)

```text
MODE: Plan. No code changes unless explicitly switching to Agent later.

Goal: End-to-end coherence of **what you sell**, **how customers buy**, **what
they receive** (license token + docs), and **how that matches runtime behavior**
— distinct from Phase 4 (crypto/tamper) and Phase 17 (doc/code link audit).

Read:
- LICENSE, README.md, CHANGELOG.md, doc/INTEGRATION.md (Commercial licensing, sales contact)
- Dart/native license gates: initLicense, evaluation mode, trial watermark, bundle/applicationId binding
- tool/license/ (token format, issuance assumptions — no private keys in repo)

Commercial sales & fulfillment (planned stack: e.g. Paddle and/or Payoneer):
- Purchase flow: who can buy (individual vs company), regions, tax/VAT, invoices
- Payment provider choice: Paddle (merchant of record, tax) vs Payoneer (payouts) — roles if using both
- After payment: manual vs automated delivery of `L24.1…` token; SLA for key issuance
- What the customer gets in writing: LICENSE acceptance, bundle IDs covered, seat/app scope, renewal/expiry
- Refunds, chargebacks, and license revocation (expired token vs support disable)
- Enterprise quotes (INTEGRATION.md) vs self-serve — single consistent story on pub.dev and GitHub

License logic vs documentation:
- Every claim in README/INTEGRATION (eval mode, watermark, offline-only, no account) matches code on iOS/Android/Dart
- Evaluation vs production: limits documented and enforced consistently
- Integrator mistakes: committing keys, wrong bundle ID — covered in docs + example patterns
- pub.dev `license:` field (LicenseRef) vs human-readable LICENSE — no contradiction with “MIT Android SDK” note
- Support contact, licensing email, and future checkout URL placeholders aligned

Security & ops (business side):
- Where license **signing** keys live (never in git); who can mint tokens; audit trail of issued keys
- Mapping Paddle/Payoneer customer record → issued token metadata (app id, expiry, tier)
- GDPR/privacy for billing data vs offline SDK (no conflation)

Deliverable:
1. **License lifecycle diagram**: Discover → Evaluate → Purchase → Agreement → Token issued → initLicense → Production scan
2. **Claims matrix**: Marketing/doc claim × Code behavior × Gap severity
3. **Sales ops checklist**: Paddle/Payoneer (or chosen provider) setup gaps before public GA
4. **P0/P1** for contradictions that create legal or revenue leakage (e.g. docs imply free production use)

Exit: No P0 doc/code/commercial contradictions; explicit list of pre-GA tasks for payment + token fulfillment (even if checkout is post-v0.0.1).
Model tier: A
```

---

## Phase 14 — Dependencies, licenses, supply chain

**Tier:** B

```text
MODE: Plan.

Goal: Third-party compliance for commercial product.

Tasks:
- List licenses: commercial plugin, MIT Android SDK, GPUImage, Caffe, OpenCV, protobuf, etc.
- lens24f pub.dev transitive deps (should be minimal)
- SBOM outline for native binaries
- Qualitative CVE risk in old vendored libs
- Secrets in repo: signing keys, license private keys, stray `.asc` files — must not ship in git

Deliverable: THIRD_PARTY_NOTICES outline + explanation of pubspec `license:` for integrators.
Exit: No P0 secret or license contradiction.
```

---

## Group G — Quality bar

## Phase 12 — Testing strategy and coverage gaps

**Tier:** B

```text
MODE: Plan.

Goal: Test pyramid adequate for a security-sensitive plugin.

Inventory:
- lens24f: test/, android/src/test/, example/integration_test/, example/test/
- lens24i: XCTest if any
- lens24a: unit/instrumented tests

Evaluate:
- License verifier unit tests on all stacks (shared test vectors?)
- Method channel contract tests
- Golden tests for token parsing edge cases
- CI readiness — propose minimal GitHub Actions pipeline

Deliverable: Test gap matrix + prioritized test list (≤10 items).
Exit: P0 flows (license fail, scan success mock) have an automated coverage plan.
```

---

## Phase 13 — Static analysis, style, dead code

**Tier:** C

```text
MODE: Plan.

Goal: Consistent style without nitpicking vendored ML/CV trees.

Commands to run and summarize:
- lens24f: `dart analyze`, `dart format --set-exit-if-changed .`
- lens24f example: same
- lens24a: `./gradlew lint` (sdk module) if configured
- lens24i: xcodebuild warning inventory if feasible

Scope limits:
- Do NOT nitpick vendored Caffe/Eigen/OpenCV
- DO flag plugin and public SDK surfaces

Deliverable: Violations grouped by auto-fix vs manual; dead code list.
Exit: No P0 analyze failures on plugin Dart/Kotlin/Swift shims.
```

---

## Phase 15 — Performance and resource budgets

**Tier:** B

```text
MODE: Plan.

Goal: Realistic device expectations.

Analyze:
- Cold start: model load, first frame latency
- APK/IPA size from models
- Memory peaks during scan (Caffe + camera buffers)
- Battery/thermal: torch, continuous preview
- Flutter plugin overhead vs native-only demos

Deliverable: Budget table (metric × target × how to measure) + doc snippets for integrators.
Exit: At least one measurable benchmark method per critical metric.
```

---

## Phase 16 — Accessibility and localization

**Tier:** C

```text
MODE: Plan.

Goal: Scanner UI usable and localizable.

Check native scan screens and Flutter example strings:
- VoiceOver/TalkBack on controls and guidance
- Dynamic type / font scaling
- RTL layout risks
- Hard-coded English in production SDK paths

Deliverable: a11y/l10n gap list (SDK vs example-only fixes).
Exit: P0 a11y blockers on primary scan flow identified or waived with rationale.
```

---

## Phase 19 — Pre-release manual QA script

**Tier:** B

```text
MODE: Plan.

Goal: Executable manual test plan for release candidate.

Matrices:
- Devices: iPhone SE, notched iPhone, low-end Android, recent Android OS
- Flows: eval mode, valid license, expired, wrong bundle, deny camera, rotate, background mid-scan
- Apps: Flutter example, lens24i Example, lens24a demo

Format: Given/When/Then steps reusable in GitHub Release notes.

Deliverable: QA checklist markdown ready to paste into release.
Exit: Full matrix covers iOS + Android + Flutter plugin entry points.
```

---

## Group H — Ship decision

## Phase 20 — Consolidation and remediation roadmap

**Tier:** A

```text
MODE: Plan.

Goal: Merge all audit log entries into one release decision.

Input: Paste full audit log (AUDIT_LOG.md).

Tasks:
1. Deduplicate findings; re-score severity.
2. Group epics: Security, API, iOS binary, Android Gradle, Docs, Tests, Tech debt, **Commercial/GTM (Phase 21)**.
3. Propose gates: RC1 (P0=0), GA (P0=0, P1≤ agreed threshold).
4. Suggest PR slicing (~400 LOC per PR where possible).
5. Order Agent-mode fix sessions.

Deliverable: Remediation roadmap + go/no-go recommendation.
Exit: Explicit ship/no-ship with conditions.
```

---

## Optional phases

Run when useful — not required for every release. Findings still go in `AUDIT_LOG.md` (use phase IDs **O1**, **O2**, …). **Suggested:** run **O1** right after Group **A** (phases 0–1).

### Phase O1 — Flutter plugin development and long-term support

**Tier:** B

```text
MODE: Plan.

Goal: Practical advice to **develop, release, and support** lens24f as a
commercial federated plugin — beyond this one audit.

Topics to cover (actionable recommendations, not generic Flutter tutorials):
- Repo layout: plugin package vs example app; what ships on pub.dev; .pubignore
- Versioning: semver for Dart API; lockstep with lens24 Maven version, lens24f-ios tag, podspec version
- Breaking change policy: changelog, migration snippets, `@Deprecated` on Dart API
- Native release train: when to publish Maven / lens24f-ios / pub.dev (order of operations)
- CI matrix: analyze, unit tests, dry-run publish, optional Maven-only Android build without lens24a
- Issue hygiene: GitHub templates (bug: include platform, plugin version, license type eval/paid), SECURITY.md
- Support boundaries: what you fix vs integrator app bugs; camera permissions, ProGuard, flavor bundle IDs
- Federated plugin maintenance: platform interface, method channel stability, integration_test in example
- pub.dev quality: description, screenshots, example, scores — without exposing paid keys
- Long-term: Flutter SDK upgrades, AGP/Xcode minimum bumps, communicating to licensees

Deliverable: “Plugin maintainer handbook” outline (10–15 sections) + prioritized backlog for tooling/docs.
Exit: Handbook outline is specific to lens24f (Maven + XCFramework + commercial license), not boilerplate.
```

### Optional deep dives (technical)

Run when earlier phases flag **P0** or production incidents suggest it.

| Title | Trigger |
|-------|---------|
| GPUImage / camera pipeline (lens24i) | Crashes, memory, rotation bugs |
| JNI crash paths (lens24a) | Native crashes in production |
| Ed25519 test vector harmonization | License passes on one platform only |
| Re-run Phase 21 after choosing Paddle vs Payoneer | Checkout or fulfillment process decided |
| Agent: security review on diff | After sensitive fixes |
| Agent: Bugbot on branch | User-requested pre-merge review |

---

## After Plan: Agent mode handoff

Use a narrow prompt per epic, for example:

```text
Implement only P0 rows from audit log where Phase=4 and Status=open.
Minimal diff; match existing style; add/update tests for license verifier changes.
Do not commit unless I ask.
```

---

## Related links

- [Wave 2 audit plan (phases 22–35)](AUDIT_PLAN_2.md)
- [Wave 2 implementation roadmap](AUDIT_ROADMAP.md)
- [Integrating lens24f](INTEGRATION.md)
- [iOS binary distribution](../ios/BINARY_DISTRIBUTION.md)
- [Package README](../README.md)
