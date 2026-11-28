## Unreleased

* **Bridge:** `camera_permission_denied` error code when the user has denied camera
  access (previously reported as `scan_failed` on both platforms).
* **iOS:** Complete or clear an in-flight scan when presentation fails or the
  scanner is dismissed without the normal finish path (**P03-001**).

## Versioning

This project follows [Semantic Versioning](https://semver.org/) with
**0.y.z** treated as unstable: minor releases may break the Dart API or
integration steps until **1.0.0**. Pin `lens24f` to a specific version or Git
tag in production apps.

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
