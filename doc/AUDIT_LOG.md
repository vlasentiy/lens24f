# Lens24 pre-release audit log

| ID | Phase | Severity | Repo | Location | Finding | Recommendation | Status |
|----|-------|----------|------|----------|---------|----------------|--------|
| P00-001 | 0 | P0 | lens24f | `.pubignore` / publish | When `.pubignore` exists, pub does not apply root `.gitignore`; local files including `tool/keys/ed25519_private.hex` could be uploaded on `dart pub publish`. | Mirror secret/maintainer paths in `.pubignore`; verify with `dart pub publish --dry-run`. | fixed |
| P00-002 | 0 | P0 | lens24f | `ios/lens24f/Package.swift` | SPM path depends on `../../../../ios/lens24i`; Flutter SPM plugin mode may use this instead of CocoaPods, breaking customer builds and compiling bridge from source. | Align `Package.swift` with customer binary path or document/disable SPM for integrators; audit in Phase 6. | fixed |
| P00-003 | 0 | P0 | lens24f | `ios/lens24f.podspec` | Unverified whether CocoaPods runs `prepare_command` for `:path` pods (Flutter symlinks); local `ios/Frameworks/` may mask missing clone on clean machines. | Clean-machine `pod install` without prebuilt Frameworks; confirm in Phase 6. | fixed |
| P00-004 | 0 | P0 | lens24f | `pubspec.yaml` URLs / lens24f-ios | `vlasentiy/lens24f` and `vlasentiy/lens24f-ios` were not anonymously reachable at audit time; customer `pod install` and doc links would fail if still private at GA. | Make repos public or update distribution before release; re-check in Phases 1 and 6. | fixed |
| P00-005 | 0 | P1 | lens24f | `ios/Frameworks/*.xcframework` | Vendored `Lens24` / `lens24f` XCFrameworks lack `PrivacyInfo.xcprivacy` while INTEGRATION.md §4 claims they ship manifests. | Add manifests to binaries or correct docs; Phase 6. | mitigated |
| P00-006 | 0 | P1 | lens24i, lens24a | `CrossPlatform/` | iOS and Android CrossPlatform trees differ in all 55 compared files (not whitespace-only), including API renames (`Lens24Mode` vs `Lens24RecognizerMode`). | Parity matrix and drift policy in Phase 8. | mitigated |
| P00-007 | 0 | P1 | lens24a, product | Threat model | Public MIT `vlasentiy/Lens24` includes C++ recognizer core and model assets; closed iOS binary mainly protects UI/bridge packaging. | Document in license/crypto and commercial phases (4, 18, 21). | open |
| P00-008 | 0 | P2 | lens24f | `android/build.gradle` | JitPack repository in `allprojects` with no clear dependency need. | Remove if unused; Phase 7 / 14. | fixed |
| P00-009 | 0 | P2 | lens24f, lens24i, lens24a | CI | No `.github/` workflows in any of the three repos at audit time. | Add minimal CI in Phase 12 / O1. | open |
| P00-010 | 0 | P2 | lens24f | `doc/AUDIT_*.md` | Audit plan/log would ship on pub.dev unless excluded. | Add `doc/AUDIT_*.md` to `.pubignore`; Phase 1. | fixed |
| P01-001 | 1 | P1 | lens24f | `CHANGELOG.md` / `pubspec.yaml` | `version: 0.0.1` while **Unreleased** documents a **Breaking** removal of `getPlatformVersion()`; first pub.dev release will not match changelog semantics (Keep a Changelog). | Before publish: either move breaking note into `0.0.1` if never shipped, or bump to `0.0.2` (+ podspec) and release that version. | fixed |
| P01-002 | 1 | P1 | lens24f | `lib/lens24f.dart` | Public dartdoc on `init` says evaluation trial/watermark enforced “in a later release”; README, CHANGELOG, and native gates already implement eval mode. | Update dartdoc to match shipped behavior (Phase 2 may bundle API doc pass). | fixed |
| P01-003 | 1 | P2 | lens24f | `pubspec.yaml` | `flutter: '>=3.3.0'` is far below `sdk: ^3.10.9` used in development; wide floor is untested for plugin + lints. | Tighten to a tested minimum (e.g. match Flutter version used in CI) or document supported range in README. | open |
| P01-004 | 1 | P2 | lens24f | `.pubignore` | `dart pub publish --dry-run` still includes `lens24f.iml` (IDE project file). | Add `*.iml` to `.pubignore`. | fixed |
| P01-005 | 1 | P2 | lens24f | `README.md` / `CHANGELOG.md` | No explicit **0.x semver / breaking-change policy** for integrators (pub.dev best practice for pre-1.0). | Add short policy: 0.x may break; pin `ref:` / version; breaking changes in CHANGELOG. | fixed |
| P01-006 | 1 | P2 | lens24f | `pubspec.yaml` | No `screenshots` / pub.dev listing assets (optional quality, not blocking). | Add scanner UI screenshots before marketing GA. | open |
| P01-007 | 1 | P2 | lens24f | `example/ios/Podfile.lock` | Published plugin tarball includes example `Podfile.lock` (local pod resolution churn; no secrets found). | Consider `.pubignore` for `example/ios/Podfile.lock` or regenerate before each release. | open |
| P01-008 | 1 | P1 | lens24f | `doc/INTEGRATION.md` | Intro claimed package is on pub.dev; `https://pub.dev/api/packages/lens24f` returned 404 (pre-publish). | Use pre-publish wording until first `dart pub publish`; link Git + planned pub.dev. | fixed |
| P02-001 | 2 | P1 | lens24f | `doc/INTEGRATION.md` §3 | Sample used `success.imageBytes`; API is `success.card.cardImageBase64`. | Fix integrator doc. | fixed |
| P02-002 | 2 | P1 | lens24f | `doc/INTEGRATION.md` §3 | Sample `switch` omitted `CardScanManualInput`. | Add case and guidance. | fixed |
| P02-003 | 2 | P1 | lens24f | `lib/lens24f_method_channel.dart` | `license_required` and `scan_failed` both mapped to `CardScanFailure` with only `message`. | Add `CardScanFailure.code` from native error codes. | fixed |
| P02-004 | 2 | P2 | lens24f | `lib/lens24f.dart` | `init` is static; `scan` uses `Lens24f()` instance. | Document pattern in INTEGRATION; unify only if breaking change accepted. | fixed |
| P02-005 | 2 | P2 | lens24f | `lib/scanned_card.dart` | `ScannedCard.fromMap` uses unchecked casts. | Harden in Phase 3 / channel layer. | open |
| P02-006 | 2 | P2 | lens24f | `doc/INTEGRATION.md` | No note that `init`/`scan` require the main isolate (method channel). | Document in INTEGRATION. | fixed |
| P02-007 | 2 | P2 | lens24f | `test/` | Missing tests for `invalid_license`, setup rethrows, null scan map. | Add in Phase 12. | fixed |
| P03-001 | 3 | P1 | lens24f | `ios/.../Lens24fPlugin.swift` | If scanner presentation fails or VC dismissed without `finish`, `pendingResult` never completes; later scans return `already_scanning`. | Fix in Swift bridge + republish lens24f-ios XCFramework (deferred). (2026-10-19: lens24f `c2af609`; confirm Phase 19 F8–F9.) | mitigated |
| P03-002 | 3 | P1 | lens24f | Native scan path | Camera permission denial: iOS `scan_failed` with message; Android generic `scan_failed`. No dedicated code for Settings UX. | New error code + Dart mapping before native (deferred). (2026-10-19: lens24f `7495835` `camera_permission_denied`; confirm F7.) | mitigated |
| P03-003 | 3 | P1 | lens24f | `test/lens24f_method_channel_test.dart` | No test pinned `scanCard` wire argument keys. | Add Dart tests (Phase 3 handoff). | fixed |
| P03-004 | 3 | P1 | lens24f | `initLicense` / `invalid_license` | Native invalid-license path lacked Dart/iOS/integration coverage. | Add tests (Phase 3 handoff); signed valid token → Phase 4. | fixed |
| P03-005 | 3 | P2 | lens24f | `doc/INTEGRATION.md` | Scan without prior `init` runs evaluation mode; failed `init` leaves previous license state. | Document in INTEGRATION §3. | fixed |
| P03-006 | 3 | P2 | lens24f | Native UI options | Null `toolbarTitle`: empty (Android) vs "Scan card" (iOS); whitespace hints hidden on iOS, shown on Android. | Align or document in Phase 17. | open |
| P03-007 | 3 | P2 | lens24f | Error messages | `manual_input` uses message "Card scan was cancelled." on both platforms. | Optional message tweak in native (breaking for string matchers). | open |
| P03-008 | 3 | P2 | lens24f | `no_activity` | iOS uses same code when no presenter VC (not strictly missing Activity). | Document platform meaning in INTEGRATION. | fixed |
| P03-009 | 3 | P2 | lens24f | License state | One plugin instance per Flutter engine; add-to-app must forward Activity results on Android. | Document in INTEGRATION. | fixed |
| P03-010 | 3 | P2 | lens24f | `Lens24fPlugin.kt` | `onDetachedFromEngine` does not complete pending scan with error. | Complete pending result on detach (backlog). | open |
| P03-011 | 3 | P2 | lens24f | Native tests | Activity-result / scan outcome mapping not unit-tested on Kotlin/Swift. | Robolectric or Phase 19 QA. | open |
| P03-012 | 3 | P2 | lens24f | `RunnerTests.swift` | `@testable import lens24f` requires `LENS24F_IOS_SOURCE=1` (vendored binary path). | Document in test file header. | fixed |
| P03-013 | 3 | P2 | lens24f | `lens24f_method_channel.dart` | Unrecognized native error codes rethrow to Dart; new codes need Dart mapping first. | Process for wire changes in INTEGRATION. | fixed |
| P11-001 | 11 | P1 | lens24f | `example/.../demo_home_page.dart` | Scan disabled when `init` fails (`_canScan` requires `_initError == null`); contradicts INTEGRATION §3 (failed `init` does not block `scan`; native gate at scan time). | Align example with docs or document intentional stricter demo policy. | fixed |
| P11-002 | 11 | P1 | lens24f | `license_section.dart`, `plugin_guide_section.dart` | In-app `DemoCodeBlock` snippets use `String.fromEnvironment('LENS24_LICENSE')` without empty-string guard; runtime uses `exampleLens24License()` correctly. | Match snippets to `example_lens24.dart` pattern. | fixed |
| P11-003 | 11 | P1 | lens24f | `integration/example_lens24.dart` | `presentScanResult` ignores `CardScanFailure.code` (`license_required` vs `scan_failed`). | Branch on `code` in example + guide. | fixed |
| P11-004 | 11 | P2 | lens24f | `plugin_guide_section.dart` | Scan snippet omits `options` and `CardScanFailure(:final code, :final message)`. | Update guide snippets. | fixed |
| P11-005 | 11 | P2 | lens24f | `example/test`, `integration_test` | Widget test is smoke-only; integration tests cover `init` only—not golden-path UI or `presentScanResult`. | Add example tests in remediate or Phase 12. | fixed |
| P11-006 | 11 | P2 | lens24f | Example guide, INTEGRATION §5 | Android `CAMERA` comes from SDK manifest merge; example `AndroidManifest.xml` has no `uses-permission`; not explained in guide or §5. | Document merge behavior for integrators. | fixed |
| P11-007 | 11 | P2 | lens24f | `example_lens24.dart` | Example does not note native `manual_input` message matches cancel text (see P03-007). | Clarify in guide or remediate pass. | fixed |
| P04-001 | 4 | P0 | lens24f, lens24i | iOS bridge + `Lens24.xcframework` | License gate and eval watermark live only in public Swift (`Lens24LicenseGate`, `ScanCardViewController`); closed recognizer has no token check. `LENS24F_IOS_SOURCE=1` compiles editable gate against vendored binary. | Move verify + watermark into closed XCFramework; remove gate from public/pub; rebuild lens24f-ios. (2026-10-19: lens24f `18ec562`, lens24i `0fd873a`; no gate in pub Swift; RC1 needs Phase 19 F1/F2 on device.) | mitigated |
| P04-002 | 4 | P1 | lens24f | `doc/INTEGRATION.md` §7, AUDIT_PLAN | Claims protection is strongest on iOS (closed binaries); enforcement is in open bridge until P04-001 fixed. | Reword to honest-use on both platforms until binary gate ships. | fixed |
| P04-003 | 4 | P1 | lens24f, lens24a | Android path | Plugin Kotlin + MIT Maven SDK allow bypass (`setWatermarkEnabled(false)`, fork gate). Relates P00-007. | Product sign-off as accepted risk; Phase 21 terms. | mitigated |
| P04-004 | 4 | P1 | lens24f | `Lens24LicenseVerifierTest.kt` | JVM unit test hits `android.util.Base64 not mocked`; valid native verify path untested on Android JVM. | Tink `subtle.Base64` or Robolectric + `org.json` on test classpath. | fixed |
| P04-005 | 4 | P1 | lens24f | Native + Dart tests | No shared signed fixture proving Dart-minted token verifies on Kotlin/Swift (P03 matrix gap). | Test keypair fixture; injectable public key in verifiers for tests. | fixed |
| P04-006 | 4 | P1 | lens24f | Issuer + Swift verifier | App-id regex rejects hyphenated iOS bundle ids (`com.my-company.app`). | iOS-specific pattern allowing `-`; keep Android rule. | fixed |
| P04-007 | 4 | P1 | lens24f | `tool/keys/` | Signing seed in repo tree (gitignored); workspace tools can read; no rotation runbook. | Key outside repo; encrypted backup; rotation process. | mitigated |
| P04-008 | 4 | P2 | lens24f | Trial / expiry | Android trial in SharedPreferences (clear data resets); clock rollback extends trial / delays expiry. | Deny negative elapsed; last-seen time high-water mark. | fixed |
| P04-009 | 4 | P2 | lens24f | `Lens24TrialKeychain` | `SecItemAdd` status ignored; failed write → fresh trial each scan. | Fail closed or fallback when Keychain write fails. | fixed |
| P04-010 | 4 | P2 | lens24f | Verifiers | Wrong-platform token (iOS-only on Android, etc.) returns `MALFORMED` not mismatch. | Clear error mapping for missing platform claim. | fixed |
| P04-011 | 4 | P2 | lens24f | Token format `L24.1` | No `kid`; key rotation revokes all outstanding tokens; no offline revocation. | `L24.2` + key list; default expiring licenses (Phase 21). | mitigated |
| P04-012 | 4 | P2 | lens24f | iOS watermark | Eval watermark is removable `UILabel` overlay. | Render inside recognizer (P04-001 epic). (2026-10-19: watermark in Lens24 SDK `0fd873a`/`4757c56`.) | mitigated |
| P04-013 | 4 | P2 | lens24f | `init` / scan | `applicationIdSuffix` or extension bundle mismatch at init → ignored init → silent trial. | Document; multi-id claims backlog. | fixed |
| P05-001 | 5 | P1 | lens24f | `doc/INTEGRATION.md` | No integrator-responsibilities / PCI posture section for PAN, images, logging, retention. | Add §7 card data + scope guidance (Phase 5 exit). | fixed |
| P05-002 | 5 | P2 | lens24a, lens24f | `CardImageCache` / `cacheDir` | SDK writes `lens24/card_image_*.jpg`; orphan if process dies before plugin reads result; JPEG also in Intent extras. | SDK cleanup on abandon; plugin sweeps stale files (mitigated in lens24f). | mitigated |
| P05-003 | 5 | P2 | lens24a | `Card.toString` | Redacts PAN but logs holder name + expiry if `toString` used in debug. | Redact or omit PII in `toString`. | open |
| P05-004 | 5 | P2 | lens24i | `Lens24Result.description` | Prints full PAN, name, expiry, image pointer in debug strings. | Redact in closed SDK release. | open |
| P05-005 | 5 | P2 | lens24f | iOS scanner UI | Live camera visible in app-switcher snapshot. | Opaque cover on resign active (bridge source; ship via lens24f-ios). | fixed |
| P05-006 | 5 | P2 | lens24a | `ScanCardActivity` | `FLAG_SECURE` only when `!BuildConfig.DEBUG` (debug SDK / local path). | Document; release Maven AAR has secure flag. | mitigated |
| P05-007 | 5 | P2 | lens24f | `ScannedCard` / channel | PAN and optional JPEG live in Dart heap until GC; no zeroization API. | Document; default `saveCardImage: false`. | mitigated |
| P05-008 | 5 | P2 | lens24f | example app | Demo shows full PAN and card image (educational). | Document as non-production pattern in INTEGRATION §7. | fixed |
| P18-001 | 18 | P1 | lens24f | `doc/INTEGRATION.md` §2 | Production sample used bare `fromEnvironment`; missing define → silent evaluation in store builds. | `kReleaseMode` guard + pre-release checklist; `licenseStatus()` API backlog. | mitigated |
| P18-002 | 18 | P2 | lens24f | Integrator hygiene | Hard-coded or committed license key in repo. | Docs + id binding limits blast radius; checklist item. | mitigated |
| P18-003 | 18 | P2 | lens24f | License binding | One key shared across multiple bundle ids / applicationIds. | `invalid_license` at init (Ed25519 claims). | mitigated |
| P18-004 | 18 | P2 | lens24f, lens24a, lens24i | Fork / bypass | Fork plugin Kotlin or MIT Android SDK; strip gate; iOS open bridge. | Honest-use + contract; P04-001, P04-003. | open |
| P18-005 | 18 | P2 | lens24f | Dart isolate | `scan` / `init` from background isolate. | Main isolate documented §2; channel fails off main. | mitigated |
| P18-006 | 18 | P2 | lens24f | Concurrency | Overlapping `scan` calls. | `already_scanning`; see P03-001 iOS hang edge case. | mitigated |
| P18-007 | 18 | P2 | lens24f | Android R8 | ProGuard strips `Lens24LicenseGate`. | Integrator runs `flutter build apk --release`; no extra plugin keep rules expected. | mitigated |
| P18-008 | 18 | P2 | lens24f, product | lens24f-ios | Redistribute XCFrameworks outside licensed apps. | LICENSE §2; enforcement Phase 21. | open |
| P18-009 | 18 | P2 | lens24f | Flavors / suffix | Release build uses key for wrong applicationId / bundle id. | Pre-release checklist; P04-013. | mitigated |
| P06-001 | 6 | P1 | lens24f, lens24f-ios | `lens24f.xcframework` v0.0.1 | Prebuilt bridge lacks Phase 4/5 Swift fixes until republish. | Bump version; publish new lens24f-ios tag (runbook). (2026-10-19: lens24f-ios `v0.0.2`, `.lens24f-ios-tag` matches.) | fixed |
| P06-002 | 6 | P1 | lens24f | `ios/lens24f.podspec` | Stale `Frameworks/` reused after plugin version bump. | `.lens24f-ios-tag` stamp in prepare_command. | fixed |
| P06-003 | 6 | P1 | lens24f | `publish_lens24f_ios.sh` | `git tag -f` / `push -f` mutates released binaries. | Refuse existing tags; `--force-retag` emergency only. | fixed |
| P06-004 | 6 | P1 | lens24i, lens24f-ios | XCFramework slices | Device-only `ios-arm64`; simulator builds fail; Lens24Sim not shipped. | Package simulator stub or document device-only (done in INTEGRATION). | open |
| P06-005 | 6 | P2 | lens24f | `PrivacyInfo.xcprivacy` | Manifest declared collected “other” data; none transmitted. | Empty collected types + FileTimestamp C617.1 for recognizer stack. | fixed |
| P06-006 | 6 | P2 | lens24f | `prepare_command` | No checksum on cloned lens24f-ios artifacts. | Phase 14 supply chain. | open |
| P06-007 | 6 | P2 | lens24f | `lens24f_privacy` | Possible duplicate privacy bundle (pod resource + xcframework). | Verify on next device build after republish. | open |
| P06-008 | 6 | P2 | lens24f | `doc/INTEGRATION.md` §4 | Missing simulator, SPM, prerequisites, size, export compliance. | INTEGRATION §4 expanded. | fixed |
| P06-009 | 6 | P2 | lens24f | pub package | Swift bridge + license gate sources ship on pub/git path. | P04-001 binary gate epic. (2026-10-19: license gate removed from pub Swift `18ec562`.) | mitigated |
| P07-001 | 7 | P1 | lens24f, lens24a | Maven `lens24:3.0.0` | Published artifact API behind plugin Kotlin (`CardImageCache`, `RESULT_CARD_IMAGE_URI`, watermark APIs); `useLocal=false` / customer path fails `:lens24f:compileDebugKotlin`. | Publish new lens24 Maven version; bump `lens24MavenVersion` in lens24f. (2026-10-19: lens24a `22c83c0`, lens24f `48abb39`; `:lens24f:compileDebugKotlin` OK with Maven `3.1.0`.) | fixed |
| P07-002 | 7 | P2 | lens24f | `example/android/settings.gradle.kts` | Example always applies `lens24_include.gradle` (local SDK when sibling lens24a exists). | Document maintainer-only; INTEGRATION §5 + BINARY_DISTRIBUTION. | mitigated |
| P07-003 | 7 | P2 | lens24f | `android/build.gradle` | Plugin `minSdk` 24 vs SDK `minSdk` 21 when built from lens24a. | Document effective floor API 24 in INTEGRATION §5. | fixed |
| P07-004 | 7 | P2 | lens24f | `android/build.gradle` | Plugin AAR has no `consumerProguardFiles` for license gate (SDK ships consumer rules only). | Release APK evidence (P18-007); optional plugin rules in Phase 14. | open |
| P07-005 | 7 | P2 | lens24f | `android/gradle.properties` | `lens24MavenVersion` only in plugin tree; customers pick up pin via lens24f release, not override. | Document in INTEGRATION §5 / BINARY_DISTRIBUTION. | fixed |
| P08-001 | 8 | P1 | lens24a | `NumberRecognizer::CheckSum` | Android first-digit whitelist is 2/4/5 only; iOS also accepts 6 and 9 (Discover, UnionPay, RuPay, Maestro, etc.). | Port iOS whitelist to lens24a; ship with **P07-001** Maven release. (2026-10-19: lens24a `89cad9c`; device scan confirmation pending.) | mitigated |
| P08-002 | 8 | P1 | lens24a | CrossPlatform recognizers | Android lacks iOS crash hardening: `.at()` in Caffe lists, unchecked date indices, missing `ValidateROI`, weak Caffe batch guards; worker exceptions → `std::terminate`. | Port iOS null/bounds/ROI guards. | open |
| P08-003 | 8 | P1 | lens24a | `RecognitionCore`, `RecognitionResult`, `TorchManager` | Android: `[this]` worker thread, unsynchronized `_edges`, non-atomic torch state, file-static date attempt counter, `SetRecognitionStatus` replaces flags (no mutex). | Port iOS snapshot, `shared_from_this`, atomics, mutex, OR status. | open |
| P08-004 | 8 | P1 | lens24a | `RecognitionCore::Recognize` | Android flow differs: card image only in Number\|Date branch; unconditional `RecognitionDidFinish(Name)`; no torch-off on idle; `Deploy()` is `void`. | Align callback order and semantics with iOS. | open |
| P08-005 | 8 | P1 | lens24i, lens24a | `DateRecognizer`, `NameRecognizer` | Date cascade: Android sorts by `levelWeights`; iOS truncates. Name: Android fixed `20×29` rect on `nameMat`; iOS uses `charSize` on `xLoc`. | Port Android date picker to iOS; port iOS name ROI to Android. | open |
| P08-006 | 8 | P1 | lens24i, lens24a | `NumberRecognizer::CheckSum` | Rule `first==2 && second!=2` accepts only **22xx** on both; rejects Mastercard 2-series **23–27** (and most Mir). | Fix BIN/IIN range on both platforms. (2026-10-19: lens24a `89cad9c`, lens24i `b636979`; device scan confirmation pending.) | mitigated |
| P08-007 | 8 | P1 | lens24i, lens24a, process | `CrossPlatform/` | Forked duplicate trees with no sync; root cause of P08-001–005. | Single shared core + CI diff gate (**P00-009**). | open |
| P08-008 | 8 | P2 | lens24i, lens24a, lens24f | Recognizer layout | 4×4 digit layout → 16-digit PAN only; no Amex (15), typical JCB/Diners, or 19-digit cards. | Document supported card scope (Phase 16). | open |
| P08-009 | 8 | P2 | lens24a | Camera pipeline | CameraX targets **1280×720** only (`FALLBACK_RULE_NONE`); fixed YV12 geometry in core vs iOS dynamic NV12 stride. | Device matrix (Phase 19) or dynamic geometry like iOS. | open |
| P08-010 | 8 | P2 | lens24i | `CaffeResources/*.caffemodel.gz` | iOS ships FP32 blobs (~2× gz size); Android FP16 `fp16_data` with identical decoded weights. | Adopt FP16 assets on iOS; ship with **P06-001** republish. | open |
| P08-011 | 8 | P2 | lens24i, lens24a | `CrossPlatform/` headers | iOS copy omits author copyright blocks; Android `CV/canny.cpp` lacks OpenCV/Intel header iOS retains. | Restore notices; Phase 14 / 21 legal review. | open |
| P09-001 | 9 | P1 | lens24i, lens24f | Shipped `Lens24.framework` | `vtool` reports **minos 15.6**; podspec, `Package.swift`, INTEGRATION §4, README claim **15.0** — dyld may refuse 15.0–15.5. | Align build + docs; `vtool` gate in `build_xcframework.sh`; ship **P06-001**. (2026-10-19: podspec `15.6`, INTEGRATION `8a9347c`; `vtool` minos 15.6 on vendored `Lens24`.) | fixed |
| P09-002 | 9 | P1 | lens24i | `Lens24.mm` model cache | `getDecompressedPathForResource` uses unversioned `Caches/<name>` + shared `.tmp`; stale weights after SDK upgrade; concurrent race. | Version/hash cache keys; unique temp files. | open |
| P09-003 | 9 | P1 | lens24i | GPUImage preview | OpenGL ES pipeline; exports 7 unprefixed `GPUImage*` classes from `Lens24` binary — collision with host apps. | `AVCaptureSession` + preview layer/Metal; drop vendored GPUImage. | open |
| P09-004 | 9 | P1 | lens24i | `Lens24.mm` (~872 lines) | God object: camera, permissions, deploy, decompression, orientation, torch, overlay UI, labels. | Split facade + `CameraSource` / `ModelStore` / overlay views; enables **P04-001** gate placement. | open |
| P09-005 | 9 | P1 | lens24i | Tests | No XCTest target; CrossPlatform untested on iOS CI. | Core unit tests with fixture frames; simulator (**P08-007**). | open |
| P09-006 | 9 | P2 | lens24i | Geometry | Hard-coded 1280×720, `720.0` UI scale, legacy `_bytesPerRow` 768/720, iPhone 4 width branch. | Derive from active `CMSampleBuffer` / format. | open |
| P09-007 | 9 | P2 | lens24i | ObjC categories | `UIView(Autolayout)`, `NSString(CreditCard)` in binary; duplicated in `Lens24Sim`. | Prefixed private helpers. | open |
| P09-008 | 9 | P2 | lens24i | Linker exports | `WONumberSamples` / `WODateSamples` / `WOHolderSamples` declared, never defined; ~5974 global symbols (~5591 C++); `com.walletone.ios.Lens24` / `WO*` keys. | `-fvisibility=hidden`, exports list; rename bundle ID to `io.github.vlasentiy.lens24` (**P21-002**). | open |
| P09-009 | 9 | P2 | lens24i | `Lens24Delegate` | `NSDictionary` + typed props; Async/Sync `*IsFilled` flags; 1s `dispatch_after` on complete; **P05-004** debug strings. | Typed result + explicit state machine. | open |
| P09-010 | 9 | P2 | lens24i | Obj-C++ bridge | `void* self` + `CFBridgingRetain`; `GetInstance` factories on delegate/torch. | Typed wrappers or blocks. | open |
| P09-011 | 9 | P2 | lens24i | `CServiceContainer` | `type_info` runtime DI per core; opaque dependency graph. | Constructor injection. | open |
| P09-012 | 9 | P2 | lens24i | Vendors boundary | OpenCV **3.0.0** static libs, Caffe fork, protobuf 2.x; legacy OpenCV C APIs in CrossPlatform. | Phase 14 SBOM/CVE; evaluate Core ML (**P08-010**). | open |
| P09-013 | 9 | P2 | lens24i | Xcode project | `gnu++0x`, framework `SWIFT_VERSION` 3.0, mixed 15.0/15.6; `Lens24.framework` / xcframework in git. | Shared xcconfig; CI artifacts only (**P00-009**). | open |
| P09-014 | 9 | P2 | lens24i | `Lens24Sim` | No-op camera; never `didFailWithError` — blank simulator (**P06-004**). | Fail fast or mock scan; package simulator slice. | open |
| P09-015 | 9 | P2 | lens24i | `README.md` | SPM “recommended for Flutter”; `from: "1.0.0"`; iOS 15 vs binary 15.6 — lens24f is CocoaPods-only. | Phase 17 doc coherence. | open |
| P10-001 | 10 | P1 | lens24a | `RecognitionCore.deploy` | `sDeployed` gate: first scan’s mode only loads models via `nativeSetDataPath`; later scans with date/name bits can hit undeployed recognizers (e.g. empty date cascade). | Track deployed mode bits; deploy delta per scan. | open |
| P10-002 | 10 | P1 | lens24a | `RecognitionCore.deploy`, `CRecognitionCore::Deploy` | `nativeDeploy` is void; Java sets `sDeployed=true` even when native `Deploy()` fails early. | Surface deploy failure to UI (mirror iOS `ModelLoadFailed`). | open |
| P10-003 | 10 | P1 | lens24a | `NeuroDataHelper`, `UnzipFile` | Model cache writes in-place; skip if `length()>0` — truncated files after kill. | Temp file + atomic rename; size/hash check. | open |
| P10-004 | 10 | P1 | lens24a | `CardRecognizer-jni.cpp`, `ProcessFrameThread` | No `GetArrayLength` vs YV12 size; hard-coded 1280×720 vs `ImageProxy` crop; `ReleaseByteArrayElements(...,0)` copies back each frame. | Validate dims/buffer; pass actual size; `JNI_ABORT`. | mitigated |
| P10-005 | 10 | P1 | lens24a | `InitLibraryFragment`, `ScanCardFragment` | `onStop` cancels deploy with no restart; request not in fragment args; permission deny → hard error; `ScanCardFragment` listener not cleared on detach. | Args + restart deploy; settings/rationale UX; detach cleanup. | open |
| P10-006 | 10 | P1 | lens24a | JNI + Java singletons | `g_core`, static frame buffers; `RecognitionCore` / `RecognitionCoreNdk` singleton; static callbacks race `sInstance` without lock. | Document one-scanner-per-process; or scoped lifecycle. | open |
| P10-007 | 10 | P1 | lens24a | `CrossPlatform/`, OpenCV headers | Working tree removes author copyright lines (58 files); `my-public-key.asc` untracked, not gitignored. | Do not commit without Phase 15 review; gitignore key file. | open |
| P10-008 | 10 | P1 | lens24a | Tests / CI | No `sdk/src/test`, `androidTest`, or `.github/workflows`. | Phase 18 strategy; JNI/YUV/deploy fixtures. | open |
| P10-009 | 10 | P1 | lens24a | Public API | No metalava/japicmp; `CHANGELOG` vs Maven 3.0.0; `CardImageCache` etc. public without `@RestrictTo` — **P07-001** root cause. | API check in release; restrict internals. (2026-10-19: lens24a `22c83c0` SDK 3.1.0; japicmp backlog remains.) | mitigated |
| P10-010 | 10 | P1 | lens24a | `RenderThread`, `CameraManager`, UI | God classes (583/480/421/416/407 lines); camera → static `RecognitionCore` with no boundary. | `FrameSource` + recognizer facade + presenter (**P09-004** parallel). | open |
| P10-011 | 10 | P2 | lens24a | `ScanCardActivity` | JPEG `byte[]` in `RESULT_CARD_IMAGE` + path — binder / `TransactionTooLarge` risk; plugin reads bytes. | URI/path only (**P05-002**). | open |
| P10-012 | 10 | P2 | lens24a | Camera / `ProcessFrameThread` | Per-frame `byte[]` alloc; analysis executor never shut down; torch unsynchronized; `processFrame` ignores `mActive`; spurious wakeup → NPE. | Pool buffers; shutdown executor; sync torch. | open |
| P10-013 | 10 | P2 | lens24a | `proguard-customer.pro` | Keeps `RecognitionCore` + `intent.**` only; JNI callbacks on `RecognitionCoreNdk` rely on defaults. | Explicit `@Keep` class keep; **P07-004**. | open |
| P10-014 | 10 | P2 | lens24a | `RecognitionCoreDelegate.cpp` | `ClearJniException` swallows callback errors; `ThrowNew` on worker then cleared; local ref churn; card preview `RGB_565`. | Log/clear policy; delete locals; ARGB for card image. | open |
| P10-015 | 10 | P2 | lens24a | `ScanCardCallback` | `Log.i` of `card.toString()` in release (holder + expiry) — escalates **P05-003** for native integrators. | `BuildConfig.DEBUG` guard or remove. | open |
| P17-001 | 17 | P1 | lens24f, lens24i | INTEGRATION §4, podspec, example guide | Docs claim iOS **15.0**; shipped `Lens24` binary **minos 15.6** — doc coherence facet of **P09-001**. | Align deployment target + docs; republish **P06-001**. (2026-10-19: lens24f `8a9347c` + podspec 15.6.) | fixed |
| P17-002 | 17 | P1 | lens24f | INTEGRATION §5, §6 | Maven **3.0.0** presented as customer path; current plugin does not compile against published AAR — doc coherence facet of **P07-001**. | Republish lens24 + bump pin; note in §6 table. (2026-10-19: pin `3.1.0`, compile verified with **P07-001**.) | fixed |
| P17-003 | 17 | P1 | lens24i | `README.md` | SPM “recommended for Flutter”; lens24f INTEGRATION §4 says SPM not supported — facet of **P09-015**. | Maintainer README banner → lens24f INTEGRATION. | open |
| P17-004 | 17 | P1 | lens24a | `README.md` | Badge **API 21+** vs lens24f effective **minSdk 24** (INTEGRATION §5 fixed for Flutter). | Update lens24a README when publishing SDK. | open |
| P17-005 | 17 | P1 | lens24a | `CHANGELOG.md` | Stops at **1.1.0**; Maven ships **3.0.0** — facet of **P10-009**. | Maintain CHANGELOG with Maven releases. | open |
| P17-006 | 17 | P2 | lens24f | INTEGRATION §6 | Version table lists lens24f-ios tag only; omits `lens24MavenVersion` pin. | Add Android row (`0.0.1` → `3.0.0`). | open |
| P17-007 | 17 | P2 | lens24f | INTEGRATION §3 | Golden path points integrators to **AUDIT_LOG Phase 11** instead of example paths only. | Link `example/` files only. | open |
| P17-008 | 17 | P2 | lens24f | `example/README.md` | Default Flutter template; no link to `doc/INTEGRATION.md`. | Replace with plugin-specific getting started. | open |
| P17-009 | 17 | P2 | lens24f | `ios/BINARY_DISTRIBUTION.md` | Example tag **`v0.0.2`** vs `pubspec.yaml` **0.0.1**. | Use current plugin version in maintainer doc. | open |
| P17-010 | 17 | P2 | lens24f | `README.md` | Hero link targets `vlasentiy/Lens24` (Android SDK repo) not lens24f plugin repo. | Primary link → lens24f + INTEGRATION. | open |
| P17-011 | 17 | P2 | lens24f | INTEGRATION | **P03-006**: null `toolbarTitle` / whitespace hints differ iOS vs Android — not documented. | Document in §3 scan options. | open |
| P17-012 | 17 | P2 | lens24f | INTEGRATION §7 | App-switcher cover on iOS tied to updated lens24f-ios — requires **P06-001** republish; may overstate vendored bits. | Qualify “when bridge binary includes fix”. | open |
| P17-013 | 17 | P2 | lens24a, lens24f | Product boundary | lens24a README documents **`lens24-lite`**; lens24f docs silent on lite vs full Maven coord. | Document Flutter uses full `lens24` only. | open |
| P17-014 | 17 | P2 | lens24f | `CHANGELOG.md` | `## Unreleased` empty while audit/doc work accumulated pre-GA. | Release-notes pass before pub bump. | open |
| P17-015 | 17 | P2 | lens24i | `README.md` | Source links mix `Lens24` vs `Lens24_iOS` GitHub URLs. | Single canonical repo URL in maintainer README. | open |
| P21-001 | 21 | P1 | lens24f, lens24f-ios, lens24i | iOS distribution notices | No `THIRD_PARTY_NOTICES` in lens24f-ios; lens24i has no LICENSE; PayCards/MIT lineage — contradicts LICENSE §3. | Ship notices with binaries; credit upstream authors. (2026-10-19: lens24f-ios `THIRD_PARTY_NOTICES` + `e1d965d`; lens24i root LICENSE still **P14-002**.) | mitigated |
| P21-002 | 21 | P1 | lens24f, lens24f-ios, lens24i | Licensor + framework ID | `lens24f-ios` LICENSE says “Vlasentiy”; shipped `CFBundleIdentifier` is legacy `com.walletone.ios.Lens24`. Canonical licensor **Vlas Artanov**; rename to `io.github.vlasentiy.lens24` + `.ErrorDomain` in `Lens24.mm` + `project.pbxproj` with **P06-001**. | Unify licensor name; bundle rename (**P09-008**). | open |
| P21-003 | 21 | P1 | lens24f | `LICENSE` | No term, scope (app-ID pairs), support/updates, termination, refunds, governing law; EULA vs LICENSE unclear. | Master license + order form (Phase 21 checklist). | open |
| P21-004 | 21 | P1 | lens24f | `issue_license.dart` | Default perpetual token (`--days` optional); no offline revocation — refunds/chargebacks unenforceable. | Default annual `exp`; renewal flow (**P04-011**). | open |
| P21-005 | 21 | P1 | lens24f | Issuance ops | No ledger (license ID, customer, order, tier); stdout-only mint. | Paddle/Payoneer → token mapping; plan `L24.2` metadata. | open |
| P21-006 | 21 | P2 | lens24f | Evaluation vs production | 30-day per-device trial + watermark; no server — store eval builds contract-only. | EULA + integrator checklist (**P18-001**). | open |
| P21-007 | 21 | P2 | lens24f, product | Pricing story | Android MIT SDK on Maven; fee is bridge + gate + support (**P04-003**). | Hybrid pricing reflects Android positioning. | open |
| P21-008 | 21 | P1 | lens24f | INTEGRATION, hybrid sales | “Fees not fixed publicly” vs Paddle self-serve tiers. | Public pricing page + ToS/refund/privacy for Paddle MoR. | open |
| P21-009 | 21 | P1 | lens24f | Fulfillment | Manual `dart run tool/issue_license.dart`; seed on maintainer machine (**P04-007**); no SLA. | v1 manual SLA; v2 webhook + KMS/HSM for seed. | open |
| P21-010 | 21 | P2 | lens24f | LICENSE §4, INTEGRATION | **30-day** trial enforced in native gates; not stated in customer docs. | Document duration; align LICENSE §4. | open |
| P21-011 | 21 | P2 | lens24f | Trial storage | Android SharedPreferences (reset on clear data); iOS Keychain persists across reinstall. | Document platform difference. | open |
| P21-012 | 21 | P2 | lens24f | `pubspec.yaml` | `license: LicenseRef-Lens24-Commercial-1.0` vs pub.dev LICENSE parsing. | SPDX or standard `license:` for pub.dev. | open |
| P21-013 | 21 | P2 | lens24f, product | SKUs | One token = one iOS + one Android ID; flavors/extensions undefined in pricing. | Define SKUs for extra IDs / annual seats. | open |
| P21-014 | 21 | P2 | lens24f | Billing privacy | No licensor privacy policy; Paddle vs Payoneer controller roles not documented. | Privacy policy + DPA posture for checkout. | open |
| P21-015 | 21 | P2 | lens24f | Tax / invoices | No runbook for Paddle VAT (MoR) vs Payoneer enterprise invoices (EU B2B reverse charge). | Sales-ops checklist item 6. | open |
| P14-001 | 14 | P1 | lens24f, lens24f-ios | iOS distribution | Customer XCFrameworks ship without bundled third-party notice file — supply-chain facet of **P21-001**. | `THIRD_PARTY_NOTICES` with lens24f-ios republish. (2026-10-19: lens24f-ios `c7bd6ec`.) | fixed |
| P14-002 | 14 | P1 | lens24i, lens24a | Copyright / LICENSE | lens24i has no root LICENSE; lens24a WT removes author headers (58 files); **P08-011**, **P10-007**. | Restore notices; lens24i LICENSE. | open |
| P14-003 | 14 | P1 | lens24i, lens24a | Vendored native CVE posture | OpenCV **3.0**, protobuf **2.x**, Caffe fork in shipped binaries; no CVE monitoring — **P09-012**. | Qualitative track + upgrade path; Core ML backlog. | open |
| P14-004 | 14 | P1 | lens24i, lens24a, process | SBOM | No generated SBOM; dual `CrossPlatform/` trees — **P08-007**. | Maintainer SBOM template → SPDX in CI (**P14-012**). | open |
| P14-005 | 14 | P2 | lens24f | `prepare_command` | lens24f-ios clone on `pod install` without checksum — **P06-006**. | Tag pin + checksum gate in Phase 12 CI. | open |
| P14-006 | 14 | P2 | lens24a | Secrets hygiene | `my-public-key.asc` untracked, not in `.gitignore` — **P10-007**. | Add to `.gitignore`; never commit. (2026-10-19: lens24a `ddbcc77`.) | fixed |
| P14-007 | 14 | P2 | lens24i | Binary provenance | `Lens24.xcframework` / frameworks tracked in git — **P09-013**. | CI-built artifacts only. | open |
| P14-008 | 14 | P2 | lens24f | `pubspec.yaml` | `LicenseRef-Lens24-Commercial-1.0`; pub.dev reads root LICENSE — **P21-012**. | Document for integrators; optional SPDX. | open |
| P14-009 | 14 | P2 | lens24f | ProGuard | Plugin AAR lacks `consumerProguardFiles` for license gate — **P07-004**. | Optional consumer rules in plugin. | open |
| P14-010 | 14 | P2 | lens24f, product | MIT recognizer public | `vlasentiy/Lens24` MIT source vs commercial lens24f wrap — **P00-007**. | Product/legal clarity in THIRD_PARTY_NOTICES. | open |
| P14-011 | 14 | P2 | lens24a | Positive control | AAR bundles `assets/licenses/` (`LICENSE.md`, `LICENSE-ThirdParty.txt`). | Point Flutter integrators to merged SDK notices. | open |
| P14-012 | 14 | P2 | lens24f, lens24i, lens24a | Automation | No `.github/workflows` for deps/SBOM/CVE — **P00-009**. | Minimal CI in Phase 12. | open |
| P12-001 | 12 | P1 | lens24f, lens24i, lens24a | CI | No `.github/workflows` in any repo — **P00-009**, **P14-012**. | Proposed GHA in Phase 12 section. (2026-10-19: lens24f `e63cd34` `.github/workflows/ci.yml`; lens24a/lens24i still none.) | mitigated |
| P12-002 | 12 | P1 | lens24a | Tests | Zero `sdk/src/test` / `androidTest` — **P10-008**. | YuvUtils JVM; JNI/deploy fixtures. | open |
| P12-003 | 12 | P1 | lens24i | Tests | No XCTest; CrossPlatform untested — **P09-005**. | Frame fixture target; simulator backlog. | open |
| P12-004 | 12 | P1 | lens24f | Native bridge | Kotlin/Swift Activity-result → scan map untested — **P03-011**. | Robolectric or instrumented mapping tests. | open |
| P12-005 | 12 | P2 | lens24f | Integration | `plugin_integration_test` covers `init` only; no `scanCard`. | Deferred camera E2E; Phase 19 device smoke. | open |
| P12-006 | 12 | P2 | lens24f | iOS XCTest | `RunnerTests` needs `LENS24F_IOS_SOURCE=1` — **P03-012**; vendored path untested in CI. | macOS source-mode job or public API tests. | open |
| P12-007 | 12 | P2 | lens24f | Android compile | No automated Maven-only `:lens24f:compileDebugKotlin` gate — **P07-001**. | CI matrix `useLocal=false`. | open |
| P12-008 | 12 | P2 | lens24f | CI hygiene | No `license_vectors.json` sync check or `pub publish --dry-run` on PR — **P14-012**. | Add to proposed workflow. | open |
| P12-009 | 12 | P2 | lens24f, product | Device QA | Real scan + camera not automatable in default CI. | Phase 19 manual script. | open |
| P12-010 | 12 | P2 | lens24f | Positive control | **21** `flutter test` + JVM `Lens24LicenseVerifierTest` / plugin tests; shared vectors **P04-005**; P0 mock flows at Dart channel. | Keep in tier-1 CI. | open |
| P13-001 | 13 | P1 | lens24f | `Lens24fPlugin.kt` | `:lens24f:lintDebug` **fails**: `RestrictedApi` on `IntentUtils.getParcelableExtra` in `onActivityResult` (line ~186); `@Suppress` only on `applyFrameColor`. | Extend `@Suppress("RestrictedApi")` or use supported parcelable API; gate lint in Phase 12 CI. (2026-10-19: `:lens24f:lintDebug` pass.) | fixed |
| P13-002 | 13 | P1 | lens24a | `sdk` lint | `:sdk:lint` **fails** (2× `NewApi`): `MenuItem#setContentDescription` (API 26), `windowLightStatusBar` in `values/styles.xml` (API 23) vs `minSdk 21`. | `values-v23`/`v26` splits or `@RequiresApi`; maintainer SDK surface only. | open |
| P13-003 | 13 | P2 | lens24f | `dart analyze` | `lib test`: **2 info** — unnecessary `material.dart` import in channel test; `use_full_hex_values_for_flutter_colors`. | Auto-fix; treat `info` as CI warning if desired. (2026-10-19: `dart analyze lib test` — no issues.) | fixed |
| P13-004 | 13 | P2 | lens24f | `dart format` | `dart format --set-exit-if-changed` would rewrite **11** files (4 under `test/`/`tool/`, 7 under `example/`). | Run `dart format .` before release / add format check to **P12-001** CI. | open |
| P13-005 | 13 | P2 | lens24f | `analysis_options.yaml` | Root + example add `analyzer.exclude` for `android/**`, `ios/**`, `build/**` (local unstaged at audit); avoids analyzing native trees. | Commit excludes; align example with package. | open |
| P13-006 | 13 | P2 | lens24f | Phase 2 log | Phase 2 still claims `dart analyze lib test` — no issues; test layer now has 2 infos (**P13-003**). | Refresh Phase 2 note or accept infos-only drift. | open |
| P13-007 | 13 | P2 | lens24f, lens24i | iOS static analysis | No SwiftLint config; vendored XCFramework path not analyzed; `xcodebuild` warning inventory not run (cost). | Optional macOS CI `xcodebuild` + SwiftLint on `ios/lens24f/Sources` only. | open |
| P13-008 | 13 | P2 | lens24f | Android lint warnings | Plugin lint: `UseKtx` on `Lens24LicenseGate`; `NewerVersionAvailable` (AGP, Tink, Mockito, json) — **P14** overlap. | KTX `edit` extension; dep bumps in supply-chain phase. | open |
| P13-009 | 13 | P2 | lens24f | Dead code | No orphaned symbols in `lib/`; `getPlatformVersion` already removed; `decodeCardImageBase64` example-only (**P02-008**); CrossPlatform/Caffe not in scope. | No action on vendored trees. | open |
| P13-010 | 13 | P2 | lens24f | Positive control | `dart analyze lib` — **no issues**; `:lens24f:compileDebugKotlin` OK; `package:flutter_lints` on package + example. | Keep `dart analyze lib test` in CI (**P12-001**). | open |
| P15-001 | 15 | P1 | lens24f, lens24a, lens24i | Benchmarks | No checked-in performance budgets or benchmark harness — **P00-009**; Phase 19 device QA. | Budget table in Phase 15 section; automate later. | open |
| P15-002 | 15 | P1 | lens24a, lens24i | Cold start | Model **deploy/decompress** on first scan (`InitLibraryFragment` / iOS `deployWithMode`); loading UI; no latency SLA. | Publish target bands after Phase 19 measurement. | open |
| P15-003 | 15 | P1 | lens24a | Memory | Peak heap during scan unbounded in docs; per-frame `byte[]` alloc — **P10-012**; Caffe + camera buffers. | Profiler + `dumpsys meminfo`; fix alloc backlog separately. | open |
| P15-004 | 15 | P2 | lens24f | APK baseline | Example release APK **~61.7 MB** (Phase 18) used **local** lens24a — not Maven-only customer baseline. | `flutter build apk --analyze-size` on customer path. | open |
| P15-005 | 15 | P2 | lens24f | IPA docs | INTEGRATION §4 **~10 MB** IPA delta without measurement recipe (slice/device variance). | Proposed INTEGRATION snippet in Phase 15. (2026-10-19: lens24f `8a9347c`.) | fixed |
| P15-006 | 15 | P2 | lens24a, lens24i | Torch / battery | `kNonTorchTries` **10** (`TorchManager.cpp`); torch from render + main — **P08-003**. | Low-light manual script Phase 19. | open |
| P15-007 | 15 | P2 | lens24f | Profiling | No iOS Simulator perf path — **P06-004**; device-only Instruments. | Document in integrator perf notes. | open |
| P15-008 | 15 | P2 | lens24f | Integrator docs | No `flutter build apk --analyze-size` / IPA size how-to in INTEGRATION. | Add § in future doc pass (outline in log). | open |
| P15-009 | 15 | P2 | lens24f | Flutter overhead | `scanCard` is thin channel + full-screen native scanner; Dart CPU negligible during scan. | Profile native session, not Dart isolate. | open |
| P15-010 | 15 | P2 | lens24a, lens24f | Positive control | Android compressed models **~3.7 MB** in `sdk/src/main/assets`; INTEGRATION 16 KB page size; local `ios/Frameworks` **~9.8 MB** (maintainer vendored; customer via lens24f-ios). | `du` / AAR unzip for regression. | open |
| P16-001 | 16 | P0 | lens24f, product | Primary scan flow | **Waived:** success path is **live camera preview** (inherently visual); no alternative non-visual scan completion in SDK. Integrators must disclose limits; chrome controls (back, torch, manual) remain testable — Phase 19. | Document waiver in Phase 16; no P0 ship blocker on camera-first design. | waived |
| P16-002 | 16 | P1 | lens24f | `ScanCardViewController.swift` | Hard-coded English `accessibilityLabel` for back/torch (~258–291); not exposed via `CardScanLocalization`. | Extend API or use localized system strings; rebuild lens24f-ios. | open |
| P16-003 | 16 | P1 | lens24a | `values/strings.xml` | SDK defaults English-only (`values/`); flash/menu `contentDescription` from `@string` — not overridable except hints/title/manual via scan request. | `values-xx` in SDK or document integrator override limits. | open |
| P16-004 | 16 | P2 | lens24f | `doc/INTEGRATION.md` | No `CardScanLocalization` or a11y expectations (dartdoc on `CardScanLocalization` only). | Proposed snippet in Phase 16 section. (2026-10-19: lens24f `8a9347c`.) | fixed |
| P16-005 | 16 | P2 | lens24a, lens24f | Dynamic type | Fixed hint 16sp (`lens24_hint_text_size`); iOS bridge hint labels without documented Dynamic Type support. | `sp` scaling / `UIFontMetrics` in backlog. | open |
| P16-006 | 16 | P2 | lens24a, lens24i | RTL | No RTL locale resources or layout audit; centered frame gravity — **untested** for mirroring. | Manual RTL device test Phase 19. | open |
| P16-007 | 16 | P2 | lens24f | Haptics | `vibrationEnabled` success feedback without required non-visual cue for TalkBack/VoiceOver users. | Optional accessibility announcement on success (native). | open |
| P16-008 | 16 | P2 | lens24f | Example app | `example/lib` English-only strings — acceptable for demo, not production SDK. | Optional `flutter gen-l10n` for example only. | open |
| P16-009 | 16 | P2 | lens24f, lens24a | Eval watermark | English `"Lens24 · Evaluation"` (`lens24_evaluation_watermark` / Swift `installEvaluationWatermarkIfNeeded`). | Localize trial chrome or document English-only eval UI. | open |
| P16-010 | 16 | P2 | lens24f | Positive control | `CardScanLocalization` wired via channel (`hint`, `toolbarTitle`, `manualInputButtonText`, `bottomHint`); Android flash TalkBack text + menu strings; example `Semantics` on Lottie demo. | INTEGRATION doc pass (**P16-004**). | open |
| P19-001 | 19 | P1 | lens24f, product | QA artifact | No versioned manual QA script in repo before Phase 19 — **P12-009**, **P15-001**. | Phase 19 section + release paste block. | open |
| P19-002 | 19 | P1 | lens24f | GA gate | RC/GA must exercise **customer path**: `example` + Maven `lens24` + lens24f-ios pod — not lens24a/demo alone. | Required block A in Phase 19 script. | open |
| P19-003 | 19 | P2 | lens24a, lens24i | Maintainer apps | `lens24a/demo` (`IntroActivity`) and lens24i **Lens24Example** scheme — pre-publish native smoke only. | Blocks B/C in Phase 19 script. | open |
| P19-004 | 19 | P2 | lens24f | License negatives | Wrong bundle / expired tokens via `tool/issue_license.dart` or maintainer-held fixtures. | Document in prerequisites. | open |
| P19-005 | 19 | P2 | lens24f | Camera deny | Denied permission → `scan_failed` (**P03-002**); no dedicated error code — verify UX manually. | Flow in Phase 19 catalog. | open |
| P19-006 | 19 | P2 | lens24f | Lifecycle | Rotate / background mid-scan — regression **P03-001** (stuck `pendingResult` / `already_scanning`). | Lifecycle steps in script. | open |
| P19-007 | 19 | P2 | lens24f | Release Android | R8 release APK install + scan — **P18-007**. | `flutter build apk --release` smoke row. | open |
| P19-008 | 19 | P2 | lens24f | A11y smoke | TalkBack + VoiceOver subset on **release** build — Phase 16 checklist. | One device per OS minimum. | open |
| P19-009 | 19 | P2 | lens24f | Perf spot-check | Optional: first deploy timing, 60s scan session — Phase 15 budget table (non-blocking). | Mark optional in matrix. | open |
| P19-010 | 19 | P2 | lens24f | Positive control | Paste-ready checklist covers **iOS + Android + Flutter** entry points and AUDIT_PLAN device/flow matrix. | Copy from Phase 19 section. | open |
| P02-008 | 2 | P2 | lens24f | example vs package | `decodeCardImageBase64` only in example. | Optional package helper in 0.0.2 or keep example-only. | open |
| P24-001 | 24 | P2 | lens24f, product | MobSF / release binaries | Minimum Phase 24 pass: no release APK/IPA built; MobSF not run. | Full Phase 24: `flutter build apk/ipa --release` on customer path + MobSF summary. | open |
| P24-002 | 24 | P1 | lens24a, product | Git commit metadata | **168/182** lens24a commits use author `vlas.artanov@privatbank.ua`; lens24f/lens24i use personal email. Commercial IP provenance unclear. | Confirm IP ownership in writing before GA; counsel review (**P21-003**). Optional `.mailmap` for display only — do not rewrite history without decision. | open |
| P24-003 | 24 | P2 | lens24f | `example/android/.../AndroidManifest.xml` | Host example does not set `android:allowBackup="false"` (platform default backup enabled). | INTEGRATION §7: integrator backup scope for trial state and cached card images. | open |
| P24-004 | 24 | P2 | lens24f, lens24i, lens24a | gitleaks (git history) | 2026-10-29: `gitleaks detect --log-opts="--all"` — **0 leaks** (80 + 40 + 182 commits scanned). | Add history scan to maintainer CI (**P14-012**, **P12-001**). | open |
| P24-005 | 24 | P2 | lens24a | `private.properties` (local) | `gitleaks --no-git` hits gitignored maintainer publish file on disk only; **never committed** (history clean). | Keep gitignored; publish via env vars in CI; no values in repo. | mitigated |
| P24-006 | 24 | P2 | lens24f, lens24i | `ios/build/`, `.build/` | `gitleaks --no-git` false positives (`gitlab-pat` rule) in Xcode DerivedData/xcbuilddata attachments — not product secrets. | Exclude `**/build/**`, `**/.build/**` from nogit scans; verify paths gitignored. | open |
| P24-007 | 24 | P2 | lens24a | `my-public-key.asc` | Untracked PGP file at repo root (**P14-006** gitignored); not in git history. | Remove from working tree or store outside repo; never commit. | mitigated |
| P24-008 | 24 | P2 | lens24f, lens24a, lens24i | Semgrep (scoped SAST) | 2026-10-29: `p/secrets` + language packs on plugin/SDK paths — **0 findings** (lens24f android/lib/tool + ios Sources; lens24a sdk java + jniImpl; lens24i CardRecognizer + CrossPlatform subsets). | Wire same paths into CI Semgrep job on PR. | open |
| P24-009 | 24 | P2 | lens24f, lens24a, lens24i | Dependencies | Qualitative: pub deps minimal (`plugin_platform_interface` only); native stack still OpenCV 3.0 / protobuf 2.x / Caffe in binaries (**P14-003**). | SBOM + CVE tracking epic unchanged; MobSF adds binary deps when run. | open |
| P24-010 | 24 | P2 | lens24a | `ScanCardCallback.java` | Semgrep/grep: no **new** PAN logging vs Phase 5; release `Log.i` + `card.toString()` still present (**P10-015**, **P05-003**). | Fix in Agent backlog G6; not a Phase 24 regression. | open |
| P26-001 | 26 | P1 | lens24a | `CardRecognizer-jni.cpp`, `RecognitionCoreNdk` | `shutdown()` locks class; `processFrameYV12` locks instance; JNI uses `g_core->` without local `shared_ptr` — destroy can race camera thread → UAF. | Copy `shared_ptr` in every JNI entry; quiesce `ProcessFrameThread` before `nativeDestroy` (**P10-006**, **P08-003**). | mitigated |
| P26-002 | 26 | P1 | lens24a | `CardRecognizer-jni.cpp` | No `GetArrayLength`; signed `jint` multiply for `src_wh`; `I420Rotate` writes static 720×1280 scratch without dest bounds — write-side + overflow beyond **P10-004** read gap. | Validate YV12 size + rotation dest; `JNI_ABORT`; extract `FrameIngest` seam (**P08-009**). | mitigated |
| P26-003 | 26 | P1 | lens24i | `RecognitionCore::Shutdown` | Worker holds last `shared_from_this()`; destructor on worker calls `_workerThread.join()` on self → `std::terminate` if host releases mid-recognition. | Detach when `get_id() == this_thread::get_id()`; confirm with R3/R4. | mitigated |
| P26-004 | 26 | P2 | lens24a | `FrameStorage::SetRawY` | Fixed `memcpy` 921600 + 460800 bytes; ignores caller `bufferSizeY`/`bufferSizeUV`. | `ConfigureFrameGeometry` + bounded copy (**P08-009**). | open |
| P26-005 | 26 | P2 | lens24a | `RecognitionCore::Recognize` | If `_recognitionResult` or `_frameStorage` `lock()` fails, `_isBusy` never cleared → `Shutdown()` waits forever. | Early `ClearBusy()` / guard paths (**P08-003**). | open |
| P26-006 | 26 | P2 | lens24i | `RecognitionCore::ProcessFrame` | `cv::Mat(frameHeight, bytesPerRow, …)` treats stride as width; UV size from Y stride — padding in Canny/Hough (**P09-006**). | ROI excludes padding or crop to `CVPixelBufferGetWidth`. | open |
| P26-007 | 26 | P2 | lens24a | `UnzipFile`, deploy assets | Unbounded gzip decompress; whole-file `names.txt`; text proto parse without size cap — tampered cache risk (**P10-003**). | Max bytes + atomic cache (**P09-002**). | open |
| P26-008 | 26 | P2 | lens24a, lens24i | Build / CI | No ASan/HWASan/UBSan lane; Android default `c++_static` blocks HWASan; iOS pbxproj has no sanitizer schemes; mixed `-fexceptions` across libs. | Maintainer CMake + demo HWASan; Xcode ASan scheme; Homebrew LLVM for libFuzzer. | mitigated |
| P26-009 | 26 | P2 | lens24f, lens24i | License parsers | No libFuzzer/Jazzer on `WOLicense.mm` / `Lens24LicenseVerifier`; Dart/Kotlin/ObjC corpus not cross-replayed (**P04-005** vectors exist). | F3 harness + tri-verifier replay in CI. | open |
| P26-010 | 26 | P2 | lens24i | CrossPlatform hardening | Positive control: input guards, worker try/catch, frame/edge snapshots, guarded Caffe `memcpy`, `ValidateROI` — reference for Android **P08-002** / **P08-003** port. | Port checklist to lens24a CrossPlatform. | open |

---

## Phase 0 — Scope and dependency graph

**Tier:** A  
**Status:** Complete (scope confirmed)  
**Exit criteria:** Scope confirmed before Phase 1. **P00-001 / P00-010:** mitigated via `.pubignore` update; `dart pub publish --dry-run` (0 warnings) no longer lists private key or audit docs.

### Audit scope

| Repo | Role |
|------|------|
| **lens24f** | Dart API, method channel, Android/iOS plugin shims, example app, tests — **customer integration** |
| **lens24i** | iOS SDK source + Lens24Example — **maintainer / audit only** |
| **lens24a** | Android SDK (`sdk/`, `demo/`) — **customers use Maven** `io.github.vlasentiy:lens24` |

**Product:** Paid commercial Flutter plugin; offline Ed25519 license (`L24.1…`); evaluation mode for technical trial only.

### Dependency graph

```mermaid
flowchart LR
  subgraph customer [Customer lane]
    App[HostFlutterApp] --> Dart["lens24f Dart API"]
    Dart -->|"MethodChannel lens24f"| AndroidShim["Lens24fPlugin.kt + LicenseGate"]
    Dart -->|"MethodChannel lens24f"| IosPod["lens24f pod vendored lens24f.xcframework"]
    AndroidShim --> Maven["Maven io.github.vlasentiy:lens24:3.0.0"]
    IosPod -->|"prepare_command git clone vX.Y.Z"| IosBins["lens24f-ios Lens24.xcframework + lens24f.xcframework"]
  end
  subgraph maintainer [Maintainer lane optional]
    Include["lens24_include.gradle"] -->|"sibling sdk or lens24.properties"| LocalSdk[":lens24-sdk from lens24a/sdk"]
    SourceFlag["LENS24F_IOS_SOURCE=1"] --> SwiftSrc["Swift sources + lens24i build_xcframework.sh"]
    PublishScript["publish_lens24f_ios.sh"] --> IosBins
    SpmPkg["ios/lens24f/Package.swift"] -->|"path ../../../../ios/lens24i"| LocalLens24i[lens24i]
  end
```

**Customer paths (production):**

- **Android:** Host apps do not apply `lens24_include.gradle`. Plugin `android/build.gradle` uses Maven when `:lens24-sdk` is absent (`lens24MavenVersion=3.0.0` in `gradle.properties`). Maintainer: `android/lens24_include.gradle` + optional `lens24.properties` / sibling `android/lens24a`.
- **iOS:** Default `lens24f.podspec` vendors XCFrameworks; `prepare_command` clones [lens24f-ios](https://github.com/vlasentiy/lens24f-ios) at tag `v` + plugin version. Maintainer: `LENS24F_IOS_SOURCE=1`, sibling `ios/lens24i`, documented in `ios/BINARY_DISTRIBUTION.md` and INTEGRATION.md §4.

### Public integration surfaces

| Surface | Details |
|---------|---------|
| **Dart** | `Lens24f.init({license})`, `Lens24f().scan({options})`; exports `CardScanOptions`, `CardScanResult`, `ScannedCard`; platform interface + `MethodChannelLens24f`. |
| **Channel `lens24f`** | Methods: `initLicense`, `scanCard`. Scan args: `scanExpirationDate`, `scanCardHolder`, `vibrationEnabled`, `saveCard`, `hint`, `toolbarTitle`, `manualInputButtonText`, `bottomHint`, `frameColor`. Success map: `cardNumber`, `cardHolderName`, `expirationDate`, `cardImageBase64`. Errors: `invalid_license`, `license_required`, `no_activity`, `already_scanning`, `cancelled`, `manual_input`, `scan_failed` (aligned Kotlin/Swift). |
| **Android plugin** | Empty plugin manifest; license gate in plugin Kotlin; `tink-android` for crypto. SDK manifest merges: `CAMERA`, `FLASHLIGHT`, `VIBRATE`; GLES 2.0 required; `ScanCardActivity`; `enableOnBackInvokedCallback` on `<application>`. SDK ships `proguard-customer.pro`. Plugin `minSdk` 24; SDK `minSdk` 21 when local. |
| **iOS plugin** | Host `NSCameraUsageDescription`; iOS 15+, device arm64; `PrivacyInfo.xcprivacy` in `lens24f_privacy` bundle; trial start in Keychain (eval). |
| **Shared recognition** | `lens24i/Lens24/CrossPlatform` ↔ `lens24a/sdk/.../CrossPlatform` — parity audits only; not compiled by customers via plugin. |

### Phase checklist (canonical order)

Matches [AUDIT_PLAN.md](AUDIT_PLAN.md) execution roadmap: `0 → 1 → 2 → 3 → 11 → 4 → 5 → 18 → 6 → 7 → 8 → 9 → 10 → 17 → 21 → 14 → 12 → 13 → 15 → 16 → 19 → 20` (+ optional **O1** after Group A).

| Phase | Title | Effort | Repo / gap notes |
|-------|--------|--------|------------------|
| 0 | Scope and dependency graph | S | Done |
| 1 | Release and packaging | S | Done — see Phase 1 section |
| 2 | Public Dart API | M | Done — see Phase 2 section |
| 3 | Method channel contract | M | Done — see Phase 3 section |
| 11 | Example app & integrator UX | M | Done — see Phase 11 section |
| 4 | License cryptography | L | Remediated in lens24f — exit not met (P04-001 P0) |
| 5 | Card data, PCI, privacy | M | Done — see Phase 5 section |
| 18 | Threat modeling (misuse) | M | Done — see Phase 18 section |
| 6 | iOS shim & binary distribution | L | Done — see Phase 6 section |
| 7 | Android shim & Maven | M | Done — see Phase 7 section |
| 8 | Cross-platform parity | L | Done — see Phase 8 section |
| 9 | Native clean architecture (iOS) | L | Done — see Phase 9 section |
| 10 | Native clean architecture (Android) | L | Done — see Phase 10 section |
| 17 | Documentation coherence | M | Done — see Phase 17 section |
| 21 | License product & commercial sales | M | Done — see Phase 21 section |
| 14 | Dependencies & supply chain | M | Done — see Phase 14 section |
| 12 | Testing strategy | M | Done — see Phase 12 section |
| 13 | Static analysis & style | S | Done — see Phase 13 section |
| 15 | Performance budgets | M | Done — see Phase 15 section |
| 16 | Accessibility & localization | S | Done — see Phase 16 section |
| 19 | Manual QA script | S | Done — see Phase 19 section |
| 20 | Consolidation & roadmap | M | Done — see Phase 20 section |
| O1 | Plugin develop & support (optional) | S | After 0–1 |

### Phase 0 summary

- Customer integration is **lens24f → Maven (Android)** and **lens24f → lens24f-ios XCFrameworks (iOS)**; maintainer local paths are optional and documented.
- **10 findings** logged (4 P0-class items including confirm-on-release P00-003/P00-004).
- **Next:** Phase 1 (packaging); resolve or track **P00-001** before treating packaging exit as met.

---

## Phase 1 — Release and packaging

**Tier:** B  
**Status:** Complete (Plan audit 2026-09-28; Agent remediation applied same day)  
**Exit criteria:** Zero **P0** in packaging/metadata — **met** (P00-001 fixed; P00-004 public repos verified).

### Checklist results

| Item | Result |
|------|--------|
| **pub.dev metadata** | `description`, `homepage`, `repository`, `issue_tracker`, `documentation`, `license: LicenseRef-Lens24-Commercial-1.0`, `topics` present. `LICENSE` file matches commercial terms. Package **not yet on pub.dev** (404 at audit). |
| **Version alignment** | `pubspec.yaml`, `ios/lens24f.podspec` → `0.0.1`. Maven pin `lens24MavenVersion=3.0.0` in `gradle.properties`. |
| **CHANGELOG** | Keep a Changelog; **P01-001** fixed — template API removal folded into `0.0.1`. |
| **INTEGRATION.md** | **P01-008** fixed — pre-publish pub.dev wording. |
| **README vs implementation** | Commercial license, eval-only, MIT Android SDK note align. **P01-002** fixed (dartdoc). **P01-005** — 0.x policy added to README/CHANGELOG. |
| **Example app** | `publish_to: none`; no hard-coded license keys; `String.fromEnvironment('LENS24_LICENSE')` only. |
| **example/ on pub** | Full `example/` ships (~275 KB) — standard Flutter plugin layout. |
| **`.pubignore`** | Secrets/audit docs excluded; **P01-004** fixed (`*.iml`). |
| **`dart pub publish --dry-run`** | Re-run after remediation; expect 0 warnings. |

### Release blockers summary (post-remediation)

| Severity | Open IDs |
|----------|----------|
| P0 | — |
| P1 | — (P01-001, P01-002, P01-008 fixed) |
| P2 | P01-003, P01-006, P01-007 (P01-004, P01-005 fixed) |

### Suggested version bump notes

First pub.dev publish can remain **`0.0.1`** after CHANGELOG cleanup. Lockstep on release: `pubspec.yaml`, `ios/lens24f.podspec`, lens24f-ios tag `v0.0.1`, INTEGRATION version table.

### Phase 1 summary

Packaging metadata meets **P0** exit; pre-publish **P1** doc/changelog items addressed. **Next:** Phase 2 (Public Dart API).

---

## Phase 2 — Public Dart API and plugin architecture

**Tier:** A  
**Status:** Complete (Plan audit + Agent remediation 2026-09-28)  
**Exit criteria:** Integrator contract matches INTEGRATION.md — **met** after P02-001/002/006 doc fixes and P02-003 `CardScanFailure.code`.

### Architecture

- **Facade:** `Lens24f` → `Lens24fPlatform.instance` (default `MethodChannelLens24f`, channel `lens24f`).
- **Public exports:** `Lens24f`, `CardScanOptions`, `CardScanLocalization`, sealed `CardScanResult`, `ScannedCard`. Platform types not exported.
- **Analysis:** `dart analyze lib test` — no issues.

### API freeze list (0.x → 1.0)

| Symbol | Contract |
|--------|----------|
| `Lens24f.init({String? license})` | Throws `PlatformException` `invalid_license` |
| `Lens24f.scan({CardScanOptions})` | `CardScanResult`; throws for `no_activity`, `already_scanning`, etc. |
| `CardScanOptions` / `toMap()` keys | Includes `saveCard` wire name for `saveCardImage` |
| `CardScanResult` variants | Success, Cancelled, ManualInput, Failure |
| `CardScanFailure` | `message` + optional `code` (e.g. `license_required`, `scan_failed`) |
| `ScannedCard` | `cardNumber`, `cardHolderName`, `expirationDate`, `cardImageBase64` |

### Deprecation strategy

- 0.x may break (README/CHANGELOG). `@Deprecated` before 1.0 removals. New sealed variants are breaking; prefer `CardScanFailure.code` over new result types.

### Phase 2 summary

| Severity | Open |
|----------|------|
| P0 | — |
| P1 | — (P02-001–003 fixed) |
| P2 | P02-004, P02-005, P02-008 |

**Next:** Phase 3 (method channel contract matrix).

---

## Phase 3 — Method channel and platform bridge contract

**Tier:** A  
**Status:** Complete (audit + docs/tests handoff 2026-09-28; native bridge P03-001/002 deferred)  
**Exit criteria:** Every protocol row has test or documented gap with severity — **met**.

### Contract summary

| Item | Dart | Android | iOS |
|------|------|---------|-----|
| Channel | `lens24f` | same | same |
| Methods | `initLicense`, `scanCard` | same | same |
| Scan args (9 keys) | `CardScanOptions.toMap()` | reads same keys | reads same keys |
| Success map (4 keys) | `ScannedCard.fromMap` | `buildMap` | payload dict |
| Error codes (7) | mapped in `MethodChannelLens24f` | `Lens24fPlugin` | `Lens24fPlugin` |

### Protocol matrix (test coverage)

| Row | Dart unit | Android unit | iOS RunnerTests | Integration | Gap |
|-----|-----------|--------------|-----------------|-------------|-----|
| `initLicense` valid token | args only | — | — | — | P1 Phase 4 (signed vectors) |
| `initLicense` null / whitespace | yes | yes (null) | null only | yes + whitespace | — |
| `initLicense` invalid string | rethrow | verifier only | yes | yes | — |
| `initLicense` non-string | — | yes | yes | — | — |
| `scanCard` wire keys | yes | — | — | — | — |
| `scanCard` success all fields | yes | — | — | — | — |
| `scanCard` null map → failure | yes | — | — | — | — |
| `cancelled` / `manual_input` / `license_required` / `scan_failed` | yes | — | — | — | P03-011 native |
| `already_scanning` / `no_activity` rethrow | yes | `no_activity` only | — | — | native gaps |
| Unknown method | — | yes | yes | — | — |
| Scan before `init` (eval) | — | — | — | — | documented P03-005 |

### Phase 3 summary

| Severity | Open |
|----------|------|
| P0 | — |
| P1 | P03-001, P03-002 (deferred XCFramework / wire change) |
| P2 | P02-005, P02-008, P03-006, P03-007, P03-010, P03-011 |

**Next:** Phase 11 — see Phase 11 section below.

---

## Phase 11 — Flutter example app and integrator UX

**Tier:** B  
**Status:** Complete (audit 2026-09-28; remediation same day)  
**Exit criteria:** Golden path documented; P0 doc/UI mismatches logged — **met** (no P0).

### Verdict

The example teaches **license hygiene** (`--dart-define=LENS24_LICENSE`, no committed keys), **init → scan → result switch** via `integration/example_lens24.dart`, and in-app pointers to `INTEGRATION.md`. iOS `NSCameraUsageDescription` matches INTEGRATION §4; Android `enableOnBackInvokedCallback` matches §5. **Remediation:** scan allowed after failed `init` with inline notice; shared `exampleInitLicenseSnippet` / `exampleScanSnippet`; `presentScanResult` branches on `CardScanFailure.code`; INTEGRATION golden-path pointer and Android camera merge note; example unit/widget tests for result presentation and license error UI.

### Golden path (integrator script)

1. Add `lens24f` to `pubspec.yaml`; run `flutter pub get`.
2. **iOS:** Minimum 15.0; add `NSCameraUsageDescription` (see `example/ios/Runner/Info.plist`); `cd ios && pod install`; scan on a **physical device**.
3. **Android:** Match `applicationId` to the license; `CAMERA` is merged from the Lens24 SDK manifest (example app manifest need not declare it); keep `android:enableOnBackInvokedCallback="true"` on `<application>`.
4. On the **main isolate**, at startup: `await Lens24f.init(license: …)` using secrets—prefer `exampleLens24License()` (`String.fromEnvironment` + `isEmpty ? null : fromEnv`), not raw `fromEnvironment` in UI snippets (P11-002).
5. On `invalid_license`, show the error; INTEGRATION §3 allows calling `scan` after failed `init` (native enforces at scan)—the example matches this (P11-001 fixed).
6. Present scan with `await const Lens24f().scan(options: …)`—use `exampleCardScanOptions()` as a template.
7. `switch` on `CardScanResult`; use `CardScanFailure.code` for `license_required` vs `scan_failed` (`presentScanResult` and guide snippets).
8. Catch `PlatformException` for `no_activity` / `already_scanning` (example: “Plugin error” headline).
9. **Camera permission:** native scanner requests on open; no `permission_handler` in example (optional pre-request for integrators).
10. Licensed run: `flutter run --dart-define=LENS24_LICENSE=L24.1…` (see `license_section.dart`).

### Gap matrix (AUDIT_PLAN checks)

| Check | Result | Finding |
|-------|--------|---------|
| License pattern safe to copy | Shared snippets in `example_lens24.dart` | — |
| Permission flow | iOS plist; Android merge documented | — |
| Error UX vs production | `failure.code` in example; camera Settings blocked by P03-002 | P03-002 |
| Widget / integration tests | `presentScanResult` + license error widget tests | device scan still manual |
| Manifest parity with doc | iOS + back callback + §5 camera merge | — |
| Eval vs licensed teaching | Scan after failed init aligned with §3 | — |
| PCI teaching | Full PAN on demo screen | P2 note for Phase 5 (masking guidance) |

### Phase 11 summary

| Severity | Open |
|----------|------|
| P0 | — |
| P1 | — (P11-001–003 fixed) |
| P2 | — (P11-004–007 fixed) |

**Next:** Phase 4 — see Phase 4 section below.

---

## Phase 4 — License and cryptography security

**Tier:** A  
**Status:** Remediated in lens24f (2026-09-28); **P04-001** / **P04-012** remain (lens24i epic)  
**Exit criteria:** No P0; P1 items have mitigation plan — **not met** (open **P04-001** P0).

### Verdict

- **Cryptography sound:** `L24.1.<payload>.<sig>`; Ed25519 (Tink Android, CryptoKit iOS); signature verified over exact payload bytes before JSON parse; canonical JSON rebuild blocks parser differentials.
- **Runtime gate:** `resolveScanAccess` re-validates stored license on every `scanCard`; enforcement is native (not Dart-only).
- **Key hygiene:** Public key `eb62329a…1f61` aligned Dart/Kotlin/Swift; private seed gitignored + pubignored, not in git history; `issue_license.dart` excluded from pub; no license/PAN logging in plugin sources.
- **Enforcement gap:** Tokens cannot be forged, but **clients can remove checks** — especially iOS (P04-001).

### Bypass paths (threat summary)

```mermaid
flowchart TD
  attacker[UnlicensedApp] --> iosA["Edit public Swift gate + LENS24F_IOS_SOURCE=1"]
  attacker --> iosB["Vendor Lens24.xcframework + custom bridge"]
  attacker --> andA["MIT lens24 SDK + watermark off"]
  attacker --> andB["Fork plugin Kotlin, drop gate"]
  iosA --> prodScan[Production scan without token]
  iosB --> prodScan
  andA --> prodScan
  andB --> prodScan
```

`ios/lens24f.podspec` source-mode `prepare_command` exits early when `Frameworks/Lens24.xcframework` exists, so a prior customer `pod install` plus `LENS24F_IOS_SOURCE=1` builds the **editable** gate against the real recognizer. `Lens24.xcframework` headers expose no license API.

### STRIDE (engineering view)

| Category | Risk | Status | IDs |
|----------|------|--------|-----|
| Spoofing (forged token) | Attacker mints `L24.1` without private key | Mitigated (Ed25519) | — |
| Tampering (payload) | Alter signed JSON | Mitigated (sig + canonical check) | — |
| Tampering (client) | Strip gate / watermark in open sources or MIT SDK | **Not mitigated** | P04-001, P04-003, P04-012 |
| Repudiation | Deny issuance | N/A offline; ledger → Phase 21 | P04-011 |
| Information disclosure | Private key / license in logs | Key in tree (P04-007); no log leak found | P04-007 |
| Denial of service | — | Low priority | — |
| Elevation (eval → licensed) | Reset trial, clock back, hide watermark | Partial / weak | P04-008, P04-009, P04-012 |

### Positive controls

| Control | Location |
|---------|----------|
| Offline Ed25519 verify | `Lens24LicenseVerifier` (Kotlin/Swift), `tool/license/license_token.dart` |
| Scan-time re-check | `Lens24LicenseGate.resolveScanAccess` |
| 30-day eval + watermark | Plugin sets trial watermark; trial anchor Keychain (iOS) / SharedPreferences (Android) |
| Minting tool | `tool/issue_license.dart` (not on pub) |
| Cross-platform public key | `license_public_key.dart`, `Lens24LicensePublicKey` |

### P0 remediation epic (P04-001)

1. Implement license verify + eval watermark **inside** closed `Lens24.xcframework` (lens24i); refuse scan or burn watermark into recognizer UI layer.
2. Stop shipping gate/watermark logic in public lens24f sources and pub tarball (private bridge or prebuilt-only `lens24f.xcframework`).
3. Restrict `LENS24F_IOS_SOURCE=1` to maintainer credentials / private lens24i.
4. Rebuild and tag **lens24f-ios**; align plugin version pins.

### Remediation delivered (lens24f)

| ID | Deliverable |
|----|-------------|
| P04-002 | INTEGRATION §7 honest-use on both platforms |
| P04-003 | INTEGRATION §7 Android MIT accepted-risk note |
| P04-004 | Tink Base64 + `org.json` test dep; JVM verify tests |
| P04-005 | `tool/license/generate_test_vectors.dart`, `test/fixtures/license_vectors.json`, Dart + Kotlin tests |
| P04-006 | iOS hyphen bundle-id regex (issuer + Swift) |
| P04-007 | `LENS24_LICENSE_SEED_FILE`, `tool/keys/README.md` rotation runbook |
| P04-008–P04-010, P04-013 | Native gates/verifiers + INTEGRATION §7 id mismatch |
| P04-011 | Documented `L24.1` rotation limits in INTEGRATION + keys README |
| Partial P04-001 | `LENS24_MAINTAINER=1` guard on source-mode `pod install` |

### Phase 4 summary

| Severity | Open |
|----------|------|
| P0 | **P04-001** (GA blocker per product decision) |
| P1 | — (P04-002–P04-007 fixed or mitigated) |
| P2 | **P04-012** (watermark; tied to P04-001); P00-007 (documented via P04-003) |

**Next:** Phase 6 (iOS shim). Track **P04-001** as a separate remediation epic (lens24i + lens24f-ios) before marketing GA.

---

## Phase 5 — Card data, PCI, and privacy

**Tier:** A  
**Status:** Complete (audit + lens24f remediate 2026-09-29)  
**Exit criteria:** Outline for integrator responsibilities to reduce PCI scope — **met** ([INTEGRATION.md](INTEGRATION.md) §7).

### Verdict

- **Fields:** PAN always on success; optional holder, expiry, JPEG (`saveCardImage`, default off). **No CVV.**
- **Network:** No plugin/SDK telemetry found; offline scan path only.
- **Logging:** Plugin Dart/Kotlin/Swift does not log card data. Native SDK debug paths may expose PII via `toString` / `description` (P05-003, P05-004).
- **Screen capture:** Android release scanner uses `FLAG_SECURE`; iOS bridge adds app-switcher black cover (P05-005; requires lens24f-ios republish for vendored customers).
- **At rest:** Transient Android cache JPEGs mitigated by plugin sweep + post-scan delete; license trial timestamps only (Keychain / SharedPreferences). See P00-005 for PrivacyInfo manifests.

### Data flow

```mermaid
flowchart LR
  camera[Camera frames] --> sdk["Native SDK lens24a / lens24i"]
  sdk -->|"PAN name expiry"| bridge[Plugin bridge]
  sdk -->|"JPEG optional"| cacheFile["Android cacheDir JPEG transient"]
  cacheFile --> bridge
  bridge -->|"MethodChannel map"| dart[ScannedCard]
  dart --> integrator["Integrator PSP tokenization UI"]
```

### Retention (engineering view)

| Data | Where | Lifetime | Cleared by |
|------|--------|----------|------------|
| Camera frames | Native recognizer buffers | During scan | SDK stop / VC dismiss |
| PAN / name / expiry | Intent / channel / Dart `String` | Until GC / app exit | Integrator must not persist |
| Card JPEG | Android `cacheDir/lens24/card_image_*.jpg` | Until read or sweep | SDK + plugin `encodeCardImageBase64`; plugin `sweepStaleCardImages` |
| Card JPEG base64 | Dart optional field | Until GC | Integrator discards after use |
| License trial anchor | Keychain / SharedPreferences | 30-day eval | Not card data |
| App-switcher snapshot | iOS system | Multitasking UI | Bridge privacy cover while scanner open |

### Positive controls

| Control | Location |
|---------|----------|
| No CVV in API | `ScannedCard`, native `Card` / `Lens24Result` |
| Default no card image | `CardScanOptions.saveCardImage == false` |
| Post-scan cache delete | `Lens24fPlugin.encodeCardImageBase64`, `CardImageCache.deleteQuietly` |
| Stale JPEG sweep | `Lens24fPlugin.sweepStaleCardImages` |
| iOS multitasking cover | `ScanCardViewController` resign-active overlay |
| Integrator PCI outline | INTEGRATION.md §7 |
| Sensitive dartdoc | `lib/scanned_card.dart` |

### Remediation delivered (lens24f)

| ID | Deliverable |
|----|-------------|
| P05-001, P05-008 | INTEGRATION.md §7 + example warning |
| P05-002 | `sweepStaleCardImages` + unit test |
| P05-005 | App-switcher cover in `ScanCardViewController` |
| P05-006, P05-007 | Documented in INTEGRATION §7 |

### Phase 5 summary

| Severity | Open |
|----------|------|
| P0 | — |
| P1 | — (P05-001 fixed) |
| P2 | P05-003, P05-004 (native SDK); P05-002/006/007 mitigated or documented |

**iOS verification:** App-switcher cover not compile-tested in this pass (vendored binary path default); source change is in public bridge Swift.

**Next:** Phase 6 (iOS shim and binary distribution).

---

## Phase 18 — Threat modeling: integrator misuse

**Tier:** A  
**Status:** Complete (audit + docs remediate 2026-09-29)  
**Exit criteria:** Top misuse scenarios covered in INTEGRATION outline or P1 tasks — **met** (§2 guard + checklist).

### Misuse catalog

| Scenario | Likelihood | Product response | Control | IDs |
|----------|------------|------------------|---------|-----|
| Store build ships without `LENS24_LICENSE` | High | Silent evaluation + watermark | INTEGRATION §2 `kReleaseMode` guard; checklist | P18-001 |
| Key committed to git / shared in chat | Medium | Key works only for bound ids | Checklist; id binding | P18-002, P18-003 |
| One purchased key used for many apps | Medium | `invalid_license` for wrong id | Ed25519 verifier | P18-003 |
| Fork plugin / MIT SDK, remove gate | Medium (Android), lower (iOS binary) | Not technically prevented | P04-001, P04-003; LICENSE | P18-004 |
| `scan` from worker isolate | Low | Channel / engine errors | INTEGRATION §2 main isolate | P18-005 |
| Concurrent `scan` | Low | `already_scanning` | Native plugin | P18-006, P03-001 |
| R8 removes license checks | Low | Gate reachable from plugin registrant | `example` release APK built (local lens24a SDK); INTEGRATION checklist | P18-007 |
| Resell lens24f-ios binaries | Low | Contractual | LICENSE §2; Phase 21 | P18-008 |
| Flavor id mismatch at release | Medium | Wrong id → invalid or prior key | Checklist; P04-013 | P18-009 |

### Hardening recommendations

| Layer | Action | Status |
|-------|--------|--------|
| Docs | Production init guard + pre-release checklist (INTEGRATION §2) | Done |
| Docs | Cross-link misuse to §7 card data and §8 license honest-use | Existing |
| Code backlog | `Lens24f.licenseStatus()` (licensed / trial / expired) for CI assertions | Open |
| Code backlog | P04-001 binary gate inside Lens24 XCFramework | Open |
| Commercial | Phase 21 terms for redistribution and key sharing | Open |

### Phase 18 summary

| Severity | Open |
|----------|------|
| P0 | — |
| P1 | — (P18-001 mitigated) |
| P2 | P18-004 (P04 epic); P18-008 (contract) |

**R8 verification:** `flutter build apk --release` in `example/` succeeded (~61.7 MB APK, R8 on); built against **local** lens24a, not Maven — compile-only evidence for P18-007.

**Next:** Phase 7 — see Phase 7 section below.

---

## Phase 6 — iOS plugin shim and binary distribution

**Tier:** A  
**Status:** Complete (audit + lens24f remediate 2026-09-29)  
**Exit criteria:** Customer integrates with lens24f + pod install + lens24f-ios only — **met** (no lens24i for customers; SPM manifest removed).

### Integrator checklist (summary)

| Item | Status |
|------|--------|
| CocoaPods + git + network on first `pod install` | Documented INTEGRATION §4 |
| Closed binary fetch from lens24f-ios (intentional) | Documented + stamp file |
| iOS 15+, physical device, `NSCameraUsageDescription` | Documented |
| No iOS Simulator with current XCFrameworks | Documented (P06-004 open for stub) |
| SPM not supported; CocoaPods for lens24f | Package.swift removed |
| Privacy: plugin `lens24f_privacy`; Lens24 manifest gap | P00-005 mitigated |
| ~10 MB IPA impact; export compliance note | INTEGRATION §4 |

### Maintainer runbook

See [ios/BINARY_DISTRIBUTION.md](../ios/BINARY_DISTRIBUTION.md): version bump → build XCFrameworks → publish **new** tag (no force-retag) → clean-machine `pod install` → device smoke. **P06-001:** republish binaries for Phase 4/5 Swift fixes.

### Positive controls

| Control | Location |
|---------|----------|
| `prepare_command` on local Flutter pods | CocoaPods 1.17 `PodSourcePreparer` |
| Version-stamped framework fetch | `Frameworks/.lens24f-ios-tag` |
| Maintainer-only source mode | `LENS24_MAINTAINER=1` + `LENS24F_IOS_SOURCE=1` |
| Non-destructive release tags | `publish_lens24f_ios.sh` |
| lens24f-ios tag `v0.0.1` on GitHub | `git ls-remote` (P00-004) |

### Phase 6 summary

| Severity | Open |
|----------|------|
| P0 | — (P00-002, P00-003 fixed) |
| P1 | **P06-001** (republish binaries); **P06-004** (simulator) |
| P2 | P06-006, P06-007, P06-009; P00-005 partial (Lens24 binary manifest in lens24i) |

**Next:** Phase 7 — see Phase 7 section below.

---

## Phase 7 — Android plugin shim and Maven SDK

**Tier:** B  
**Status:** Complete (audit + lens24f remediate 2026-09-29)  
**Exit criteria:** No P0 on **customer** Maven release path — **not met** until **P07-001** (Maven `3.0.0` API drift vs plugin); dependency **resolve** verified.

### Integrator checklist (summary)

| Item | Status |
|------|--------|
| Maven `io.github.vlasentiy:lens24` (no lens24a clone) | Documented INTEGRATION §5 |
| Do not apply `lens24_include.gradle` in host apps | Documented §5 + example comment |
| `applicationId` / license binding | Existing §2 |
| minSdk **24+**, ABIs armeabi-v7a / arm64-v8a | INTEGRATION §5 |
| Manifest merge CAMERA / FLASHLIGHT / VIBRATE | INTEGRATION §5 |
| R8: SDK `proguard-customer.pro`; verify release APK | §2 checklist; P18-007 |
| 16 KB page size (Play) | lens24a native link flag; noted §5 |
| Predictive back merge | INTEGRATION §5 |

### Maintainer runbook

See [android/BINARY_DISTRIBUTION.md](../android/BINARY_DISTRIBUTION.md): sibling **lens24a**, `lens24.properties` / `lens24.properties.example`, `useLocal=false` to mimic licensees. Publish new **`lens24`** artifacts from **lens24a**; then bump `lens24MavenVersion` in lens24f.

### Positive controls

| Control | Location |
|---------|----------|
| Maven when `:lens24-sdk` absent | `android/build.gradle` |
| `useLocal=false` forces Maven | `lens24_include.gradle` |
| JitPack removed | `android/build.gradle` |
| SDK consumer ProGuard | lens24a `proguard-customer.pro` |
| 16 KB max page size | lens24a `CMakeLists.txt` |
| Activity lifecycle + scan results | `Lens24fPlugin.kt` |

### Verification (2026-09-29)

- `android/lens24.properties` with `useLocal=false`: Gradle logs Maven `io.github.vlasentiy:lens24:3.0.0`; `:dependencies` resolves artifact from Central.
- `:lens24f:compileDebugKotlin` with Maven pin **fails** (unresolved `CardImageCache`, `RESULT_CARD_IMAGE_URI`, watermark APIs) — **P07-001**.
- Same compile with local `:lens24-sdk` **succeeds**.
- `flutter test` — 21 passed.

### Phase 7 summary

| Severity | Open |
|----------|------|
| P0 | — |
| P1 | **P07-001** (republish Maven lens24 + bump pin) |
| P2 | P07-004; P07-002 mitigated |

**Next:** Phase 8 — see Phase 8 section below.

---

## Phase 8 — Cross-platform recognition parity (lens24i ↔ lens24a)

**Tier:** A  
**Status:** Complete (audit-only 2026-09-30)  
**Exit criteria:** Intentional differences documented; unintentional drift flagged P1+ — **met**.

### Method

- Compared `ios/lens24i/Lens24/CrossPlatform/**` with `android/lens24a/sdk/src/main/cpp/crossplatform/CrossPlatform/**` (**58** `.cpp`/`.h` files).
- Normalized diffs: `diff -w -B --strip-trailing-cr` with comment-line ignore where noted.
- **39** files differ only by ≤14 lines (mostly Android’s 7-line “Created by Vladimir Tchernitski” header absent on iOS); **19** files have substantive drift.
- Model parity: all **8** paired `.prototxt` / cascade `.xml.gz` files byte-identical; `.caffemodel.gz` differ in on-disk encoding only — decoded weights match (**max abs diff 0.0**; Android `fp16_data` field in `caffe.proto`).

### Parity matrix

| Feature | iOS | Android | Notes |
|---------|-----|---------|-------|
| PAN layout (4×4 → 16 digits) | Yes | Yes | Same |
| Luhn check | Yes | Yes | Same |
| First-digit BIN gate | 2, 4, 5, **6, 9** | 2, 4, 5 only | **Drift** P08-001 |
| 2-series second digit rule | `2` then `2` only | Same | **Shared bug** P08-006 |
| Expiry (MMYY, 5 attempts) | Yes | Yes | Cascade rect pick differs P08-005 |
| Holder name pipeline | Same nets | Same nets | ROI/char rect differs P08-005 |
| Edge detect + torch (`kNonTorchTries=10`) | Same algo | Same algo | Guards/atomics differ P08-003 |
| Camera buffer | NV12, dynamic `bytesPerRow` | YV12 1280×720 after JNI rotate | Intentional P08-009 |
| Card image grab timing | After text phases; any mode combo | Only inside Number\|Date; before name | **Drift** P08-004 |
| `RecognitionDidFinish` phases | Name callback if Name mode on | Always sends Name (`isFinal`) | **Drift** P08-004 |
| `Deploy()` | `bool` | `void` | **Drift** P08-004 |
| Public enums | `Lens24Mode` / `Lens24Orientation` | `Lens24RecognizerMode` / `…Orientation` | Intentional (names only) |
| Model weights | FP32 files | FP16 on disk | Intentional P08-010 |
| Wire to lens24f | `Lens24Result` month+year → `MM/yy` | `Card` `MM/yy` | Same at channel layer |
| Async vs sync result delivery | `Lens24ResultMode` | JNI `isFirst` / `isFinal` only | Intentional (native SDK) |

### Drift heatmap (substantive diff lines, top 10)

| Lines | File |
|------:|------|
| 282 | `Recognizer/RecognitionCore.cpp` |
| 100 | `CV/canny.cpp` (NEON/OpenCV header; not algorithm) |
| 60 | `Recognizer/FrameStorage.cpp` |
| 59 | `Recognizer/NameRecognizer.cpp` |
| 55 | `CaffePredictor/CaffeNeuralNetwork.cpp` |
| 52 | `Recognizer/DateRecognizer.cpp` |
| 49 | `Recognizer/RecognitionCore.h` |
| 35 | `Include/Public/Enums.h` (renames) |
| 34 | `Recognizer/RecognitionResult.cpp` |
| 33 | `Recognizer/NumberRecognizer.cpp` |

### Positive controls

| Control | Evidence |
|---------|----------|
| Identical Caffe weights (8 nets) | FP16 decode vs FP32; max diff 0.0 |
| Identical prototxt + Haar cascades | Byte match across asset trees |
| Same Luhn + 16-digit recognition path | Shared algorithm structure |
| lens24f expiry wire format | `MM/yy` on both bridges |

### Remediation bundling

| Track | Ship with |
|-------|-----------|
| lens24a: P08-001–004 (and CrossPlatform API for **P07-001**) | New Maven `lens24` + `lens24MavenVersion` bump |
| lens24i: P08-005 (date rects), P08-010 (FP16 models) | **P06-001** lens24f-ios republish |
| Both: P08-006 BIN rule, P08-007 single source | Maintainer epic; CI in **P00-009** |
| Docs: P08-008 card scope | Phase 16 |

### Phase 8 summary

| Severity | Open |
|----------|------|
| P0 | — |
| P1 | P08-001, P08-002, P08-003, P08-004, P08-005, P08-006, P08-007 |
| P2 | P08-008, P08-009 (intentional platform choices), P08-010, P08-011 |

**Next:** Phase 9 — see Phase 9 section below.

---

## Phase 9 — Native SDK clean architecture (lens24i)

**Tier:** A  
**Status:** Complete (audit-only 2026-09-30)  
**Exit criteria:** Top refactor themes ranked and mapped to P1/P2 — **met** (15 themes, no implementation).

**Scope:** `Lens24/**` excluding bulk `Vendors/` (GPUImage, Caffe, protobuf trees) except at integration boundaries; includes `CrossPlatform/`, `CardRecognizer/`, `Lens24Sim`, `Lens24Example` as reference only.

### Layering (maintainer view)

```mermaid
flowchart TB
  Host[Host_or_lens24f_bridge] --> Facade[Lens24_mm]
  Facade --> GPUImage[GPUImage_OpenGLES]
  Facade --> Core[CRecognitionCore]
  Core --> SC[CServiceContainer]
  SC --> Rec[Number_Date_Name_recognizers]
  Rec --> Stack[Caffe_protobuf_OpenCV_3_0]
  Core --> Bridge[CRecognitionCoreDelegate_Lens24Delegate]
  Bridge --> Result[Lens24Result_NSDictionary]
```

iOS-specific Obj-C++ is ~1,700 lines (`Lens24.mm` **872**); static `Lens24/lib` ~13 MB, `include` ~9.3 MB.

### Evidence (2026-09-30)

| Item | Finding |
|------|---------|
| Deployment | Shipped `Lens24` **minos 15.6** (`vtool`); lens24f bridge **15.0**; podspec / INTEGRATION §4 claim 15.0 — **P09-001** |
| Exports | ObjC: `Lens24`, 7× `GPUImage*`, `Lens24Delegate`, `WO*` helpers; **~5974** global symbols (**~5591** C++ mangled) — **P09-008** |
| Dead API | `WONumberSamples`, `WODateSamples`, `WOHolderSamples` in `Lens24.h`, no definitions |
| Cache | Model decompress to `Caches/<basename>` without SDK version |
| Tests | Targets: Lens24, Lens24Sim, Lens24Example — **no XCTest** |
| Binaries in git | `Lens24.framework`, `Lens24.xcframework`, `dist/*.zip` tracked |

**Doc note:** [INTEGRATION.md](INTEGRATION.md) §4 states minimum iOS 15.0 for `Lens24.xcframework`; current binary is **15.6**. Fix with **P09-001** republish or Phase 17.

### Ranked refactor themes

| Rank | ID | Theme | Sev | Related |
|------|-----|-------|-----|---------|
| 1 | P09-001 | Align minos 15.6 vs documented 15.0 | P1 | P06-001 |
| 2 | P09-002 | Versioned model decompression cache | P1 | P08-010 |
| 3 | P09-003 | Replace GPUImage (GLES + symbol leak) | P1 | P06-004 |
| 4 | P09-004 | Decompose `Lens24.mm` god object | P1 | P04-001 |
| 5 | P09-005 | XCTest + CrossPlatform fixtures | P1 | P08-007, P00-009 |
| 6 | P09-006 | Remove hard-coded 1280×720 geometry | P2 | P08-009 |
| 7 | P09-007 | Remove global UIView/NSString categories | P2 | — |
| 8 | P09-008 | Symbol hygiene + WO/walletone legacy | P2 | Phase 14 |
| 9 | P09-009 | Typed result / delivery state machine | P2 | P05-004 |
| 10 | P09-010 | Modernize Obj-C++ bridge | P2 | — |
| 11 | P09-011 | Replace `CServiceContainer` DI | P2 | — |
| 12 | P09-012 | Vendored stack age / Core ML path | P2 | P08-010, Phase 14 |
| 13 | P09-013 | Build settings + binary-in-git | P2 | P00-009 |
| 14 | P09-014 | `Lens24Sim` behavior | P2 | P06-004 |
| 15 | P09-015 | README / SPM drift | P2 | Phase 17 |

### Positive controls

| Control | Location |
|---------|----------|
| Weak delegate → recognizer (no retain cycle) | `Lens24Delegate`, `WOTorchDelegate` |
| GPUImage delegate cleared in `dealloc` | `Lens24.mm` |
| Safe `CVPixelBuffer` lock + plane checks | `willOutputSampleBuffer` |
| Main-thread delivery (no `dispatch_sync` to main from worker) | `Lens24Delegate` |
| `Deploy()` failure → `Lens24ErrorCodeModelLoadFailed` | `deployWithMode` |
| Worker frame snapshot + `shared_from_this` | `RecognitionCore.cpp` (CrossPlatform) |

### Phase 9 summary

| Severity | Open |
|----------|------|
| P0 | — |
| P1 | P09-001 … P09-005 |
| P2 | P09-006 … P09-015 |

**Next:** Phase 10 — see Phase 10 section below.

---

## Phase 10 — Native SDK clean architecture (lens24a)

**Tier:** E  
**Status:** Complete (audit-only 2026-10-05)  
**Exit criteria:** Top refactor themes ranked and mapped to P1/P2 — **met** (15 themes, no implementation).

**Scope:** `sdk/src/main/java/lens24/**`, `sdk/src/main/cpp/crossplatform/jniImpl/`, CrossPlatform recognizer boundary at JNI; skip bulk `eigen/`, `opencv2/` vendored trees except integration notes.

### Layering (maintainer view)

```mermaid
flowchart TD
  hostApp[HostApp or Lens24fPlugin] --> scanIntent[ScanCardIntent and ScanCardActivity]
  scanIntent --> initFrag[InitLibraryFragment deploy]
  scanIntent --> scanFrag[ScanCardFragment UI]
  scanFrag --> scanMgr[ScanManager]
  scanMgr --> renderThr[RenderThread GL plus camera owner]
  renderThr --> camMgr[CameraManager CameraX 1280x720]
  camMgr --> yuv[YuvUtils YV12 copy per frame]
  yuv --> procThr[ProcessFrameThread]
  procThr --> recCore[RecognitionCore static singleton]
  initFrag --> recCore
  recCore --> ndk[RecognitionCoreNdk static callbacks]
  ndk --> jni["CardRecognizer-jni.cpp g_core plus static buffers"]
  jni --> cpp[CrossPlatform CRecognitionCore worker thread]
  cpp --> delegate[jniImpl RecognitionCoreDelegate]
  delegate --> ndk
```

Java SDK surface ~6.5k lines under `lens24/`; largest types: `RenderThread` (583), `CameraManager` (480), `ScanCardFragment` (421), `CardDetectionStateView` (416), `ScanManager` (407). JNI entry: `CardRecognizer-jni.cpp` (340) + `RecognitionCoreDelegate.cpp` (288).

### JNI safety matrix

| Surface | Risk | Evidence | Theme |
|---------|------|----------|-------|
| `nativeProcessFrameYV12` | OOB read / wrong geometry | No `GetArrayLength`; static 720×1280 buffers; Java always `(1280,720)` | **P10-004**, **P08-009** |
| `GetByteArrayElements` | Unnecessary copy-back | `ReleaseByteArrayElements(..., 0)` on read-only input | **P10-004** |
| `nativeSetDataPath` / deploy | Partial model load | Mode bitmask gates asset paths; deploy-once in Java | **P10-001**, **P10-002** |
| Static `g_core` + frame temps | One core per process | File-scope buffers in JNI | **P10-006** |
| `RecognitionDidFinish` | Swallowed Java errors | `ClearJniException` after `CallStaticVoidMethod`; `catch(...)` + `ThrowNew` on worker | **P10-014** |
| Global refs | Leak if core outlives JVM teardown | Cached in delegate ctor; `DeleteGlobalRef` in dtor via `JniHelpers` | Positive control |
| UTF strings | Leak on failure path | `GetJStringContent` releases on success | Positive control |

### Thread map

| Thread / executor | Work | Handoff |
|-------------------|------|---------|
| Main | Activity/Fragment, CameraX bind/unbind, overlay invalidate, recognition result `Handler` | `RecognitionCoreNdk` messages |
| `RenderThread` | EGL preview, owns `CameraManager` open/release | `Handler` IPC to camera |
| `mAnalysisExecutor` (single) | CameraX `ImageAnalysis`, `YuvUtils.imageToYv12`, `processFrame` | Latest frame to `ProcessFrameThread` |
| `ProcessFrameThread` | `processFrameYV12` → native | `onFrameProcessed` → main `ScanManagerHandler` |
| CrossPlatform worker | `ProcessFrameThreaded` (`std::thread [this]`) | `RecognitionCoreDelegate` attach → static Java callbacks |

Races: torch `enableTorch` from render + main (**P10-012**); static JNI callbacks vs `shutdown()` (**P10-006**); analysis callback after pause partially gated (**P10-012**).

### Evidence (2026-10-05)

| Item | Finding |
|------|---------|
| Deploy once | `RecognitionCore.java:47-53` `sDeployed`; `CardRecognizer-jni.cpp:153-196` mode-gated paths |
| Deploy errors | `CRecognitionCore::Deploy` early return; Java still marks deployed — **P10-002**, **P08-004** |
| Camera | `FALLBACK_RULE_NONE`, 1280×720 only — **P08-009**, **P10-004** |
| Results | `ScanCardActivity` puts JPEG bytes + cache path — **P10-011**, **P05-002** |
| ProGuard | `proguard-customer.pro` two keep lines; library `-dontobfuscate` — **P10-013** |
| Maven API drift | Plugin needs `CardImageCache`, `RESULT_CARD_IMAGE_URI` — **P07-001**, **P10-009** |
| Copyright diff | 58-file header deletion in lens24a working tree (not committed in lens24f audit) — **P10-007** |
| Tests | Zero unit/instrumentation tests — **P10-008** |

### Ranked refactor themes

| Rank | ID | Theme | Sev | Related |
|------|-----|-------|-----|---------|
| 1 | P10-001 | Deploy-once vs per-scan recognition mode | P1 | Lens24fPlugin scan options |
| 2 | P10-002 | Propagate native deploy failure | P1 | P08-004 |
| 3 | P10-003 | Crash-safe model cache (assets + `.gz`) | P1 | P09-002 |
| 4 | P10-004 | JNI frame validation + geometry | P1 | P08-009 |
| 5 | P10-005 | Init/scan fragment lifecycle + permissions | P1 | — |
| 6 | P10-006 | Process-global singletons (Java + JNI) | P1 | P08-003 |
| 7 | P10-007 | Copyright / key hygiene in lens24a tree | P1 | P08-011, Phase 14 |
| 8 | P10-008 | Tests and CI for SDK | P1 | Phase 18 |
| 9 | P10-009 | Public API stability tooling | P1 | P07-001 |
| 10 | P10-010 | Split god classes; camera ↔ core boundary | P1 | P09-004 |
| 11 | P10-011 | Result Intent image delivery | P2 | P05-002 |
| 12 | P10-012 | Frame pipeline perf + lifecycle hygiene | P2 | P08-009 |
| 13 | P10-013 | Consumer R8 explicit JNI keeps | P2 | P07-004 |
| 14 | P10-014 | JNI callback error handling | P2 | — |
| 15 | P10-015 | Release logging of cardholder PII | P2 | P05-003 |

### Positive controls

| Control | Location |
|---------|----------|
| Global jclass/method refs; attach-safe `DeleteGlobalRef` | `RecognitionCoreDelegate`, `TorchDelegate`, `JniHelpers.h` |
| `GetStringUTFChars` / `ReleaseStringUTFChars` paired | `CardRecognizer-jni.cpp` |
| Versioned model cache dir | `NeuroDataHelper` + `NEURO_DATA_VERSION` |
| `STRATEGY_KEEP_ONLY_LATEST` + latest-wins in `ProcessFrameThread` | `CameraManager`, `ProcessFrameThread` |
| `image.close()` in `finally` | `CameraManager` analyzer |
| Stride-aware YUV copy (when not fast-path) | `YuvUtils` |
| Camera unbind on main without blocking render join | `CameraManager` |
| `WeakReference` in `ScanManagerHandler` | `ScanManagerHandler` |
| `ScanCardActivity` `exported=false`, portrait, release `FLAG_SECURE` | Manifest + activity |
| Demo Activity Result API + `project(":sdk")` | `demo/` |
| Linker 16 KB page size | `CMakeLists.txt` `max-page-size=16384` |
| `Lens24.release()` / `RecognitionCore.shutdown()` documented per-process | `Lens24.java`, `RecognitionCore.java` |
| `keys/`, `private.properties` gitignored | lens24a `.gitignore` |

### Phase 10 summary

| Severity | Open |
|----------|------|
| P0 | — |
| P1 | P10-001 … P10-010 |
| P2 | P10-011 … P10-015 |

Remediation for customer-visible Android fixes ships with a new Maven `lens24` artifact (**P07-001**); lens24f audit did not modify lens24a sources.

**Next:** Phase 17 — see Phase 17 section below.

---

## Phase 17 — Documentation coherence

**Tier:** B  
**Status:** Complete (audit-only 2026-10-06)  
**Exit criteria:** Every INTEGRATION integrator step has a verified code/doc anchor or logged P1 gap — **met** (anchor matrix below; P1 gaps **P17-001**, **P17-002**, **P09-001**, **P07-001**).

**Scope:** Customer docs in lens24f — [INTEGRATION.md](INTEGRATION.md), [README.md](../README.md), [CHANGELOG.md](../CHANGELOG.md), example in-app guide (`plugin_guide_section.dart`, `example_lens24.dart`, `demo_home_page.dart`); pins in `pubspec.yaml`, `ios/lens24f.podspec`, `android/gradle.properties`, `android/build.gradle`. Maintainer-only: [android/BINARY_DISTRIBUTION.md](../android/BINARY_DISTRIBUTION.md), [ios/BINARY_DISTRIBUTION.md](../ios/BINARY_DISTRIBUTION.md). Sibling drift logged (no commits): lens24i/lens24a READMEs and lens24a CHANGELOG. Commercial/checkout claims deferred to **Phase 21**.

### Doc ↔ code flow (customer lane)

```mermaid
flowchart LR
  subgraph customerDocs [Customer docs]
    INT[INTEGRATION.md]
    RM[README.md]
    CL[CHANGELOG.md]
    EX[example guide widgets]
  end
  subgraph code [Verified anchors]
    DART[lib and example_lens24.dart]
    AND[android/build.gradle gradle.properties]
    IOS[ios/lens24f.podspec]
  end
  INT --> DART
  INT --> AND
  INT --> IOS
  RM --> INT
  EX --> INT
```

### INTEGRATION step anchor matrix

| Step | Doc location | Code / doc anchor | Status |
|------|----------------|-------------------|--------|
| Pre-start | Intro, Commercial licensing | [LICENSE](../LICENSE), `tool/keys/README.md` | **Verified** |
| §1 Add dependency | `pubspec.yaml`, git `ref:` | `pubspec.yaml` `version: 0.0.1` | **Verified** |
| §2 Init (production) | `--dart-define`, release guard | `lib/lens24f.dart`, `example_lens24.dart` | **Verified** |
| §2 Pre-release checklist | R8, isolate, no binary redistribution | `Lens24fPlugin.kt`, `proguard-customer.pro` (SDK) | **Gap** — Maven **3.0.0** path broken until **P07-001** (**P17-002**) |
| §2 Evaluation / invalid key | trial, `invalid_license` | native gates + Dart `Lens24f.init` | **Verified** |
| §3 Scan / errors | sealed results, channel codes | `lib/src/`, Kotlin/Swift plugin mapping | **Verified**; UI option asymmetry **P03-006** (**P17-011**) |
| §3 Golden path | Phase 11 audit log + example files | `demo_home_page.dart`, `example_lens24.dart` | **Gap** — AUDIT_LOG not integrator-facing (**P17-007**) |
| §4 iOS setup | 15.0, device, pod clone lens24f-ios | `lens24f.podspec` `platform :ios, '15.0'`, `prepare_command` tag `v#{version}` | **Gap** — binary **minos 15.6** (**P09-001**, **P17-001**) |
| §5 Android (Maven-only) | checklist, do not clone lens24a | `android/build.gradle`, `lens24MavenVersion=3.0.0` | **Verified** checklist; **Gap** on compile (**P07-001**, **P17-002**) |
| §5 Permissions / manifest merge | CAMERA, predictive back | lens24a SDK `AndroidManifest.xml` (Maven artifact) | **Verified** |
| §6 Version alignment | lens24f ↔ lens24f-ios tag | `0.0.1` → `v0.0.1` | **Partial** — missing Maven row (**P17-006**) |
| §7 Card data / PCI | fields, integrator duties | `ScannedCard`, §7 tables (**P05-001** in doc) | **Verified**; iOS switcher note vs **P06-001** (**P17-012**) |
| §8 Security | offline license, MIT Android SDK | **P04-003**, signing key paths | **Verified** |
| §9 Technical support | email | matches Commercial table | **Verified** |

No integrator-facing step **requires** cloning lens24i or lens24a; §5 and BINARY_DISTRIBUTION quarantine maintainer paths (**P07-002** mitigated for example `lens24_include.gradle`).

### Proposed INTEGRATION.md TOC (future edit — not applied this phase)

1. What you need before you start  
2. Commercial licensing (cross-link Phase 21 when written)  
3. Add the dependency  
4. Initialize the license (production, checklist, evaluation, invalid key)  
5. Scan a card (options table incl. **P03-006** quirks, errors, golden path → `example/` only)  
6. iOS setup (+ **§6.1 Deployment target vs shipped binary (15.6)**)  
7. Android setup (Maven-only checklist unchanged)  
8. **Version alignment** — table: lens24f ↔ lens24f-ios tag ↔ `io.github.vlasentiy:lens24` (from `lens24MavenVersion`)  
9. Card data and integrator responsibilities  
10. Security and expectations  
11. Technical support  
12. **Appendix: Maintainer-only** — links to `android/` and `ios/` BINARY_DISTRIBUTION only  
13. **Supported cards and platforms** (stub → Phase 16 / **P08-008**)

### Ranked doc defects (Phase 17 themes)

| Rank | ID | Theme | Sev | Related |
|------|-----|-------|-----|---------|
| 1 | P17-001 | iOS 15.0 docs vs 15.6 binary | P1 | P09-001, P06-001 |
| 2 | P17-002 | Maven 3.0.0 doc vs plugin compile | P1 | P07-001 |
| 3 | P17-003 | lens24i README SPM/Flutter vs CocoaPods-only | P1 | P09-015 |
| 4 | P17-004 | lens24a README minSdk 21 vs API 24 floor | P1 | P07-003 |
| 5 | P17-005 | lens24a CHANGELOG vs Maven 3.0.0 | P1 | P10-009 |
| 6 | P17-006 | §6 missing Android version row | P2 | — |
| 7 | P17-007 | Golden path references AUDIT_LOG | P2 | Phase 11 |
| 8 | P17-008 | example/README template | P2 | — |
| 9 | P17-009 | BINARY_DISTRIBUTION version example drift | P2 | — |
| 10 | P17-010 | README links Android SDK repo first | P2 | — |
| 11 | P17-011 | Scan UI option platform asymmetry undocumented | P2 | P03-006 |
| 12 | P17-012 | §7 iOS switcher cover vs vendored binary age | P2 | P06-001 |
| 13 | P17-013 | lens24-lite not in lens24f product story | P2 | — |
| 14 | P17-014 | CHANGELOG Unreleased empty | P2 | — |
| 15 | P17-015 | lens24i README URL inconsistency | P2 | — |

### Positive controls

| Control | Location |
|---------|----------|
| Maven-only Android path; explicit “do not clone lens24a” | INTEGRATION §5 checklist |
| Maintainer local SDK / iOS source flags documented separately | `android/BINARY_DISTRIBUTION.md`, `ios/BINARY_DISTRIBUTION.md`, podspec `LENS24_MAINTAINER` guard |
| Single integrator entry from README | README → INTEGRATION |
| pub.dev documentation URL | `pubspec.yaml` `documentation:` → INTEGRATION on GitHub |
| Example in-app guide matches `example_lens24.dart` snippets | Phase 11 fixes in `plugin_guide_section.dart` |
| iOS customer binary fetch via lens24f-ios tag (not lens24i clone) | podspec `prepare_command`, INTEGRATION §4 |
| `Package.swift` customer binary path (no lens24i path for Flutter) | **P00-002** fixed |
| Version table iOS slice correct for current release | INTEGRATION §6 `0.0.1` / `v0.0.1` |
| Commercial contact consistent | INTEGRATION Commercial + §9 support email |

### Phase 17 summary

| Severity | Open |
|----------|------|
| P0 | — |
| P1 | P17-001 … P17-005 (overlap remediation with P07-001, P09-001, P10-009) |
| P2 | P17-006 … P17-015 |

This phase did not edit INTEGRATION.md, README, CHANGELOG, example copy, or sibling-repo READMEs.

**Next:** Phase 21 — see Phase 21 section below.

---

## Phase 21 — License product, documentation, and commercial sales

**Tier:** A  
**Status:** Complete (audit-only 2026-10-06)  
**Exit criteria:** No P0 doc/code/commercial contradictions; pre-GA sales/licensing tasks listed — **met** (no doc claims free production use; **P04-001** P0 enforcement remains separate).  
**Not legal advice:** findings are engineering/product audit recommendations only.

**Scope:** [LICENSE](../LICENSE), [doc/INTEGRATION.md](INTEGRATION.md) (Commercial licensing, §2, §7–8), [README.md](../README.md), [CHANGELOG.md](../CHANGELOG.md), [pubspec.yaml](../pubspec.yaml), `tool/issue_license.dart`, `tool/license/`, Android/iOS license gates; maintainer notes for `lens24f-ios` LICENSE and lens24i framework identity. Checkout automation not implemented.

**Sales model (recorded):** **Hybrid** — Paddle merchant-of-record for self-serve tiers; enterprise quotes/invoices via Payoneer; manual token issuance v1.

### Identity decisions (required remediation — not applied in this phase)

| Topic | Decision |
|-------|----------|
| **Licensor** | **Vlas Artanov** is the sole licensor/copyright holder in LICENSE files, podspec, `lens24f-ios`, EULA, invoices, Paddle/Payoneer seller profiles. Fix `lens24f-ios` LICENSE line 1 (“Vlasentiy” → Vlas Artanov). |
| **Unchanged technical IDs** | Maven `io.github.vlasentiy`, GitHub URLs, Kotlin `com.vlasentiy.lens24f`, trial Keychain/SharedPreferences service names (renaming resets trials). |
| **Third-party notices** | Upstream authors (PayCards, OpenCV, Caffe, etc.) stay named in notices; Vlas Artanov is commercial product licensor only. |
| **iOS framework bundle ID** | Rename `com.walletone.ios.Lens24` → **`io.github.vlasentiy.lens24`**; error domain **`io.github.vlasentiy.lens24.ErrorDomain`**. Change together: `Lens24.mm` (`kBundleIdentifier`, `Lens24ErrorDomain`) + 4× `PRODUCT_BUNDLE_IDENTIFIER` in `project.pbxproj` (models load via `[NSBundle bundleWithIdentifier:]`). Ship with **P06-001**; supersedes P09-008 “major version” rename note (**P21-002**). |

### License lifecycle (hybrid commercial)

```mermaid
flowchart LR
  discover[Discover pubdev GitHub] --> evaluate["Evaluate: no key, 30-day trial, watermark"]
  evaluate --> purchase{Purchase path}
  purchase -->|self-serve| paddle[Paddle checkout MoR]
  purchase -->|enterprise| quote[Quote Payoneer invoice]
  paddle --> agreement[EULA or order form]
  quote --> agreement
  agreement --> issue["Mint L24.1 token ios android exp ledger"]
  issue --> initLic[Lens24f.init license]
  initLic --> prodScan[Licensed scan]
  prodScan --> renewal{exp reached}
  renewal -->|renew| issue
  renewal -->|lapse| denied[license_required]
```

### Claims matrix (marketing/doc × code)

| Claim | Sources | Code behavior | Status |
|-------|---------|---------------|--------|
| Production requires paid license | LICENSE §1–2, README, INTEGRATION | Per-device 30-day eval without key | Contract + watermark (**P21-006**) |
| Trial + watermark | LICENSE §4, INTEGRATION §2 | 30 days; `Lens24LicenseGate` both platforms | **Verified**; duration undocumented (**P21-010**) |
| Offline, no account | INTEGRATION §8 | No HTTP in plugin native/Dart scan path | **Verified** |
| Key bound to bundle ID / applicationId | INTEGRATION §8 | Ed25519 claims `ios` / `android` | **Verified** |
| Expired key denied | INTEGRATION §2 | `Denied` at scan; no eval fallback | **Verified** |
| Android SDK MIT | LICENSE §3, README | lens24a `LICENSE.md` | **Verified** (**P21-007** positioning) |
| iOS notices “as provided with binaries” | LICENSE §3 | lens24f-ios ships no third-party file | **Gap P21-001** |
| Single licensor Vlas Artanov | LICENSE, podspec | lens24f-ios “Vlasentiy” | **Gap P21-002** |
| Framework identity seller-owned | Product expectation | `com.walletone.ios.Lens24` in shipped XCFramework | **Gap P21-002** → `io.github.vlasentiy.lens24` |
| Fees quoted by scope only | INTEGRATION Commercial | Conflicts with Paddle public pricing | **Gap P21-008** |
| Eval keys on request | INTEGRATION | `issue_license --days` | **Verified** |
| No standalone lens24f-ios redistribution | LICENSE §2 | Public git clone on `pod install` | Contract (**P18-008**) |

**P0 commercial-doc check:** no integrator-facing text implies unlimited free production use. Open **P04-001** is technical enforcement (iOS gate in open bridge), not a “free production” marketing contradiction.

### Pre-GA sales-ops checklist (hybrid)

1. **Vlas Artanov** on all LICENSE/seller surfaces; rename iOS framework ID to `io.github.vlasentiy.lens24` before republish (**P21-002**).
2. EULA / master license + order form: term, app-ID scope, support, termination, refunds, governing law (**P21-003**).
3. `THIRD_PARTY_NOTICES` with iOS binaries + lens24f package (**P21-001**).
4. Website: public tiers (Paddle), ToS, refund policy, privacy policy; licensing contact (**P21-008**, **P21-014**).
5. Paddle: seller verification, SKUs (app-ID pair, annual), webhook → fulfillment backlog (**P21-009**).
6. Payoneer: enterprise invoice template, VAT/reverse-charge notes (**P21-015**).
7. Issuance: default `--days 365`; renewal reminders (**P21-004**).
8. Ledger: customer, order ID, license ID, app IDs, `exp`, tier; plan `L24.2` (**P21-005**, **P04-011**).
9. Fulfillment v1 manual SLA; v2 automated mint with seed in KMS (**P21-009**, **P04-007**).
10. Refund/chargeback runbook vs non-revocable offline tokens (**P21-004**).
11. Document 30-day trial in LICENSE §4 + INTEGRATION (**P21-010**).

### Ranked themes

| Rank | ID | Theme | Sev | Related |
|------|-----|-------|-----|---------|
| 1 | P21-001 | iOS third-party notices missing | P1 | P08-011, Phase 14 |
| 2 | P21-002 | Licensor Vlas Artanov + bundle ID rename | P1 | P09-008, P06-001 |
| 3 | P21-003 | Incomplete commercial LICENSE | P1 | — |
| 4 | P21-004 | Perpetual tokens / no revocation | P1 | P04-011 |
| 5 | P21-005 | No issuance ledger | P1 | — |
| 6 | P21-008 | Public pricing vs INTEGRATION quotes | P1 | Phase 17 |
| 7 | P21-009 | Manual fulfillment / key custody | P1 | P04-007 |
| 8 | P21-006 | Eval in production builds | P2 | P18-001 |
| 9 | P21-007 | Android MIT pricing story | P2 | P04-003 |
| 10 | P21-010 | Undocumented 30-day trial | P2 | — |
| 11 | P21-011 | Trial persistence iOS vs Android | P2 | — |
| 12 | P21-012 | pubspec LicenseRef | P2 | — |
| 13 | P21-013 | SKU / multi-ID pricing | P2 | — |
| 14 | P21-014 | Billing privacy | P2 | — |
| 15 | P21-015 | Tax / invoice runbook | P2 | — |

### Positive controls

| Control | Evidence |
|---------|----------|
| Offline Ed25519 verify; no license server | `Lens24LicenseVerifier` Kotlin/Swift; `license_token.dart` |
| Forged tokens rejected | Shared test vectors (**P04-005**) |
| Expired token → scan denied | `resolveScanAccess` both platforms |
| Clock rollback clamp on trial | `recordAndClampClock` |
| Keychain trial write fail-closed | **P04-009** |
| “Technical assessment only” consistent | README, INTEGRATION, LICENSE, example |
| Honest-use disclosure | INTEGRATION §8 |
| Issuer seed outside git optional path | `LENS24_LICENSE_SEED_FILE`, `tool/keys/README.md` |
| Time-bound eval keys supported | `issue_license --days` |
| Hybrid model recorded for GA planning | This section |

### Phase 21 summary

| Severity | Open |
|----------|------|
| P0 | — (commercial docs); **P04-001** enforcement epic unchanged |
| P1 | P21-001 … P21-005, P21-008, P21-009 |
| P2 | P21-006, P21-007, P21-010 … P21-015 |

No edits to LICENSE, INTEGRATION, README, CHANGELOG, lens24i, or lens24f-ios in this phase.

**Next:** Phase 14 — see Phase 14 section below.

---

## Phase 14 — Dependencies, licenses, supply chain

**Tier:** B  
**Status:** Complete (audit-only 2026-10-08)  
**Exit criteria:** No P0 secret or license contradiction blocking publish — **met** for secrets (**P00-001** reaffirmed); P1 notice/SBOM gaps remain (**P14-001** … **P14-004**).

**Scope:** [LICENSE](../LICENSE), [pubspec.yaml](../pubspec.yaml), [android/build.gradle](../android/build.gradle), `.pubignore` / `.gitignore`, `tool/keys/`; customer paths Maven `lens24` (lens24a), lens24f-ios XCFrameworks (lens24i source for SBOM); qualitative CVE on vendored native stacks. No SPDX file or legal notice text authored this phase.

### License & product layers

| Layer | Customer artifact | License / notices | Gap |
|-------|-------------------|-------------------|-----|
| lens24f pub package | Dart plugin | Commercial [LICENSE](../LICENSE); `LicenseRef-Lens24-Commercial-1.0` | **P14-008** |
| Dart runtime (pub) | `plugin_platform_interface` only | BSD-style (via Flutter SDK) | — |
| Dart dev-only | `cryptography` | Not in published package | Positive |
| Android plugin | Kotlin + Tink 1.16.0 | Apache 2.0 (Tink) | — |
| Android SDK | Maven AAR | MIT + `LICENSE-ThirdParty.txt` in `assets/licenses/` | **P14-011** (surfacing) |
| Android native (in AAR) | Caffe, OpenCV 3.0, protobuf 2.x, libyuv, eigen, PayCards lineage | Listed in third-party file | **P14-003** |
| iOS SDK | `Lens24.xcframework` | Proprietary; no bundled OSS notice file | **P14-001** |
| iOS native | GPUImage, OpenCV, Caffe, protobuf (`Vendors/`) | Same as Android stack (forked trees) | **P14-003**, **P14-004** |
| iOS bridge | `lens24f.xcframework` | Proprietary lens24f-ios | **P14-005** fetch |
| Public MIT source | `vlasentiy/Lens24` | Recognizer forkable — product note | **P14-010** |

```mermaid
flowchart TB
  subgraph customer [Customer receives]
    Pub[lens24f pub package]
    Maven[lens24 AAR MIT]
    XC[lens24f-ios XCFrameworks]
  end
  subgraph notices [Notice files today]
    LF_LICENSE[lens24f LICENSE commercial]
    AAR_TP[lens24a LICENSE-ThirdParty in AAR]
    IOS_TP[missing in lens24f-ios]
  end
  Pub --> LF_LICENSE
  Maven --> AAR_TP
  XC --> IOS_TP
```

### Secrets & publish hygiene (2026-10-08)

| Check | Result |
|-------|--------|
| `dart pub publish --dry-run` | **Pass** — archive lists `tool/keys/README.md`, `license_public_key.dart`, `tool/license/*`; **no** `ed25519_private.hex`, **no** `issue_license.dart`, **no** `doc/AUDIT_*`. 1 warning: dirty git tree (unrelated example/ios files), not secrets. |
| `.pubignore` mirrors private key + audit docs | Yes (**P00-001**) |
| `git ls-files tool/keys/` | `README.md`, `license_public_key.dart` only |
| lens24a `my-public-key.asc` | Untracked; not gitignored (**P14-006**) |
| lens24a `keys/`, `private.properties` | gitignored |

**P0 secret exit:** no path found for private Ed25519 seed or `.asc` in pub/Maven/customer iOS binary docs.

### Qualitative CVE posture (vendored native)

| Component | Pinned / era | Shipped via | CVE posture |
|-----------|--------------|-------------|-------------|
| OpenCV | 3.0 (jni + iOS static) | AAR / Lens24.xcframework | **High** — unmaintained major; image decode paths; no repo scanner |
| protobuf | 2.x fork | Native link | **Medium** — parser C++ |
| Caffe (BVLC fork) | In-tree | Native inference | **Medium** — offline only |
| libyuv, eigen | In-tree | Native | **Low–medium** — see lens24a third-party file |
| GPUImage | iOS Vendors | Lens24 binary | **Low** CVE; **P09-003** symbol export |
| AndroidX CameraX / Material | Maven (lens24a) | AAR | **Low** — Google-maintained coords |
| Tink | 1.16.0 | lens24f plugin AAR | **Low** — Google-maintained |

Dual **CrossPlatform/** trees require duplicate SBOM maintenance until **P08-007**.

### SBOM outline (maintainer template)

Columns: `Component | Version | Location | License | Customer path | CVE note`

Use lens24a [LICENSE-ThirdParty.txt](file:///Users/dn240293avo/Projects/home/android/lens24a/LICENSE-ThirdParty.txt) as the Android native baseline; extend with GPUImage and iOS-only vendored paths under `lens24i/Lens24/Vendors/`. Automate export in **P14-012** / Phase 12.

### THIRD_PARTY_NOTICES outline (future file — not created this phase)

1. **lens24f** — commercial license; Dart deps (`plugin_platform_interface` only at runtime).
2. **Android `io.github.vlasentiy:lens24`** — MIT + full text or pointer to AAR `assets/licenses/`.
3. **iOS `Lens24.xcframework` + `lens24f.xcframework`** — proprietary wrapper + **Embedded open-source** section (OpenCV, Caffe, protobuf, libyuv, eigen, GPUImage, PayCards attribution).
4. **PayCards / legacy Wallet One lineage** — match Android LICENSE.md; iOS code path (**P21-002** bundle ID rename separate).
5. **Integrator note** — Flutter apps must comply with merged Maven manifest SDK **and** pod-vendored XCFrameworks (not visible in `pubspec.lock`).

### `pubspec.yaml` `license:` (integrator note)

- `license: LicenseRef-Lens24-Commercial-1.0` is a custom identifier; pub.dev displays the root **LICENSE** file content (**P14-008** / **P21-012**).
- Runtime pub dependencies are minimal; **card recognition and Ed25519 verify are native** (Maven + XCFrameworks).
- `cryptography` is **dev_dependency** only; issuer script `tool/issue_license.dart` is excluded from publish (`.pubignore`).
- Compliance for OpenCV/Caffe/etc. is **not** derivable from `pubspec.lock` alone.

### Ranked themes

| Rank | ID | Theme | Sev | Related |
|------|-----|-------|-----|---------|
| 1 | P14-001 | iOS missing third-party notices | P1 | P21-001 |
| 2 | P14-002 | Copyright / LICENSE gaps | P1 | P08-011, P10-007 |
| 3 | P14-003 | Aged native stack CVE posture | P1 | P09-012 |
| 4 | P14-004 | No SBOM; dual CrossPlatform | P1 | P08-007 |
| 5 | P14-005 | lens24f-ios fetch without checksum | P2 | P06-006 |
| 6 | P14-006 | Stray `.asc` not gitignored | P2 | P10-007 |
| 7 | P14-007 | Binaries in lens24i git | P2 | P09-013 |
| 8 | P14-008 | pubspec LicenseRef | P2 | P21-012 |
| 9 | P14-009 | Plugin consumer ProGuard | P2 | P07-004 |
| 10 | P14-010 | Public MIT recognizer vs commercial wrap | P2 | P00-007 |
| 11 | P14-011 | AAR licenses (positive) | P2 | — |
| 12 | P14-012 | No SBOM/dep CI | P2 | P00-009, Phase 12 |

### Positive controls

| Control | Evidence |
|---------|----------|
| Private Ed25519 seed gitignored + `.pubignore` | **P00-001** |
| Publish dry-run excludes secrets and audit docs | 2026-10-08 dry-run |
| Public verify key only in git under `tool/keys/` | `license_public_key.dart` |
| Android AAR ships `LICENSE.md` + third-party list | lens24a packaging |
| `cryptography` not a runtime pub dep | `pubspec.yaml` |
| Commercial LICENSE §3 acknowledges MIT Android SDK separately | No contradiction with MIT Maven coord |
| Issuer tooling optional off-repo seed | `LENS24_LICENSE_SEED_FILE` |

### Phase 14 summary

| Severity | Open |
|----------|------|
| P0 | — (secrets / publish path) |
| P1 | P14-001 … P14-004 |
| P2 | P14-005 … P14-012 |

No new repo files; lens24a/lens24i/lens24f-ios sources unchanged.

**Next:** Phase 12 — see Phase 12 section below.

---

## Phase 12 — Testing strategy and coverage gaps

**Tier:** B  
**Status:** Complete (audit 2026-10-08)  
**Exit criteria:** P0 flows (**license fail**, **scan success mock**) have an **automated coverage plan** — **met** at lens24f Dart channel + JVM license layer; native/SDK/CI gaps logged.

### Verdict

**lens24f** has a solid **mock channel** regression suite and shared Ed25519 vectors across Dart and Kotlin. **Integration** exercises native `init` + `invalid_license` only. **lens24a** and **lens24i** have **no** automated test targets. **No CI** runs `flutter test`, Gradle unit tests, or vector sync (**P00-009**, **P14-012**). Real camera scan remains **Phase 19** manual QA.

### Evidence (2026-10-08)

| Command | Result |
|---------|--------|
| `flutter test` (repo root) | **21 passed** |
| Android JVM unit tests | `cd example/android && ./gradlew :lens24f:testDebugUnitTest` (documented in `Lens24fPluginTest.kt` header; not run in CI) |

### Inventory — lens24f automated today

| Layer | Path | Coverage |
|-------|------|----------|
| Dart unit | `test/lens24f_method_channel_test.dart` (~13 cases) | `initLicense`, `invalid_license`, `scanCard` wire keys, `CardScanSuccess` / cancel / manual / `license_required` / `scan_failed` / `already_scanning` / `no_activity` via mock channel |
| Dart unit | `test/license_token_test.dart`, `test/license_vectors_test.dart` | Ed25519 mint/verify; `test/fixtures/license_vectors.json` (**P04-005**) |
| Dart unit | `test/lens24f_test.dart` | Facade `Lens24f.init` / `scan` delegation |
| JVM (Android plugin) | `android/src/test/kotlin/.../Lens24LicenseVerifierTest.kt` | Vectors + verify statuses (**P04-004**) |
| JVM | `Lens24fPluginTest.kt`, `CardImageSweepTest.kt` | `no_activity`, `initLicense`, stale image sweep |
| Example Dart | `example/test/` | `presentScanResult` / license UI (**P11-005**) |
| Integration | `example/integration_test/plugin_integration_test.dart` | Native `init` + `invalid_license`; **no** `scanCard` |
| iOS XCTest | `example/ios/RunnerTests/RunnerTests.swift` | `initLicense` eval + `invalid_license`; requires **`LENS24F_IOS_SOURCE=1`** (**P03-012**) — not default vendored CI path |

### Inventory — lens24a / lens24i

| Repo | Automated tests |
|------|-----------------|
| **lens24a** | None — no `sdk/src/test` or `androidTest` (**P10-008**) |
| **lens24i** | None — no XCTest target; maintainer scripts under `.zed/scripts/` only (**P09-005**) |

### Test pyramid (today)

```mermaid
flowchart TB
  subgraph pyramid [Test pyramid today]
    E2E[Device scan manual Phase19]
    INT[integration_test init only]
    UNIT[Dart 21 + JVM Kotlin]
    NATIVE[CrossPlatform JNI zero]
  end
  UNIT --> INT
  INT --> E2E
  NATIVE -.->|gap| UNIT
```

### P0 flow coverage plan

| P0 flow | Automated today | Plan / gap |
|---------|-----------------|------------|
| **License fail** (`invalid_license` on `init`) | Dart channel test; integration test; Kotlin verifier vectors; iOS RunnerTests if source build | **Covered** — maintain in CI tier 1 |
| **Scan success (mock)** | Dart `scan success` / full result map via mock `scanCard` | **Covered** at channel boundary — not native UI or camera |
| **License fail at scan** (`license_required`) | Dart channel test → `CardScanFailure` | **Covered** mock only |
| **Real scan success** | None without device + camera | **P12-009** → Phase 19 manual QA + optional device farm |

### Test gap matrix

| Area | Existing | Gap | Severity | Owner phase |
|------|----------|-----|----------|-------------|
| Kotlin Activity Result → scan map | Dart mock only | Native extras mapping untested (**P03-011**) | P1 | **P12-004** |
| Swift scan / `ScanCard` result mapping | iOS RunnerTests init-only | Symmetric to P03-011 | P1 | Phase 12 backlog |
| `scanCard` integration / instrumented | None | Camera permission, activity lifecycle | P2 | **P12-005** |
| **lens24a** JNI / deploy / YuvUtils | None | **P10-004**, **P10-002** | P1 | **P12-002** |
| **lens24i** CrossPlatform frames | None | **P09-005**, **P08-007** | P1 | **P12-003** |
| CI | None in any repo | Maven compile gate (**P07-001**) not gated | P1 | **P12-001** |
| iOS XCTest vendored vs source | Source-mode tests only | Default pod path untested (**P03-012**, **P06-004**) | P2 | **P12-006** |
| `license_vectors.json` drift | Two copies (Dart + Android resources) | No CI diff step | P2 | **P12-008** |
| `flutter test` on PRs | Local only | No workflow | P1 | **P12-001** |
| Gradle `:lens24f:testDebugUnitTest` | Documented in plugin test header | Not automated | P2 | **P12-001** |
| Real device scan | Manual | Not automatable in default CI | P2 | **P12-009** / Phase 19 |

### Prioritized automation backlog (≤10)

1. **CI workflow (lens24f):** `dart analyze lib test` + `flutter test` + `example/android ./gradlew :lens24f:testDebugUnitTest` (optional matrix: Maven-only `useLocal=false`).
2. **Sync check:** `license_vectors.json` identical in `test/fixtures/` and `android/src/test/resources/`.
3. **Kotlin Robolectric or instrumented:** `Lens24fPlugin` scan result mapping from mocked `ScanCardIntent` extras (**P03-011**).
4. **Swift tests:** document “source-mode CI only” or lightweight tests against public channel API without `@testable` internals.
5. **Dart:** keep channel contract tests as regression gate when adding error codes (Phase 3 matrix).
6. **Integration:** add `scanCard` test behind skip flag when activity + mock native (hard); defer full camera to Phase 19.
7. **lens24a:** JVM unit test for `YuvUtils` stride fast-path vs padded planes (pure Java).
8. **lens24a:** native/cpp test target for token-free `NeuroDataHelper` path logic (optional, maintainer).
9. **lens24i:** XCTest target with static frame buffer injection into CrossPlatform (long-term **P09-005**).
10. **Device smoke:** document in Phase 19 script; link from “not automatable in CI” row above.

### Proposed minimal GitHub Actions (outline only — not committed)

```yaml
# lens24f/.github/workflows/ci.yml (proposed)
on: [push, pull_request]
jobs:
  analyze-and-test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      - run: dart analyze lib test
      - run: flutter test
  android-unit:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
      - run: cd example/android && ./gradlew :lens24f:testDebugUnitTest
```

Optional job: `pod lib lint` / iOS build with `LENS24F_IOS_SOURCE=1` on macOS (cost).

### Ranked themes

| Rank | ID | Theme | Sev | Related |
|------|-----|-------|-----|---------|
| 1 | P12-001 | No CI in any repo | P1 | P00-009, P14-012 |
| 2 | P12-002 | lens24a zero automated tests | P1 | P10-008 |
| 3 | P12-003 | lens24i no XCTest / CrossPlatform fixtures | P1 | P09-005 |
| 4 | P12-004 | Native scan Activity-result mapping untested | P1 | P03-011 |
| 5 | P12-005 | Integration `init` only; no `scanCard` E2E | P2 | — |
| 6 | P12-006 | iOS RunnerTests source-mode only | P2 | P03-012 |
| 7 | P12-007 | No Maven-only Android compile gate in CI | P2 | P07-001 |
| 8 | P12-008 | No vector sync / publish dry-run in CI | P2 | P14-012 |
| 9 | P12-009 | Real device scan manual | P2 | Phase 19 |
| 10 | P12-010 | Dart + JVM P0 mock coverage (positive) | P2 | P04-005 |

### Positive controls

| Control | Evidence |
|---------|----------|
| 21 Dart tests pass (2026-10-08) | `flutter test` |
| Channel P0 mock flows | `lens24f_method_channel_test.dart` |
| Shared license vectors Dart ↔ Kotlin | **P04-005**, `Lens24LicenseVerifierTest` |
| Example widget tests for integrator UX | **P11-005** |
| Integration native init + invalid_license | `plugin_integration_test.dart` |
| JVM plugin tests documented path | `Lens24fPluginTest.kt` header |

### Phase 12 summary

| Severity | Open |
|----------|------|
| P0 | — |
| P1 | P12-001 … P12-004 |
| P2 | P12-005 … P12-010 |

Audit-only: no workflow files or new test code added.

**Next:** Phase 13 — see Phase 13 section below.

---

## Phase 13 — Static analysis, style, and dead code

**Tier:** C  
**Status:** Complete (audit 2026-10-08; **re-verified 2026-10-08** — unchanged vs commit `c58877b`)  
**Exit criteria:** No **P0** analyzer failures on plugin **Dart / Kotlin / Swift shims** — **met** (`dart analyze lib` clean; Kotlin **compiles**; no Swift analyzer run). **Android lint** on the plugin module **fails** one error (**P13-001**); treat as P1 CI gate, not compiler P0.

### Verdict

**lens24f** `lib/` is analyzer-clean with default **flutter_lints**. Tests report **info**-level lints only. **Formatting** is not enforced in repo (11 files would change under `--set-exit-if-changed`). Plugin **lintDebug** fails on SDK-restricted `IntentUtils` usage in scan result handling. **lens24a** `sdk:lint` fails two **NewApi** issues on public UI resources (maintainer path). Vendored OpenCV/Caffe trees were **not** reviewed.

### Evidence (last verified 2026-10-08)

Re-audit pass: command outputs match the initial Phase 13 log; **P13-001..010** master rows unchanged. `analysis_options.yaml` excludes remain **local unstaged** (**P13-005**).

| Command | Result |
|---------|--------|
| `dart analyze lib` | No issues |
| `dart analyze lib test` | 2 **info** — `unnecessary_import`, `use_full_hex_values_for_flutter_colors` in `lens24f_method_channel_test.dart` (**P13-003**) |
| `dart analyze example/lib example/test` | No issues |
| `dart format --output=none --set-exit-if-changed lib test tool` | Exit 1 — **4** files would change |
| `dart format --output=none --set-exit-if-changed example/lib example/test` | Exit 1 — **7** files would change |
| `cd example/android && ./gradlew :lens24f:compileDebugKotlin` | BUILD SUCCESSFUL |
| `cd example/android && ./gradlew :lens24f:lintDebug` | BUILD FAILED — **1 error**, **5 warnings** (`RestrictedApi` **P13-001**) |
| `cd lens24a && ./gradlew :sdk:lint` | BUILD FAILED — **2 errors**, **20 warnings** (`NewApi` **P13-002**) |
| iOS `xcodebuild` / SwiftLint | Not run (vendored default; shim sources under `ios/lens24f/Sources`) — **P13-007** |
| `git status analysis_options.yaml example/analysis_options.yaml` | Modified, not committed |

### Violations — auto-fix vs manual

| Bucket | Items | Action |
|--------|-------|--------|
| **Auto-fix** | **P13-003** (remove import, hex literal); **P13-004** (`dart format` on package + example) | Single Agent PR; safe before CI format gate |
| **Manual — plugin** | **P13-001** `RestrictedApi` in `onActivityResult` | Suppress or replace `IntentUtils.getParcelableExtra` call site |
| **Manual — lens24a SDK** | **P13-002** `NewApi` in fragment + styles | Resource qualifiers or API guards (not lens24f plugin) |
| **Config** | **P13-005** analyzer excludes | Commit `analysis_options.yaml` alignment |
| **Defer / optional** | **P13-007** Swift lint; **P13-008** dependency version lint noise | Phase 12 macOS job; Phase 14 bumps |

### Dead code inventory (plugin surfaces only)

| Symbol / area | Status |
|---------------|--------|
| `lib/` public exports (`Lens24f`, scan types, `ScannedCard`) | In use; no unused public API |
| `getPlatformVersion()` | Removed per CHANGELOG — no stale references in `lib/` |
| `example/lib/util/scanned_card_format.dart` `decodeCardImageBase64` | Example-only (**P02-008**) |
| `tool/license/*`, `tool/issue_license.dart` | Maintainer; excluded from pub publish |
| Kotlin `applyFrameColor` / iOS `CardImageEncoder` | Used on scan path |
| CrossPlatform / Caffe / OpenCV under lens24a/lens24i | **Out of scope** per AUDIT_PLAN |

### Ranked themes

| Rank | ID | Theme | Sev | Related |
|------|-----|-------|-----|---------|
| 1 | P13-001 | Plugin Android lint error (`RestrictedApi`) | P1 | P03-011, P12-001 |
| 2 | P13-002 | lens24a SDK lint `NewApi` | P1 | P10-008 |
| 3 | P13-004 | No format gate | P2 | P12-001 |
| 4 | P13-003 | Test-layer analyzer infos | P2 | — |
| 5 | P13-005 | Analyzer exclude config | P2 | — |
| 6 | P13-007 | iOS shim static analysis gap | P2 | P03-012, P12-006 |
| 7 | P13-008 | Lint dependency / KTX warnings | P2 | P14-005 |
| 8 | P13-006 | Stale Phase 2 analyze claim | P2 | Phase 17 |
| 9 | P13-009 | Dead code (minimal) | P2 | P02-008 |
| 10 | P13-010 | Clean `lib/` analyze (positive) | P2 | — |

### Positive controls

| Control | Evidence |
|---------|----------|
| Plugin Dart API analyzer-clean | `dart analyze lib` |
| Kotlin shim compiles | `:lens24f:compileDebugKotlin` |
| flutter_lints enabled | `analysis_options.yaml` + example |
| Native ML/CV not lint-scanned | Scope limit honored |

### Phase 13 summary

| Severity | Open |
|----------|------|
| P0 | — |
| P1 | P13-001, P13-002 |
| P2 | P13-003 … P13-010 |

Audit-only: no format/analyze fixes or lint config committed.

**Next:** Phase 15 — see Phase 15 section below.

---

## Phase 15 — Performance and resource budgets

**Tier:** B  
**Status:** Complete (audit 2026-10-08)  
**Exit criteria:** At least one **measurable benchmark method** per critical metric — **met** via budget table below (methods documented; no in-repo harness).

### Verdict

Card recognition cost is **native-dominated**: Caffe model deploy/decompress on first open, continuous CameraX/AVFoundation preview, and per-frame inference. The **lens24f** Dart layer adds only method-channel launch/teardown. There are **no** checked-in latency or memory SLAs (**P15-001**). Android ships **~3.7 MB** gzip-compressed models in AAR assets (decompressed RAM/disk higher at runtime). Integrators see **~10 MB** IPA guidance (**P15-005**) and must measure on **physical devices** (**P15-007**). Frame-path allocation and torch threading risks are logged under **P10-012** / **P08-003**.

### Evidence (2026-10-08)

| Source | Finding |
|--------|---------|
| `du -sh lens24a/sdk/src/main/assets` | **3.7M** (`.caffemodel.gz` + cascades under `data/model/`) |
| `du -sh lens24f/ios/Frameworks` | **9.8M** local vendored XCFrameworks (maintainer tree; customer path = lens24f-ios pod) |
| Phase 18 | `flutter build apk --release` example **~61.7 MB** total APK (local lens24a, R8 on) — not isolated SDK delta |
| INTEGRATION §4 | **~10 MB** IPA order-of-magnitude from recognizer + bridge XCFrameworks |
| Android cold path | `ScanCardActivity` → `InitLibraryFragment` when deploy required → `RecognitionCoreUtils.deployRecognitionCoreSync` → JNI `CRecognitionCore::Deploy()` |
| iOS cold path | `Lens24.mm` `deployWithMode:` / `deployCameraWithMode:` → `_recognitionCore->Deploy()` |
| Torch | `kNonTorchTries` **10** in `TorchManager.cpp` before torch escalation |
| Flutter | `Lens24fPlugin` starts `ScanCardActivity` / presents `ScanCardViewController`; no Dart-side frame loop |

### Scan open pipeline (Android)

```mermaid
flowchart TB
  subgraph cold [Cold scan open Android]
    FlutterScan[Flutter scanCard]
    Activity[ScanCardActivity]
    InitLib[InitLibraryFragment deploy]
    Preview[ScanCardFragment CameraX]
    Infer[RecognitionCore per frame]
  end
  FlutterScan --> Activity
  Activity --> InitLib
  InitLib --> Preview
  Preview --> Infer
```

### Resource budget table

Proposed integrator expectations (numeric **TBD** until Phase 19 device QA). Each row includes ≥1 measurement method.

| Metric | Proposed target (expectation) | How to measure |
|--------|------------------------------|----------------|
| **Model deploy / library init** | First scan session shows loading UI; noticeably slower than warm reopen | Android: logcat + stopwatch `InitLibraryFragment` → `onInitLibraryComplete`; iOS: time `deployWithMode`; repeat after `RecognitionCore.isDeployed()` |
| **Time to camera preview** | Low single-digit seconds on mid-tier **physical** device | `adb shell am start -W` to scan activity; Android Studio System Trace (CameraX); iOS Instruments Time Profiler |
| **Compressed model payload (Android)** | **~3.6–4 MB** in AAR `assets/` | `du` on `sdk/src/main/assets`; unzip Maven `lens24` AAR `assets/data/model` |
| **App binary delta (customer)** | Android: native libs + models inside Maven AAR; iOS: **~10 MB** order-of-magnitude per INTEGRATION | `flutter build apk --analyze-size`; Play/App Store size reports; `du` XCFramework slices after `pod install` |
| **Peak native heap during scan** | Device-dependent; set budget in Phase 19 | Android Studio Memory Profiler during scan; `adb shell dumpsys meminfo <pid>`; Xcode Instruments Allocations |
| **Sustained CPU / thermal** | Preview + Caffe inference continuous while scanning | Android CPU Profiler; iOS Energy Log; test ≥60s scan session on warm device |
| **Torch / flash** | Auto after failed edge detect attempts (`kNonTorchTries=10`) | Code review `TorchManager.cpp`; manual low-light Phase 19 script |
| **Flutter plugin overhead** | Negligible vs native UI | Timeline: method-channel `scanCard` invoke vs Activity/VC foreground; no Dart frame processing |

### Proposed INTEGRATION.md snippet (not applied — Phase 15 record only)

```markdown
### Performance and size expectations

- **First scan** may show a brief library initialization screen while recognition models deploy and decompress (Android `InitLibraryFragment`; iOS equivalent in closed `Lens24` binary).
- **Binary size:** Android ships compressed models inside the Maven `lens24` AAR (~3–4 MB of `assets/` in current SDK source); your total APK/IPA increase depends on ABIs, Flutter engine, and other deps. iOS: plan for on the order of **~10 MB** from Lens24 + bridge XCFrameworks (device slice; verify with an Archive build).
- **Profiling:** Use Android Studio Profiler or Xcode Instruments on a **physical device** during a full scan. The lens24f Dart API does not process camera frames; optimize native scan duration and memory, not the Flutter isolate.
- **Size analysis:** `flutter build apk --analyze-size` (Android) and App Store Connect “App Size” after release candidate.
```

### Ranked themes

| Rank | ID | Theme | Sev | Related |
|------|-----|-------|-----|---------|
| 1 | P15-001 | No benchmark harness / CI perf | P1 | P00-009, Phase 19 |
| 2 | P15-002 | Deploy latency on first open | P1 | InitLibraryFragment |
| 3 | P15-003 | Memory / per-frame alloc | P1 | P10-012 |
| 4 | P15-004 | Example APK not customer baseline | P2 | Phase 18 |
| 5 | P15-005 | IPA size doc without recipe | P2 | INTEGRATION §4 |
| 6 | P15-006 | Torch and battery | P2 | P08-003 |
| 7 | P15-007 | Device-only profiling | P2 | P06-004 |
| 8 | P15-008 | Missing analyze-size guidance | P2 | P15-008 |
| 9 | P15-009 | Native-dominated Flutter path | P2 | — |
| 10 | P15-010 | Known asset sizes (positive) | P2 | — |

### Positive controls

| Control | Evidence |
|---------|----------|
| Compressed models bounded in source tree | **3.7M** `sdk/src/main/assets` |
| Deploy gated behind explicit UI | `InitLibraryFragment` / availability checker |
| 16 KB page size documented for Play | INTEGRATION §Android |
| Cross-platform torch attempt cap | `kNonTorchTries=10` shared CrossPlatform |
| Flutter does not duplicate inference | Channel + native UI only |

### Phase 15 summary

| Severity | Open |
|----------|------|
| P0 | — |
| P1 | P15-001 … P15-003 |
| P2 | P15-004 … P15-010 |

Audit-only: no INTEGRATION edits, benchmark scripts, or **P10-012** code fixes.

**Next:** Phase 16 — see Phase 16 section below.

---

## Phase 16 — Accessibility and localization

**Tier:** C  
**Status:** Complete (audit 2026-10-08)  
**Exit criteria:** P0 a11y blockers on primary scan flow identified or waived — **met** (**P16-001** **waived** with rationale: camera-first recognition; operable chrome documented for Phase 19 manual test).

### Verdict

**Production scanner UI** is implemented in **native** Maven `lens24` / closed **Lens24** binary, with **lens24f** supplying integrator strings through `CardScanOptions.localization` (`CardScanLocalization`). Visible hints, toolbar title, manual-entry label, and bottom hint are **localizable by the app**. Toolbar **accessibility chrome** on iOS (back/torch labels) and several **default Android strings** (flash on/off, default title) remain **English** in SDK/bridge sources. The **Flutter example** is English-only by design. **Dynamic type** and **RTL** are weak or unverified. **P08-008** supported card scope (16-digit PAN layout) should be documented alongside l10n for integrators.

### Localization wiring

```mermaid
flowchart LR
  integrator[Integrator CardScanLocalization]
  channel[Method channel toMap]
  androidSDK[lens24 ScanCard UI]
  iosBridge[ScanCardViewController]
  integrator --> channel
  channel --> androidSDK
  channel --> iosBridge
```

### Gap matrix (a11y / l10n)

| Check | SDK (native + plugin) | Example app | Sev | ID |
|-------|----------------------|-------------|-----|-----|
| VoiceOver / TalkBack on back navigation | iOS: back `accessibilityLabel` "Back" (EN) | N/A during native scan | P1 | P16-002 |
| Torch / flash control | iOS: EN labels; Android: `@string` + `setContentDescription` (API 26 call — **P13-002**) | N/A | P1/P2 | P16-002, P16-003 |
| Manual entry button | Text from `manualInputButtonText` or Android default string | Uses `exampleCardScanOptions()` | OK if localized | P16-003 |
| Scan hints on screen | From `scanHint` / `bottomHint` or Android defaults | Example English | Integrator | P16-010 |
| Camera preview / card frame | Visual only; no spoken edge guidance | — | **Waived P0** | P16-001 |
| Dynamic type / font scaling | Fixed sp sizes in Android styles; iOS bridge not audited for `UIFontMetrics` | Flutter scales demo UI | P2 | P16-005 |
| RTL layouts | Not tested; center-aligned frame | Flutter directionality only | P2 | P16-006 |
| Success feedback | Vibration optional | — | P2 | P16-007 |
| Evaluation watermark | English fixed copy | Eval init copy EN | P2 | P16-009 |
| Supported card types doc | 16-digit layout (**P08-008**) | Not in example | P2 | Phase 16 narrative |
| INTEGRATION guidance | Missing | — | P2 | P16-004 |

### l10n responsibility matrix

| String / UI element | Integrator via `CardScanLocalization` | SDK / bridge default (English) |
|--------------------|----------------------------------------|----------------------------------|
| Toolbar title | `toolbarTitle` | Android `lens24_title`; iOS `"Scan card"` |
| Frame hints | `scanHint`, `bottomHint` | `lens24_hint_position_card_in_frame` |
| Manual entry button | `manualInputButtonText` | `lens24_button_enter_card_number` |
| Flash/torch a11y | — | Android `@string` flash on/off; iOS hard-coded torch/back labels |
| Evaluation watermark | — | `Lens24 · Evaluation` |

### Primary scan flow — manual a11y checklist (Phase 19)

On a **physical device** with TalkBack (Android) and VoiceOver (iOS) enabled:

1. Open scan from Flutter example or host app; confirm **loading/deploy** screen is announced if shown.
2. Reach scanner: verify **toolbar back** and **torch/flash** are focusable and activatable.
3. Confirm **on-screen hints** match visible text (localized if app supplied `CardScanLocalization`).
4. Activate **manual card entry** if shown; verify button label is spoken.
5. Complete or cancel scan; confirm **cancel** path returns to Flutter without trapping focus.
6. Note: **automatic card detection** has no spoken “card found” requirement beyond vibration (**P16-007**).

### P0 waiver rationale (**P16-001**)

Bank-card scanning **requires** sight of the physical card and live preview. The SDK does not provide a non-visual OCR path. WCAG-oriented “full” equivalence for the recognition step is **out of product scope**; waiver is acceptable if marketing/docs state camera requirement and **manual entry** remains accessible where offered. This is a **product/documentation** stance, not a code defect.

### Proposed INTEGRATION.md snippet (not applied — Phase 16 record only)

Heading: **Localization and accessibility**

Body bullets to add:

- Pass UI copy through `CardScanOptions.localization` (`CardScanLocalization`) for `toolbarTitle`, `scanHint`, `manualInputButtonText`, `bottomHint` (use your ARB / `intl` strings).
- **Camera requirement:** scanning uses the device camera; offer **manual entry** where users cannot use the camera.
- **Platform chrome:** iOS torch/back VoiceOver labels may stay English until a future bridge release; Android flash strings default to English in the Maven AAR `values/strings.xml`.
- **Supported cards:** recognizer framing targets typical **16-digit** PAN (**P08-008**); state supported card types in your app.
- **Testing:** TalkBack + VoiceOver on a release build before GA (Phase 19 script).

Example call (for INTEGRATION):

```dart
await Lens24f().scan(
  options: CardScanOptions(
    localization: CardScanLocalization(
      toolbarTitle: '…',
      scanHint: '…',
      manualInputButtonText: '…',
      bottomHint: '…',
    ),
  ),
);
```

### Ranked themes

| Rank | ID | Theme | Sev | Related |
|------|-----|-------|-----|---------|
| 1 | P16-001 | P0 waived — camera-primary flow | P0 | Phase 19 |
| 2 | P16-002 | iOS EN accessibility chrome | P1 | — |
| 3 | P16-003 | Android default strings / flash l10n | P1 | P13-002 |
| 4 | P16-004 | INTEGRATION missing l10n/a11y | P2 | P17 |
| 5 | P16-005 | Dynamic type | P2 | — |
| 6 | P16-006 | RTL untested | P2 | — |
| 7 | P16-007 | Haptics-only success | P2 | — |
| 8 | P16-009 | Eval watermark English | P2 | P04 eval |
| 9 | P16-008 | Example English-only | P2 | — |
| 10 | P16-010 | CardScanLocalization wired (positive) | P2 | — |

### Positive controls

| Control | Evidence |
|---------|----------|
| Integrator-facing localization API | `lib/card_scan_options.dart` |
| Channel maps all localization keys | `Lens24fPlugin.kt` / Swift bridge |
| Android flash menu has content description | `ScanCardFragment.updateFlashMenuItem` |
| Example demo Lottie has `Semantics` | `demo_lottie_card.dart` |

### Phase 16 summary

| Severity | Open |
|----------|------|
| P0 | P16-001 (waived) |
| P1 | P16-002, P16-003 |
| P2 | P16-004 … P16-010 |

Audit-only: no INTEGRATION, `strings.xml`, or Swift a11y changes.

**Next:** Phase 19 — see Phase 19 section below.

---

## Phase 19 — Pre-release manual QA script

**Tier:** B  
**Status:** Complete (audit 2026-10-08)  
**Exit criteria:** Full matrix covers **iOS + Android + Flutter** plugin entry points — **met** (device matrix, flow catalog, and Given/When/Then blocks for all three apps below).

### Verdict

Automated CI does not replace **physical-device** card scan validation (**P12-009**). This phase records a **manual script** maintainers run before tagging **lens24f**, publishing Maven **lens24**, or releasing **lens24f-ios** XCFrameworks. **Customer GA** requires block **A** (Flutter `example` on release builds). Blocks **B** / **C** are **maintainer-only** native SDK checks. iOS requires a **physical device** (**P06-004**); Android should include a low-end and a recent API device per matrix.

### Prerequisites

| Item | Notes |
|------|--------|
| Devices | See device matrix; no iOS Simulator for current XCFrameworks |
| Physical payment cards | Test PAN in controlled environment; do not log full PAN in tickets |
| Licenses | Valid `L24.1…` for example `applicationId` / iOS bundle; eval = omit `LENS24_LICENSE` |
| Negative tokens | Mint with `tool/issue_license.dart` — wrong bundle, expired (**P19-004**) |
| Flutter example | `cd example && flutter pub get`; iOS: `cd ios && pod install` |
| Android demo | `lens24a` — run `demo` module from Android Studio or `./gradlew :demo:installDebug` |
| iOS example app | Open `lens24i/Lens24.xcodeproj`, scheme **Lens24Example**, device destination |
| Release smoke | `flutter build apk --release` (Android **P19-007**); iOS Archive + device install |

### Entry points

| ID | App | Path / launch | Audience |
|----|-----|---------------|----------|
| **A** | **lens24f example** | `flutter run` / release IPA/APK from `example/` | **Customer integrator path — required** |
| **B** | **lens24a demo** | `demo.IntroActivity` launcher | Maintainer pre-Maven |
| **C** | **Lens24Example** | Xcode scheme on lens24i | Maintainer pre-XCFramework |

### Device matrix (minimum)

| Profile | OS | Run blocks |
|---------|-----|------------|
| iPhone SE (or smallest supported) | iOS 15+ physical | A, C |
| Notched iPhone | iOS 15+ physical | A |
| Low-end Android (≤3 GB RAM class) | API 21–28 if available | A, B |
| Recent Android | API 33+ | A, B (required for GA) |

### Flow catalog

| # | Flow | Expected (high level) | Refs |
|---|------|----------------------|------|
| F1 | Evaluation (no license) | Init OK or eval path; watermark on scan; trial limits | INTEGRATION §3 |
| F2 | Valid license | `init` OK; scan success; no watermark | Phase 11 |
| F3 | `invalid_license` on `init` | `PlatformException` `invalid_license` | Integration test |
| F4 | `license_required` on `scan` | `CardScanFailure.code == license_required` | P02-003 |
| F5 | Wrong bundle / applicationId | `invalid_license` or scan license failure | **P19-004** |
| F6 | Expired token | Rejected at init or scan | `tool/issue_license.dart` |
| F7 | Camera permission deny | Scan fails; `scan_failed` message (**P03-002**) | F7 |
| F8 | Rotate device mid-scan | UI recovers or cancel; no permanent lock (**P03-001**) | F8 |
| F9 | Background app mid-scan | Return or cancel cleanly; no `already_scanning` trap | **P03-001** |
| F10 | Cancel / back | `CardScanCancelled` or platform cancel | Phase 3 |
| F11 | Manual input (if enabled) | `CardScanManualInput` | Phase 11 |
| F12 | Low-light / torch | Torch toggles after edge attempts (**P15-006**) | Optional |
| F13 | TalkBack / VoiceOver | Chrome focusable — Phase 16 checklist | **P19-008** |
| F14 | Release R8 Android APK | Install release; licensed scan succeeds | **P19-007** |

```mermaid
flowchart TB
  subgraph devices [Device matrix]
    iPhoneSE[iPhone SE class]
    iPhoneNotch[Notched iPhone]
    AndroidLow[Low-end Android]
    AndroidRecent[Recent Android API]
  end
  subgraph flows [Flows]
    Eval[Eval no license]
    Licensed[Valid L24.1 license]
    BadLic[Expired wrong bundle]
    CamDeny[Camera deny]
    Lifecycle[Rotate background mid-scan]
  end
  subgraph apps [Entry points]
    FlutterEx[example lens24f]
    AndroidDemo[lens24a demo]
    iOSEx[Lens24Example]
  end
  devices --> flows
  flows --> apps
```

### A. Flutter example (required for RC / GA)

**Given** a matrix device with camera, **When** running the example:

| Flow | When | Then |
|------|------|------|
| F1 Eval | `flutter run` without `LENS24_LICENSE` | App opens; scan shows evaluation watermark; result or trial limit behaves per INTEGRATION |
| F2 Licensed | `flutter run --dart-define=LENS24_LICENSE=L24.1…` (key matches bundle/`applicationId`) | `init` succeeds; scan returns `CardScanSuccess` with plausible fields |
| F3 Invalid init | Pass malformed license string | UI shows init error; `invalid_license` |
| F4 License at scan | Force trial exhausted or omit valid license at scan | `CardScanFailure` with `license_required` |
| F5 Wrong app id | License for different bundle than Runner | `invalid_license` or scan license failure |
| F7 Camera deny | Deny camera on first prompt | Scan fails with user-visible error (note: generic `scan_failed`) |
| F8–F9 Lifecycle | During active scan: rotate; home and return | No stuck scan; second scan works without app restart |
| F10 Cancel | Tap back / cancel | `CardScanCancelled` (or documented manual message) |
| F13 A11y | Enable TalkBack or VoiceOver | Back, torch, manual button focusable (Phase 16) |
| F14 Release | Install `flutter build apk --release` artifact | Cold start + one successful licensed scan |

### B. Android lens24a demo (maintainer, pre-Maven)

**Given** `demo` installed on Android matrix device, **When** launching from **IntroActivity**:

| Flow | When | Then |
|------|------|------|
| F1–F2 | Start scan from intro | Deploy screen if needed; preview; recognition or manual path works |
| F7 | Deny camera | Graceful failure |
| F8–F9 | Rotate / background during scan | No crash; can retry |
| F12 | Low light | Torch menu toggles; flash `contentDescription` spoken (TalkBack) |

### C. iOS Lens24Example (maintainer, pre-XCFramework)

**Given** **Lens24Example** on **physical** iPhone, **When** exercising native scan UI:

| Flow | When | Then |
|------|------|------|
| F1–F2 | Eval vs licensed per example app settings | Watermark vs clean scan per mode |
| F7 | Deny camera | Failure path without hang |
| F8–F9 | Rotate / Control Center / app switch | No stuck presenter (**P03-001**) |
| F13 | VoiceOver | Back and torch labels announced (English — **P16-002**) |

### Optional perf spot-check (**P19-009**, non-blocking)

- **First open:** note time from tap Scan until live preview after deploy (`InitLibrary` / iOS deploy).
- **Sustained scan:** 60s preview + inference; device warm but no kill; optional `dumpsys meminfo` / Instruments snapshot (Phase 15).

### Paste into GitHub Release (manual QA summary)

```text
## Manual QA (lens24f RC)

Devices: iPhone (physical) ___, Android ___ (API ___).

- [ ] Flutter example — evaluation scan (no license)
- [ ] Flutter example — licensed scan (`LENS24_LICENSE` matches app id)
- [ ] Flutter example — invalid / wrong-bundle license rejected
- [ ] Flutter example — release APK/IPA smoke scan
- [ ] Camera deny + cancel/back paths OK
- [ ] Rotate / background mid-scan — no stuck scanner
- [ ] (Maintainer) lens24a demo + Lens24Example spot-check if native SDK changed
- [ ] TalkBack or VoiceOver smoke on one device (optional)

Known open: P04-001 iOS gate in public Swift; P03-001 presenter edge cases.
```

### Ranked themes

| Rank | ID | Theme | Sev | Related |
|------|-----|-------|-----|---------|
| 1 | P19-002 | Customer path required for GA | P1 | Phase 11 |
| 2 | P19-001 | QA script was missing | P1 | P12-009 |
| 3 | P19-007 | Release R8 smoke | P2 | P18-007 |
| 4 | P19-006 | Lifecycle / stuck scan | P2 | P03-001 |
| 5 | P19-005 | Camera deny UX | P2 | P03-002 |
| 6 | P19-004 | License negative fixtures | P2 | Phase 4 |
| 7 | P19-003 | Maintainer native apps | P2 | — |
| 8 | P19-008 | A11y smoke | P2 | Phase 16 |
| 9 | P19-009 | Optional perf | P2 | Phase 15 |
| 10 | P19-010 | Full matrix delivered (positive) | P2 | — |

### Positive controls

| Control | Evidence |
|---------|----------|
| Golden path documented | Phase 11 |
| Integration test for `invalid_license` | `plugin_integration_test.dart` |
| Example teaches license + result codes | `example_lens24.dart` |
| Native maintainer launchers exist | `demo.IntroActivity`, Lens24Example scheme |

### Phase 19 summary

| Severity | Open |
|----------|------|
| P0 | — |
| P1 | P19-001, P19-002 |
| P2 | P19-003 … P19-010 |

Audit-only: no `doc/MANUAL_QA.md`, Maestro flows, or code fixes.

**Next:** Phase 20 — see Phase 20 section below.

---

## Phase 20 — Consolidation and remediation roadmap

**Tier:** A  
**Status:** Complete (audit 2026-10-09)  
**Exit criteria:** Explicit ship / no-ship with conditions — **met** (verdict below). Master table rows **unchanged**; dedupe mapping lives in this section only.

### Release decision (go / no-ship)

| Verdict | **NO-SHIP** for RC1 and GA as of Step 9 (2026-10-19) — see Phase 20b |
|---------|--------------------------------------------------------|
| **Primary blockers** | **P04-001** (mitigated — binary gate landed; Phase 19 F1/F2 device sign-off pending); **P19-002** (block A checklist not yet executed); GA commercial items **P21-002** … **P21-009** |
| **RC1 flip conditions** | Treat **P04-001** as closed only after Phase 19 block **A** (F1/F2/F8/F9) on physical devices; **P07-001** / **P06-001** remediated in tree (Maven `3.1.0`, lens24f-ios `v0.0.2`) |
| **GA flip conditions** | RC1 met **and** every **customer-path** canonical P1 below fixed or entered in accepted-risk register with owner + review date |

**Gate policy (recorded):** RC1 requires **P0 = 0**. GA requires **P0 = 0** and all customer-path P1 canonicals **fixed or formally accepted** (strict).

### Master table inventory (unchanged rows)

| Severity | open | mitigated | fixed / waived | Notes |
|----------|------|-----------|----------------|-------|
| **P0** | 0 | 1 (**P04-001**) | 4 fixed; **P16-001** waived | RC1: confirm **P04-001** on device before counting P0 closed |
| **P1** | 43 | 12 | 25 fixed | Step 9 status refresh 2026-10-19; counts from master table `Status` column |
| **P2** | 94 | 13 | 30 fixed | Backlog; tie to epics |

**Phase 20 note:** **P19-001** (manual QA artifact missing) is **addressed** by the Phase 19 section and release paste block; master row left **open** for traceability.

### Canonical dedupe map (facets → one theme)

| Canonical | Facet IDs | Theme |
|-----------|-----------|--------|
| **P07-001** | P17-002, P10-009, P17-005; ship **P08-001**, **P08-006** with Maven | Android Maven `lens24` API vs plugin; CHANGELOG/docs coherence |
| **P06-001** | P09-001, P17-001, P21-002, P09-008, P16-002 (bridge rides republish) | lens24f-ios XCFramework + bridge version; iOS 15.0 vs 15.6; bundle ID |
| **P04-001** | P18-004 (iOS fork), P04-012 (watermark) | iOS enforcement inside closed binary |
| **P21-001** | P14-001, P14-002, P08-011, P10-007 (copyright) | THIRD_PARTY_NOTICES + LICENSE hygiene on shipped artifacts |
| **P08-007** | P00-006, P08-002, P08-003, P08-004, P08-005, P14-004 | Dual CrossPlatform trees; parity + SBOM maintenance |
| **P12-001** | P00-009, P14-012, P10-008, P12-002, P12-003, P12-004, P13-001, P13-002 | Minimal CI + lint/test gates |
| **P19-002** | P12-009, P15-001, P15-002, P15-003 | Customer-path device QA + optional perf evidence |
| **P21-003** | P21-004, P21-005, P21-008, P21-009; ops **P04-007**, **P04-011** | Commercial LICENSE, issuance, Paddle/Payoneer, renewal |
| **P03-001** | P03-010, P19-006 | Stuck scan / lifecycle |
| **P03-002** | P19-005 | Camera deny UX |
| **P16-002** | (see P06-001 if bundled) | iOS a11y chrome English |
| **P16-003** | — | Android SDK default strings |

### Re-score: customer-path canonical P1 (GA accountability)

| Canonical | Customer path? | RC1 | GA |
|-----------|----------------|-----|-----|
| P04-001 | Yes | **Must fix** | Must fix |
| P07-001 | Yes | **Must fix** | Must fix |
| P06-001 | Yes | **Must fix** | Must fix |
| P03-001, P03-002 | Yes | Fix or defer with risk | Fix before GA |
| P08-001, P08-006 | Yes (recognition) | Ship with Maven | Must fix |
| P21-001, P21-002, P21-003, P21-008 | Yes (legal/compliance) | Notices can trail RC1 | **Must fix** or legal sign-off |
| P19-002 | Yes (process) | Execute script | Execute + record |
| P12-001 | Yes (quality) | Optional for RC1 | **Must fix** (minimal CI) |
| P17-001, P17-002 | Yes (docs) | Fixed when binaries ship | Must match shipped bits |
| P04-003, P00-007 | Yes (threat) | — | **Accepted-risk candidates** |
| P06-004 | Yes (platform) | — | **Accepted-risk candidate** (device-only iOS) |
| P09-002, P09-003, P09-004, P10-001..006, P10-010, P08-007, P14-003 | Maintainer / long-term | Post-GA | Post-GA unless escalates |

### Epics → gates

| Epic | Canonical IDs (representative) | RC1 | GA | Size |
|------|------------------------------|-----|-----|------|
| **Security** | P04-001, P04-003, P18-004 | P04-001 | Gate + accepted risks | L |
| **API / channel** | P03-001, P03-002, P02-005 | Partial | P1 fixes | M |
| **iOS binary** | P06-001, P09-001, P21-002, P04-001 | Republish | Republish + notices | L |
| **Android Maven** | P07-001, P08-001, P08-006, P10-009 | Republish | Republish + API check | L |
| **Docs** | P17-001..005, P16-004, Phase 15/16 snippets | With pins | INTEGRATION pass | M |
| **Tests / CI** | P12-001, P12-004, P13-001 | Optional | CI on PR | M |
| **Tech debt** | P08-007, P09-004, P10-010, P15-003 | — | Post-GA | XL |
| **Commercial / GTM** | P21-003..009, P21-001 | — | Legal + ops | L |

### Dependency graph (RC1 → GA)

```mermaid
flowchart LR
  P04[P04-001 iOS gate in binary]
  iOSRepub[P06-001 lens24f-ios republish]
  MavenRepub[P07-001 Maven lens24 republish]
  CustomerPath[Customer path compiles]
  QA[P19-002 Phase 19 block A]
  RC1[RC1]
  Notices[P21-001 notices]
  Commercial[P21-003 to P21-009]
  CI[P12-001 minimal CI]
  GA[GA]
  P04 --> iOSRepub
  MavenRepub --> CustomerPath
  iOSRepub --> CustomerPath
  CustomerPath --> QA
  QA --> RC1
  Notices --> GA
  Commercial --> GA
  CI --> GA
  RC1 --> GA
```

### PR slicing (~400 LOC per PR, suggested order)

1. **lens24f** — P13-001 `RestrictedApi` + P13-003/004 format/analyze hygiene (unblocks lint in CI).
2. **lens24f** — `.github/workflows/ci.yml` per Phase 12 outline (**P12-001**).
3. **lens24a** — **P08-001** + **P08-006** BIN/checksum parity (customer-visible recognition).
4. **lens24a** — Deploy failure surfacing **P10-002**, JNI frame guards **P10-004** (can split).
5. **lens24a** — Maven release **3.x** + API visibility **P10-009** (**P07-001**); README/CHANGELOG **P17-004/005**.
6. **lens24i** — Move license verify + watermark into `Lens24` binary (**P04-001**, **P04-012**); may be 2 PRs.
7. **lens24i** — **P21-002** bundle ID + **P09-001** deployment target alignment; rebuild XCFrameworks.
8. **lens24f-ios** — Tag republish with **THIRD_PARTY_NOTICES** (**P21-001**, **P14-001**).
9. **lens24f** — Bump `lens24MavenVersion`, pod prepare pin; INTEGRATION **P17-001/002** + Phase 15/16 proposed snippets.
10. **lens24f** — P03-001 Swift bridge + P03-002 error code (wire + Dart mapping).

### Agent remediation sessions (ordered)

| # | Focus | Repo | Verify |
|---|--------|------|--------|
| 1 | Lint/format CI prep | lens24f | `dart analyze lib test`; `:lens24f:lintDebug` |
| 2 | CI workflow | lens24f | `flutter test`; Gradle unit tests |
| 3 | Recognition parity | lens24a | Local demo scan; unit tests if added |
| 4 | Maven publish + plugin pin | lens24a, lens24f | `useLocal=false` → `:lens24f:compileDebugKotlin` |
| 5 | iOS gate in binary | lens24i | Device Lens24Example licensed/eval |
| 6 | Binary republish | lens24f-ios, lens24f | Clean `pod install`; `vtool -show` minos |
| 7 | Bridge fixes | lens24f | Phase 19 block **A** full matrix |
| 8 | Commercial docs | lens24f | Legal review checklist Phase 21 |

### Accepted-risk register (stub — fill before GA)

Superseded by the filled register in **Phase 20b — GA readiness (Step 9)** below.

### Phase 20 summary

| Item | Outcome |
|------|---------|
| Deduped themes | ~12 canonical clusters |
| Ship verdict | **NO-SHIP** until RC1 + GA conditions met (see Phase 20b) |
| Next work | Phase 19 block **A**; GA commercial checklist; optional **Phase O1** |

Step 9 (2026-10-19): master-table statuses refreshed for remediated items; see **Phase 20b**.

**Next:** Execute Phase 19 block **A** for RC1; complete Phase 20b GA checklist before GA; Phase **O1** outline recorded (Step 10).

---

## Phase 20b — GA readiness (Step 9)

**Tier:** A  
**Status:** Complete (audit-doc 2026-10-19)  
**Exit criteria:** Customer-path P1 fix vs accept decisions recorded; accepted-risk register filled; GA legal/commercial checklist drafted — **met** (engineering view only; not legal advice).

### Verification evidence (2026-10-19, lens24f)

| Check | Result |
|-------|--------|
| `dart analyze lib test` | Pass (no issues) |
| `flutter test` | Not run locally — `pubspec.yaml` SDK `3.13.5` vs host Dart `3.10.9`; CI/local Flutter 3.47.x expected |
| `:lens24f:lintDebug`, `:lens24f:testDebugUnitTest` | Pass |
| `:lens24f:compileDebugKotlin` with `useLocal=false`, Maven `io.github.vlasentiy:lens24:3.1.0` | Pass |
| Pub Swift: no `Lens24LicenseGate` / `Lens24LicenseVerifier` in `ios/lens24f/Sources` | Pass |
| `ios/lens24f.podspec` platform | `15.6` |
| `vtool` minos on vendored `Lens24.framework` | `15.6` |
| `ios/Frameworks/.lens24f-ios-tag` | `v0.0.2` |
| lens24f-ios `LICENSE` + `THIRD_PARTY_NOTICES` | Vlas Artanov; file present |
| lens24i bundle ID (`walletone`) | Still **P21-002** open |

### GA verdict

| Verdict | **NO-SHIP** for GA |
|---------|-------------------|
| **RC1 (remaining)** | Phase 19 block **A** executed and signed off; confirm **P04-001** on device (status `mitigated` until F1/F2 pass) |
| **GA (remaining)** | Commercial/legal items below; customer-path P1s not accepted or fixed; **P21-008** pricing decision open |

### Customer-path canonical P1 — GA decision table

| Canonical | GA decision | Evidence / gap | Owner |
|-----------|-------------|----------------|-------|
| **P04-001** | Must close for RC1 (then GA) | Binary gate in Lens24 SDK; pub Swift clean | Maintainer — device QA |
| **P07-001**, **P06-001**, **P09-001**, **P17-001**, **P17-002** | Fixed in tree | Maven `3.1.0`, lens24f-ios `v0.0.2`, docs/podspec | Maintainer |
| **P03-001**, **P03-002** | Fix before GA (or accept with risk) | Code landed; Phase 19 F7–F9 | Maintainer |
| **P08-001**, **P08-006** | Fix before GA | C++ parity commits; card-type device proof | Maintainer |
| **P12-001** | Must fix (lens24f scope) | `ci.yml` present; enable Maven-only job; lens24a/lens24i CI post-GA | Maintainer |
| **P19-002** | Must fix | [PHASE_19_BLOCK_A_CHECKLIST.md](PHASE_19_BLOCK_A_CHECKLIST.md) prepared; not filled | Tester |
| **P21-001** | Must fix or legal sign-off | lens24f-ios notices shipped; **P14-002** lens24i LICENSE/headers | Vlas Artanov |
| **P21-002** | **Must fix** | `com.walletone.ios.Lens24` in lens24i; republish lens24f-ios after rename | Vlas Artanov |
| **P21-003** | **Must fix** | LICENSE lacks term, scope, support, termination, refunds, governing law | Vlas Artanov + counsel |
| **P21-004** | **Must fix** | `issue_license.dart` default perpetual (`--days` optional) | Vlas Artanov |
| **P21-005** | **Must fix** | No issuance ledger | Vlas Artanov |
| **P21-008** | **Must fix** (decision open) | INTEGRATION quote-only vs hybrid Paddle — see checklist §3 | Vlas Artanov |
| **P21-009** | **Must fix** | Manual fulfillment; no published SLA | Vlas Artanov |
| **P04-003** | **Accepted risk** | MIT Android SDK bypass; contract + honest-use | See register |
| **P00-007** | **Accepted risk** | Public MIT recognizer core | See register |
| **P06-004** | **Accepted risk** | Device-only iOS XCFrameworks; INTEGRATION §4 | See register |
| **P08-007**, **P09-002**–**004**, **P10-001**–**006**, **P10-010**, **P14-003**, **P14-004** | Post-GA | Maintainer epics | Maintainer |

### Accepted-risk register (fill owner sign-off before GA)

| ID | Rationale | Owner | Review date | Status | Signed |
|----|-----------|-------|-------------|--------|--------|
| **P04-003** | MIT Android Maven SDK + plugin Kotlin allow stripping the license gate; mitigation is LICENSE §2, honest-use (INTEGRATION §8), and commercial contract—not technical DRM on Android. | Vlas Artanov | 2027-01-19 | Accepted (pending owner sign-off) | |
| **P00-007** | Public MIT `vlasentiy/Lens24` ships recognizer core/assets; commercial product value is bridge, licensing, support, and closed iOS distribution. Document in notices and sales materials. | Vlas Artanov | 2027-01-19 | Accepted (pending owner sign-off) | |
| **P06-004** | No iOS Simulator slice in shipped XCFrameworks; physical device required. Documented in INTEGRATION §4; revisit with **P09-014** if simulator stub ships. | Vlas Artanov | 2027-01-19 | Accepted (pending owner sign-off) | |

### GA legal and commercial checklist

- [ ] **Notices (P21-001 / P14-001):** lens24f-ios `THIRD_PARTY_NOTICES` retained with releases. **Remaining:** lens24i root LICENSE; restore copyright headers (**P14-002**, **P08-011**, **P10-007**).
- [ ] **LICENSE terms (P21-003):** Add term, licensed app-ID pairs, support/updates, termination, refunds/chargebacks vs offline tokens, governing law; clarify EULA vs order form. State **30-day** in-app trial in §4 (**P21-010**). **Requires legal review.**
- [ ] **Pricing (P21-008) — open decision:**
  - **Option A (hybrid):** Public Paddle tiers; rewrite INTEGRATION [Commercial licensing](INTEGRATION.md) (fees paragraph); publish ToS, refund policy, privacy policy (**P21-014**).
  - **Option B (quote-only):** No public self-serve tiers; update Phase 21 sales-model text to match INTEGRATION; enterprise quotes only.
  - Record: decision owner __________ · due date __________
- [ ] **Issuance ops:** Default `--days 365` in `tool/issue_license.dart`; customer/order ledger template (**P21-005**); refund/chargeback runbook for non-revocable tokens (**P21-004**); fulfillment SLA (**P21-009**).
- [ ] **Identity (P21-002):** Rename framework bundle ID to `io.github.vlasentiy.lens24` in `Lens24.mm` + `project.pbxproj`; rebuild and tag lens24f-ios.
- [ ] **CI (P12-001):** lens24f workflow on push after remote publish; uncomment Maven-only `compileDebugKotlin` job in [ci.yml](../.github/workflows/ci.yml) before GA gate.

### Post-GA P2 backlog (suggested order)

1. **P08-007** — Single CrossPlatform tree (+ **P08-002**–**005**, **P14-004**, **P00-006**).
2. **P09-004**, **P10-010** — Split god objects (iOS `Lens24.mm`, Android camera/recognizer).
3. **P14-003** — OpenCV 3.0 / protobuf 2.x CVE posture and upgrade path.
4. **P09-002**, **P10-003** — Model cache versioning and atomic deploy.
5. **P05-003**, **P05-004**, **P10-015** — PII in logs/`toString` (escalate if PCI posture tightens).
6. **P16-003**, **P16-009** — SDK default strings and eval watermark localization.
7. **P21-011**–**P21-015** — Trial persistence docs, pubspec license ref, SKUs, billing privacy, tax runbook.

### Phase 20b summary

| Item | Outcome |
|------|---------|
| Master table | 25 P1 **fixed**, 12 P1 **mitigated** (Step 9 evidence) |
| Accepted risks | 3 proposed accepts with review date 2027-01-19 |
| GA blockers | **P21-002**–**P21-009**, **P19-002**, remaining **P03**/**P08** device proof, **P21-008** decision |
| Next | RC1: Phase 19 block **A**; GA: legal checklist + owner sign-off on accepted risks |

Audit-doc only in this step; no LICENSE or INTEGRATION edits.

---

## Phase O1 — Plugin maintainer handbook (outline)

**Tier:** B  
**Status:** Complete (audit-only 2026-10-19, Step 10)  
**Exit criteria:** Handbook outline specific to lens24f + Maven + lens24f-ios + commercial license — **met** (outline below; no standalone `doc/MAINTAINER.md` unless you add one later).

**Scope:** [AUDIT_PLAN.md](AUDIT_PLAN.md) optional Phase O1; [INTEGRATION.md](INTEGRATION.md); [ios/BINARY_DISTRIBUTION.md](../ios/BINARY_DISTRIBUTION.md); [android/BINARY_DISTRIBUTION.md](../android/BINARY_DISTRIBUTION.md); `tool/issue_license.dart`; `.pubignore`; `.github/workflows/ci.yml`.

**Purpose:** Long-term **develop → release → support** playbook for the commercial federated plugin. Integrators use INTEGRATION; this section is for **Vlas Artanov** and future maintainers.

### 1. Repositories and ownership

| Repo | Role | Customer touches? |
|------|------|-------------------|
| **lens24f** | Flutter plugin (Dart + thin Android/iOS shims) | pub.dev / git dependency |
| **lens24a** | Android SDK source; Maven `io.github.vlasentiy:lens24` | Maven only (via plugin pin) |
| **lens24i** | iOS recognizer source; `Lens24.xcframework` | No (binary via lens24f-ios) |
| **lens24f-ios** | Vendored `Lens24` + `lens24f` XCFrameworks + notices | `pod install` fetch only |

Do not ask licensees to clone lens24a/lens24i unless they have a separate native SDK contract.

### 2. What ships on pub.dev

- **Included:** `lib/`, `android/` (plugin AAR sources), `ios/lens24f.podspec`, `ios/lens24f/Sources` (bridge; license enforcement in closed Lens24 binary), `LICENSE`, `README`, `CHANGELOG`, public verify key under `tool/keys/`.
- **Excluded:** `doc/AUDIT_*`, private issuer seed, `tool/issue_license.dart`, maintainer audit docs (`.pubignore`).
- **Verify before every publish:** `dart pub publish --dry-run` (no `ed25519_private.hex`, no audit tree).

### 3. Version lockstep (single release train)

| Artifact | Version source | Must align with |
|----------|----------------|-----------------|
| lens24f **pub** + **podspec** | `pubspec.yaml` `version:` | Same semver (e.g. `0.0.2`) |
| **lens24f-ios** git tag | `v` + plugin version | `ios/Frameworks/.lens24f-ios-tag` |
| **Maven lens24** pin | `android/gradle.properties` `lens24MavenVersion` | AAR published from lens24a `sdk` (e.g. `3.1.0`) |
| **INTEGRATION §6** table | Manual on release | All three rows above |

Breaking Dart API → bump semver per [README](../README.md) 0.x policy; native-only fixes may ship under same plugin patch if wire contract unchanged.

### 4. Native release order (maintainer runbook)

```mermaid
flowchart TD
  A[lens24a: recognition or API fix] --> B[Publish Maven lens24 X.Y.Z]
  C[lens24i: recognizer or license gate] --> D[Rebuild Lens24.xcframework]
  D --> E[Rebuild lens24f bridge XCFramework]
  B --> F[lens24f: bump lens24MavenVersion if needed]
  E --> F
  F --> G[Tag lens24f-ios v plugin version]
  G --> H[lens24f: INTEGRATION pins + CHANGELOG]
  H --> I[dart pub publish when GA-ready]
```

**Rules:**

1. Never bump `lens24MavenVersion` in a published lens24f without that AAR on Maven Central (or document pre-release git ref for betas only).
2. Never tag lens24f-ios without matching `pubspec.yaml` / podspec version.
3. After lens24i API changes, run `example/ios && pod install` (`rebuildNative` or publish script); Flutter does not rebuild pods every run.
4. License / crypto changes: update shared vectors in `test/` and both native verifiers (or closed Lens24 only on iOS).

### 5. Pre-release checklist (condensed)

- [ ] `dart analyze lib test`; `flutter test`; `:lens24f:lintDebug`; `:lens24f:testDebugUnitTest`
- [ ] Customer Android: `useLocal=false` → `:lens24f:compileDebugKotlin`
- [ ] Clean-machine mindset: `pod install` without stale `Frameworks/` (or stamp matches tag)
- [ ] Phase 19 block **A** on physical devices for RC/GA tiers you claim
- [ ] `CHANGELOG.md` + `pubspec.yaml` version; no secrets in dry-run tarball
- [ ] Mint test licenses with `tool/issue_license.dart` (never commit tokens)
- [ ] Commercial: ledger entry for each shipped key (**P21-005**)

### 6. CI expectations ([P12-001](../.github/workflows/ci.yml))

**Today (lens24f):** analyze, `flutter test`, Gradle unit tests.

**Before GA:** enable commented Maven-only job; optional `dart pub publish --dry-run` on PR.

**Not in default CI:** device scans, lens24a/lens24i native test matrices — schedule manually or add separate workflows in those repos.

### 7. Breaking changes and Dart API

- Document in `CHANGELOG` under version heading; prefer `@Deprecated` + one release grace for Dart.
- Method channel: new error codes **require** Dart mapping first ([INTEGRATION](INTEGRATION.md) wire-change note, **P03-013**).
- Do not remove `getPlatformVersion`-style APIs without semver bump (historical lesson **P01-001**).

### 8. Support boundaries (what you fix vs integrator)

| In scope (lens24f / bundled SDK) | Out of scope (integrator app) |
|----------------------------------|-------------------------------|
| Scan UI, recognition, license verify, eval watermark | App navigation, backend PAN storage, PCI program |
| Maven/pod resolution documented in INTEGRATION | Wrong `applicationId` / bundle vs license key |
| Documented `CardScanFailure.code` values | Parsing only `message` strings |
| SDK manifest CAMERA merge | Host app denying camera before scan |
| Release APK with plugin consumer rules | Custom ProGuard strips unrelated code |

**Eval vs production:** integrator must not ship store builds without `LENS24_LICENSE` in release (**P18-001**). You provide keys and docs; you do not audit their CI.

**Security reports:** route via `SECURITY.md` (backlog: add file with email + scope: license bypass, PAN leakage in plugin, supply-chain).

### 9. Issue hygiene (recommended GitHub templates)

**Bug report fields:** lens24f version; Flutter/Dart; iOS vs Android; device model + OS; eval vs licensed; `CardScanFailure.code`; steps; **no** full PAN in tickets.

**License / commercial:** separate template → email vlas.artanov@gmail.com (order ID, app IDs, token `exp` only).

**Native SDK:** if repro is outside Flutter example, ask whether Maven `lens24` version matches plugin pin.

### 10. Federated plugin maintenance

- Single implementation: `Lens24fMethodChannel`; keep `plugin_platform_interface` surface minimal.
- Example app is the golden path — keep `example_lens24.dart` aligned with INTEGRATION (**P11-***).
- `integration_test`: extend to scan only when device farm exists; until then Phase 19 manual script.
- iOS maintainer mode: `ios/lens24.properties` (`useLocal`, `rebuildNative`); Android: `android/lens24.properties`.

### 11. Commercial license operations

- Issuance: `dart run tool/issue_license.dart` with seed outside git (**P04-007**).
- Default token lifetime: move to `--days 365` before GA (**P21-004**).
- Offline tokens: no revocation — refunds are contractual, not technical (**P21-004**).
- Do not publish issuer script or private key on pub.

### 12. pub.dev and marketing quality

- `LicenseRef-Lens24-Commercial-1.0` + root LICENSE (**P14-008**).
- Screenshots (**P01-006**) before marketing GA.
- Description links to lens24f repo + INTEGRATION, not only lens24a (**P17-010**).

### 13. Long-term upgrades

- Track Flutter stable used in CI; tighten `environment.sdk` when you drop old Flutter (**P01-003**).
- AGP / Gradle: example and plugin aligned; lens24a may lead SDK compileSdk.
- Xcode / iOS: podspec platform must match `vtool` minos on shipped `Lens24` (**P09-001**).
- Communicate minimum iOS/Android to licensees via INTEGRATION + release notes.

### 14. Security and supply chain

- lens24f-ios: tag pin in podspec; checksum job backlog (**P14-005**).
- `THIRD_PARTY_NOTICES` ships with lens24f-ios; refresh when vendored native changes (**P21-001**).
- No force-push tags on lens24f-ios except documented emergency (**P06-003**).

### 15. Prioritized tooling/docs backlog (from audit)

| Priority | Item | Finding |
|----------|------|---------|
| 1 | `SECURITY.md` + bug template | O1 / **P18-*** |
| 2 | Enable Maven-only CI job | **P12-007** |
| 3 | `dart pub publish --dry-run` in CI | **P12-008** |
| 4 | Optional `doc/MAINTAINER.md` export of this outline | O1 |
| 5 | lens24a/lens24i minimal CI | **P00-009**, **P10-008**, **P09-005** |
| 6 | Issuance ledger template (spreadsheet or doc) | **P21-005** |

### Phase O1 summary

| Item | Outcome |
|------|---------|
| Deliverable | 15-section maintainer handbook **outline** in this log |
| Code changes | None |
| Next | Optional: extract §1–§15 to `doc/MAINTAINER.md`; add GitHub issue templates |

Audit-only: no new repo files in Step 10.

---

## Phase 24 — OWASP MASVS and automated scanners (minimum, no builds)

**Tier:** A  
**Status:** Complete (2026-10-29)  
**Scope:** Wave 2 minimum pass per [AUDIT_PLAN_2.md](AUDIT_PLAN_2.md) Phase 24 — **no** release APK/IPA, **no** MobSF. Tools: **gitleaks 8.30.1**, **semgrep 1.182.0** (Homebrew). Reports stored locally under `/tmp/lens24-p24/` (not committed).

### Verdict

| Item | Result |
|------|--------|
| **Exit: no P0 secret in git history** | **Met** — gitleaks history clean on lens24f, lens24i, lens24a |
| **Exit: no new P0 PAN/logging vs Phase 5** | **Met** — no new Semgrep hits; known **P10-015** / **P05-003** only (**P24-010**) |
| **MobSF / MASTG dynamic tests** | **Not run** — **P24-001** |

### Scanner summary (counts only)

| Scan | lens24f | lens24i | lens24a |
|------|---------|---------|---------|
| gitleaks `--log-opts="--all"` | 0 | 0 | 0 |
| gitleaks `--no-git` (working tree) | 5 (build FP + doc FP) | 5 (build FP) | 2 (gitignored `private.properties`) |
| Semgrep scoped surfaces | 0 | 0 | 0 |

**Notes:** nogit lens24f included false positive on `doc/AUDIT_PLAN_2.md` line 187 (prose “API key” in Phase 24 task list). nogit build-artifact hits documented as **P24-006**.

### MASVS mapping (engineering view — not certification)

MASVS v2 categories mapped to **customer-relevant** controls for lens24f + bundled SDK behavior. Full MASTG device tests deferred without release binaries.

| MASVS area | Representative control | Evidence | Gap / link |
|------------|------------------------|----------|------------|
| **STORAGE** | Sensitive data not in logs; secure UI | `FLAG_SECURE` on SDK scan activity (**P05-006**); iOS app-switcher cover (**P05-005**); trial in SharedPreferences / Keychain (**P21-011**) | Example `allowBackup` default — **P24-003**; card JPEG cache **P05-002** |
| **STORAGE** | Local files | lens24a `CardImageCache` / intent JPEG (**P05-002**) | Integrator cleanup documented |
| **CRYPTO** | Strong crypto for licenses | Ed25519 verify in Kotlin/Swift + closed iOS binary (**P04-001** mitigated); public key in `tool/keys/` only | Issuer seed off-repo (**P04-007**); L24.2 backlog **P04-011** |
| **CRYPTO** | No private keys in VCS | gitleaks history **P24-004**; `private.properties` gitignored **P24-005** | Maintain CI gitleaks |
| **NETWORK** | Offline SDK | No outbound telemetry in plugin/lib grep; integrator apps may add network separately | Document “SDK does not phone home” in INTEGRATION (positive) |
| **PLATFORM** | Component exposure | SDK `ScanCardActivity` `exported="false"` in lens24a manifest; example `MainActivity` exported (normal launcher) | MobSF would validate merged manifest — **P24-001** |
| **PLATFORM** | Inter-process / backup | Android backup defaults on example host | **P24-003** |
| **RESILIENCE** | Tamper / unpaid use | iOS closed binary gate; Android MIT bypass accepted (**P04-003**) | Red-team epic Phase 25 |
| **PRIVACY** | Transparency | `PrivacyInfo.xcprivacy` on bridge (**P06-005**); lens24f-ios notices (**P14-001**) | Store privacy labels for integrators — Phase 29 |
| **CODE** | Third-party risk | Vendored OpenCV/Caffe/protobuf (**P14-003**, **P09-012**) | SBOM **P14-004**; Semgrep does not scan bulk vendors |
| **CODE** | Secret patterns in source | Semgrep **P24-008** clean on scoped surfaces | Expand rules in CI |

### Positive controls

- Full **git history** secret scan clean (**P24-004**).
- **Semgrep** zero findings on plugin + public SDK Java/Kotlin/Swift/Dart surfaces (**P24-008**).
- Maven publish credentials in lens24a history use **env vars / empty placeholders** only (manual pickaxe + gitleaks history).
- **pub** runtime dependency surface: `plugin_platform_interface` only (**P24-009**).

### Recommended CI jobs (backlog)

1. `gitleaks detect --log-opts="--all"` on push (all three repos or monorepo checkout).
2. Semgrep on fixed path list (same as minimum pass scopes).
3. Optional: `gitleaks detect --no-git` with `--exclude-paths` for `build/`, `.build/`, `doc/AUDIT_*.md` maintainer docs if scanned from repo root.
4. MobSF on lens24f example release artifacts when **P24-001** closed.

### Phase 24 summary

| Item | Outcome |
|------|---------|
| New findings | **P24-001** … **P24-010** in master table |
| Blockers | **None** (P0) from this pass |
| Pre-GA attention | **P24-002** (IP / commit metadata) with **P21-003** |
| Next | Full Phase 24 with release build + MobSF, or Phase 25 red-team |

Audit-doc only; scanner JSON under `/tmp/lens24-p24/`; no product code changes.

---

## Phase 26 — Native memory safety and fuzzing (plan, no builds)

**Tier:** A  
**Status:** Complete (2026-10-29); remediation **P26-001**–**003**, **P10-004**, **P26-008** (host lane) shipped in lens24a/lens24i (2026-10-29)  
**Scope:** Wave 2 Phase 26 per [AUDIT_PLAN_2.md](AUDIT_PLAN_2.md). Initial pass: source review only. Follow-up Agent: **FrameIngest**, host harness, JNI/Java/iOS fixes.

### Verdict

| Item | Result |
|------|--------|
| **Exit: at least one fuzz target spec** | **Met** — **F1** `fuzz_frame_ingest` (below) |
| **Exit: at least one ASan repro recipe** | **Met** — **R1** host ASan/UBSan; **R2** Android HWASan equivalent |
| **Exit: ranked crash themes vs P08-002, P10-004** | **Met** — table below; **P08-002** reinforced by Android `CCaffeNeuralNetwork::Predict` unchecked `memcpy` (`CaffeNeuralNetwork.cpp` 63–72) |
| **New P0** | **None** |
| **W2-M3 fuzz backlog** | **P26-004** … **P26-010** open; **P26-001**–**003** mitigated; host **F1** + CI smoke (**P26-008** partial) |

### Remediation evidence (2026-10-29)

| ID | Evidence |
|----|----------|
| **P26-001** | lens24a `g_core_mutex` + `GetCoreSnapshot()` in `CardRecognizer-jni.cpp`; `RecognitionCoreNdk.NATIVE_LOCK` shared by `shutdown()` and `processFrameYV12()` |
| **P26-002** / **P10-004** | `jniImpl/FrameIngest.{h,cpp}` — `Yv12BufferSizeBytes`, `RotateYv12ToPortrait`; JNI `GetArrayLength`, validation before libyuv, `JNI_ABORT` |
| **P26-003** | lens24i `RecognitionCore::Shutdown()` — `detach()` when worker thread equals caller |
| **P26-008** (partial) | `lens24a/sdk/src/test/native/` (CMake, `frame_ingest_smoke`, `fuzz_frame_ingest`); `.github/workflows/native-safety.yml` (macOS ASan smoke). **Open:** Android HWASan demo (**R2**), iOS Xcode ASan scheme (**R4**) |
| **Verify** | `cd lens24a/sdk/src/test/native && cmake -B build -DLENS24_SANITIZE=address,undefined && cmake --build build && ./build/frame_ingest_smoke` |

### Wave 1 cross-links (status unchanged)

| ID | Phase 26 evidence |
|----|-------------------|
| **P10-004** | **Mitigated** (2026-10-29): **FrameIngest** + `GetArrayLength` + `JNI_ABORT`; `ProcessFrameThread` still hard-codes 1280×720 (**P08-009**) |
| **P10-006** | **P26-001** mitigated — mutex + snapshot; full lifecycle doc still **open** |
| **P08-003** | **P26-001** teardown race; **P26-005** stuck `_isBusy`; TSan repro **R3(a)**; iOS mitigations in **P26-010** |
| **P08-002** | Android worker `[this]` without try/catch; unguarded Caffe `Predict` `memcpy`; port **P26-010** guards |

### Ranked crash themes

| Rank | Theme | Primary IDs |
|------|--------|-------------|
| 1 | Frame ingest OOB read/write (libyuv + scratch) | **P10-004**, **P26-002** — **mitigated** (FrameIngest) |
| 2 | `g_core` UAF on teardown | **P26-001**, **P10-006** — **P26-001 mitigated** |
| 3 | iOS worker self-join → `std::terminate` | **P26-003** — **mitigated** (detach); device **R4** optional |
| 4 | Android worker / OpenCV / Caffe → terminate | **P08-002** (+ `Predict` `memcpy`) |
| 5 | `_edges` / torch / static date counter races | **P08-003** |
| 6 | Fixed-geometry `SetRawY` | **P26-004**, **P08-009** |
| 7 | Model/asset parse (gzip, names, proto) | **P26-007**, **P10-003**, **P09-002** |
| 8 | License token parsing surface | **P26-009** |

### Source evidence (pre-remediation archive)

Historical citations before **FrameIngest** / **NATIVE_LOCK** (kept for audit trail).

**JNI frame path (before fix)** — no length check; direct `g_core->`; copy-back release:

```285:336:/Users/dn240293avo/Projects/home/android/lens24a/sdk/src/main/cpp/CardRecognizer-jni.cpp
    // Remediated: see FrameIngest + GetCoreSnapshot in current tree.
```

**Java lock mismatch (before fix)**:

```48:52:/Users/dn240293avo/Projects/home/android/lens24a/sdk/src/main/java/lens24/ndk/RecognitionCoreNdk.java
    // Remediated: NATIVE_LOCK on shutdown() and processFrameYV12().
```

**iOS input guards + worker lifetime** (reference for Android port — **P26-010**):

```338:395:/Users/dn240293avo/Projects/home/ios/lens24i/Lens24/CrossPlatform/Recognizer/RecognitionCore.cpp
    if (bufferY == nullptr || bufferUV == nullptr) return;
    if (bytesPerRow <= 0 || bufferSizeY < (size_t)bytesPerRow || bufferSizeUV == 0) return;
    ...
                        shared_ptr<CRecognitionCore> strongSelf = shared_from_this();
                        ...
                        _workerThread = std::thread([strongSelf, frameSnapshot, edgesSnapshot] {
                            try { strongSelf->ProcessFrameThreaded(...); }
                            catch (...) { strongSelf->ClearBusy(); }
                        });
```

**Fixed-size storage copy** — **P26-004**:

```75:82:/Users/dn240293avo/Projects/home/android/lens24a/sdk/src/main/cpp/crossplatform/CrossPlatform/Recognizer/FrameStorage.cpp
void CFrameStorage::SetRawY(...) {
    ...
    memcpy(_bufferY, rawY, _bufferSizeY);
    memcpy(_bufferUV, rawUV, _bufferSizeUV);
```

### Host harness design (Task 1)

```mermaid
flowchart LR
  subgraph host [lens24a sdk src test native CMake]
    ingest["FrameIngest seam"]
    cp["CrossPlatform CROSSPLATFORM_ROOT"]
    deps["OpenCV 3.4.3 host caffe protobuf libyuv Eigen"]
  end
  fuzzers["libFuzzer F1-F4"] --> ingest
  fuzzers --> cp
  tests["GoogleTest TSan"] --> cp
  cp --> deps
  models["Tier1 gunzipped assets data model"] --> cp
```

| Item | Spec |
|------|------|
| **Location** | `lens24a/sdk/src/test/native/CMakeLists.txt` (not wired into AAR Gradle CMake path) |
| **Tree switch** | `-DCROSSPLATFORM_ROOT` → lens24a or lens24i; adapter for `ProcessFrame` / `bytesPerRow` |
| **Tier 0** | `FrameIngest`, `FrameStorage`, `EdgesDetector`, `Utils::ValidateROI`, `warp` |
| **Tier 1** | Full `IRecognitionCore` + deployed models from `sdk/src/main/assets/data/model` |
| **Agent seam** | `crossplatform/jniImpl/FrameIngest.{h,cpp}` — **implemented**; JNI calls `RotateYv12ToPortrait` |

### Fuzz target specs (Task 3)

| ID | Target | Input / invariant |
|----|--------|-------------------|
| **F1** | `fuzz_frame_ingest` | `u16 w \| u16 h \| u8 rot \| payload`; reject unless `w,h>0`, overflow-safe `w*h*3/2 ≤ len`, dest fits 720×1280; seeds: valid 1280×720, empty, `len=w*h*3/2-1`; `-max_len=1400000 -rss_limit_mb=2048`. Current JNI logic should ASan-fail immediately (**P26-002**). |
| **F2** | `fuzz_edges_storage` | 720×1280 Y + fuzzed content → `DetectEdges` → `SetRawFrame`; uncaught `cv::Exception` = fail (**P08-002**). |
| **F3** | `fuzz_license_token` | `WOLicense.mm` + `-DWOLICENSE_TESTING`; Mode A raw tokens; Mode B sign fuzz payload; Jazzer on Kotlin `verify(testKey)`; replay corpus through Dart `tool/license/license_token.dart` (**P26-009**). |
| **F4** | `fuzz_caffe_predict` | Tier 1: fuzz datum count vs blob batch + Mat sizes (**P08-002**). |

### Sanitizer repro recipes (Task 2)

| ID | Platform | Steps | Expected |
|----|----------|-------|----------|
| **R1** | macOS host | `cmake -DLENS24_SANITIZE=address,undefined` + Homebrew LLVM; run **F1** with `w=1280 h=720 len=1000` | ASan READ in libyuv `I420Rotate` / transpose |
| **R2a** | Android HWASan | Demo: `-DANDROID_STL=c++_shared`, `-fsanitize=hwaddress`; instrumented `processFrameYV12(1280,720,new byte[1000])` | HWASan read report |
| **R2b** | Android HWASan | Thread A valid frames; thread B `Lens24.release()` | UAF in `ProcessFrame` (**P26-001**) |
| **R3a** | host TSan | Emulate `g_core` reset vs `ProcessFrame` | Data race / UAF (**P26-001**, **P08-003**) |
| **R3b** | host TSan | iOS tree: four-edge frame then release core on worker | `"Resource deadlock avoided"` (**P26-003**) |
| **R4** | iOS device | Lens24Example + Address + UBSan; dismiss scanner mid-recognition | Confirm **P26-003** |

### Static analysis scope (Task 4)

**Changed-files-only:** `CardRecognizer-jni.cpp`, `jniImpl/*.cpp`, both `RecognitionCore.cpp`, `FrameStorage.cpp`, `CaffeNeuralNetwork.cpp`, `Lens24.mm` frame path, `WOLicense.mm`.

- **clang-tidy:** `-checks=-*,bugprone-*,clang-analyzer-*,concurrency-*,cert-err58-cpp` on host `compile_commands.json`
- **cppcheck:** `--enable=warning,portability --inconclusive` on `git diff --name-only`

### Recommended CI jobs (backlog)

1. **Done (partial):** lens24a `native-safety.yml` — ASan `frame_ingest_smoke` on macOS push/path filter.
2. Nightly **F1** corpus on maintainer runner (extend workflow when LLVM fuzzer available).
3. Optional **F3** + `license_vectors.json` tri-verifier replay (**P12-008**).
4. Demo-app HWASan job (**R2**) on Firebase Test Lab arm64 API 34+.

### Phase 26 summary

| Item | Outcome |
|------|---------|
| New findings | **P26-001** … **P26-010** in master table |
| Remediation | **P26-001**, **P26-002**, **P26-003**, **P10-004**, **P26-008** (host) → **mitigated** |
| Blockers | **None** (P0) |
| Pre-GA attention | **P26-004**–**007**, **P26-009**; optional **R4** confirm **P26-003** on device |
| Agent backlog | **F2**–**F4**, Android HWASan **R2**, iOS ASan scheme; port **P26-010** to lens24a (**P08-002** / **P08-003**) |
| Next | Phase 27 benchmark harness (**P08-007**); Phase 25 red-team (parallel) |

Audit log updated after lens24a/lens24i native safety fixes; host harness under `lens24a/sdk/src/test/native/`.
