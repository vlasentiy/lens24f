# iOS binary distribution

Prebuilt iOS artifacts live in **[lens24f-ios](https://github.com/vlasentiy/lens24f-ios)** (tag `v` + plugin version, e.g. `v0.0.1`).

## Default (customers and CI)

`pod install` runs `prepare_command` in `lens24f.podspec`:

- If `ios/Frameworks/Lens24.xcframework` and `lens24f.xcframework` are missing, **git clone** `lens24f-ios` at the matching tag and copy `Frameworks/`.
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
| `-n` / `--dry-run` | Print steps without writing |

Examples:

```bash
# Frameworks already built locally
./ios/scripts/publish_lens24f_ios.sh --skip-build --commit --push

# Preview only
./ios/scripts/publish_lens24f_ios.sh --skip-build --commit --push -n
```

**Version alignment:** `pubspec.yaml` `0.0.2` → tag **`v0.0.2`** on lens24f-ios. The podspec clones that tag on customer `pod install`.

## Simulator

Lens24 is **device-only** (no simulator slice in `lens24f-ios` yet).
