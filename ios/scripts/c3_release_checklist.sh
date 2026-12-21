#!/usr/bin/env bash
# Stage C3 release checklist (run locally before tagging).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
LENS24I="${ROOT}/../../../ios/lens24i"
# Workspace layout: ~/Projects/home/{flutter,ios,android}
if [[ ! -d "$LENS24I" ]]; then
  LENS24I="${HOME}/Projects/home/ios/lens24i"
fi
FAIL=0

check() {
  if "$@"; then echo "OK: $*"; else echo "FAIL: $*"; FAIL=1; fi
}

check test -x "${LENS24I}/scripts/check_exports.sh"
check "${LENS24I}/scripts/check_exports.sh" "${LENS24I}/Lens24.xcframework/ios-arm64/Lens24.framework/Lens24"
check grep -q 'lens24-core' "${ROOT}/ios/THIRD_PARTY_NOTICES"
if [[ -f "${ROOT}/doc/CORPUS_GATE.md" ]]; then
  echo "OK: doc/CORPUS_GATE.md present (maintainer-local)"
else
  echo "SKIP: doc/CORPUS_GATE.md (gitignored; optional locally)"
fi

if [[ "$FAIL" -ne 0 ]]; then
  echo "Release checklist failed." >&2
  exit 1
fi
echo "Release checklist passed (device matrix + corpus gate still manual)."
