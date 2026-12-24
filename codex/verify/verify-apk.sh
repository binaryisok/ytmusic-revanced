#!/usr/bin/env bash
# Use Android build-tools r34 on PATH. Stock is valid unless --require-renamed is set.
set -euo pipefail
require=0
if [[ ${1-} == --require-renamed ]]; then require=1; shift; fi
[[ $# == 1 && -f $1 ]] || { echo "Usage: $0 [--require-renamed] FILE" >&2; exit 2; }
apk=$1
[[ $apk == /* ]] || apk=$PWD/$apk
badging=$(aapt2 dump badging "$apk")
package=$(sed -n "s/^package: name='\([^']*\)'.*/\1/p" <<<"$badging")
[[ -n $package ]] || { echo "Missing package" >&2; exit 1; }
grep '^package:' <<<"$badging"
status=0
if [[ $package == app.morphe.android.apps.youtube.music ]]; then
  echo 'Renamed package: yes'
else
  echo 'Renamed package: no'
  status=$require
fi
if certs=$(apksigner verify --verbose --print-certs "$apk" 2>&1); then
  grep -E '^(Verifies|Verified using|Number of signers|Signer .* certificate SHA-256 digest:)' <<<"$certs"
else
  printf '%s\n' "$certs" >&2
  status=1
fi
python3 - "$apk" <<'PY'
import hashlib, re, sys, zipfile
with open(sys.argv[1], 'rb') as f:
    print('File SHA-256:', hashlib.sha256(f.read()).hexdigest())
with zipfile.ZipFile(sys.argv[1]) as z:
    entries = z.infolist()
    abis = {m[1] for e in entries if (m := re.match(r'lib/([^/]+)/.+', e.filename)) and not e.is_dir()}
    dex = [e.file_size for e in entries if e.filename.endswith('.dex')]
    print('ABIs:', ', '.join(sorted(abis)) or '(none)')
    print('DEX files:', len(dex), 'bytes:', sum(dex))
    print('ZIP entries:', len(entries), 'uncompressed bytes:', sum(e.file_size for e in entries))
PY
if zipalign -c -v 4 "$apk" | awk '/BAD|Verification/'; then
  echo 'Aligned (4 bytes): yes'
else
  echo 'Aligned (4 bytes): no'
  status=1
fi
exit "$status"
