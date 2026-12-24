#!/usr/bin/env bash
# Deltas are patched minus stock. Compare decompressed content, ignoring ZIP metadata.
set -euo pipefail
[[ $# == 2 ]] || { echo "Usage: $0 STOCK PATCHED" >&2; exit 2; }
python3 - "$@" <<'PY'
import hashlib, json, os, re, subprocess, sys, zipfile
from collections import Counter

def inspect(path):
    badging = subprocess.check_output(['aapt2', 'dump', 'badging', os.path.abspath(path)], text=True)
    permissions = {line for line in badging.splitlines()
                   if re.match(r'^(?:uses-)?permission(?:-sdk-?\d+)?:', line)}
    sizes = Counter()
    files = {}
    with zipfile.ZipFile(path) as apk:
        for entry in apk.infolist():
            name = entry.filename
            if name in files:
                sys.exit(f'Duplicate ZIP entry in {path}: {name!r}')
            prefix = name.partition('/')[0]
            category = ('dex' if name.endswith('.dex') else
                        prefix if '/' in name and prefix in ('lib', 'res', 'assets') else 'other')
            sizes[category] += entry.file_size
            with apk.open(entry) as stream:
                digest = hashlib.sha256()
                for chunk in iter(lambda: stream.read(1048576), b''):
                    digest.update(chunk)
                files[name] = digest.digest()
    return files, permissions, sizes

a, p, s = inspect(sys.argv[1])
b, q, t = inspect(sys.argv[2])
print('APK bytes delta: %+d' % (os.stat(sys.argv[2]).st_size - os.stat(sys.argv[1]).st_size))
print('Uncompressed bytes     stock    patched      delta')
for key in ('dex', 'lib', 'res', 'assets', 'other'):
    print(f'{key:18} {s[key]:9d} {t[key]:10d} {t[key]-s[key]:+10d}')
for label, values in [('Permissions added', q-p), ('Permissions removed', p-q),
                      ('Entries added', b.keys()-a.keys()), ('Entries removed', a.keys()-b.keys()),
                      ('Entries changed', {k for k in a.keys() & b.keys() if a[k]!=b[k]})]:
    print(f'{label}: {len(values)}')
    for item in sorted(values):
        print(' ', json.dumps(item, ensure_ascii=False))
PY
