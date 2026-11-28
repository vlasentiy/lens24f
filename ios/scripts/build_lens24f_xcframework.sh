#!/usr/bin/env bash
# Build a device-only lens24f.xcframework (Flutter iOS bridge; license gate is in Lens24).
#
# Output (gitignored): ios/Frameworks/lens24f.xcframework (must match inner lens24f.framework for CocoaPods)
# Also ensures ios/Frameworks/Lens24.xcframework (device-only recognizer).
#
# Requires: Xcode, Flutter SDK, local lens24i at ../../../ios/lens24i (sibling of lens24f).
#
# Usage:
#   ./ios/scripts/build_lens24f_xcframework.sh
#   ./ios/scripts/build_lens24f_xcframework.sh --skip-lens24   # Lens24.xcframework already present
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
IOS_DIR="${ROOT}/ios"
FRAMEWORKS_DIR="${IOS_DIR}/Frameworks"
LENS24_LOCAL="${ROOT}/../../../ios/lens24i"
EXAMPLE_IOS="${ROOT}/example/ios"
DERIVED="${IOS_DIR}/build/xcode-derived"
SKIP_LENS24=0

for arg in "$@"; do
  case "$arg" in
    --skip-lens24) SKIP_LENS24=1 ;;
    -h|--help)
      sed -n '2,12p' "$0"
      exit 0
      ;;
    *)
      echo "Unknown argument: $arg" >&2
      exit 1
      ;;
  esac
done

if [[ "$SKIP_LENS24" -eq 0 ]]; then
  if [[ ! -d "${LENS24_LOCAL}/Lens24.xcodeproj" ]]; then
    echo "error: lens24i not found at ${LENS24_LOCAL}" >&2
    exit 1
  fi
  echo "==> Building Lens24.xcframework from ${LENS24_LOCAL}"
  (cd "${LENS24_LOCAL}" && ./scripts/build_xcframework.sh --rebuild)
  mkdir -p "${FRAMEWORKS_DIR}"
  rm -rf "${FRAMEWORKS_DIR}/Lens24.xcframework"
  cp -R "${LENS24_LOCAL}/Lens24.xcframework" "${FRAMEWORKS_DIR}/Lens24.xcframework"
else
  if [[ ! -d "${FRAMEWORKS_DIR}/Lens24.xcframework" ]]; then
    echo "error: --skip-lens24 but ${FRAMEWORKS_DIR}/Lens24.xcframework is missing" >&2
    exit 1
  fi
fi

echo "==> flutter pub get (example)"
(cd "${ROOT}/example" && flutter pub get)

echo "==> pod install (example/ios)"
(cd "${EXAMPLE_IOS}" && pod install)

echo "==> xcodebuild lens24f (Release, iphoneos)"
rm -rf "${DERIVED}"
xcodebuild \
  -workspace "${EXAMPLE_IOS}/Runner.xcworkspace" \
  -scheme lens24f \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath "${DERIVED}" \
  BUILD_LIBRARY_FOR_DISTRIBUTION=YES \
  ONLY_ACTIVE_ARCH=NO

DEVICE_FW="${DERIVED}/Build/Products/Release-iphoneos/lens24f/lens24f.framework"
if [[ ! -d "${DEVICE_FW}" ]]; then
  echo "error: expected ${DEVICE_FW}" >&2
  exit 1
fi

OUT="${FRAMEWORKS_DIR}/lens24f.xcframework"
echo "==> create-xcframework -> ${OUT}"
rm -rf "${OUT}"
xcodebuild -create-xcframework \
  -framework "${DEVICE_FW}" \
  -output "${OUT}"

echo "Done. Pod uses binary mode when ${OUT} exists (see ios/lens24f.podspec)."
