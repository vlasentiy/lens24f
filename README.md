# lens24f

Flutter plugin for **Lens24** payment card scanning on **iOS and Android**: native
scanner UI, **offline** license verification, and no calls to a Lens24 server.

<p align="center">
  <img src="https://raw.githubusercontent.com/vlasentiy/assets/main/lens24-demo.gif" width="320" alt="Lens24 scan demo">
</p>

## Install

```yaml
dependencies:
  lens24f: ^1.0.4
```

Requires **Flutter ≥ 3.22**, **Dart ^3.4**.

Full setup (license key, iOS/Android native steps, version lockstep):
**[Integration guide](https://github.com/vlasentiy/lens24f/blob/main/doc/INTEGRATION.md)**.

## Quick start

```dart
import 'package:lens24f/lens24f.dart';

await Lens24f.init(license: const String.fromEnvironment('LENS24_LICENSE'));
final result = await Lens24f().scan();

switch (result) {
  case CardScanSuccess(:final card):
    // card.cardNumber, cardHolderName, expirationDate, cardImageBase64
    break;
  case CardScanCancelled():
    break;
  case CardScanFailure(:final code, :final message):
    break;
  default:
    break;
}
```

Pass a production key at build time:

```bash
flutter run --dart-define=LENS24_LICENSE='L24.1...'
```

Without a key, the plugin runs in **evaluation** mode (trial + watermark).

## Platform requirements

| Platform | Requirements |
|----------|----------------|
| **iOS** | 15.6+, `NSCameraUsageDescription`. **CocoaPods** or **Swift Package Manager**. Binaries download from [lens24f-ios v1.0.2](https://github.com/vlasentiy/lens24f-ios/releases/tag/v1.0.2) with SHA-256 verification. **Real scanning needs a physical iPhone.** On the **Simulator**, the app builds and `scan()` shows a **test sheet**. |
| **Android** | minSdk **24**. Maven `io.github.vlasentiy:lens24:4.0.0` (resolved automatically). |

## Version lockstep

| lens24f | lens24f-ios tag | Maven `lens24` |
|---------|-----------------|----------------|
| 1.0.4 | v1.0.2 | 4.0.0 |
| 1.0.3 | v1.0.2 | 4.0.0 |
| 1.0.2 | v1.0.2 | 4.0.0 |
| 1.0.1 | v1.0.0 | 4.0.0 |
| 1.0.0 | v1.0.0 | 4.0.0 |

## Licensing & pricing

**Try it first, no strings attached.** Without a license key, lens24f runs in evaluation mode: everything works, with a time-limited trial and an on-screen watermark. You can integrate and test before talking to anyone.

**For App Store and Google Play releases** you need a license key for your app. There is no fixed price list. I look at each app individually and price it fairly, based on what your app does, your audience, and how you distribute it.

**Many small, non-commercial, and early-stage projects get a license for free**, so just ask.

Licenses run for a year and include every update released in that time. If you do not renew, the app versions you already released keep working.

### How to get a license

Email [vlas.artanov@gmail.com](mailto:vlas.artanov@gmail.com?subject=lens24f%20license%20request) with:

- your name or company, and country
- app name and a short description (store link if live)
- iOS bundle ID and Android `applicationId`
- a rough estimate of your user base

I usually reply within **2 business days** with a quote or a free key. Keys are verified **offline** and bound to your app IDs.

Full terms: [LICENSE](https://github.com/vlasentiy/lens24f/blob/main/LICENSE).

## Links

- [pub.dev](https://pub.dev/packages/lens24f)
- [CHANGELOG](https://github.com/vlasentiy/lens24f/blob/main/CHANGELOG.md)
- [Android SDK on Maven Central](https://central.sonatype.com/artifact/io.github.vlasentiy/lens24)
- [Issues](https://github.com/vlasentiy/lens24f/issues)