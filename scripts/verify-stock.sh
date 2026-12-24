#!/usr/bin/env bash
# Verify a stock base APK really is Google's build of the pinned version.
# usage: verify-stock.sh APK [expected-abi]
set -uo pipefail
cd "$(dirname "$0")/.."
BT=${BT:-$(ls -d work/build-tools/*/ 2>/dev/null | head -1)}
APK=${1:?usage: verify-stock.sh APK [abi]}
ABI=${2:-}
fail=0
badging=$("$BT/aapt2" dump badging "$APK" | head -1)
echo "$badging"
case "$badging" in
  *"package: name='com.google.android.apps.youtube.music'"*) ;;
  *) echo "NOT the YouTube Music package"; fail=1;;
esac
case "$badging" in
  *"versionName='${BASE_VERSION:-9.35.54}'"*) ;;
  *) echo "wrong version"; fail=1;;
esac
certs=$("$BT/apksigner" verify --print-certs "$APK" 2>&1)
if ! grep -q "O=Google Inc." <<<"$certs"; then
  echo "NOT signed by Google: $certs"; fail=1
else
  echo "$certs" | head -3
fi
if [ -n "$ABI" ]; then
  abis=$(unzip -l "$APK" | awk '{print $4}' | grep '^lib/' | cut -d/ -f2 | sort -u | tr '\n' ' ')
  echo "abis: $abis"
  case "$abis" in *"$ABI"*) ;; *) echo "missing $ABI"; fail=1;; esac
fi
exit $fail
