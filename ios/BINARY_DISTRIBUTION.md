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
cd example/ios && pod install
```

Requires sibling `ios/lens24i` or an existing `Frameworks/Lens24.xcframework`.

## Publish a new iOS binary release

1. From `lens24f` root: `./ios/scripts/build_lens24f_xcframework.sh`
2. Copy `ios/Frameworks/*` into the `lens24f-ios` repo, commit, tag `vX.Y.Z`, push.
3. Bump `s.version` in `lens24f.podspec` to match the tag.

## Simulator

Lens24 is **device-only** (no simulator slice in `lens24f-ios` yet).
