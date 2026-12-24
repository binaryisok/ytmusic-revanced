#!/usr/bin/env bash
# Build patched YouTube Music APKs.
#
# Inputs (env):
#   BASE_ARM64_URL / BASE_ARM64_SHA256   stock arm64-v8a APK (required)
#   BASE_X86_64_URL / BASE_X86_64_SHA256 stock x86_64 APK (optional; enables the universal build)
#   KEYSTORE_B64 / KEYSTORE_PASS / KEYSTORE_ALIAS  signing identity (required for a releasable APK)
#   TARGETS (default "arm64 universal")
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT=$PWD
WORK="${WORK:-$ROOT/work}"
OUT="${OUT:-$ROOT/out}"
mkdir -p "$WORK" "$OUT"

BASE_VERSION="${BASE_VERSION:-9.35.54}"
BASE_ARM64_URL="${BASE_ARM64_URL:?BASE_ARM64_URL is required}"
BASE_ARM64_SHA256="${BASE_ARM64_SHA256:?BASE_ARM64_SHA256 is required}"
TARGETS="${TARGETS:-arm64 universal}"
KEYSTORE_ALIAS="${KEYSTORE_ALIAS:-Morphe}"

"$ROOT/scripts/fetch-deps.sh" >/dev/null
BT=$(ls -d "$WORK"/build-tools/*/ | head -1)
JAR="$WORK/morphe-desktop.jar"
MPP="$WORK/patches.mpp"

# Patches enabled on top of the defaults. Default-enabled set already covers the
# 75 compatible patches; these two are off by default and matter for a sideloaded app.
EXTRA_PATCHES=(
  "Disable Play Store updates"
)

die() { echo "ERROR: $*" >&2; exit 1; }

download() { # url dest sha256
  local url=$1 dest=$2 sha=$3
  if [ ! -s "$dest" ]; then
    echo "download $url"
    curl -fsSL --retry 3 --retry-delay 2 -o "$dest.part" "$url" || die "download failed: $url"
    mv "$dest.part" "$dest"
  fi
  local got; got=$(sha256sum "$dest" | cut -d' ' -f1)
  [ "$got" = "$sha" ] || die "sha256 mismatch for $dest: got $got want $sha"
  echo "ok $dest ($(stat -c%s "$dest") bytes, sha256 $got)"
}

download "$BASE_ARM64_URL" "$WORK/base-arm64.apk" "$BASE_ARM64_SHA256"

# ---- signing identity -------------------------------------------------------
KS="$WORK/signing.keystore"
if [ -n "${KEYSTORE_B64:-}" ]; then
  printf '%s' "$KEYSTORE_B64" | base64 -d > "$KS"
elif [ -s "$KS" ]; then
  echo "using existing $KS"
else
  die "KEYSTORE_B64 is not set and $KS does not exist"
fi
KS_PASS="${KEYSTORE_PASS:?KEYSTORE_PASS is required}"

# ---- patch ------------------------------------------------------------------
patch_one() { # in.apk out.apk label
  local in=$1 out=$2 label=$3
  local res="$OUT/patch-result-$label.json"
  echo "== patching $label"
  local args=(patch "$in" -p "$MPP" -o "$out" --unsigned -r "$res")
  for p in "${EXTRA_PATCHES[@]}"; do args+=(-e "$p"); done
  java -jar "$JAR" "${args[@]}" | tail -3
  python3 - "$res" "$label" <<'PY'
import json, sys
r = json.load(open(sys.argv[1]))
if not r.get("success"):
    sys.exit(f"patching failed for {sys.argv[2]}: {r.get('failedPatches')}")
print(f"  applied {len(r['appliedPatches'])} patches, failed {len(r['failedPatches'])}")
PY
}

sign_one() { # in.apk out.apk
  local in=$1 out=$2
  "$BT/zipalign" -p -f 4 "$in" "$out.unaligned" >/dev/null
  rm -f "$out"
  "$BT/apksigner" sign --ks "$KS" --ks-key-alias "$KEYSTORE_ALIAS" \
    --ks-pass "pass:$KS_PASS" --key-pass "pass:$KS_PASS" \
    --v1-signing-enabled true --v2-signing-enabled true --v3-signing-enabled true \
    --out "$out" "$out.unaligned"
  rm -f "$out.unaligned"
  "$BT/apksigner" verify --print-certs "$out" | head -3
}

record() { # apk label base_apk
  python3 - "$1" "$2" "$3" "$BASE_VERSION" "$OUT" <<'PY'
import json, sys, hashlib, os, subprocess
apk, label, base, ver, out = sys.argv[1:6]
h = hashlib.sha256(open(apk,'rb').read()).hexdigest()
data = {
  "label": label, "file": os.path.basename(apk), "bytes": os.path.getsize(apk),
  "sha256": h, "base_version": ver, "base_file": os.path.basename(base),
  "base_bytes": os.path.getsize(base),
  "delta_bytes": os.path.getsize(apk) - os.path.getsize(base),
}
print(json.dumps(data))
open(os.path.join(out, f"manifest-{label}.json"), "w").write(json.dumps(data, indent=2))
PY
}

for t in $TARGETS; do
  case "$t" in
    arm64)
      patch_one "$WORK/base-arm64.apk" "$OUT/ytmusic-${BASE_VERSION}-arm64-v8a-unsigned.apk" arm64
      sign_one "$OUT/ytmusic-${BASE_VERSION}-arm64-v8a-unsigned.apk" "$OUT/ytmusic-morphe-${BASE_VERSION}-arm64-v8a.apk"
      record "$OUT/ytmusic-morphe-${BASE_VERSION}-arm64-v8a.apk" arm64 "$WORK/base-arm64.apk"
      ;;
    universal)
      if [ -n "${BASE_X86_64_FILE:-}" ] && [ -s "${BASE_X86_64_FILE:-}" ]; then
        if [ "$BASE_X86_64_FILE" -ef "$WORK/base-x86_64.apk" ]; then
          echo "x86_64 base already in place"
        else
          cp "$BASE_X86_64_FILE" "$WORK/base-x86_64.apk"
        fi
        "$ROOT/scripts/verify-stock.sh" "$WORK/base-x86_64.apk" x86_64
      elif [ -n "${BASE_X86_64_URL:-}" ]; then
        download "$BASE_X86_64_URL" "$WORK/base-x86_64.apk" "${BASE_X86_64_SHA256:?BASE_X86_64_SHA256 is required with BASE_X86_64_URL}"
        "$ROOT/scripts/verify-stock.sh" "$WORK/base-x86_64.apk" x86_64
      else
        echo "skip universal: no BASE_X86_64_FILE or BASE_X86_64_URL"; continue
      fi
      python3 "$ROOT/scripts/merge-universal.py" "$WORK/base-arm64.apk" "$WORK/base-universal.apk" "$WORK/base-x86_64.apk"
      patch_one "$WORK/base-universal.apk" "$OUT/ytmusic-${BASE_VERSION}-universal-unsigned.apk" universal
      sign_one "$OUT/ytmusic-${BASE_VERSION}-universal-unsigned.apk" "$OUT/ytmusic-morphe-${BASE_VERSION}-universal.apk"
      record "$OUT/ytmusic-morphe-${BASE_VERSION}-universal.apk" universal "$WORK/base-arm64.apk"
      ;;
    *) die "unknown target $t" ;;
  esac
done

rm -f "$OUT"/*-unsigned.apk
echo "== done"; ls -l "$OUT"/*.apk
