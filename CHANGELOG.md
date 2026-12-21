## Unreleased

* *(none)*

## 1.0.4

* `dart format` on `card_scan_options.dart` (pub analyzer). No Dart API or native
  binary changes; iOS **lens24f-ios v1.0.2** and Maven **4.0.0** unchanged.

## 1.0.3

* Lower Dart SDK floor to **^3.4.0** (Flutter **≥ 3.22.0**), matching Flutter 3.22’s bundled Dart.
  iOS **lens24f-ios v1.0.2** and Maven **4.0.0** unchanged.

## 1.0.2

* **iOS:** Fix repeat scan crashes (camera teardown idle gate, correct arm64/x86_64 simulator
  `Lens24` stub slice, SPM `Package.swift` sync for maintainers). Requires **lens24f-ios v1.0.2**.
  Maven **4.0.0** unchanged.

## Versioning

This project follows [Semantic Versioning](https://semver.org/). From **1.0.0**
onward, breaking Dart API changes ship in **2.0.0** only.

## 1.0.1

* **iOS:** Fix CocoaPods `prepare_command` XCFramework unpack (release zips use
  `ditto --keepParent`); validate `Info.plist` before skipping cache.
* README, [LICENSE](LICENSE), and [INTEGRATION.md](doc/INTEGRATION.md) on pub.dev
  (unchanged Dart API). Still uses **lens24f-ios v1.0.0** and Maven **4.0.0**.

## 1.0.0

* First stable pub.dev release; lockstep **lens24f-ios v1.0.0** and Maven **lens24 4.0.0**.
* **iOS:** Swift Package Manager support; binaries download from GitHub Releases with SHA-256 verification (CocoaPods uses the same zips).
* **iOS:** Apps build and run on the Simulator; `scan()` shows a native test sheet. Real scanning still needs a physical iPhone.
* License agreement updated (annual licenses, free licenses for qualifying apps, Ukrainian law).
* `camera_permission_denied` when camera access is denied.
* `plugin_platform_interface` uses a compatible range (`^2.1.8`).

## 0.0.2

* **iOS:** License verification, trial enforcement, and evaluation watermark run in
  the closed `Lens24` recognizer (lens24i). Removed `Lens24License*.swift` from the
  pub package; the bridge calls `Lens24.setLicenseKey` and scan-time checks on
  `Lens24` APIs.
* **iOS:** Minimum deployment target **15.6** (matches shipped `Lens24` binary
  `LC_BUILD_VERSION`); podspec and integration docs updated.
* **iOS:** `THIRD_PARTY_NOTICES` shipped with [lens24f-ios](https://github.com/vlasentiy/lens24f-ios)
  tag `v0.0.2` (P21-001).
* Requires lens24f-ios **`v0.0.2`** XCFrameworks after `pod install`.

## 0.0.1

* Initial release: `Lens24f.init` and `Lens24f.scan` on iOS and Android.
* Offline license verification (`L24.1…` tokens) and evaluation mode with trial watermark.
* iOS binaries fetched from [lens24f-ios](https://github.com/vlasentiy/lens24f-ios) on `pod install`.
* Android recognizer via `io.github.vlasentiy:lens24` from Maven Central.
* Removed unused template API `Lens24f.getPlatformVersion()` (never shipped on pub.dev).
