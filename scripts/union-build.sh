#!/usr/bin/env bash
# Build the union APK from locally provided base APKs.
#   union-build.sh BASE_ARM64.apk [BASE_X86_64.apk]
# Pass 1: Morphe, all default patches.  Pass 2: RVX extras that apply to this base.
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT=$PWD
WORK="${WORK:-$ROOT/work}"
OUT="${OUT:-$ROOT/out}"
mkdir -p "$OUT"
BASE_ARM64=${1:?usage: union-build.sh BASE_ARM64.apk [BASE_X86_64.apk]}
BASE_X86_64=${2:-}
BASE_VERSION="${BASE_VERSION:-$(uname -n)}"
KEYSTORE_ALIAS="${KEYSTORE_ALIAS:-Morphe}"

"$ROOT/scripts/fetch-deps.sh" >/dev/null
BT=$(ls -d "$WORK"/build-tools/*/ | head -1)
JAR="$WORK/morphe-desktop.jar"
MPP="$WORK/patches.mpp"
RVX_REPO="${RVX_REPO:-https://github.com/anddea/revanced-patches}"

BASE_VERSION=$(python3 - "$BASE_ARM64" "$BT" <<'PY'
import sys, subprocess, re
out = subprocess.run([sys.argv[2]+"aapt2","dump","badging",sys.argv[1]], capture_output=True, text=True).stdout
m = re.search(r"versionName='([^']+)'", out); print(m.group(1) if m else "unknown")
PY
)
echo "base version: $BASE_VERSION"

TARGET="$BASE_ARM64"
if [ -n "$BASE_X86_64" ]; then
  python3 "$ROOT/scripts/merge-universal.py" "$BASE_ARM64" "$WORK/base-universal.apk" "$BASE_X86_64"
  TARGET="$WORK/base-universal.apk"
fi

java -jar "$JAR" list-versions --patches="$RVX_REPO" -f com.google.android.apps.youtube.music >/dev/null
RVX_MPP=$(find "$WORK/morphe-data/patches" -name '*.mpp' -path '*anddea*' | head -1)

pass1="$OUT/union-${BASE_VERSION}-pass1-unsigned.apk"
java -Xmx3g -jar "$JAR" patch "$TARGET" -p "$MPP" --unsigned -o "$pass1" -r "$OUT/union-${BASE_VERSION}-pass1.json" | tail -2

extras=("Disable edge-to-edge display" "Spoof Wi-Fi connection" "Enable landscape mode" "Disable music video in album" "Restore old style library shelf" "Return YouTube Username" "Spoof app version for lyrics" "Track crossfade" "Watch history" "Bitrate default value")
pass2="$OUT/union-${BASE_VERSION}-pass2-unsigned.apk"
args=(patch "$pass1" -p "$RVX_MPP" -f --exclusive --continue-on-error --unsigned -o "$pass2" -r "$OUT/union-${BASE_VERSION}-pass2.json")
for p in "${extras[@]}"; do args+=(-e "$p"); done
java -Xmx3g -jar "$JAR" "${args[@]}" | tail -2

python3 - "$OUT" "$BASE_VERSION" <<'PY'
import json, sys, os
out, ver = sys.argv[1], sys.argv[2]
p1 = json.load(open(f"{out}/union-{ver}-pass1.json"))
p2 = json.load(open(f"{out}/union-{ver}-pass2.json"))
print(f"pass1 applied {len(p1['appliedPatches'])} failed {len(p1['failedPatches'])}")
print(f"pass2 applied {len(p2['appliedPatches'])} {p2['appliedPatches']} failed {len(p2['failedPatches'])}")
open(f"{out}/union-{ver}-patches.txt","w").write("\n".join(p1['appliedPatches']+p2['appliedPatches']))
PY

KS="$WORK/signing.keystore"
if [ -n "${KEYSTORE_B64:-}" ]; then printf '%s' "$KEYSTORE_B64" | base64 -d > "$KS"; fi
: "${KEYSTORE_PASS:?KEYSTORE_PASS required}"
FINAL="$OUT/union-${BASE_VERSION}-arm64-v8a.apk"
"$BT/zipalign" -p -f 4 "$pass2" "$pass2.aligned" >/dev/null
"$BT/apksigner" sign --ks "$KS" --ks-key-alias "$KEYSTORE_ALIAS" \
  --ks-pass "pass:$KEYSTORE_PASS" --key-pass "pass:$KEYSTORE_PASS" \
  --v1-signing-enabled true --v2-signing-enabled true --v3-signing-enabled true \
  --out "$FINAL" "$pass2.aligned"
rm -f "$pass2.aligned" "$pass1" "$pass2"
"$BT/apksigner" verify --print-certs "$FINAL" | head -3
"$BT/aapt2" dump badging "$FINAL" | head -1
ls -l "$FINAL"; sha256sum "$FINAL"
