#!/usr/bin/env python3
"""Compare APKs without extracting files to disk. A dash reads stdin once."""
import argparse
import hashlib
import io
import json
import os
from pathlib import Path
import re
import sys
import zipfile

STATIC = dict(apk_bytes="bytes", dex_bytes="bytes", native_lib_bytes="bytes",
              resource_bytes="bytes", entry_count="entries")
DEVICE = dict(apk_bytes="bytes", installed_bytes="bytes", cold_start_ms="ms",
              pss_kib="KiB", idle_cpu_jiffies="jiffies/30s", process_count="processes",
              services="components", receivers="components", providers="components",
              exported_receivers="components")


def table(units, rows):
    lines = ["| Metric | Stock | Patched | Delta | Unit |", "|---|---:|---:|---:|---|"]
    for key, unit in units.items():
        values = [str(rows.get(key, {}).get(k, "—")) for k in ("stock", "patched", "delta")]
        lines.append(" | ".join(["| " + key, *values, unit + " |"]))
    return "\n".join(lines)


def report(title, units, pair, notes):
    rows = {}
    for key, unit in units.items():
        a, b = [item[key] for item in pair]
        if any(type(x) is not int or x < 0 for x in (a, b)):
            raise ValueError(key)
        rows[key] = dict(stock=a, patched=b, delta=b-a, unit=unit)
    out = Path(os.getenv("ARTIFACTS") or ".")
    out.mkdir(parents=True, exist_ok=True)
    md = f"# {title}\n\n{table(units, rows)}\n\n{notes}\n"
    (out / "measurements.json").write_text(json.dumps(rows, indent=2)+"\n")
    (out / "numbers.md").write_text(md, encoding="utf-8")
    print(md)


def inspect(path):
    digest = hashlib.sha256()
    with (io.BytesIO(path) if isinstance(path, bytes) else open(path, "rb")) as f:
        for chunk in iter(lambda: f.read(1048576), b""):
            digest.update(chunk)
        size = f.tell()
        with zipfile.ZipFile(f) as z:
            entries = z.infolist()
            if "AndroidManifest.xml" not in z.namelist():
                raise ValueError("Missing AndroidManifest.xml")
            bad = z.testzip()
            if bad is not None:
                raise ValueError(f"CRC failure: {bad}")
    stats = dict.fromkeys(STATIC, 0)
    stats.update(apk_bytes=size, entry_count=len(entries))
    for e in entries:
        name = e.filename
        if name.endswith(".dex"):
            stats["dex_bytes"] += e.file_size
        elif re.fullmatch(r"lib/[^/]+/[^/]+\.so", name):
            stats["native_lib_bytes"] += e.file_size
        elif name == "resources.arsc" or name.startswith("res/"):
            stats["resource_bytes"] += e.file_size
    top = sorted((e for e in entries if not e.is_dir()),
                 key=lambda e: (-e.file_size, e.filename))[:10]
    return stats, top, digest.hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("stock")
    parser.add_argument("patched")
    args = parser.parse_args()
    stdin = sys.stdin.buffer.read() if "-" in vars(args).values() else None
    pair, tops, hashes = zip(*(inspect(stdin if p == "-" else p)
                               for p in (args.stock, args.patched)))
    units = STATIC.copy()
    lines = [f"{side} SHA-256 `{h}`\n" for side, h in zip(("Stock","Patched"), hashes)]
    lines += ["## Largest files by uncompressed size", "",
              "| Rank | Stock entry | Bytes | Patched entry | Bytes |", "|---:|---|---:|---|---:|"]
    for i in range(max(map(len, tops))):
        key = f"largest_{i+1:02}_bytes"
        cells = []
        for stats, top in zip(pair, tops):
            if i < len(top):
                entry = top[i]
                stats[key] = entry.file_size
                name = entry.filename.replace("|", "&#124;").replace("`", "&#96;").replace("\n"," ")
                cells.append(f"`{name}` | {entry.file_size}")
            else:
                cells.append("— | —")
        if all(key in stats for stats in pair):
            units[key] = "bytes"
        lines.append(f"| {i+1} | " + " | ".join(cells) + " |")
    title = "Static APK comparison"
    if hashes[0] == hashes[1]:
        title += " — identical inputs (smoke test only)"
    report(title, units, pair, "\n".join(lines))


if __name__ == "__main__":
    main()
