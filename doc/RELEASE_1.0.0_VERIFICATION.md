# Release 1.0.0 — verification log (2026-12-03)

## Published artifacts

| Artifact | Location | Status |
|----------|----------|--------|
| lens24f **1.0.0** | https://pub.dev/packages/lens24f/versions/1.0.0 | Published |
| lens24f-ios **v1.0.0** | https://github.com/vlasentiy/lens24f-ios/releases/tag/v1.0.0 | Released |
| Maven **lens24 4.0.0** | https://repo1.maven.org/maven2/io/github/vlasentiy/lens24/4.0.0/ | HTTP 200 |
| Play **lens24.demo** | Play Console (user upload) | Submitted |
| GitHub Release | https://github.com/vlasentiy/lens24f/releases/tag/v1.0.0 | Created |

## Automated checks (agent / CI-style)

- `dart analyze lib test` — pass
- `flutter test` — 22 pass
- `:lens24f:compileDebugKotlin` with **`useLocal=false`** and Maven **4.0.0** — pass (Gradle may need proxy disabled on corporate network: `GRADLE_OPTS='-Djava.net.useSystemProxies=false -Dhttp.proxyHost= -Dhttps.proxyHost='`)

## Manual — deferred (physical devices)

**Status:** PHASE_19 **deferred** post-debut; schedule before calling RC1 “device signed off.”

When ready, complete [PHASE_19_BLOCK_A_CHECKLIST.md](PHASE_19_BLOCK_A_CHECKLIST.md) rows **F1–F11**, **F14** on at least one iPhone and one Android API 33+ device.

Mint a QA key:

```bash
dart run tool/issue_license.dart \
  --ios com.vlasentiy.lens24fExample \
  --android com.vlasentiy.lens24f_example
```

Run example:

```bash
cd example
flutter run -d <device> --dart-define=LENS24_LICENSE='L24.1...'
```

## Post-launch (first week)

- Watch pub.dev analysis score and GitHub issues
- Play pre-launch / crash reports for **lens24.demo**
- Maven resolution from a clean machine (no `mavenLocal()`)