#!/usr/bin/env python3
"""Merge the native libraries of extra per-ABI APKs into one base APK.

All inputs must be the same app build (same versionName/versionCode family); only
lib/<abi>/ entries are taken from the extras. Existing entries always win, so the
base APK's manifest, resources and signature-relevant data stay untouched.
"""
import sys, zipfile, shutil, os

def main(base, extras, out):
    with zipfile.ZipFile(base) as z:
        names = set(z.namelist())
        added = []
        with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED, compresslevel=6) as o:
            for item in z.infolist():
                data = z.read(item.filename)
                zi = zipfile.ZipInfo(item.filename, date_time=item.date_time)
                zi.compress_type = item.compress_type
                zi.external_attr = item.external_attr
                o.writestr(zi, data)
            for extra in extras:
                with zipfile.ZipFile(extra) as e:
                    for item in e.infolist():
                        n = item.filename
                        if not n.startswith("lib/"):
                            continue
                        if n in names:
                            continue
                        zi = zipfile.ZipInfo(n, date_time=item.date_time)
                        zi.compress_type = zipfile.ZIP_STORED  # native libs stay stored; zipalign -p aligns them
                        zi.external_attr = item.external_attr
                        o.writestr(zi, e.read(n))
                        names.add(n)
                        added.append(n)
    print(f"merged {len(added)} native lib entries into {out}")
    for n in added[:5]:
        print("  +", n)
    if len(added) > 5:
        print(f"  ... {len(added)-5} more")

if __name__ == "__main__":
    if len(sys.argv) < 4:
        sys.exit("usage: merge-universal.py BASE.apk OUT.apk EXTRA.apk [EXTRA.apk...]")
    main(sys.argv[1], sys.argv[3:], sys.argv[2])
