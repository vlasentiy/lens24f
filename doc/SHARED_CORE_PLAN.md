# Shared C++ recognition core (lens24-core): staged plan

Maintainer-only document (excluded from pub.dev in `.pubignore`). Paths outside this repo are relative to the shared workspace root (`~/Projects/home/`): `android/lens24a`, `ios/lens24i`, `flutter/lens24f`.

Unify the duplicated C++ recognition core of lens24a (Android, MIT) and lens24i (iOS, private) in three stages, each shipped on its own:

- **Stage A** ships quick fixes.
- **Stage B** merges the two copies into identical source.
- **Stage C** moves that source into one public MIT repo, `lens24-core`, used as a git submodule by both SDKs.

lens24a stays fully MIT and free. Only the lens24f Flutter plugin is paid, mainly for its closed iOS SDK.

## Status

| Step | Description | Status |
|---|---|---|
| A0 | Commit pending Phase 26 Android work, local baselines, secret scan, `lens24f-ios` reachability, Maven 3.1.0 check | done (two items blocked on the maintainer, see A0) |
| A1 | Android parity hotfix (`ValidateROI` and null checks, P26-003 detach) | done (`4.0.1` coordinates; publish to Maven still manual) |
| A2 | Hide core, Caffe, protobuf and `WOLicense` symbols in `Lens24.xcframework`, `check_exports.sh` gate | done (`Lens24.exp`, 15 public exports) |
| A3 | FP16 models on iOS | done (Android FP16 copied to `CaffeResources`) |
| B1 | Frame dump, test corpus, on-device replay tests, baselines | done (dump hooks + instrument/XCTest stubs; private corpus repo still maintainer) |
| B2 | Create `lens24-core` and merge the cores | done (`/core/lens24-core` @ `34b8ed7`) |
| B3 | Unify the API and public headers | done (`include/lens24`, JNI/iOS glue updated) |
| B4 | `sync_core.sh`, drift check, corpus gate, release | done (`sync_core.sh`, `check_core_drift.sh`, `CORPUS_GATE.md`; SDK release manual) |
| C1 | Public submodule and build integration | done locally (sync + `LENS24_CORE_SUBMODULE.md`; GitHub submodule URL after push) |
| C2 | Developer switch (`lens24-core.properties`) | done (`.example` in lens24a/lens24i/lens24f; `prepare_core.sh`) |
| C3 | Validation, docs and release | done (`c3_release_checklist.sh`, export gate; device/corpus matrix manual) |
| Later | iOS OpenCV 3.0.0 to 3.4.3 upgrade | documented (`doc/LATER_OPENCV.md`) |

## 1. Decisions

- **Three stages, each shipped on its own.** Decide after each whether to go on. Stage B alone already ends the double work.
- **The core is public and MIT:** a new repo, `github.com/vlasentiy/lens24-core`, used as a git submodule by `lens24a` (public) and `lens24i` (private). No prebuilt pipeline, no symbol localization, no squash-publish.
- **lens24a** stays fully MIT and free, including commercial use. All existing versions stay MIT too.
- **lens24i** stays private and proprietary, and is distributed only as binaries through `lens24f-ios`.
- **Only lens24f is paid.** Its gates are the Kotlin `Lens24LicenseGate` on Android and `WOLicense` in the closed iOS SDK. Buyers pay for the closed iOS SDK (camera pipeline, UI, license gate, Swift bridge) and the finished Flutter integration.
- **Models:** FP16 on both platforms. Already validated by the maintainer.
- **FP16 loader:** option A. Keep reading the weights through protobuf's unknown fields, and don't declare `fp16_data` in `caffe.proto`.
- **iOS OpenCV stays at 3.0.0 for now.** The merged core must compile against both 3.0.0 (iOS) and 3.4.3 (Android). The upgrade is a separate, later task.
- **Testing replays frames on devices, not on a host machine.** This avoids building OpenCV for macOS or Linux, and tests the real platform builds.

## 2. Findings this plan is based on

- **Same core in both repos:** both contain the same 58-file `CrossPlatform/` tree. About 1,150 lines differ, mostly in `RecognitionCore`, `FrameStorage`, the `*Recognizer` files, `canny.cpp`, `Enums.h` and `IRecognitionCore.h`.
- **Fixes are made twice:** P08-006 was committed to both repos on the same day, and iOS has an "align iOS core with Android native fixes" commit.
- **Fixes are missing on Android:** `ValidateROI` and null checks in `NumberRecognizer`, and the P26-003 self-join detach in `Shutdown`.
- **Models:** the FP16 Android files are a packed copy of the FP32 iOS files, which were byte-identical before commit `3865aaa`.
  - Sizes: 3.69 MB versus 4.68 MB compressed.
  - The FP16 loader is already in both copies of `blob.cpp`.
  - `caffe.pb.cc` is identical in both repos and doesn't know about field 8.
- **Vendored code differs:**
  - OpenCV is 3.4.3 on Android and 3.0.0 on iOS.
  - iOS `net.cpp` comments out `FORCE_REG` for BNLL, LRN, MemoryData and Split.
  - Android ships only `armeabi-v7a` and `arm64-v8a`.
- **The Android glue includes an internal core header** (`CrossPlatform/Recognizer/RecognitionCore.h`). The delegate API exposes `cv::Mat`.
- **The iOS binary exposes the license gate:** it exports 6,049 symbols, including `WOLicenseIsScanProcessingAllowed` and the whole core, because of `GCC_SYMBOLS_PRIVATE_EXTERN = NO` (commit `e455832`).
- **Repo state:**
  - `Lens24` (Android) is public.
  - `Lens24_iOS`, `lens24f` and `lens24f-ios` returned 404, so they're private or don't exist.
  - The local `lens24a` `dev` branch is 83 commits ahead of `origin/dev`.

## 3. Target architecture and licensing

```mermaid
flowchart TB
    subgraph publicMIT [Public, MIT]
        core["lens24-core: Recognizer, CaffePredictor, CV, Torch, caffe, protobuf, eigen, FP16 models"]
        android["lens24a: Java UI, JNI glue, FrameIngest"]
    end
    subgraph closedSrc [Private or closed]
        ios["lens24i: ObjC++ glue, camera, UI, WOLicense"]
        bridge["lens24f: Dart API, Kotlin LicenseGate, Swift bridge"]
    end
    core -->|submodule| android
    core -->|submodule| ios
    android -->|"Maven AAR, MIT"| bridge
    ios -->|"XCFramework, hidden symbols"| bins["lens24f-ios binaries"]
    bins --> bridge
```

Rules:
1. No license or entitlement logic, keys or watermark code in `lens24-core` or `lens24a`.
2. The iOS binary exports only its public ObjC API (Stage A2).
3. Every artifact keeps the PayCards MIT notice and the third-party notices (Caffe BSD-2, protobuf BSD-3, Eigen MPL2, OpenCV BSD/Apache, libyuv BSD).
4. Corpus frames come only from test or specimen cards, and are stored in a private repo.
5. The Ed25519 private key never goes into any CI.

## 4. Stage A: quick fixes (2 to 3 days, ships immediately)

### A0: preparation
- Commit the pending Phase 26 Android work (`FrameIngest.*`, `sdk/src/test/native/*`, `native-safety.yml`).
- Tag local baselines: `pre-core` in `lens24a`, `lens24i` and `lens24f`.
- Before pushing the 83 `lens24a` `dev` commits, run `gitleaks detect` on `origin/dev..dev` to catch keys or passwords committed by accident. The core source in them is fine, since the core becomes public MIT anyway.
- Make sure customers can install from `lens24f-ios`. The podspec runs `git clone https://github.com/vlasentiy/lens24f-ios.git` during `pod install`, so that repo must be public or otherwise reachable. It currently returns 404.
- Check whether `io.github.vlasentiy:lens24:3.1.0` is on Maven Central, and pick the next version number accordingly.

Results (2026-10-29):
- Phase 26 was committed (`4ca5242`), reverted (`0832a4b`) and replaced by `1684304` (busy-flag ANR fix). Nothing is pending.
- Local annotated tags `pre-core` (not pushed): `lens24a` at `1684304`, `lens24i` at `5c6837b`, `lens24f` at `f1ebc2c`. The uncommitted `lens24i/Lens24.framework/Lens24` binary change is not part of the baseline.
- gitleaks 8.30.1 on unpushed commits: `lens24a` (74 commits) and `lens24i` (20) are clean. `lens24f` (71) had one false positive, the prose line `doc/AUDIT_PLAN_2.md:187`, now listed in `.gitleaksignore`.
- Blocked on the maintainer: `lens24f-ios` still can't be cloned anonymously. Make it public before publishing lens24f, or `pod install` fails for every customer.
- Blocked on the maintainer: Maven Central has only up to `3.0.0`. `lens24a/sdk/build.gradle` says `3.1.0`, its README says `4.0.0`, and lens24f pins `lens24MavenVersion=3.1.0`. Choose one version, publish `lens24a` first, then pin it in lens24f. lens24f isn't on pub.dev yet, so no customers are affected.

### A1: Android parity hotfix
- In [NumberRecognizer.cpp](../../../android/lens24a/sdk/src/main/cpp/crossplatform/CrossPlatform/Recognizer/NumberRecognizer.cpp):
  - `ValidateROI` on `numberWindowRect` and `extendedRect`
  - null and empty checks on `resultY`
  - the bounds limit on the X-result loop
  - the null-result guards
- In [RecognitionCore.cpp](../../../android/lens24a/sdk/src/main/cpp/crossplatform/CrossPlatform/Recognizer/RecognitionCore.cpp): the P26-003 detach when `Shutdown` runs on the worker thread.
- Release `lens24a`, and bump `lens24MavenVersion` in lens24f.

### A2: hide symbols in the closed iOS binary
- In [Lens24.xcodeproj](../../../ios/lens24i/Lens24.xcodeproj/project.pbxproj), set `GCC_SYMBOLS_PRIVATE_EXTERN = YES` and `GCC_INLINES_ARE_PRIVATE_EXTERN = YES`, and add `EXPORTED_SYMBOLS_FILE = Lens24/Lens24.exp`. The file lists only the `_OBJC_CLASS_$_` and `_OBJC_METACLASS_$_` entries for the public classes, plus any C symbols the Swift bridge needs.
- Check with `nm -gU` that there are no `WOLicense`, `CRecognitionCore`, `caffe::` or `google::protobuf` exports.
- Confirm that the lens24f iOS build links in both source mode and binary mode. This is what commit `e455832` originally fixed.
- Add `scripts/check_exports.sh`, called from `build_xcframework.sh` and from lens24f's `publish_lens24f_ios.sh`.

### A3: FP16 models on iOS
- Replace the eight `.caffemodel.gz` files in `lens24i/Lens24/CaffeResources` with the Android FP16 files. The prototxt files, cascades and `names.txt` are already identical.
- Rebuild and scan 5 to 10 test cards. Expect the framework to be about 0.99 MB smaller.
- Release through `lens24f-ios` together with A2.

## 5. Stage B: one merged core, copied into both SDKs (1.5 to 2 weeks)
Build systems don't change in this stage. Each SDK keeps compiling its own `CrossPlatform/` folder, but the folder's contents are the same in both, copied from `lens24-core`.

### B1: test corpus and on-device replay (before any merge)
- **Frame dump** in the Android and iOS demo apps, debug builds only, behind a hidden toggle. It saves the raw frames passed to `ProcessFrame`, with geometry metadata:
  - iOS: NV12 with `bytesPerRow`.
  - Android: portrait I420 after `RotateYv12ToPortrait`.
- **Corpus:** 100 to 300 frames from test cards (varied lighting, angles, card types, embossing) with `expected.json`, in a private `lens24-corpus` repo.
- **Replay tests** feed the corpus frames through the real SDK core on a device and write JSON metrics:
  - Android: an instrumentation test.
  - iOS: XCTest on a device.
  - Metrics:
    - recognition rate per field (number, date, name)
    - false-positive rate for numbers that pass the Luhn check but are wrong
    - frames until the first correct result
    - time per frame
- **Baselines:** record the current core on each platform, with FP16 on both after A3.

### B2: create lens24-core and merge
- Create `lens24-core` as a **private** repo for now; it becomes public in C1. Starting layout:
  - `src/`, `include/lens24/`, `third_party/` (caffe, protobuf, eigen)
  - `models/fp16/` (shipped) and `models/fp32/` (masters for regeneration), with `tools/quantize_caffemodel_fp16.py`
  - `tests/model_load_test.cpp`
  - `scripts/sync_core.sh`
  - `LICENSE` (MIT, Vlas Artanov), `NOTICE` (PayCards MIT plus third-party licenses)
- Merge starting from the iOS core, reviewing per file with `diff -w -B`. There's no common git ancestor.
  - **Take from iOS:**
    - atomics plus `ClearBusy()`
    - `shared_from_this()` and copies of the frame and edges taken before the worker starts
    - `try`/`catch` around the worker thread
    - `ConfigureFrameGeometry` and `SetBufferSizes`
    - `bool Deploy()`
    - `_dateRecognitionAttempts` as a member
    - the torch turned off when idle
    - the phase order: grab the card image after the text phases
    - `ValidateROI` checks everywhere, and the `std::vector` buffer in `CaptureView`
    - the P26-003 detach
  - **Take from Android:**
    - the I420 handling in `CaptureView`
    - the full `FORCE_REG` list and `param.debug_info()` in `net.cpp`
    - the C++17 cleanups
  - **Remove:**
    - the `#ifdef __APPLE__` and `#ifdef __ANDROID__` branches, replaced by the pixel-format parameter (B3)
    - Android's `fp16_data = 8` declaration
    - the x86 `NEON_2_SSE` shim (x86 isn't shipped)
- **Option A for FP16:** in `caffe.proto`, a comment explains that field 8 of `BlobProto` holds packed binary16 weights, is read through unknown fields in `blob.cpp`, and must not be declared unless `caffe.pb.cc` is regenerated and the loader updated. `caffe.pb.cc` stays as it is.
- **`model_load_test`:** loads every FP16 model, checks that each blob's element count matches its shape with none empty, and runs one forward pass with finite outputs. It runs inside the Android instrumentation suite, so no host OpenCV is needed.

### B3: unify the API
- `include/lens24/` contains:
  - `Enums.h`
  - `IRecognitionCore.h`, `IRecognitionCoreDelegate.h`, `ITorchDelegate.h`
  - `IRecognitionResult.h`, `INeuralNetworkResult.h`, `INeuralNetworkResultList.h`
  - `IBaseObj.h`
  - `PixelFormat.h`
  - `Lens24CoreVersion.h`
- Enum names: use `Lens24Mode` and `Lens24Orientation`, with `Lens24RecognizerMode` and `Lens24RecognizerOrientation` as deprecated `typedef` aliases for one release.
- `IRecognitionCore::Create(delegate, torch, bytesPerRow)` and `bool Deploy()`.
- `ProcessFrame(edgeFlags, bufferY, bufferUV, sizeY, sizeUV, bytesPerRow, Lens24PixelFormat fmt)`, with `enum class Lens24PixelFormat { NV12, NV21, I420 }`.
- `const char* Lens24CoreVersion()`: the tag, or `<tag>+local.<sha>[.dirty]` for any other build.
- Android glue ([CardRecognizer-jni.cpp](../../../android/lens24a/sdk/src/main/cpp/CardRecognizer-jni.cpp), [RecognitionCoreNdk.java](../../../android/lens24a/sdk/src/main/java/lens24/ndk/RecognitionCoreNdk.java)):
  - include only `include/lens24`
  - pass `bytesPerRow = 720` and `I420`
  - handle `Deploy()` returning `false`
- iOS glue ([Lens24.mm](../../../ios/lens24i/Lens24/CardRecognizer/Lens24.mm)): pass `NV12`. `WOLicense` calls stay where they are.
- **OpenCV compatibility:** use only APIs available in both 3.0.0 and 3.4.3 (for example `cv::COLOR_YUV2BGR_NV12` and `cv::COLOR_YUV2RGB_I420`). Both SDK builds are the compile check.

### B4: sync, check and release
- `scripts/sync_core.sh <sdk-path>` copies `src/` and `include/` into the SDK's existing `CrossPlatform/` layout and updates the file list (Android `crossplatform/CMakeLists.txt`, iOS Xcode group).
  - It writes `CORE_VERSION` (the core commit) into the copied folder.
  - It also copies `models/fp16`.
- **Drift check** in `lens24i` CI, which is private and can clone the public `lens24a`: fail if the two copied cores or their `CORE_VERSION` differ.
- **Corpus gate:** every field must be within 0.5 percentage points of the B1 baselines on both platforms, with no rise in false positives.
- Release both SDKs, then `lens24f-ios` and lens24f.
- **Stop point:** if Stage C isn't worth it, keep this setup. It already removes the double fixing.

## 6. Stage C: one repo used as a submodule (about 1 week)

### C1: public submodule and build integration
- Make `lens24-core` public. Before that, run gitleaks on its history.
- **lens24a:**
  - `git submodule add https://github.com/vlasentiy/lens24-core sdk/src/main/cpp/lens24-core`
  - In [CMakeLists.txt](../../../android/lens24a/sdk/src/main/cpp/CMakeLists.txt): `add_subdirectory(lens24-core)` and link `data` to `lens24core`.
  - Delete `crossplatform/CrossPlatform`, `caffe/`, `protobuf/`, `eigen/`, `armneon2x86sse/` and `scripts/quantize_caffemodel_fp16.py`.
  - A Gradle task copies the models from the submodule into `assets/data/model`. The AAR stays self-contained, with nothing downloaded at runtime.
  - CI: `actions/checkout` with `submodules: recursive`.
- **lens24i:**
  - `git submodule add https://github.com/vlasentiy/lens24-core Lens24/lens24-core`
  - `scripts/prepare_core.sh` builds the core as a static library with CMake (`CMAKE_SYSTEM_NAME=iOS`, arm64) into `.lens24-core/current/` (gitignored): `include/`, `lib/liblens24core.a` and `models/fp16/`.
  - A committed `Lens24/Config/Lens24Core.xcconfig` points `HEADER_SEARCH_PATHS`, `LIBRARY_SEARCH_PATHS` and `-llens24core` at that folder.
  - The first Run Script build phase, and `build_xcframework.sh`, call `prepare_core.sh`.
  - Delete `Lens24/CrossPlatform`, `Vendors/Caffe`, the duplicated headers in `Lens24/include`, and `CaffeResources`. Models are bundled from `.lens24-core/current/models/fp16`.
  - Keep `check_exports.sh` (A2).
- **lens24-core CI** (public): build the Android ABIs with the NDK, the iOS static library on a macOS arm64 runner, `model_load_test` on an Android emulator, and a check that `models/fp16` contains no FP32 data. No Linux x86 host build, so no NEON shim is needed.

### C2: developer switch
- `lens24-core.properties` (gitignored; a committed `.example`) at the root of `lens24a` and `lens24i`:

```properties
# Build the core from a separate checkout instead of the submodule (default false).
useLocal=false
# Path to that checkout (default ../../core/lens24-core).
# dir=/absolute/path/to/lens24-core
# Debug (default for local) | Release
buildType=Debug
```

- **Why it's useful:** with `useLocal=true`, both SDKs, and the lens24f example, build from one checkout. Edit the core once and test on both platforms. With the default `useLocal=false`, the pinned submodule is used, which is what releases use.
  - Android: CMake `add_subdirectory` of the chosen path. Core sources appear in Android Studio, and C++ breakpoints work.
  - iOS: `prepare_core.sh` builds the chosen path. lldb steps into core code using the debug info.
- **Build banner:** for example `lens24-core: SUBMODULE 1.0.0` or `lens24-core: LOCAL /…/lens24-core (Debug, 1.0.0+local.ab12cd3.dirty)`. The demo apps log `Lens24CoreVersion()` at startup.
- **Release guard:** `lens24a` publish tasks and `build_xcframework.sh` (when run with `--release` or from `publish_lens24f_ios.sh`) fail unless the core is the submodule, clean, at a tag.
- **lens24f:**
  - Add `coreUseLocal` and `coreDir` to [android/lens24.properties.example](../android/lens24.properties.example) and [ios/lens24.properties.example](../ios/lens24.properties.example). They only take effect when the SDK is local (`useLocal=true`).
  - [lens24_include.gradle](../android/lens24_include.gradle) and [lens24_properties.rb](../ios/lens24_properties.rb) pass them on as `LENS24_CORE_USE_LOCAL` and `LENS24_CORE_DIR`.
  - The podspec stores the core commit and dirty flag in `Frameworks/.lens24-core-stamp`. If they change, `Lens24.xcframework` is rebuilt even when `rebuildNative=false`.

### C3: validation, docs and release
- **Corpus gate** on both platforms against the B4 results. Expect no change, because C only changes how the code is built.
- **Devices:** low- and high-end Android on arm64-v8a and armeabi-v7a; iOS on two device generations, the minimum supported iOS (15.6), and the latest.
- **Licensing behaviour:** a valid key, an expired key, a key for the wrong app, the evaluation watermark, and re-init.
- **Artifacts:**
  - `check_exports.sh` passes.
  - The AAR contains `jni/<abi>/libdata.so` and `assets/data/model/**`.
  - Sizes are unchanged from B4.
- **Notices:** update [ios/THIRD_PARTY_NOTICES](../ios/THIRD_PARTY_NOTICES) and [LICENSE-ThirdParty.txt](../../../android/lens24a/LICENSE-ThirdParty.txt) to include `lens24-core` (MIT), PayCards and the third-party code.
- **Docs:** update the `lens24a` and `lens24i` READMEs, [ios/BINARY_DISTRIBUTION.md](../ios/BINARY_DISTRIBUTION.md) and [AUDIT_ROADMAP.md](AUDIT_ROADMAP.md).
- **Release order:**
  1. `lens24-core` v1.0.0 tag
  2. `lens24a`
  3. `lens24i`
  4. `lens24f-ios` binaries
  5. lens24f on pub.dev

## 7. Later, as separate tasks
- **Upgrade iOS OpenCV from 3.0.0 to 3.4.3,** with its own corpus check before and after.
- **Host builds with sanitizers and fuzzing,** only if needed. This requires OpenCV 3.4 for macOS.
- **Extra dev-switch options** (pinning a version, sanitizers, prebuilt archives) only if a real need appears.

## 8. Risks
- **Recognition changes after the merge.** Covered by the B1 baselines and the B4 and C3 corpus gates, with the `pre-core` tags for rollback.
- **The merged core doesn't compile with one of the two OpenCV versions.** Both SDK builds are the gate in B3, and only shared APIs are used.
- **Hiding symbols breaks the plugin link** (the problem `e455832` fixed). An explicit export list, plus test builds in both source and binary mode.
- **Copies drift during Stage B.** The drift check in `lens24i` CI. Stage B should be short, with Stage C following soon after.
- **Competitors use the public MIT core.** Accepted. The older core was public already, and lens24f's value is the closed iOS SDK and the integration.
- **The closed iOS part is a thin barrier.** The only closed piece is `Lens24.xcframework`; lens24f's Dart, Kotlin (including `Lens24LicenseGate`) and Swift sources ship readable on pub.dev. A skilled iOS developer could rebuild an iOS wrapper in about 1 to 3 weeks, using the public core, the public models, and [PayCards_iOS](https://github.com/faceterteam/PayCards_iOS) (MIT, last updated 2021) as a template. Mitigations, which are business decisions rather than code:
  - Price lens24f clearly below the cost of building it yourself. Sell it as a yearly license that includes updates.
  - Keep the iOS UX quality in the closed SDK (camera pipeline, overlay, torch, haptics, accessibility, card image extraction), and keep it ahead of the old PayCards_iOS.
  - Optional: future retrained models (new work) under a proprietary license, shipped only in lens24f. `lens24a` keeps the current MIT models.
  - Don't invest in DRM. The license, the evaluation watermark and the iOS gate hidden in A2 are enough for companies that comply.
- **Customers can't install the iOS binaries** if `lens24f-ios` isn't reachable. Checked in A0.
- **The submodule isn't initialized when building.** CI uses `submodules: recursive`. `prepare_core.sh` and the Gradle task fail with a clear message.

## 9. Effort (one maintainer)
- Stage A: 2 to 3 days.
- Stage B: 7 to 10 days. That's 2 to 3 for corpus and replay tooling, 4 to 5 for the merge and API, and 1 to 2 for sync, gates and release.
- Stage C: 4 to 6 days.
- Total: about 3 to 4 weeks. Stage A delivers value in the first days, and Stage B ends the double work.
