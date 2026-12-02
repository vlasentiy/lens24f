#!/usr/bin/env bash
# Build lens24f.xcframework (device + simulator) and Lens24.xcframework from lens24i.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
IOS_DIR="${ROOT}/ios"
FRAMEWORKS_DIR="${IOS_DIR}/Frameworks"
LENS24_LOCAL="${ROOT}/../../ios/lens24i"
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

build_lens24f_fw() {
  local sdk="$1"
  local dir_suffix="$2"
  local log="${DERIVED}/xcodebuild-${dir_suffix}.log"
  rm -rf "${DERIVED}"
  mkdir -p "${DERIVED}"
  if ! xcodebuild \
    -workspace "${EXAMPLE_IOS}/Runner.xcworkspace" \
    -scheme lens24f \
    -configuration Release \
    -sdk "$sdk" \
    -derivedDataPath "${DERIVED}" \
    BUILD_LIBRARY_FOR_DISTRIBUTION=YES \
    ONLY_ACTIVE_ARCH=NO \
    >"$log" 2>&1; then
    echo "xcodebuild failed for ${sdk}; see ${log}" >&2
    tail -30 "$log" >&2
    exit 1
  fi
  local fw="${DERIVED}/Build/Products/Release-${dir_suffix}/lens24f/lens24f.framework"
  if [[ ! -d "$fw" ]]; then
    echo "error: expected ${fw}" >&2
    exit 1
  fi
  printf '%s' "$fw"
}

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
(cd "${ROOT}/example" && flutter config --no-enable-swift-package-manager >/dev/null 2>&1 || true)
(cd "${ROOT}/example" && flutter pub get)

echo "==> pod install (example/ios)"
(cd "${EXAMPLE_IOS}" && pod install)

DEVICE_FW="${DERIVED}/Build/Products/Release-iphoneos/lens24f/lens24f.framework"
build_lens24f_fw iphoneos iphoneos
if [[ ! -d "$DEVICE_FW" ]]; then
  echo "error: missing ${DEVICE_FW}" >&2
  exit 1
fi
SIM_FW="${DERIVED}/Build/Products/Release-iphonesimulator/lens24f/lens24f.framework"
# Reuse derived data; only rebuild for simulator SDK.
if ! xcodebuild \
  -workspace "${EXAMPLE_IOS}/Runner.xcworkspace" \
  -scheme lens24f \
  -configuration Release \
  -sdk iphonesimulator \
  -derivedDataPath "${DERIVED}" \
  BUILD_LIBRARY_FOR_DISTRIBUTION=YES \
  ONLY_ACTIVE_ARCH=NO \
  >"${DERIVED}/xcodebuild-iphonesimulator.log" 2>&1; then
  echo "xcodebuild iphonesimulator failed; see ${DERIVED}/xcodebuild-iphonesimulator.log" >&2
  tail -30 "${DERIVED}/xcodebuild-iphonesimulator.log" >&2
  exit 1
fi
if [[ ! -d "$SIM_FW" ]]; then
  echo "error: missing ${SIM_FW}" >&2
  exit 1
fi

OUT="${FRAMEWORKS_DIR}/lens24f.xcframework"
echo "==> create-xcframework -> ${OUT}"
rm -rf "${OUT}"
xcodebuild -create-xcframework \
  -framework "${DEVICE_FW}" \
  -framework "${SIM_FW}" \
  -output "${OUT}"

echo "Done."