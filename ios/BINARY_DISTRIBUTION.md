# iOS binary distribution

Prebuilt iOS artifacts live in **[lens24f-ios](https://github.com/vlasentiy/lens24f-ios)** releases (tag `v` + plugin version, e.g. `v1.0.0`).

## Default (customers and CI)

From **1.0.0**, customers get binaries via **GitHub Release zips** (not git clone):

- **CocoaPods:** `prepare_command` downloads `Lens24.xcframework.zip` and
  `lens24f.xcframework.zip`, verifies **SHA-256**, and unpacks to `Frameworks/`.
- **SPM:** `Package.swift` uses `.binaryTarget(url:checksum:)` for `Lens24`; the
  Swift bridge compiles from source.
- Cached copies are kept when `Frameworks/.lens24f-ios-tag` matches `v` + version.

## Maintainer: edit plugin Swift

Compile the bridge from source and use local **lens24i** for Lens24 (same idea as
`android/lens24.properties` / `useLocal` for lens24a):

1. Copy [`lens24.properties.example`](lens24.properties.example) to
   **`lens24.properties`** (gitignored) in this `ios/` directory.
2. Set `useLocal=true` (default when `Lens24.xcodeproj` exists at `dir`) or
   `useLocal=false` to mimic customers (`lens24f-ios` git fetch).
3. Set `rebuildNative=true` when lens24i changed and you need a fresh
   `Lens24.xcframework`; leave `false` for faster `flutter run` / `pod install`.
   After lens24i API changes, run **`cd example/ios && pod install`** (Flutter does
   not re-run the pod `prepare_command` on every build). Stale `ios/Frameworks/` is
   replaced on install when `rebuildNative=true` or when the copied framework lacks
   current APIs (e.g. `setLicenseKey`).

```bash
cd example/ios && pod install
# or
cd example && flutter run
```

The example [`Podfile`](../example/ios/Podfile) applies `lens24.properties` before
pods resolve. Other host apps using a path/git `lens24f` dependency can copy that
`apply_lens24_plugin_properties` block.

**Legacy env vars** (still supported): `LENS24F_IOS_SOURCE=1`,
`LENS24_MAINTAINER=1`, `LENS24F_FORCE_FRAMEWORK_REBUILD=1`.

Requires sibling `ios/lens24i` (or `dir=`) or an existing `Frameworks/Lens24.xcframework`.

## Publish to lens24f-ios

**One-time:** clone the distribution repo next to your other projects (default path used by the script):

```bash
git clone https://github.com/vlasentiy/lens24f-ios.git ../../../ios/lens24f-ios
```

**Each release** (after bumping `version` in `pubspec.yaml` and `ios/lens24f.podspec`):

```bash
# From lens24f repo root — build, copy, commit, tag v<version>, push
./ios/scripts/publish_lens24f_ios.sh --build --commit --push
```

| Flag | Meaning |
|------|---------|
| `--build` | Rebuild bridge only (`build_lens24f_xcframework.sh --skip-lens24`) |
| `--rebuild-all` | Rebuild Lens24 from lens24i and bridge |
| `--skip-build` | Only copy existing `ios/Frameworks/` (no rebuild) |
| `--dist PATH` | Override lens24f-ios clone location |
| `--commit` | `git add Frameworks` and commit in lens24f-ios |
| `--tag vX.Y.Z` | Tag to create/push (default: `v` + `pubspec.yaml` version) |
| `--push` | Push branch and tag to `origin` (requires `--commit`) |
| `--force-retag` | Reuse an existing tag (emergency only; overwrites a published release) |
| `-n` / `--dry-run` | Print steps without writing |

Examples:

```bash
# Frameworks already built locally
./ios/scripts/publish_lens24f_ios.sh --skip-build --commit --push

# Preview only
./ios/scripts/publish_lens24f_ios.sh --skip-build --commit --push -n
```

**Version alignment:** `ios_binaries_version` in `lens24f.podspec` (e.g. **1.0.2** → tag **`v1.0.2`**) pins the GitHub Release zips customers fetch on `pod install`. Dart-only plugin bumps may reuse an existing iOS tag; native changes require a new lens24f-ios release. **Never force-retag** a tag customers already use. Maintainer checklist: `doc/IOS_POD_INSTALL_CHECKLIST.md` (local copy, gitignored).

Maintainer shell scripts live under `ios/scripts/` (gitignored; keep a local copy
in your checkout). Release staging zips under `ios/dist/` are local-only as well.

## Maintainer release runbook

1. Bump `version` in `pubspec.yaml`, `ios/lens24f.podspec`, and `CHANGELOG.md`.
2. Build XCFrameworks: `./ios/scripts/build_lens24f_xcframework.sh` (or
   `--rebuild-all` when Lens24 changed in lens24i).
3. Confirm `ios/Frameworks/Lens24.xcframework` includes `PrivacyInfo.xcprivacy`
   inside the framework when lens24i ships it (until then, plugin
   `lens24f_privacy` covers bridge APIs).
4. Publish: `./ios/scripts/publish_lens24f_ios.sh --skip-build --commit --push`
   (creates a **new** tag; script refuses if the tag already exists).
5. Copy `ios/THIRD_PARTY_NOTICES` into lens24f-ios (the publish script does this).
6. **Clean-machine check** (from a clone without `ios/Frameworks/`):
   `rm -rf ios/Frameworks && cd example/ios && pod install --clean-install` —
   verify clone from GitHub, `.lens24f-ios-tag`, `THIRD_PARTY_NOTICES`, and a device smoke scan.
7. After lens24i changes, run `./ios/scripts/build_lens24f_xcframework.sh --rebuild-all`
   (requires Flutter **≥ 3.22.0** / Dart **^3.4.0** per `pubspec.yaml`) before publish.

## Never publish to customers

- **lens24i** recognizer sources or unsigned “full SDK” drops that bypass licensing.
- Production apps built with `LENS24F_IOS_SOURCE=1` (maintainer path only).
- Force-retagged `lens24f-ios` tags that change binaries under the same version.

## Simulator

Lens24 is **device-only** (no simulator slice in `lens24f-ios` yet). A
`Lens24Sim` stub exists in lens24i but is not packaged in customer XCFrameworks.
