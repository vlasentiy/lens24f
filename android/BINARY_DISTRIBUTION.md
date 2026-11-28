# Android SDK distribution

Customers integrate the recognizer through the **lens24f** Flutter plugin only.
The native dependency is **`io.github.vlasentiy:lens24`** (MIT) from **Maven Central** —
not a git clone of [lens24a](https://github.com/vlasentiy/Lens24).

## Default (customers and CI)

When your Flutter app resolves the `lens24f` plugin:

1. Gradle loads the plugin’s [`build.gradle`](build.gradle).
2. If project **`:lens24-sdk`** is **not** in the Gradle graph, the plugin adds
   `implementation "io.github.vlasentiy:lens24:<version>"`.
3. Version is pinned in the published plugin’s [`gradle.properties`](gradle.properties)
   (`lens24MavenVersion`, currently **3.0.0**). Upgrade **lens24f** to pick up a
   newer SDK pin.

**Do not** add [`lens24_include.gradle`](lens24_include.gradle) to your host app’s
`settings.gradle`. That file is for lens24f maintainers and the bundled **example** app.

Corporate builds may use a Maven mirror/proxy as long as the same coordinates resolve.

## Maintainer: local lens24a SDK

To compile the Android SDK from a sibling checkout (faster iteration on recognizer code):

1. Clone **lens24a** next to your other projects (default path from this repo:
   `../../../android/lens24a`).
2. Copy [`lens24.properties.example`](lens24.properties.example) to
   **`lens24.properties`** (gitignored) in this `android/` directory.
3. Set `useLocal=true` or omit `useLocal` when `sdk/build.gradle` exists at `dir`.
4. Build the plugin or example:

```bash
cd android && ./gradlew testDebugUnitTest
# or
cd example && flutter run
```

[`lens24_include.gradle`](lens24_include.gradle) is applied from:

- [`settings.gradle`](settings.gradle) (standalone plugin Android project)
- [`example/android/settings.gradle.kts`](../example/android/settings.gradle.kts) (example only)

### Mimic customer / licensee machines

With lens24a present locally, force the Maven path:

```properties
useLocal=false
```

Gradle logs: `Lens24: useLocal=false in lens24.properties — using Maven io.github.vlasentiy:lens24:…`

## Publish Maven artifact (lens24a maintainers)

Releasing a new **`io.github.vlasentiy:lens24`** version is done from the **lens24a**
repo (`sdk/` module, `com.vanniktech.maven.publish`), not from lens24f.

After a new SDK is on Maven Central:

1. Bump `lens24MavenVersion` in lens24f `android/gradle.properties`.
2. Release a new **lens24f** version so customers pick up the pin via pub.

## R8 / ProGuard

The Maven AAR ships **consumer** rules in `proguard-customer.pro` (keeps
`lens24.ndk.RecognitionCore` and `lens24.intent.**`). The Flutter plugin’s license
gate is Kotlin in the plugin AAR; integrators should not need extra keep rules for
`Lens24LicenseGate` — verify with `flutter build apk --release` (see INTEGRATION §2).

## Native ABI and 16 KB page size

Published AARs include **armeabi-v7a** and **arm64-v8a** native libraries. The lens24a
build links with **16 KB max page size** for Google Play compatibility.

## Never ship to customers as “the product”

- A fork of lens24f that removes the license gate while still using the MIT Maven SDK.
- Instructions to depend on a private `:lens24-sdk` project instead of Maven unless
  you are explicitly maintaining an internal fork (not supported by lens24f docs).
