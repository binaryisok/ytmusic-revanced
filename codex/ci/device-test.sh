#!/usr/bin/env bash
set -euo pipefail
apk=${1:?usage: device-test.sh APK [PACKAGE]}
pkg=${2:-app.morphe.android.apps.youtube.music}
dir=${ARTIFACTS:-artifacts}
mkdir -p "$dir"
collect() {
  local status=$?
  trap - EXIT
  set +e
  timeout 12 adb logcat -b all -d > "$dir/logcat-final.txt"
  timeout 12 adb exec-out screencap -p > "$dir/screen-final.png"
  timeout 20 adb shell dumpsys package "$pkg" > "$dir/package.txt"
  timeout 20 adb shell dumpsys activity > "$dir/activity.txt"
  if (( status == 0 )); then
    for f in logcat-final.txt screen-final.png package.txt activity.txt; do
      [[ -s "$dir/$f" ]] || status=1
    done
    check_log "$dir/logcat-final.txt" || status=1
  fi
  exit "$status"
}
check_log() {
  python3 - "$1" "$pkg" <<'PY'
import re, sys
log = open(sys.argv[1], errors='replace').read()
if not log.strip():
    sys.exit('empty logcat')
error = re.search(r'FATAL EXCEPTION|Force finishing|ANR in '+re.escape(sys.argv[2])+r'(?![\w.])', log)
if error:
    sys.exit('launch failed: '+error.group())
PY
}
trap collect EXIT
timeout 30 adb wait-for-device
# shellcheck disable=SC2016 # getprop runs on Android
timeout 120 adb shell 'until [ "$(getprop sys.boot_completed)" = 1 ]; do sleep 2; done'
abis=$(adb shell getprop ro.product.cpu.abilist | tr -d '\r')
echo "$abis" | tee "$dir/abis.txt"
if [[ -n ${PRIMARY_ABI:-} ]]; then
  [[ ${abis%%,*} == "$PRIMARY_ABI" ]] || { echo "wrong primary ABI"; exit 1; }
fi
if [[ -n ${REQUIRED_ABI:-} ]]; then
  [[ ,$abis, == *",$REQUIRED_ABI,"* ]] || { echo "missing ABI $REQUIRED_ABI"; exit 1; }
fi
if [[ -n ${MICROG_APK:-} ]]; then
  timeout 90 adb install -r -g "$MICROG_APK" | tee "$dir/microg.txt"
  grep -qx 'Success' "$dir/microg.txt"
fi
sha256sum "$apk" | tee "$dir/sha256.txt"
timeout 90 adb install -r -g "$apk" | tee "$dir/install.txt"
grep -qx 'Success' "$dir/install.txt"
adb shell pm path "$pkg" | grep '^package:'
adb shell am force-stop "$pkg"
adb logcat -b all -c
# Bound the complete launch and focus loop, including blocked adb commands.
timeout 120 python3 -u - "$pkg" "$dir" <<'PY'
import pathlib, re, subprocess, sys, time
pkg, root = sys.argv[1], pathlib.Path(sys.argv[2])
def adb(file, *args):
    with (root/file).open('wb') as out:
        subprocess.run(['adb', *args], stdout=out, check=True)
    return (root/file).read_bytes()

start = adb('am-start.txt','shell','am','start','-W','-a','android.intent.action.MAIN',
            '-c','android.intent.category.LAUNCHER','-p',pkg)
if not re.search(rb'^Status:\s*ok\s*$', start, re.M):
    sys.exit('launcher failed')
def focused():
    window = adb('window.txt','shell','dumpsys','window')
    return re.search(rb'mCurrentFocus=Window\{[^\n}]*\s'+re.escape(pkg.encode())+rb'/', window)

while not focused():
    time.sleep(1)
adb('screen-first.png','exec-out','screencap','-p')
time.sleep(3)
if not focused():
    sys.exit('lost app focus')
adb('screen-settled.png','exec-out','screencap','-p')
adb('logcat.txt','logcat','-b','all','-d')
PY
check_log "$dir/logcat.txt"
python3 - "$dir/screen-first.png" "$dir/screen-settled.png" <<'PY'
import sys, zlib
def check(path):
    data = open(path,'rb').read()
    if data[:8] != b'\x89PNG\r\n\x1a\n':
        sys.exit('invalid screenshot')
    pos, packed = 8, bytearray()
    while True:
        n = int.from_bytes(data[pos:pos+4], 'big')
        tag = data[pos+4:pos+8]
        block = data[pos+8:pos+8+n]
        pos += 12+n
        if pos > len(data) or zlib.crc32(tag+block) != int.from_bytes(data[pos-4:pos], 'big'):
            sys.exit('broken PNG chunk')
        if tag == b'IHDR':
            w, h = (int.from_bytes(block[i:i+4], 'big') for i in (0,4))
            channels = {2:3, 6:4}[block[9]]
            if block[8] != 8 or block[10:] != bytes(3) or min(w,h) < 1:
                sys.exit('unsupported PNG')
        elif tag == b'IDAT':
            packed.extend(block)
        elif tag == b'IEND':
            break
    raw = zlib.decompress(packed)
    stride = w*channels
    if len(raw) != h*(stride+1):
        sys.exit('bad PNG dimensions')
    prev = bytearray(stride)
    first = None
    varied = False
    for y in range(h):
        off = y*(stride+1)
        mode = raw[off]
        row = bytearray(raw[off+1:off+1+stride])
        if mode > 4:
            sys.exit('bad PNG filter')
        # Until the first different pixel, reconstruct each byte per PNG spec.
        if varied:
            continue
        for i in range(stride):
            a = row[i-channels] if i >= channels else 0
            b = prev[i]
            c = prev[i-channels] if i >= channels else 0
            if mode == 4:
                p = a+b-c
                pred = min((a,b,c), key=lambda v: abs(p-v))
            else:
                pred = (0,a,b,(a+b)//2)[mode]
            row[i] = (row[i]+pred) & 255
            if i % channels == 2:
                rgb = row[i-2:i+1]
                if first is None:
                    first = rgb
                elif first != rgb:
                    varied = True
                    break
        prev = row
    if not varied:
        sys.exit('uniform frame: '+path)
    print('nonuniform:',path)
for path in sys.argv[1:]:
    check(path)
PY
