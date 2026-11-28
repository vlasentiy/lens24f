# iOS binary distribution (maintainer)

Buyers receive **prebuilt** `Frameworks/Lens24.xcframework` and `Frameworks/lens24f.xcframework`. Swift bridge sources under `lens24f/Sources/lens24f/*.swift` are not compiled when `lens24f.xcframework` is present (see `lens24f.podspec`).

## Build release artifacts

From the `lens24f` repo root (with sibling `ios/lens24i`):

```bash
chmod +x ios/scripts/build_lens24f_xcframework.sh
./ios/scripts/build_lens24f_xcframework.sh
```

Artifacts land in `ios/Frameworks/` (gitignored). Ship both XCFrameworks with the commercial plugin package.

## Developer mode (open Swift)

Delete `ios/Frameworks/lens24f.xcframework` (keep or rebuild `Lens24.xcframework`). `pod install` compiles Swift from `lens24f/Sources/lens24f/`.

## Simulator

Lens24 remains **device-only**. Flutter iOS debug on the simulator will not load the recognizer until a simulator slice or stub is added (future work).
