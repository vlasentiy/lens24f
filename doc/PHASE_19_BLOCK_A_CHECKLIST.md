# Phase 19 — Block A device QA checklist (lens24f `example`)

**Purpose:** RC1 customer-path sign-off per [AUDIT_LOG.md](AUDIT_LOG.md) Phase 19 block **A** and [REMEDIATION_NEXT_STEPS.md](REMEDIATION_NEXT_STEPS.md) Step 8.

**Tester:** ____________________  
**Date:** 2026-10-19  
**Git refs (fill after `git rev-parse --short HEAD` in each repo you built from):**

| Repo | Branch | Commit |
|------|--------|--------|
| lens24f | | |
| lens24f-ios tag (if used) | | `ios/Frameworks/.lens24f-ios-tag` → |
| lens24a / Maven lens24 version (Android) | | |

**Build labels (optional):** lens24f pub version ______ · example `versionName` ______

---

## RC1 gate reminder (do not confuse with “all flows green”)

| Condition | RC1 |
|-----------|-----|
| **P0 = 0** (incl. **P04-001** iOS gate in closed binary) | Required — **blocking** until closed in AUDIT_LOG |
| **P07-001** customer Maven path compiles | Required — **blocking** |
| **P06-001** fresh lens24f-ios XCFrameworks shipped | Required — **blocking** |
| **This checklist (P19-002 / block A)** | Required — **blocking** |

You can complete block A **before** RC1 flip if you are validating a WIP build; RC1 is **not** signed until P0 + P07-001 + P06-001 are resolved **and** block A passes.

---

## Prerequisites

- [ ] **Physical iPhone** (iOS 15+; no Simulator for current XCFrameworks — **P06-004**)
- [ ] **Android device(s):** at least one **API 33+**; optional low-end API 21–28
- [ ] Test payment card(s) in a controlled environment; **do not** paste full PAN in this file or tickets
- [ ] Licenses minted for example IDs (below)
- [ ] From repo root: `cd example && flutter pub get`
- [ ] iOS: `cd example/ios && pod install` (see [IOS_POD_INSTALL_CHECKLIST.md](IOS_POD_INSTALL_CHECKLIST.md) if frameworks were refreshed)

### Example app IDs (license must match)

| Platform | ID |
|----------|-----|
| Android `applicationId` | `com.vlasentiy.lens24f_example` |
| iOS bundle | `com.vlasentiy.lens24fExample` |

### Mint licenses (maintainer machine only)

```bash
cd /path/to/lens24f

# Licensed runs — one token per platform ID (or both in one token if your issuer supports it):
dart run tool/issue_license.dart \
  --android com.vlasentiy.lens24f_example \
  --ios com.vlasentiy.lens24fExample

# Negative fixtures (P19-004):
dart run tool/issue_license.dart --android com.wrong.app.id   # wrong applicationId
dart run tool/issue_license.dart --ios com.wrong.bundle       # wrong bundle
# Expired: use issuer flags documented in `dart run tool/issue_license.dart --help`
```

Keep tokens in shell history / password manager — **not** in git.

---

## Setup commands (run from `lens24f/example`)

### Android — evaluation (F1)

```bash
flutter run -d <android_device_id>
# No --dart-define=LENS24_LICENSE
```

### Android — licensed (F2)

```bash
flutter run -d <android_device_id> \
  --dart-define=LENS24_LICENSE='L24.1....'
```

### iOS — evaluation (F1)

```bash
flutter run -d <iphone_device_id>
# No --dart-define=LENS24_LICENSE
```

### iOS — licensed (F2)

```bash
flutter run -d <iphone_device_id> \
  --dart-define=LENS24_LICENSE='L24.1....'
```

### Release smoke — Android F14 (**P19-007**)

```bash
flutter build apk --release \
  --dart-define=LENS24_LICENSE='L24.1....'
# Install build/app/outputs/flutter-apk/app-release.apk; cold start + one licensed scan
```

### Release smoke — iOS (optional for RC1 paste block)

Archive / install via Xcode or `flutter build ipa` with your signing setup; one licensed scan on device.

---

## Device matrix (minimum)

| Profile | OS | Block A done? | Device name / model |
|---------|-----|---------------|---------------------|
| iPhone SE class (or smallest) | iOS 15+ physical | [ ] | |
| Notched iPhone | iOS 15+ physical | [ ] | |
| Low-end Android (≤3 GB class) | API 21–28 if available | [ ] | |
| Recent Android | API 33+ **required** | [ ] | |

---

## Block A flows — Flutter `example`

For each row: **Pass** / **Fail** / **Skip** · **Notes** (error code, screenshot ref, build flavor).

| ID | Flow | Steps (Given / When / Then) | Android | iOS | Notes |
|----|------|-----------------------------|---------|-----|-------|
| **F1** | Evaluation | Omit `LENS24_LICENSE`. Open app → scan. | [ ] | [ ] | Expect eval watermark; trial/limit per INTEGRATION §3 |
| **F2** | Licensed | `--dart-define=LENS24_LICENSE=…` matching app id. Init OK → scan. | [ ] | [ ] | `CardScanSuccess`; plausible PAN/expiry; **no** watermark |
| **F3** | Invalid init | Pass malformed license string (edit dart-define or in-app if exposed). | [ ] | [ ] | UI shows init error; `invalid_license` |
| **F4** | License at scan | Eval/trial exhausted or scan without valid license when required. | [ ] | [ ] | `CardScanFailure` with `code == license_required` |
| **F5** | Wrong app id | Token for different bundle/`applicationId` than Runner. | [ ] | [ ] | `invalid_license` or scan license failure |
| **F6** | Expired token | Use expired minted token (optional if F5 done). | [ ] | [ ] | Rejected at init or scan |
| **F7** | Camera deny | Deny camera on first system prompt → scan. | [ ] | [ ] | Record **actual** `CardScanFailure.code` (`camera_permission_denied` expected per INTEGRATION; note if `scan_failed`) |
| **F8** | Rotate mid-scan | During active scan UI, rotate device. | [ ] | [ ] | UI recovers or cancel; **second scan works** without restart (**P03-001**) |
| **F9** | Background mid-scan | Home / app switch during scan; return. | [ ] | [ ] | No permanent `already_scanning`; retry scan (**P03-001**) |
| **F10** | Cancel / back | Back or cancel on scan UI. | [ ] | [ ] | `CardScanCancelled` or documented cancel message |
| **F11** | Manual input | Tap manual entry if shown. | [ ] | [ ] | `CardScanManualInput` (optional) |
| **F12** | Low-light / torch | Dark scene; wait for torch. | [ ] | [ ] | Optional — **P15-006** |
| **F13** | TalkBack / VoiceOver | Enable a11y; focus back, torch, manual. | [ ] | [ ] | Optional — Phase 16 chrome checklist |
| **F14** | Release APK | Install release APK; licensed cold start + scan. | [ ] | n/a | **P19-007** |

### Optional perf spot-check (**P19-009**, non-blocking)

| Metric | Android | iOS | Notes |
|--------|---------|-----|-------|
| Time tap Scan → live preview (first deploy) | | | |
| 60s sustained preview (warm, no kill) | | | |

---

## Open findings — acceptable vs blocking for **this** session

| ID | Severity | Block RC1 sign-off? | What to do on device |
|----|----------|---------------------|----------------------|
| **P04-001** | **P0** | **Yes — RC1 blocked** until moved into closed `Lens24` binary and AUDIT_LOG status closed | Still test F1/F2; note watermark/gate behavior; **do not** mark RC1 done while P0 open |
| **P07-001** | P1 (RC1 epic) | **Yes — RC1 blocked** until Maven customer path compiles + pin updated | Android build must use customer path you intend to ship (`useLocal=false` mindset) |
| **P06-001** | P1 (RC1 epic) | **Yes — RC1 blocked** until lens24f-ios republish matches bridge fixes | Confirm `ios/Frameworks/.lens24f-ios-tag` matches what you tested |
| **P03-001** | P1 | **No for RC1** per Phase 20 (fix or defer with risk); **must fix before GA** | **F8–F9 are the regression test** — any stuck scan = fail row + file issue |
| **P03-002** | P1 | **No for RC1**; GA accountability | **F7** — record observed error code and UX |

---

## RC1 sign-off (customer path)

Complete only when **all** are true:

- [ ] P0 = 0 in [AUDIT_LOG.md](AUDIT_LOG.md) (especially **P04-001** closed)
- [ ] **P07-001** resolved (Maven + plugin compile on customer settings)
- [ ] **P06-001** resolved (lens24f-ios binaries republished and pinned)
- [ ] Block **A** required rows **Pass** on matrix devices (F1, F2, F7, F8, F9, F10, F14 on Android; F1, F2, F7, F8, F9, F10 on iOS)
- [ ] No new **P0** regressions from this build

**Sign-off**

| Role | Name | Date | Verdict |
|------|------|------|---------|
| Tester | | | Pass / Fail |
| Maintainer | | | RC1 approved / not approved |

**Summary (2–5 sentences for release notes):**

_______________________________________________________________________________

_______________________________________________________________________________

---

## Paste into GitHub Release (after you push)

```text
## Manual QA (lens24f RC)

Devices: iPhone (physical) ___, Android ___ (API ___).
Build: lens24f @ ______ · lens24f-ios ______ · lens24 Maven ______

- [ ] Flutter example — evaluation scan (no license)
- [ ] Flutter example — licensed scan (`LENS24_LICENSE` matches app id)
- [ ] Flutter example — invalid / wrong-bundle license rejected
- [ ] Flutter example — release APK smoke scan
- [ ] Camera deny + cancel/back paths OK
- [ ] Rotate / background mid-scan — no stuck scanner
- [ ] (Maintainer) lens24a demo + Lens24Example if native SDK changed
- [ ] TalkBack or VoiceOver smoke (optional)

Known open at audit consolidation: P04-001; P03-001 edge cases — update this line to match AUDIT_LOG at release time.
```

---

*Aligned with AUDIT_LOG Phase 19 block A. Fill locally; commit only if you want the record in-repo.*
