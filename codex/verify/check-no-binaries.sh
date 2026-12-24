#!/usr/bin/env bash
set -euo pipefail
[[ $# -le 1 ]] || { echo "Usage: $0 [TREE]" >&2; exit 2; }
python3 - "${1:-.}" <<'PY'
import os, stat, sys
from pathlib import Path

def fail(error):
    raise error

count = 0
blocked = {'.apk', '.apkm', '.jar', '.mpp', '.keystore', '.jks', '.bks', '.p12', '.pfx', '.pkcs12'}
for root, dirs, names in os.walk(sys.argv[1], onerror=fail):
    dirs[:] = [d for d in dirs if d != '.git']
    for name in names:
        path = Path(root, name)
        info = path.lstat()
        lower = name.lower()
        if lower == 'keystore' or lower.endswith(tuple(blocked)):
            print(f'Forbidden file: {str(path)!r}')
            count += 1
        elif stat.S_ISREG(info.st_mode) and info.st_size > 5_000_000:
            print(f'Oversize ({info.st_size} bytes): {str(path)!r}')
            count += 1
print(f'Violations: {count}')
sys.exit(int(count != 0))
PY
