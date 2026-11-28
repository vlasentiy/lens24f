#!/usr/bin/env bash
# Copy built XCFrameworks into the lens24f-ios git repo and optionally commit/tag/push.
#
# Tag must match lens24f pod version: pubspec 0.0.1 → git tag v0.0.1 (used by pod prepare_command).
#
# Usage (from lens24f repo root):
#   ./ios/scripts/publish_lens24f_ios.sh --build --commit --push
#   ./ios/scripts/publish_lens24f_ios.sh --skip-build --commit --tag v0.0.2 --push
#
# Options:
#   --build          Run build_lens24f_xcframework.sh --skip-lens24 first
#   --rebuild-all    Run full build_lens24f_xcframework.sh (includes Lens24 from lens24i)
#   --skip-build     Use existing ios/Frameworks (default if neither build flag)
#   --dist PATH      lens24f-ios clone (default: ../../../ios/lens24f-ios)
#   --commit         git add Frameworks/ and commit
#   --tag TAG        Annotated tag (default: v<pubspec version>)
#   --push           Push current branch and the tag to origin
#   --force-retag    Allow reusing an existing tag (emergency only; mutates releases)
#   --message MSG    Commit message (default mentions version)
#   -n|--dry-run     Print actions only
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SRC="${ROOT}/ios/Frameworks"
DEFAULT_DIST="${ROOT}/../../../ios/lens24f-ios"
DIST="${DEFAULT_DIST}"
DO_BUILD=0
DO_REBUILD_ALL=0
DO_SKIP_BUILD=0
DO_COMMIT=0
DO_PUSH=0
DO_FORCE_RETAG=0
DRY_RUN=0
TAG=""
MESSAGE=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --build) DO_BUILD=1 ;;
    --rebuild-all) DO_REBUILD_ALL=1 ;;
    --skip-build) DO_SKIP_BUILD=1 ;;
    --dist) DIST="$2"; shift ;;
    --commit) DO_COMMIT=1 ;;
    --tag) TAG="$2"; shift ;;
    --push) DO_PUSH=1 ;;
    --force-retag) DO_FORCE_RETAG=1 ;;
    --message) MESSAGE="$2"; shift ;;
    -n|--dry-run) DRY_RUN=1 ;;
    -h|--help)
      sed -n '2,18p' "$0"
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      exit 1
      ;;
  esac
  shift
done

run() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] $*"
  else
    "$@"
  fi
}

VERSION="$(sed -n 's/^version:[[:space:]]*//p' "${ROOT}/pubspec.yaml" | head -1 | sed 's/+.*//')"
if [[ -z "$VERSION" ]]; then
  echo "error: could not read version from ${ROOT}/pubspec.yaml" >&2
  exit 1
fi
if [[ -z "$TAG" ]]; then
  TAG="v${VERSION}"
fi

if [[ "$DO_REBUILD_ALL" -eq 1 ]]; then
  run "${ROOT}/ios/scripts/build_lens24f_xcframework.sh"
elif [[ "$DO_BUILD" -eq 1 ]]; then
  run "${ROOT}/ios/scripts/build_lens24f_xcframework.sh" --skip-lens24
elif [[ "$DO_SKIP_BUILD" -eq 0 ]]; then
  if [[ ! -d "${SRC}/Lens24.xcframework" ]] || [[ ! -d "${SRC}/lens24f.xcframework" ]]; then
    echo "error: missing ${SRC}/Lens24.xcframework or lens24f.xcframework. Use --build or --skip-build after building." >&2
    exit 1
  fi
fi

for fw in Lens24.xcframework lens24f.xcframework; do
  if [[ ! -d "${SRC}/${fw}" ]]; then
    echo "error: ${SRC}/${fw} not found" >&2
    exit 1
  fi
done

LENS24_BIN="${SRC}/Lens24.xcframework/ios-arm64/Lens24.framework/Lens24"
CHECK="${ROOT}/../../../ios/lens24i/scripts/check_exports.sh"
if [[ -f "$LENS24_BIN" && -x "$CHECK" ]]; then
  run "$CHECK" "$LENS24_BIN"
fi

if [[ "$DIST" != /* ]]; then
  DIST="$(cd "${ROOT}/$(dirname "$DIST")" 2>/dev/null && pwd)/$(basename "$DIST")"
fi
if [[ ! -d "$DIST/.git" ]]; then
  echo "error: lens24f-ios repo not found at ${DIST} (expected git clone of https://github.com/vlasentiy/lens24f-ios.git)" >&2
  exit 1
fi

echo "==> Sync Frameworks/ → ${DIST}"
if [[ "$DRY_RUN" -eq 1 ]]; then
  echo "[dry-run] rm -rf ${DIST}/Frameworks && mkdir && cp -R from ${SRC}"
else
  rm -rf "${DIST}/Frameworks"
  mkdir -p "${DIST}/Frameworks"
  cp -R "${SRC}/Lens24.xcframework" "${SRC}/lens24f.xcframework" "${DIST}/Frameworks/"
fi

NOTICES="${ROOT}/ios/THIRD_PARTY_NOTICES"
if [[ -f "$NOTICES" ]]; then
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] cp ${NOTICES} → ${DIST}/THIRD_PARTY_NOTICES"
  else
    cp "$NOTICES" "${DIST}/THIRD_PARTY_NOTICES"
  fi
fi

if [[ "$DO_COMMIT" -eq 0 ]] && [[ "$DO_PUSH" -eq 1 ]]; then
  echo "error: --push requires --commit" >&2
  exit 1
fi

if [[ "$DO_COMMIT" -eq 1 ]]; then
  if [[ -z "$MESSAGE" ]]; then
    MESSAGE="chore(ios): update XCFrameworks for lens24f ${VERSION}"
  fi
  run git -C "$DIST" add Frameworks
  if [[ -f "${DIST}/THIRD_PARTY_NOTICES" ]]; then
    run git -C "$DIST" add THIRD_PARTY_NOTICES
  fi
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] git -C $DIST commit -m \"$MESSAGE\""
  else
    if git -C "$DIST" diff --cached --quiet; then
      echo "No changes in Frameworks/ — nothing to commit."
    else
      git -C "$DIST" commit -m "$MESSAGE"
    fi
  fi
fi

if [[ "$DO_PUSH" -eq 1 ]]; then
  if [[ "$DO_FORCE_RETAG" -eq 0 ]]; then
    if git -C "$DIST" rev-parse "$TAG" >/dev/null 2>&1; then
      echo "error: tag ${TAG} already exists locally. Bump the version or pass --force-retag (emergency only)." >&2
      exit 1
    fi
    if git -C "$DIST" ls-remote --exit-code origin "refs/tags/${TAG}" >/dev/null 2>&1; then
      echo "error: tag ${TAG} already exists on origin. Bump the version or pass --force-retag (emergency only)." >&2
      exit 1
    fi
  fi
  BRANCH="$(git -C "$DIST" rev-parse --abbrev-ref HEAD)"
  if [[ "$DO_FORCE_RETAG" -eq 1 ]]; then
    run git -C "$DIST" tag -f "$TAG"
    run git -C "$DIST" push origin "$BRANCH"
    run git -C "$DIST" push -f origin "$TAG"
  else
    run git -C "$DIST" tag "$TAG"
    run git -C "$DIST" push origin "$BRANCH"
    run git -C "$DIST" push origin "$TAG"
  fi
  echo "Pushed ${BRANCH} and tag ${TAG} to origin."
fi

echo "Done. Customers on lens24f ${VERSION} need tag ${TAG} on lens24f-ios."
