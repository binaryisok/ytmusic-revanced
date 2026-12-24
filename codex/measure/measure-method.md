# Comparing two APKs

## Run

Use Bash and Python 3.9+ with the standard library. Keep the two scripts together. Each successful run replaces measurements.json and numbers.md under ARTIFACTS (default current directory). Use separate fresh directories so a failed run cannot leave a previous result looking current.

```bash
ARTIFACTS=static ./measure.sh --static "$STOCK_APK" "$PATCHED_APK"
ARTIFACTS=device ./measure.sh "$STOCK_APK" "$PATCHED_APK" \
  com.google.android.apps.youtube.music app.morphe.android.apps.youtube.music
```

For device mode use an authorized, booted, unlocked Android 11+ test device compatible with both APKs, with MicroG-RE 7.6.2 already present. Set ANDROID_SERIAL when several devices are connected. Put adb and build-tools r34 aapt2 on PATH or set ADB and AAPT2 to executable paths. Use a disposable test profile. The script runs `adb install -r -g` on both APKs, granting runtime permissions and retaining existing data. It force-stops the apps and leaves them installed. Use comparable fresh state, network, screen and animation settings. Record device, OS, ABI, build hashes and conditions alongside CI results. An arm64-only APK needs arm64 support even if the other APK is universal.

The numeric delta is patched minus stock. Use docs/numbers.md as the device table template. Both modes use the same table renderer and JSON rows. A failed command or missing sample should be investigated before publishing. See stderr for device commands and launch responses.

## What the rows mean

* APK bytes count the complete local file. Installed bytes sum `du -sk` allocation times 1024 for each APK returned by `pm path`, including splits. This excludes separate optimized code, extracted libraries, data, caches and companion apps. Filesystem allocation can differ from file length.
* Cold start is the median of three launcher `am start -W` TotalTime values after force-stop and a two-second pause each time. Stock runs first. The three observations are in the report. Process restart leaves OS caches warm. A successful timing alone cannot establish that the intended screen loaded or playback worked.
* After 20 seconds on the third launch, count processes matching the package or its colon suffixes in ps. Sum per-PID dumpsys meminfo TOTAL PSS (older TOTAL first column as fallback) in KiB. Shared pages contribute proportionally. This snapshot misses unrelated names and external services and cannot establish peak memory or leaks.
* Leave the app foregrounded and untouched. Sum changes in /proc/PID/stat fields 14 and 15 across those processes around a 30-second sleep. Sampling adds overhead. The script checks PID and start time at sample boundaries, rejecting changed sets. Short-lived workers between snapshots may be missed. Restricted procfs access can prevent this measurement. Jiffies depend on clock tick rate. Emulator idle CPU cannot predict phone battery life.
* Count unique service, receiver and provider names under the corresponding package headings in `dumpsys package --all-components`. Compare with the local manifest and fail on disagreement. When a list is absent, use aapt2 dump xmltree declarations and log the fallback. Android's [package printer](https://github.com/aosp-mirror/platform_frameworks_base/blob/master/services/core/java/com/android/server/pm/Settings.java) prints flattened names without export flags. Count exported receivers from android:exported in the matching manifest, using intent-filter presence for an omitted attribute. Unresolved explicit values fail the run. These are declarations, including potentially disabled components. Runtime registrations, permissions, actual reachability and activity are outside the counts.
* Static mode inflates every ZIP member for CRC checking in memory. It sums uncompressed .dex files, lib/ABI/*.so files and resources.arsc plus res/ files, assigning DEX first. Assets and other files can fall outside these categories. Entry count includes directory records. The ten largest files are ranked by uncompressed length with filename tie-breaking. Rank deltas compare positions, potentially different files. Only shared ranks get numeric JSON rows. Compression and alignment prevent direct comparison of these sums with APK length. Static results establish neither launch nor runtime behavior.

## Evidence from this sandbox

No device run or patched build was performed. The root numbers.md and measurements.json are a stock-against-itself smoke test. Both columns use the same downloaded bytes. Zero differences carry no evidence of patch impact. A dash in both positions reuses the same in-memory buffer. The full command output is in numbers.md.

```bash
set -o pipefail
curl -fsSL 'https://archive.org/download/jhc-apks/apks/com.google.android.apps.youtube.music/com.google.android.apps.youtube.music-9.35.54-arm64-v8a.apk' | python3 measure-static.py - -
```

Selected environment and repository checks follow.

```text
$ java -XX:-UsePerfData -version
openjdk version "21.0.12.1" 2026-08-18
$ df -h .
Filesystem      Size  Used Avail Use% Mounted on
/dev/vdb         20G   20G  188M 100% /data
$ command -v adb || echo 'adb absent'
adb absent
$ which aapt2 || echo 'aapt2 absent'
aapt2 absent
$ curl -fsSL https://raw.githubusercontent.com/binaryisok/ytmusic-revanced/HEAD/README.md | head -80
# ytmusic-revanced
$ curl -fsSL https://raw.githubusercontent.com/binaryisok/ytmusic-revanced/HEAD/.github/workflows/measure.yml
curl: (22) The requested URL returned error: 404
$ curl -fsSL https://raw.githubusercontent.com/binaryisok/ytmusic-revanced/HEAD/.github/workflows/ci.yml | grep -iE 'measure|adb|install'
            ARTIFACTS=measurements scripts/measure.sh work/base-arm64.apk "$f" "$STOCK_PKG" "$PATCHED_PKG"
$ cat /sys/fs/cgroup/memory.max
cat: /sys/fs/cgroup/memory.max: No such file or directory
$ curl -fsSL https://raw.githubusercontent.com/aosp-mirror/platform_frameworks_base/master/tools/aapt2/dump/DumpXmlTree.cpp | head -120
curl: (22) The requested URL returned error: 404
$ curl -fsSL https://raw.githubusercontent.com/aosp-mirror/platform_frameworks_base/master/services/core/java/com/android/server/pm/Settings.java | grep -A20 -E 'if \(dumpAllComponents|if \(allComponents|"(Receivers|receivers):"'
            pw.println(component.getComponentName().flattenToShortString());
```

With only 188 MB free, I used the permitted smoke test. The missing standalone workflow was superseded for this inspection by the measurement job in ci.yml. The optional memory limit and XML source lookups yielded no data.

## Reproduce the checks

The following synthetic test exercises parsing and arithmetic without adb, sleeping, or creating APKs. It cannot verify a particular device's output format.

```bash
set -e
bash -n measure.sh
python3 - <<'PY'
from pathlib import Path
import runpy, json
from unittest.mock import patch
src = Path("measure.sh").read_text().split("<<'PY'\n")[1].rsplit("\nPY",1)[0]
compile(src,"device","exec")
compile(Path("measure-static.py").read_text(),"static","exec")
print("Bash syntax and both Python compilations passed")
m = runpy.run_path("measure-static.py")
rows = json.loads(Path("measurements.json").read_text())
assert set(rows) == set(m["STATIC"]) | {f"largest_{i:02}_bytes" for i in range(1,11)}
for r in rows.values():
    assert set(r)=={"stock","patched","delta","unit"} and isinstance(r["unit"],str)
    assert all(type(r[k]) is int for k in ("stock","patched","delta"))
    assert r["patched"]-r["stock"]==r["delta"]==0
assert rows["apk_bytes"]["stock"]==71412054
md = Path("numbers.md").read_text()
assert md.count("23166b0b6356bfd105db1174dc3f87a3f9f8b6c21a32946acb5fc84106095d6f")==2
assert m["table"]({k:v["unit"] for k,v in rows.items()},rows) in md
print("15 numeric rows passed schema, delta, digest and Markdown checks")
ns={"__name__":"test"}
with patch("sys.argv",["-","measure-static.py","measure.sh","measure.sh","x.a","x.b"]):
    exec(src.split("if len(set(packages))")[0],ns)
ns["run"]=lambda *args: """E: manifest
  A: package="x.a"
  E: application
    E: receiver
      A: android:exported(0x01010010)=false
      E: intent-filter
    E: receiver
      A: android:exported(0x01010010)=true
    E: service
    E: provider"""
times=iter([310,100,210])
ticks=iter([1,2,4,5,11,14])
def fake(*args):
    if args[:2]==("am","start"):
        return f"Status: ok\nLaunchState: COLD\nTotalTime: {next(times)}"
    if args[0]=="cat":
        return "1 (x y) S "+"0 "*10+str(next(ticks))+" 2 "+"0 "*6+"100"
    return {"pm":"package:/base\npackage:/split","du":"4 file",
            "cmd":"x.a/.Main","am":"","ps":"1 x.a\n2 x.a:worker\n3 x.ax",
            "dumpsys": "TOTAL PSS: 123" if args[1]=="meminfo" else
            "Package [x.a]\n  receivers:\n    x.a/.R\n    x.a/.S\n  services:\n    x.a/.A\n  providers:\n    x.a/.P"}[args[0]]
ns["shell"]=fake
with patch("time.sleep"):
    data,_=ns["measure"](Path("measure.sh"),"x.a",ns["manifest"]("dummy","x.a"))
assert data==dict(apk_bytes=Path("measure.sh").stat().st_size, installed_bytes=8192,
                  cold_start_ms=210,pss_kib=246,process_count=2,idle_cpu_jiffies=16,
                  receivers=2,services=1,providers=1,exported_receivers=1)
assert set(data)==set(m["DEVICE"])
print("Synthetic device sample passed all 10 metrics")
PY
```

Observed output

```text
Status: ok
LaunchState: COLD
TotalTime: 310
Status: ok
LaunchState: COLD
TotalTime: 100
Status: ok
LaunchState: COLD
TotalTime: 210
Bash syntax and both Python compilations passed
15 numeric rows passed schema, delta, digest and Markdown checks
Synthetic device sample passed all 10 metrics
```
