## Unreleased

### 0.0.2 (unreleased)

* **iOS:** Move license verification, trial enforcement, and evaluation watermark into
  the closed `Lens24` recognizer (lens24i). Remove `Lens24License*.swift` from the
  pub package; the bridge calls `Lens24.setLicenseKey` / `Lens24.verifyScanAccess`.
* Requires a rebuilt `Lens24.xcframework` from lens24i (see Step 6 / `lens24f-ios`).

## Versioning

This project follows [Semantic Versioning](https://semver.org/) with
**0.y.z** treated as unstable: minor releases may break the Dart API or
integration steps until **1.0.0**. Pin `lens24f` to a specific version or Git
tag in production apps.

## 0.0.1

* Initial release: `Lens24f.init` and `Lens24f.scan` on iOS and Android.
* Offline license verification (`L24.1…` tokens) and evaluation mode with trial watermark.
* iOS binaries fetched from [lens24f-ios](https://github.com/vlasentiy/lens24f-ios) on `pod install`.
* Android recognizer via `io.github.vlasentiy:lens24` from Maven Central.
* Removed unused template API `Lens24f.getPlatformVersion()` (never shipped on pub.dev).
