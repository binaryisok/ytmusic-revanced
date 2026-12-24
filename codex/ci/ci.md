# Device gate review

Place ci.yml at .github/workflows/ci.yml and the three executable scripts under scripts/. Keep the existing build.sh. Require **gate** for merging. This is a local dry review with synthetic tests. I did not run hosted Actions, boot an emulator or install on a OnePlus. No device pass is claimed.

## ARM runner limitation

The API 34 ARM guest is listed. The Linux emulator **host** remains unresolved. Both Linux downloads in the SDK index were x64. On ubuntu-24.04-arm the workflow accepts a native Linux ARM64 ZIP containing emulator/emulator through repository variables LINUX_ARM64_EMULATOR_URL and LINUX_ARM64_EMULATOR_SHA256. It verifies the archive before extraction, uses Ubuntu adb and checks the executable before launch. I found no verified native archive. Without a compatible host executable expect the ARM job to fail. The x86 job can still try the exact phone build when Android advertises arm64-v8a. Translation and successful launch are unverified. If neither route works, expect red.

## Job walk-through

1. **verify** fetches full history and scans HEAD plus every reachable commit outside the push or PR base. Missing or zero base means all reachable commits. A shallow checkout or unresolved base fails. NUL-delimited tree records preserve whitespace and newlines. The four suffixes are case-insensitive. The decimal threshold is strictly greater than 5,000,000 bytes. A small renamed binary can escape this name and size policy.
2. **build** requires verify. The optional x86 fetch goes to incoming-x86.apk to avoid copying a file onto itself. The existing Java 21 build must sign successfully. Missing signing secrets can block PRs. Explicit arm64 and universal labels prevent the v8a suffix from silently skipping patch-result verification. Missing required files, failed verification or a wrong package stop the build. Signed outputs, reports and checksums are selected for upload. Build has no proof output.
3. **device-test** checks the downloaded hashes, stages checksum-pinned MicroG-RE 7.6.2 in runner temp and prefers universal on x86_64. The fallback requires arm64-v8a in the guest ABI list. An incompatible device, failed dependency install or failed app install cannot produce proof.
4. **device-test-arm64** uses ubuntu-24.04-arm, API 34 google_apis and arm64-v8a. It requires the exact signed phone path and arm64-v8a first in the ABI list. It shares the same device script and success condition as x86.
5. **measure** is advisory to preserve the requested OR gate. It compares matching arm64 APKs on the x86 guest and may fail if translation is unavailable. It checks installs and launches, counts service, receiver and provider declarations separately in r34 aapt2 XML tree dumps, and writes stock, patched and patched-minus-stock values to measurements.json and numbers.md. The installed size sums package APK files only. Restricted CPU or size data and unavailable PSS are null or n/a. No measurement output can satisfy the gate.
6. **gate** runs even after skipped or failed dependencies. Both verify and build must succeed. Device job failures are tolerated individually so one unavailable architecture cannot veto the other. The gate consumes explicit proof outputs. Each requires a successful emulator step and a fresh marker created by shell `&&` after device-test.sh exits successfully. A skipped job or tolerated failure with no marker supplies no proof. A universal-only pass proves that artifact alone. Check the evidence SHA before claiming the phone build was tested.

The workflow sets contents read permission and uses major action versions. Each device test force-stops the package and clears logs before launch. It allows 120 seconds for launcher status, exact window ownership, first screenshot and a second focus and frame check after three seconds. Boot and cleanup have separate limits. The PNG reader uses Python and zlib, verifies CRCs and reconstructs filters 0–4 for 8-bit RGB/RGBA. It rejects uniform RGB even when alpha varies. The first sample is the first captured focused screen. System bars or a splash can make a blank app look nonuniform. The test does not establish playback or sign-in.

The exit trap attempts fresh logcat, screenshot, package and activity dumps before emulator teardown even on install failure. Empty required final evidence blocks success. Fatal exceptions and force-finishing messages anywhere in the cleared logs are conservative failures, including unrelated processes. ANR detection targets the package and its subprocesses. Both evidence uploads run with always(). A host failure before adb connects cannot yield device dumps. An upload failure after proof can leave evidence unavailable.

## Checks and selected command output

I read the four source files via raw GitHub GETs. No APKMirror retest was made. Earlier host probes of emulator3.xml, AOSP android/docs/LINUX_AARCH64.md and the CI branch status URL returned `curl: (22) The requested URL returned error: 404`.

Temporary tools and synthetic fixtures were staged in .check under this output directory. Initial checks returned `ModuleNotFoundError: No module named 'yaml'` and `shellcheck missing`. ShellCheck initially reported `SC2016 (info): Expressions don't expand in single quotes` for intentional Android-side expansion, now documented inline. Actionlint reported `SC2211:warning:5:3: This is a glob used as a command name` and `SC2129:style:3:1: Consider using { cmd1; cmd2; } >> file instead of individual redirects`. The workflow now uses an array and a grouped redirect.

```text
$ python3 -m pip install --disable-pip-version-check --no-cache-dir --target .check pyyaml shellcheck-py
Successfully installed pyyaml-6.0.5 shellcheck-py-0.12.0.1
export PYTHONPATH=$PWD/.check PATH=$PWD/.check/bin:$PWD/.check:$PATH
base=https://raw.githubusercontent.com/binaryisok/ytmusic-revanced/876afb7ab535416d2d81d4a96dd6a1841e910ba3
for f in .github/workflows/ci.yml scripts/{device-test,measure,build,verify}.sh; do echo "$f"; curl -fsSL "$base/$f" | grep -E 'No universal APK|grep -q "FATAL|components\(\)|local res=|cp "\$BASE_X86_64_FILE"|record .* arm64 |label=\$\(basename|if \[ -n "\$RES"'; done
.github/workflows/ci.yml
            label=$(basename "$apk" .apk | sed 's/.*-//')
            echo "::error::No universal APK: the stock x86_64 base could not be fetched, so nothing can install on the x86_64 emulator."
scripts/device-test.sh
  if adb logcat -d 2>/dev/null | grep -q "FATAL EXCEPTION"; then break; fi
if grep -q "FATAL EXCEPTION" "$ARTIFACTS/logcat.txt"; then
scripts/measure.sh
components() { adb shell dumpsys package "$1" | grep -cE '^\s+(Service|Receiver|Provider)\b' ; }
scripts/build.sh
  local res="$OUT/patch-result-$label.json"
      record "$OUT/ytmusic-morphe-${BASE_VERSION}-arm64-v8a.apk" arm64 "$WORK/base-arm64.apk"
        cp "$BASE_X86_64_FILE" "$WORK/base-x86_64.apk"
scripts/verify.sh
if [ -n "$RES" ] && [ -f "$RES" ]; then
curl -fsSL https://dl.google.com/android/repository/sys-img/google_apis/sys-img2-3.xml | grep 'path="system-images;android-34;google_apis;arm64-v8a"'
  <remotePackage path="system-images;android-34;google_apis;arm64-v8a">
curl -fsSL https://dl.google.com/android/repository/repository2-3.xml | grep -E 'url>emulator-linux'
          <url>emulator-linux_x64-17302827.zip</url>
          <url>emulator-linux_x64-16970787.zip</url>
for n in 17302827 16970787; do curl -sIL https://dl.google.com/android/repository/emulator-linux_aarch64-$n.zip | grep '^HTTP'; done
HTTP/2 404 
HTTP/2 404 
curl -fsSL https://api.github.com/repos/MorpheApp/MicroG-RE/releases/tags/7.6.2 | python3 -c 'import json,sys; print([(i["name"],i["digest"]) for i in json.load(sys.stdin)["assets"] if i["name"]=="microg-7.6.2.apk"])'
[('microg-7.6.2.apk', 'sha256:98a720b1cea6e1b507b2de634627be574993c3b92ec13bcaa411346678ea73a6')]
python3 -c 'import yaml,sys; f="ci.yml"; yaml.safe_load(open(f)); print("parsed", f)'
parsed ci.yml
for f in *.sh; do bash -n "$f" && echo "$f OK"; done
device-test.sh OK
measure.sh OK
verify-no-binaries.sh OK
shellcheck *.sh && echo 'shellcheck OK'
shellcheck OK
.check/actionlint ci.yml && echo 'actionlint OK'
actionlint OK
# Local Git fixture with a clean commit, synthetic five-byte suffix files and a large file, then deletion
(script=$PWD/verify-no-binaries.sh; cd .check/fixture; "$script" HEAD~2 || echo "rejection exit=$?")
0f6ed495fa0244515bc8c71e05a0ac25715d9506 rejected 'large' (5000001 bytes)
0f6ed495fa0244515bc8c71e05a0ac25715d9506 rejected 'test.APK' (5 bytes)
0f6ed495fa0244515bc8c71e05a0ac25715d9506 rejected 'test.apkm' (5 bytes)
0f6ed495fa0244515bc8c71e05a0ac25715d9506 rejected 'test.jar' (5 bytes)
0f6ed495fa0244515bc8c71e05a0ac25715d9506 rejected 'test.mpp' (5 bytes)
rejection exit=1
# Fake adb and aapt2, empty placeholders, sleep disabled for the second measurement run
cat .check/metrics2/numbers.md
# Device measurements

| Metric | Stock | Patched | Patched minus stock |
|---|---:|---:|---:|
| apk_bytes | 0 | 0 | 0 |
| services | 1 | 2 | 1 |
| receivers | 1 | 1 | 0 |
| providers | 2 | 2 | 0 |
| cold_start_ms | 123 | 123 | 0 |
| pss_kb_20s | 456 | 456 | 0 |
| idle_ticks_30s | n/a | n/a | n/a |
| installed_apk_bytes | 1234 | 1234 | 0 |
python3 -c 'import json;print(json.load(open(".check/metrics2/measurements.json"))["patched_minus_stock"])'
{'apk_bytes': 0, 'services': 1, 'receivers': 0, 'providers': 0, 'cold_start_ms': 0, 'pss_kb_20s': 0, 'idle_ticks_30s': None, 'installed_apk_bytes': 0}
# Gate shell truth table plus fake adb and generated PNGs. Also assert four nonempty final diagnostics per case.
PRIMARY_ABI=arm64-v8a REQUIRED_ABI=arm64-v8a python3 .check/test.py
gate cases passed: 16
install 1 Failure
blank 1 uniform frame: .check/run17/screen-first.png
FATAL EXCEPTION 1 launch failed: FATAL EXCEPTION
Force finishing 1 launch failed: Force finishing
ANR in app.morphe.android.apps.youtube.music 1 launch failed: ANR in app.morphe.android.apps.youtube.music
normal 0 nonuniform: .check/run21/screen-settled.png
```

The first measurement fixture checked argument four instead of five and printed `| services | 1 | 1 | 0 |`. With the mock corrected, the second run used the command below. The table and parsed JSON above come from that run.

```bash
PYTHONPATH=$PWD/.check PATH="$PWD/.check:$PATH" ARTIFACTS=.check/metrics2 ./measure.sh .check/stock .check/patched stock patched
```

The temporary test harness used the workflow's actual gate shell. Its assertions follow.

```python
jobs=yaml.safe_load(open('ci.yml'))['jobs']
n=0
for v,b,x,a in itertools.product(['failure','success'],['skipped','success'],['','passed'],['','passed']):
    rc=sp.run(['bash','-ec',jobs['gate']['steps'][0]['run']],env=dict(os.environ,VERIFIED=v,BUILT=b,X86=x,ARM=a),stdout=sp.DEVNULL).returncode
    assert (rc==0)==(v==b=='success' and bool(x or a))
    n+=1
print('gate cases passed:',n,flush=True)
for mode in ['install','blank','FATAL EXCEPTION','Force finishing','ANR in app.morphe.android.apps.youtube.music','normal']:
    d='.check/run'+str(n)
    n+=1
    r=sp.run(['./device-test.sh','.check/color'],env=dict(os.environ,MODE=mode,ARTIFACTS=d),capture_output=True,text=True)
    assert (r.returncode==0)==(mode=='normal'),r
    for f in ('package.txt','activity.txt','screen-final.png','logcat-final.txt'):
        assert (P(d)/f).stat().st_size>0
    print(mode, r.returncode, (r.stderr or r.stdout).strip().splitlines()[-1],flush=True)
```
