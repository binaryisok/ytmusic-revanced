#!/usr/bin/env bash
set -euo pipefail
helper="$(dirname "$0")/measure-static.py"
if [[ ${1:-} == --static ]]; then
    shift
    exec python3 "$helper" "$@"
fi
if [[ $# != 4 ]]; then
    echo "Usage: $0 STOCK_APK PATCHED_APK STOCK_PKG PATCHED_PKG | --static STOCK_APK PATCHED_APK" >&2
    exit 2
fi
exec python3 - "$helper" "$@" <<'PY'
import os
from pathlib import Path
import re
import runpy
import shlex
import subprocess
import sys
import time
from statistics import median

shared = runpy.run_path(sys.argv[1])
apks = [Path(p).resolve(strict=True) for p in sys.argv[2:4]]
packages = sys.argv[4:]
adb = os.getenv("ADB", "adb")


def run(*args):
    print("+", shlex.join(map(str, args)), file=sys.stderr)
    result = subprocess.run(args, stdout=subprocess.PIPE, text=True, timeout=180)
    if result.returncode:
        raise RuntimeError(result.stdout or f"exit {result.returncode}")
    return result.stdout


def shell(*args):
    return run(adb, "shell", shlex.join(args))


def manifest(apk, pkg):
    tree = run(os.getenv("AAPT2", "aapt2"), "dump", "xmltree", apk, "--file", "AndroidManifest.xml")
    if not re.search(r'(?m)^\s*A: package="' + re.escape(pkg) + '"', tree):
        raise ValueError(f"{apk} does not declare {pkg}")
    counts = dict(services=0, receivers=0, providers=0, exported_receivers=0)
    elements = list(re.finditer(r"(?m)^( *)E: ([\w-]+)", tree))
    for i, element in enumerate(elements):
        kind = element[2]
        if kind not in ("service", "receiver", "provider"):
            continue
        counts[kind+"s"] += 1
        if kind != "receiver":
            continue
        end = next((e.start() for e in elements[i+1:] if len(e[1]) <= len(element[1])), len(tree))
        block = tree[element.end():end]
        flag = re.search(r'A: (?:android:|http://schemas.android.com/apk/res/android:)?exported(?:\([^)]*\))?=(.*)', block)
        if flag:
            value = re.sub(r'^\(type 0x12\)', '', flag[1].strip()).strip()
            if value not in ("true", "false", "0x0", "0xffffffff", "0x1"):
                raise ValueError(f"Unknown exported value {value}")
            exported = value not in ("false", "0x0")
        else:
            exported = bool(re.search(r'E: intent-filter\b', block))
        counts["exported_receivers"] += int(exported)
    return counts


def components(pkg, declared):
    dump = shell("dumpsys", "package", "--all-components", pkg)
    if f"Package [{pkg}]" not in dump:
        dump = shell("dumpsys", "package", pkg)
    if f"Package [{pkg}]" not in dump:
        raise RuntimeError(dump[:500])
    counts = declared.copy()
    for key in ("services", "receivers", "providers"):
        section = re.search(r"(?m)^( *)" + key + r":[ \t]*$", dump)
        if not section:
            print(pkg, key, "using manifest", file=sys.stderr)
            continue
        names = set()
        for line in dump[section.end():].splitlines():
            if not line.strip():
                continue
            if len(line)-len(line.lstrip()) <= len(section[1]):
                break
            if line.strip().startswith(pkg+"/"):
                names.add(line.strip())
        if len(names) != declared[key]:
            raise ValueError(f"{pkg} {key}: dumpsys {len(names)}, manifest {declared[key]}")
        counts[key] = len(names)
    return counts


def snapshot(pkg):
    stats = {}
    for line in shell("ps", "-A", "-o", "PID,ARGS").splitlines():
        fields = line.split()
        if len(fields) < 2 or fields[1].split(":")[0] != pkg:
            continue
        pid = str(int(fields[0]))
        # The comm field in parentheses can contain spaces and closing parentheses.
        rest = shell("cat", f"/proc/{pid}/stat").rsplit(")", 1)[1].split()
        stats[(pid, rest[19])] = int(rest[11])+int(rest[12])
    if not stats:
        raise RuntimeError(f"No live processes for {pkg}")
    return stats


def measure(apk, pkg, declared):
    paths = [s[8:] for s in shell("pm", "path", pkg).splitlines() if s.startswith("package:")]
    if not paths:
        raise RuntimeError("No APK paths for "+pkg)
    data = components(pkg, declared)
    data.update(apk_bytes=apk.stat().st_size,
                installed_bytes=sum(int(shell("du", "-sk", p).split()[0])*1024 for p in paths))
    activity = shell("cmd", "package", "resolve-activity", "--brief", "-a",
                     "android.intent.action.MAIN", "-c", "android.intent.category.LAUNCHER",
                     "-p", pkg).strip().splitlines()[-1]
    if not activity.startswith(pkg+"/"):
        raise RuntimeError(activity)
    times = []
    for _ in range(3):
        shell("am", "force-stop", pkg)
        time.sleep(2)
        launch = shell("am", "start", "-W", "-a", "android.intent.action.MAIN",
                       "-c", "android.intent.category.LAUNCHER", "-n", activity)
        print(launch, file=sys.stderr)
        timing = re.search(r"(?m)^TotalTime:\s*(\d+)\s*$", launch)
        if not timing or not re.search(r"(?m)^Status: ok\s*$", launch) or re.search(
                r"(?m)^LaunchState: (?!COLD)", launch):
            raise RuntimeError("Invalid cold launch")
        times.append(int(timing[1]))
    data["cold_start_ms"] = median(times)
    time.sleep(20)
    pids = snapshot(pkg)
    pss = 0
    for pid, _ in pids:
        mem = shell("dumpsys", "meminfo", pid)
        total = re.search(r"TOTAL PSS:\s*([\d,]+)", mem)
        if not total:
            total = re.search(r"(?m)^[ \t]*TOTAL[ \t]+([\d,]+)[ \t]+\d+", mem)
        if not total:
            raise RuntimeError(mem[-500:])
        pss += int(total[1].replace(",", ""))
    before = snapshot(pkg)
    time.sleep(30)
    after = snapshot(pkg)
    if pids.keys() != before.keys() or before.keys() != after.keys():
        raise RuntimeError(f"{pkg} processes changed during sampling")
    data.update(pss_kib=pss, process_count=len(pids),
                idle_cpu_jiffies=sum(after.values())-sum(before.values()))
    shell("am", "force-stop", pkg)
    return data, times


if len(set(packages)) != 2 or not all(re.fullmatch(r"[\w.]+", p) for p in packages):
    raise ValueError("Supply two distinct package IDs")
declared = [manifest(a, p) for a, p in zip(apks, packages)]
for apk in apks:
    result = run(adb, "install", "-r", "-g", apk)
    if "Success" not in result:
        raise RuntimeError(result)
for pkg in packages:
    shell("am", "force-stop", pkg)
pair, runs = zip(*(measure(*args) for args in zip(apks, packages, declared)))
notes = "\n\n".join(f"`{p}` cold starts in ms {t}" for p,t in zip(packages, runs))
shared["report"]("Device comparison", shared["DEVICE"], pair, notes)
PY
