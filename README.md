# lens24f

Flutter plugin for the [Lens24](https://github.com/vlasentiy/Lens24) card
scanning SDK on **iOS and Android**, with **offline license** verification.

## Install

```yaml
dependencies:
  lens24f: ^0.0.2
```

See the **[integration guide](doc/INTEGRATION.md)** for license setup, iOS `pod install`, and Android notes.

**Pre-1.0 versions:** `0.x` releases may include breaking API or integration
changes; pin an exact version or Git `ref:` in production and read
[CHANGELOG.md](CHANGELOG.md) before upgrading.

## Status

- **iOS binaries:** fetched from [lens24f-ios](https://github.com/vlasentiy/lens24f-ios) on `pod install`.
- **Android recognizer:** `io.github.vlasentiy:lens24` (MIT) via Maven Central.

## Documentation

- **[Integration guide](doc/INTEGRATION.md)** — dependency, license key, iOS/Android setup.
- **[iOS binary distribution](ios/BINARY_DISTRIBUTION.md)** — maintainer notes for XCFramework releases.

## License

**Commercial / proprietary.** Production use requires a **paid license**; fees
are quoted by application scope (see
[Commercial licensing](doc/INTEGRATION.md#commercial-licensing)).
Evaluation mode is for technical assessment only.

**Licensing:** [vlas.artanov@gmail.com](mailto:vlas.artanov@gmail.com) ·
[Integration guide](doc/INTEGRATION.md)

The standalone Android Lens24 SDK remains MIT-licensed when used outside this
plugin. Third-party notices apply to embedded native components.
