#!/usr/bin/env bash
# Optional argument is the last trusted commit. Always inspect the final tree.
set -euo pipefail
python3 - "${1:-}" <<'PY'
import os, subprocess, sys

def git(*args):
    return subprocess.check_output(['git', *args])

base = sys.argv[1]
if base and set(base) != {'0'}:
    base = git('rev-parse', '--verify', '--end-of-options', base+'^{commit}').strip().decode()
else:
    base = ''
if git('rev-parse', '--is-shallow-repository').strip() != b'false':
    sys.exit('incomplete history')
commits = git('rev-list', 'HEAD', *(['^'+base] if base else [])).decode().split()
bad = False
for rev in dict.fromkeys(['HEAD', *commits]):
    for entry in git('ls-tree', '-rlz', '--full-tree', rev).split(b'\0'):
        if not entry:
            continue
        meta, name = entry.split(b'\t', 1)
        mode, kind, oid, size = meta.split()
        if name.lower().endswith((b'.apk', b'.apkm', b'.jar', b'.mpp')) or (
                kind == b'blob' and int(size) > 5_000_000):
            print(f'{rev} rejected {os.fsdecode(name)!r} ({size.decode()} bytes)')
            bad = True
if bad:
    sys.exit(1)
print(f'clean HEAD and {len(commits)} commits')
PY
