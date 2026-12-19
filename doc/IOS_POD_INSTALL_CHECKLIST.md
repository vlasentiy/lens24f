# iOS clean-machine `pod install` checklist (lens24f 0.0.2)

Run before you push **lens24f-ios** tag `v0.0.2` or publish **lens24f** `0.0.2`.

## Prerequisites

- macOS with Xcode (iphoneos SDK)
- CocoaPods (`pod --version`)
- `git`
- Flutter **≥ 3.22.0** (Dart **^3.4.0**) if rebuilding XCFrameworks
- Physical iPhone for scanner smoke tests

## 1. Rebuild binaries (maintainer)

From **lens24f** repo root, after lens24i / bridge Swift changes:

```bash
./ios/scripts/build_lens24f_xcframework.sh --rebuild-all
```

Confirm:

```bash
vtool -show ios/Frameworks/Lens24.xcframework/ios-arm64/Lens24.framework/Lens24 | grep minos
# Expect: minos 15.6 (until lens24i lowers deployment target)
```

## 2. Stage lens24f-ios (local; push when ready)

```bash
./ios/scripts/publish_lens24f_ios.sh --skip-build --commit --tag v0.0.2 \
  --dist /path/to/lens24f-ios
# Optional: --push   (only when you want remote customers to fetch v0.0.2)
```

Verify `THIRD_PARTY_NOTICES` and both XCFrameworks are in the lens24f-ios commit.

## 3. Clean-machine customer path

```bash
cd /path/to/lens24f
rm -rf ios/Frameworks
cd example/ios
pod install --clean-install
```

Build for device:

```bash
cd ../..
flutter build ios --no-codesign
vtool -show build/ios/iphoneos/Runner.app/Frameworks/Lens24.framework/Lens24 | grep minos
```

Check stamp after pod fetch:

```bash
cat ../../ios/Frameworks/.lens24f-ios-tag
# v0.0.2
```

## 4. Device smoke (RC1 block A subset)

| Case | Command / setup | Expect |
|------|-----------------|--------|
| Eval | No `--dart-define=LENS24_LICENSE` | Watermark; trial behavior |
| Licensed | `--dart-define=LENS24_LICENSE=L24.1…` | Scan without watermark |
| Bad license | Invalid token | `invalid_license` / scan blocked |
| Lifecycle | Rotate / dismiss scan UI | No stuck Flutter channel |

## 5. Still open after 0.0.2 (optional GA)

- **P21-002:** Framework `CFBundleIdentifier` still `com.walletone.ios.Lens24` until lens24i rename + republish.
- **lens24f.xcframework:** Rebuild with `--rebuild-all` when Flutter SDK matches `pubspec.yaml` if bridge binary must differ from 0.0.1.
