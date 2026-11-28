# Integrating lens24f

This document describes integration requirements for **authorized licensees** of
the Lens24 Flutter plugin (`lens24f`). Add the dependency from
[pub.dev](https://pub.dev/packages/lens24f) when the package is listed there,
or use a **Git dependency** (below) to pin a tag or fork until the first pub.dev
release is available.

## What you need before you start

1. **Agreement** — commercial use under [LICENSE](../LICENSE).
2. **License key** — offline string `L24.1…` issued for:
   - **iOS:** your app’s bundle ID (e.g. `com.example.myapp`)
   - **Android:** your app’s `applicationId` (same string unless you use flavors)
3. **iOS:** a **physical iPhone** (iOS **15.6**+). The recognizer is not available on
   the simulator in current releases.
4. **Network for first iOS build** — CocoaPods downloads iOS binaries from
   [lens24f-ios](https://github.com/vlasentiy/lens24f-ios) during `pod install`.

### Commercial licensing

**Production deployment requires a paid commercial license** under the
[LICENSE](../LICENSE). Evaluation mode (limited trial with watermark) is
provided for technical assessment only and does not substitute for a production
license.

**License fees are not fixed publicly.** Quotations are based on application
scope, including estimated user base, geographic distribution, and the role of
card capture in your product. Published pricing targets **enterprise and
mid-market** licensees; fee schedules may differ by organization size and use
case.

**Smaller organizations** (limited distribution, internal tools, or pre-release
products) may submit a licensing inquiry. Time-bound evaluation keys or
adjusted commercial terms may be granted **at the Licensor’s sole discretion**;
such arrangements are not advertised rates and require written agreement.

**Sales and licensing contact**

| Purpose | Contact |
|--------|---------|
| License purchase, quotation, contract questions | [vlas.artanov@gmail.com](mailto:vlas.artanov@gmail.com) |
| Short-term evaluation key (beyond in-app trial) | Same |

Include in your inquiry:

- Legal entity name and country of operation  
- iOS bundle identifier(s) and Android `applicationId`(s) to be licensed  
- Product description, release stage, and estimated audience scale  

License keys are confidential. Do not commit keys to source control; inject via
`--dart-define`, secure CI variables, or an enterprise secrets manager.

---

## 1. Add the dependency

In your app’s `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  lens24f: ^0.0.2
```

Then:

```bash
flutter pub get
```

**Git dependency** (optional — pin a tag or fork):

```yaml
  lens24f:
    git:
      url: https://github.com/vlasentiy/lens24f.git
      ref: v0.0.2
```

---

## 2. Initialize the license

Call once during startup, **before** [Lens24f.scan](https://github.com/vlasentiy/lens24f).
Call `init` and `scan` from the **main isolate** only (method-channel requirement).

### Production (licensed)

An empty or missing license string is treated as **evaluation mode** — `init`
does **not** throw in that case. Guard release builds so a forgotten
`--dart-define` cannot ship to the store silently in trial mode.

```dart
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lens24f/lens24f.dart';

const _lens24License = String.fromEnvironment('LENS24_LICENSE');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kReleaseMode && _lens24License.isEmpty) {
    throw StateError(
      'LENS24_LICENSE is not set; this release build would run in evaluation mode.',
    );
  }
  await Lens24f.init(
    license: _lens24License.isEmpty ? null : _lens24License,
  );
  runApp(const MyApp());
}
```

Build with:

```bash
flutter run --dart-define=LENS24_LICENSE=L24.1.your.payload.and.signature
```

Or pass the string from your own secure configuration layer.

### Pre-release checklist

Before shipping a **release** build to testers or stores:

- [ ] CI / release pipeline passes `--dart-define=LENS24_LICENSE=…` (or your
      secure inject); the guard above should fail fast if it is missing.
- [ ] The key is issued for the **release** iOS bundle id and Android
      `applicationId` (not a debug suffix, flavor-only id, or another app).
- [ ] Smoke-test a **release** build: scan succeeds **without** the evaluation
      watermark.
- [ ] The license string is **not** committed to git; use CI secrets or
      `--dart-define` only on build agents.
- [ ] Call `Lens24f.init` and `Lens24f().scan` from the **main isolate** only;
      do not start a second scan until the first `scan` future completes
      (`already_scanning` otherwise).
- [ ] **Android R8/ProGuard:** you should not need extra keep rules for
      `Lens24LicenseGate` in the plugin — consumer rules retain the scan path;
      verify with `flutter build apk --release` in your app. **iOS** enforcement
      lives in the closed `Lens24` recognizer binary (not in pub-shipped Swift).
- [ ] Do **not** redistribute `lens24f-ios` XCFrameworks or lens24f sources as
      a standalone SDK outside your licensed app ([LICENSE](../LICENSE) §2).

### Evaluation (trial)

Omit the license or pass `null`:

```dart
await Lens24f.init();
```

Native code enforces a **time-limited trial** and **evaluation watermark** on
scan. Trial behavior is device-local and not tied to an account.

### Invalid key

`Lens24f.init` throws [PlatformException](https://api.flutter.dev/flutter/services/PlatformException-class.html)
with code `invalid_license` if the key is malformed, expired, or not issued for
this app’s IDs.

---

## 3. Scan a card

```dart
final result = await const Lens24f().scan();

switch (result) {
  case CardScanSuccess success:
    // PAN, optional name/expiry, optional JPEG as base64:
    final pan = success.card.cardNumber;
    final imageBase64 = success.card.cardImageBase64; // when saveCardImage is true
    break;
  case CardScanCancelled():
    break;
  case CardScanManualInput():
    // User chose manual entry — present your own card form.
    break;
  case CardScanFailure failure:
    // e.g. trial ended (failure.code == 'license_required') or SDK error
    break;
}
```

`Lens24f.init` is static; `scan` is invoked on a `Lens24f()` instance (stateless
facade — either style is fine).

### Errors and edge cases

| Situation | Behavior |
|-----------|----------|
| **Scan without `init`** | Evaluation mode (trial clock + watermark). Same as `init()` with no license. |
| **`init` fails** | Previous license state is unchanged (a later successful `init` replaces it). |
| **`invalid_license` on `init`** | Thrown as [PlatformException](https://api.flutter.dev/flutter/services/PlatformException-class.html); scan is not blocked until you call `scan` (native gate applies at scan time). |
| **`license_required` on `scan`** | Returned as `CardScanFailure` with `code == 'license_required'` (trial ended or no valid license). |
| **`no_activity`** | Android: plugin not attached to an Activity. iOS: no suitable view controller or scanner presentation failed (same error code). |
| **`already_scanning`** | A scan is already in progress; wait for the first future to complete. |
| **`cancelled` / `manual_input`** | Mapped to `CardScanCancelled` / `CardScanManualInput` (not thrown). |
| **`camera_permission_denied`** | `CardScanFailure` with `code == 'camera_permission_denied'` when the user denied camera access; open system Settings before retrying. |
| **`scan_failed`** | `CardScanFailure` with `code == 'scan_failed'` (other SDK/camera errors; message may differ by platform). |
| **Per Flutter engine** | License state is stored in the native plugin instance for that engine. Call `init` in each engine (e.g. multiple Flutter views). |
| **Add-to-app (Android)** | Host Activity must forward activity results to Flutter so `scanCard` can complete (standard Flutter embedding). |

New native error codes must be handled in the Dart plugin before native releases
send them; otherwise Dart rethrows an unrecognized [PlatformException].

### Localization and accessibility

- Pass on-screen scanner copy through `CardScanOptions.localization`
  (`CardScanLocalization`): `toolbarTitle`, `scanHint`, `manualInputButtonText`,
  and `bottomHint` (wire from your ARB / `intl` strings).
- **Camera requirement:** scanning uses the device camera; offer **manual entry**
  where users cannot use the camera.
- **Platform chrome:** iOS back/torch VoiceOver labels may remain English until a
  future bridge release; Android flash menu strings default to English in the
  Maven AAR `values/strings.xml`.
- **Supported cards:** recognizer framing targets typical **16-digit** PAN
  layouts; document supported card types in your app.
- **Testing:** run TalkBack (Android) and VoiceOver (iOS) on a release build
  before GA (see maintainer Phase 19 manual QA script).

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

### Performance and size expectations

- **First scan** may show a brief library initialization screen while recognition
  models deploy and decompress (Android `InitLibraryFragment`; iOS equivalent in
  the closed `Lens24` binary).
- **Binary size:** Android ships compressed models inside the Maven `lens24` AAR
  (~3–4 MB of `assets/` in current SDK source); your total APK/IPA increase
  depends on ABIs, Flutter engine, and other deps. iOS: plan for on the order of
  **~10 MB** from Lens24 + bridge XCFrameworks (device slice; verify with an
  Archive build).
- **Profiling:** use Android Studio Profiler or Xcode Instruments on a
  **physical device** during a full scan. The lens24f Dart API does not process
  camera frames; optimize native scan duration and memory, not the Flutter
  isolate.
- **Size analysis:** `flutter build apk --analyze-size` (Android) and App Store
  Connect “App Size” after a release candidate.

### Golden path (example app)

Follow the numbered script in the maintainer audit log (Phase 11), or trace the
same flow in the bundled example:

1. [example/lib/integration/example_lens24.dart](../example/lib/integration/example_lens24.dart) — `exampleLens24License()`, `exampleCardScanOptions()`, `presentScanResult()`.
2. [example/lib/demo/demo_home_page.dart](../example/lib/demo/demo_home_page.dart) — startup `init`, scan button, error handling.

Minimal wiring lives in `demo_home_page.dart`. API docs are under `lib/`.

---

## 4. iOS setup

- **Minimum iOS:** **15.6** (plugin podspec and shipped `Lens24.xcframework`;
  verify with `vtool -show …/Lens24 | grep minos` on your built app).
- **Device required:** card scanning needs a **physical iPhone**. The vendored
  `Lens24.xcframework` is **device-only** (`ios-arm64`); host apps **cannot**
  link lens24f for the **iOS Simulator** in current releases. Use a device for
  development and CI device farms for scanner tests.
- **Swift Package Manager:** not supported for this plugin. Flutter uses
  **CocoaPods** for lens24f even when your app enables SPM for other packages.
- **Prerequisites:** **CocoaPods** (tested with 1.17), **`git`**, and **network**
  on the first `pod install` in your app’s `ios/` folder. The pod’s
  `prepare_command` **clones** prebuilt XCFrameworks from
  [lens24f-ios](https://github.com/vlasentiy/lens24f-ios). That is **intentional**
  closed distribution—not a pub.dev packaging bug. Upgrading the plugin version
  re-fetches binaries when the version stamp no longer matches.
- **Camera:** add a usage description to your app’s `Info.plist` (the example
  app sets `NSCameraUsageDescription`). The scanner requests access when it
  opens; without this key the system denies camera access.
- **Privacy manifests:** the lens24f pod ships `PrivacyInfo.xcprivacy` via
  `lens24f_privacy` (plugin bridge + required-reason APIs for the recognizer
  stack). The vendored **`Lens24.xcframework`** may not include its own manifest
  until a future lens24i release; your app’s privacy report should still list
  SDK APIs from the plugin manifest. If you use evaluation mode without a license,
  the plugin stores a **device-local trial start time in the Keychain**—reflect
  that in your App Privacy answers (not used for tracking).
- **App size:** see §3 **Performance and size expectations** (~10 MB IPA
  order-of-magnitude from recognizer + bridge XCFrameworks).
- **Export compliance:** the plugin verifies license signatures with standard
  Ed25519 (authentication only). Whether you answer **no** to custom encryption
  on App Store Connect (`ITSAppUsesNonExemptEncryption`) is your compliance
  decision; many apps treat this as exempt authentication crypto.
- **Scan UI:** card capture runs in a **full-screen UIKit** view controller
  presented from Flutter (not SwiftUI).

After `flutter pub get`:

```bash
cd ios
pod install
cd ..
```

On first install (or after a plugin version bump), the lens24f pod **clones**
[lens24f-ios](https://github.com/vlasentiy/lens24f-ios) at tag **`v` + plugin
version** (e.g. `v0.0.2`) and vendors `Lens24.xcframework` and
`lens24f.xcframework`. See [ios/BINARY_DISTRIBUTION.md](../ios/BINARY_DISTRIBUTION.md).

Ensure your **bundle ID** matches the one on the license.

**Maintainers only:** copy `ios/lens24.properties.example` → `ios/lens24.properties`
(`useLocal=true`, optional `rebuildNative=true` after lens24i changes). Legacy:
`LENS24F_IOS_SOURCE=1` and `LENS24_MAINTAINER=1`. Do not use local mode in customer apps.

---

## 5. Android setup

### Integrator checklist (Maven-only)

- [ ] Add **lens24f** via `pubspec.yaml` and run `flutter pub get` — **do not** clone
      [lens24a](https://github.com/vlasentiy/Lens24) or add `lens24_include.gradle`
      to your host `settings.gradle`.
- [ ] The plugin pulls **`io.github.vlasentiy:lens24`** from **Maven Central**
      (version pinned in the plugin release, e.g. **3.1.0**). A corporate Maven
      mirror is fine if coordinates resolve unchanged.
- [ ] **`applicationId`** matches the id on your license (no debug suffix / wrong
      flavor at release — see §2 checklist).
- [ ] **minSdk:** the plugin requires **API 24+** (`minSdk` in the plugin’s
      `android/build.gradle`). Your app’s `minSdk` must be ≥ 24 to use lens24f.
- [ ] **ABIs:** native code in the Maven AAR is **armeabi-v7a** and **arm64-v8a**.
- [ ] **Google Play 16 KB page size:** lens24 native libs are built with 16 KB max
      page size in the published SDK; no extra integrator step for current releases.
- [ ] **Release R8:** run `flutter build apk --release` (or app bundle) in CI; you
      should not need custom ProGuard rules for `lens24.intent.**` (SDK consumer
      rules) or the plugin license gate — see §2 checklist item on R8.
- [ ] **Add-to-app:** forward Activity results to Flutter so `scanCard` can complete
      (standard Flutter embedding).

Maintainer local-SDK notes: [android/BINARY_DISTRIBUTION.md](../android/BINARY_DISTRIBUTION.md).

### Permissions and manifest merge

- **Camera and hardware:** the Lens24 SDK manifest merges `CAMERA`, `FLASHLIGHT`,
  and `VIBRATE` into your app. You do not need to declare them again in your
  host `AndroidManifest.xml` unless your policy requires explicit documentation.
  Runtime permission is requested when the scanner opens.
- **Predictive back (Android 13+):** the Lens24 SDK manifest enables
  `android:enableOnBackInvokedCallback`. For predictive animations on your own
  Flutter routes, keep that flag on your app’s `<application>` (if merge does not
  apply), use `PopScope` instead of deprecated `WillPopScope`, and optionally
  set `PredictiveBackPageTransitionsBuilder` in `ThemeData.pageTransitionsTheme`.

The plugin’s own `AndroidManifest.xml` is empty; permissions and scanner activities
come from the merged Maven SDK manifest.

No extra steps beyond a normal Flutter Android build after `flutter pub get`,
unless your organization mirrors Maven or uses a private artifact proxy.

The **license gate** runs in the Flutter plugin, not inside the MIT SDK itself.

---

## 6. Version alignment

| lens24f version | lens24f-ios Git tag | Maven `io.github.vlasentiy:lens24` |
|-----------------|---------------------|--------------------------------------|
| `0.0.2`         | `v0.0.2`            | **3.1.0**                            |
| `0.0.1`         | `v0.0.1`            | **3.1.0**                            |

Pin `ref:` in `pubspec.yaml` to a **tag** when you need reproducible builds.
After upgrading the plugin, run `pod install` again on iOS.

---

## 7. Card data and integrator responsibilities

This section is **engineering guidance**, not legal or PCI advice. Your acquirer,
QSA, or counsel decides your compliance scope.

### What the SDK returns

| Field | When | Notes |
|-------|------|--------|
| `cardNumber` (PAN) | Always on success | Primary account number as recognized text |
| `cardHolderName` | When `scanCardHolder` is true (default) | Optional |
| `expirationDate` | When `scanExpirationDate` is true (default) | Typically `MM/YY` |
| `cardImageBase64` | When `saveCardImage` is true (default **false**) | JPEG; may show PAN and name on the card |

The SDK does **not** scan or return **CVV/CVC**. Do not build flows that ask users
to scan or type CVV into fields populated from this plugin.

There is **no network telemetry** in the plugin or documented offline SDK path;
card data leaves the device only if **your app** sends it (for example to a PSP).

### What you must do in your app

- **Do not log** PAN, expiry, holder name, or card images (`print`, `debugPrint`,
  crash breadcrumbs, analytics). Configure crash reporters to scrub card patterns.
- **Mask PAN in UI** (for example last four digits). The bundled **example app**
  shows full PAN and the card image on purpose for demos — **do not copy that
  into production**.
- **Minimize retention** — tokenize with your payment provider as soon as
  possible; do not write PAN to `SharedPreferences`, files, or backups. Exclude
  sensitive screens from Android backup (`allowBackup` / backup rules).
- **`saveCardImage`** — enable only when you need a preview; decode, use, then
  drop references so the JPEG bytes can be collected. The image can contain
  readable card details.
- **Protect result screens** — on Android, consider `FLAG_SECURE` on activities
  that show PAN. On iOS, hide sensitive Flutter content when the app resigns
  active (app switcher). The native **scanner** on Android uses `FLAG_SECURE` in
  release SDK builds; the plugin adds an app-switcher cover on iOS in bridge
  source (shipped via updated `lens24f-ios` binaries).
- **Strings in memory** — Dart, Kotlin, and Swift strings cannot be securely
  zeroed; keep card data in scope for the shortest time needed.

### PCI scope (high level)

Using this SDK does not by itself make you PCI compliant. If you **store,
process, or transmit** cardholder data outside your PSP’s tokenization, you may
need SAQ or full PCI programs. Prefer **direct tokenization** (PAN sent only to
your certified PSP) and avoid persisting PAN in your backend.

---

## 8. Security and expectations

- The license is verified **offline**; there is no license server.
- **Honest-use compliance** — on **iOS**, license verification, trial limits, and
  the evaluation watermark are enforced inside the closed `Lens24` recognizer
  binary (the Flutter bridge only forwards `init` / `scan`). On **Android**, checks
  remain in visible plugin Kotlin and the MIT `vlasentiy/Lens24` SDK; a determined
  integrator can still patch either platform. Contractual terms remain essential.
- **Android** — the plugin Kotlin sources are visible, and the underlying
  `vlasentiy/Lens24` SDK is MIT-licensed. Treat commercial use as an accepted
  product risk documented in your license agreement (see audit item P04-003).
- **Application identifiers** — each key is bound to the exact iOS bundle id and
  Android `applicationId` encoded in the token. Gradle `applicationIdSuffix`,
  debug-only ids, App Clips, and extensions need their own keys (multi-id tokens
  are backlog). If `init` fails because the id does not match, the plugin keeps
  the previous stored key; a failed init does **not** grant a new trial—`scan`
  still uses evaluation mode when no valid license is stored.
- **Signing keys** — seller keys must stay off integrator machines. Maintainer
  tooling reads the Ed25519 seed from `tool/keys/ed25519_private.hex` by default
  or from `LENS24_LICENSE_SEED_FILE` (see `tool/keys/README.md`). Tokens use
  format `L24.1` with a single embedded public key; rotation requires a new key
  pair and re-issuing outstanding licenses (no `kid` / revocation list yet).
- Do **not** commit license keys or commit `ios/Frameworks/` from local builds;
  iOS frameworks are fetched by CocoaPods or live under gitignored paths during
  development.

---

## 9. Technical support

For integration issues under an active license or evaluation, contact
**[vlas.artanov@gmail.com](mailto:vlas.artanov@gmail.com)**. Licensing and
billing inquiries use the same address.

Provide:

- Plugin `ref` / version from `pubspec.lock`
- iOS bundle ID and Android `applicationId`
- Device model and OS version
- Whether you use a license key or evaluation mode
- Redacted first/last characters of the key if licensed (never send the full key
  in public channels)
