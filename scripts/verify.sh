#!/usr/bin/env bash
# Verify a built APK: signature, package identity, ABI set, patch result.
# usage: verify.sh APK [PATCH_RESULT_JSON]
set -uo pipefail
cd "$(dirname "$0")/.."
BT=${BT:-$(ls -d work/build-tools/*/ 2>/dev/null | head -1)}
[ -n "$BT" ] || { echo "build-tools not found; run scripts/fetch-deps.sh"; exit 1; }
APK=${1:?usage: verify.sh APK [PATCH_RESULT_JSON]}
RES=${2:-}
fail=0

echo "== signature"
"$BT/apksigner" verify --print-certs "$APK" || fail=1

echo "== badging"
"$BT/aapt2" dump badging "$APK" | head -1

echo "== abis"
abis=$(unzip -l "$APK" | awk '{print $4}' | grep '^lib/' | cut -d/ -f2 | sort -u | tr '\n' ' ')
echo "abis: $abis"
case "$abis" in *arm64-v8a*) ;; *) echo "MISSING arm64-v8a"; fail=1;; esac

echo "== size"
stat -c '%s bytes  %n' "$APK"

if [ -n "$RES" ] && [ -f "$RES" ]; then
  echo "== patches"
  python3 - "$RES" <<'PY' || fail=1
import json, sys
r = json.load(open(sys.argv[1]))
print(f"applied={len(r['appliedPatches'])} failed={len(r['failedPatches'])} success={r['success']}")
if r["failedPatches"]:
    print("FAILED:", r["failedPatches"]); sys.exit(1)
if not r["success"]:
    sys.exit(1)
PY
fi
exit $fail
