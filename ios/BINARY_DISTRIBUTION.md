# iOS binary distribution

Prebuilt iOS artifacts live in **[lens24f-ios](https://github.com/vlasentiy/lens24f-ios)** (tag `v` + plugin version, e.g. `v0.0.1`).

## Default (customers and CI)

`pod install` runs `prepare_command` in `lens24f.podspec`:

- If both XCFrameworks are present **and** `Frameworks/.lens24f-ios-tag` matches
  `v` + plugin version, the fetch is skipped.
- Otherwise **git clone** `lens24f-ios` at the matching tag, copy `Frameworks/`,
  and write the stamp file.
- The pod uses **vendored XCFrameworks** only (no Swift source compile).

## Maintainer: edit plugin Swift

Compile the bridge from source and use local **lens24i** for Lens24:

```bash
export LENS24F_IOS_SOURCE=1
export LENS24_MAINTAINER=1
cd example/ios && pod install
```

`LENS24_MAINTAINER=1` is required; customer builds must not set `LENS24F_IOS_SOURCE`.
Set `LENS24F_FORCE_FRAMEWORK_REBUILD=1` to rerun the lens24i copy step when
`Frameworks/` already exists.

Requires sibling `ios/lens24i` or an existing `Frameworks/Lens24.xcframework`.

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

**Version alignment:** `pubspec.yaml` `0.0.2` → tag **`v0.0.2`** on lens24f-ios. The podspec clones that tag on customer `pod install`. **Never force-retag** a tag customers already use; bump the plugin version and publish **`v0.0.3`** (etc.) instead.

## Maintainer release runbook

1. Bump `version` in `pubspec.yaml`, `ios/lens24f.podspec`, and `CHANGELOG.md`.
2. Build XCFrameworks: `./ios/scripts/build_lens24f_xcframework.sh` (or
   `--rebuild-all` when Lens24 changed in lens24i).
3. Confirm `ios/Frameworks/Lens24.xcframework` includes `PrivacyInfo.xcprivacy`
   inside the framework when lens24i ships it (until then, plugin
   `lens24f_privacy` covers bridge APIs).
4. Publish: `./ios/scripts/publish_lens24f_ios.sh --skip-build --commit --push`
   (creates a **new** tag; script refuses if the tag already exists).
5. **Clean-machine check** (from a clone without `ios/Frameworks/`):
   `rm -rf ios/Frameworks && cd example/ios && pod install --clean-install` —
   verify clone from GitHub, `.lens24f-ios-tag`, and a device smoke scan.
6. **Pending:** republish **v0.0.2** (or next version) so `lens24f.xcframework`
   includes Phase 4/5 Swift fixes (license errors, trial fail-closed, app-switcher cover).

## Never publish to customers

- **lens24i** recognizer sources or unsigned “full SDK” drops that bypass licensing.
- Production apps built with `LENS24F_IOS_SOURCE=1` (maintainer path only).
- Force-retagged `lens24f-ios` tags that change binaries under the same version.

## Simulator

Lens24 is **device-only** (no simulator slice in `lens24f-ios` yet). A
`Lens24Sim` stub exists in lens24i but is not packaged in customer XCFrameworks.
