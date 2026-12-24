#!/usr/bin/env bash
# Build the merged APK: Morphe's full patch set, plus the ReVanced Extended (RVX)
# patches that actually apply to the same base and are worth having.
#
# Two passes, because the two patch sets target different app versions and the
# patcher cannot resolve duplicate names across bundles itself:
#   pass 1: Morphe, all default patches                      -> 75 patches
#   pass 2: RVX with --exclusive, only the chosen extras      -> +2 patches
#
# Everything RVX-only that cannot apply to this base is listed in docs/merge-report.md.
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT=$PWD
WORK="${WORK:-$ROOT/work}"
OUT="${OUT:-$ROOT/out}"
RVX_REPO="${RVX_REPO:-https://github.com/anddea/revanced-patches}"
BASE_VERSION="${BASE_VERSION:-9.35.54}"

# RVX patches to add on top of Morphe. Chosen because they apply to 9.35.54 and
# add behaviour Morphe does not provide. Add names here to extend the union.
RVX_EXTRAS=(
  "Disable edge-to-edge display"
  "Spoof Wi-Fi connection"
)

"$ROOT/scripts/fetch-deps.sh" >/dev/null
JAR="$WORK/morphe-desktop.jar"
MPP="$WORK/patches.mpp"

# Let the patcher resolve and cache the RVX bundle from its own repository.
java -jar "$JAR" list-versions --patches="$RVX_REPO" -f com.google.android.apps.youtube.music >/dev/null
RVX_MPP=$(find "$WORK/morphe-data/patches" -name '*.mpp' -path '*anddea*' | head -1)
[ -n "$RVX_MPP" ] || { echo "could not resolve the RVX bundle"; exit 1; }

"$ROOT/scripts/build.sh"   # pass 1 produces out/ytmusic-morphe-${BASE_VERSION}-arm64-v8a.apk

IN="$OUT/ytmusic-morphe-${BASE_VERSION}-arm64-v8a.apk"
MERGED_UNSIGNED="$OUT/ytmusic-merged-${BASE_VERSION}-arm64-v8a-unsigned.apk"

args=(patch "$IN" -p "$RVX_MPP" -f --exclusive --continue-on-error -o "$MERGED_UNSIGNED" -r "$OUT/patch-result-merged.json")
for p in "${RVX_EXTRAS[@]}"; do args+=(-e "$p"); done
java -jar "$JAR" "${args[@]}" | tail -3

python3 - "$OUT/patch-result-merged.json" <<'PY'
import json, sys
r = json.load(open(sys.argv[1]))
if r["failedPatches"]:
    sys.exit(f"merged pass had failures: {r['failedPatches']}")
print(f"merged pass applied {len(r['appliedPatches'])} RVX patches: {r['appliedPatches']}")
PY

BT=$(ls -d "$WORK"/build-tools/*/ | head -1)
KS="$WORK/signing.keystore"
: "${KEYSTORE_PASS:?KEYSTORE_PASS is required}"
"$BT/zipalign" -p -f 4 "$MERGED_UNSIGNED" "$MERGED_UNSIGNED.aligned" >/dev/null
rm -f "$OUT/ytmusic-merged-${BASE_VERSION}-arm64-v8a.apk"
"$BT/apksigner" sign --ks "$KS" --ks-key-alias "${KEYSTORE_ALIAS:-Morphe}" \
  --ks-pass "pass:$KEYSTORE_PASS" --key-pass "pass:$KEYSTORE_PASS" \
  --v1-signing-enabled true --v2-signing-enabled true --v3-signing-enabled true \
  --out "$OUT/ytmusic-merged-${BASE_VERSION}-arm64-v8a.apk" "$MERGED_UNSIGNED.aligned"
rm -f "$MERGED_UNSIGNED" "$MERGED_UNSIGNED.aligned"
"$BT/apksigner" verify --print-certs "$OUT/ytmusic-merged-${BASE_VERSION}-arm64-v8a.apk" | head -3
ls -l "$OUT/ytmusic-merged-${BASE_VERSION}-arm64-v8a.apk"
