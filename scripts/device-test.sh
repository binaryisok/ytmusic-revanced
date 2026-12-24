#!/usr/bin/env bash
# Install a patched APK on a connected device/emulator, launch it, and prove three
# things: it installs, it reaches its first screen, and a patch is actually live.
# Writes screenshots, logcat and dumpsys output into $ARTIFACTS.
set -uo pipefail
APK=${1:-}
PKG=${2:-app.morphe.android.apps.youtube.music}
[ -n "$APK" ] && [ -s "$APK" ] || { echo "APK NOT FOUND: '$APK'"; echo "cwd=$(pwd)"; ls -l out 2>/dev/null || true; ls -l . 2>/dev/null | head -20; exit 1; }
STOCK_PKG=${STOCK_PKG:-com.google.android.apps.youtube.music}
ARTIFACTS=${ARTIFACTS:-artifacts}
TIMEOUT=${TIMEOUT:-180}
mkdir -p "$ARTIFACTS"

adb wait-for-device
adb shell 'while [ "$(getprop sys.boot_completed)" != "1" ]; do sleep 2; done'

echo "== device"
adb shell getprop ro.product.cpu.abilist | tee "$ARTIFACTS/abilist.txt"
adb shell getprop ro.build.version.release | tee -a "$ARTIFACTS/abilist.txt"

echo "== quiet period before install"
# Installing a 129 MB APK on a cold software-emulated device starves systemui.
# Let the freshly booted device settle first, with nothing installed yet.
sleep 75
adb shell dumpsys window 2>/dev/null | grep -E "mCurrentFocus" | head -1 | tee "$ARTIFACTS/focus-pre-install.txt" || true

echo "== install"
adb install -r -g "$APK" 2>&1 | tee "$ARTIFACTS/install.txt"
grep -q "Success" "$ARTIFACTS/install.txt" || { echo "INSTALL FAILED"; exit 1; }

echo "== state right after install, before launch (so a dialog here is not the app's fault)"
adb shell dumpsys window 2>/dev/null | grep -E "mCurrentFocus" | head -1 | tee "$ARTIFACTS/focus-post-install.txt" || true
adb exec-out screencap -p > "$ARTIFACTS/screen-00-post-install-pre-launch.png"
echo "captured screen-00-post-install-pre-launch.png"

echo "== package identity"
adb shell dumpsys package "$PKG" > "$ARTIFACTS/package.txt" 2>&1
grep -E "versionName|versionCode|pkg=" "$ARTIFACTS/package.txt" | head -5

echo "== patch liveness: the package name and versionCode are themselves patch output"
if ! grep -q "app.morphe.android.apps.youtube.music" "$ARTIFACTS/package.txt"; then
  echo "PATCH MARKER MISSING: package name was not renamed by the GmsCore support patch"; exit 1
fi
if ! grep -q "versionCode=2147483647" "$ARTIFACTS/package.txt"; then
  echo "NOTE: versionCode is not the patched maximum (Disable Play Store updates may be off)"
fi

echo "== settle"
# TCG emulators throw "System UI isn't responding" dialogs that sit on top of the
# app and would be captured instead of the app's own UI.
adb shell settings put global hide_error_dialogs 1 || true
adb shell settings put global window_animation_scale 0 || true
sleep 20

echo "== launch"
adb logcat -c
adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 > "$ARTIFACTS/monkey.txt" 2>&1
adb shell am start -W -n "$PKG/com.google.android.apps.youtube.music.activity.MusicActivity" > "$ARTIFACTS/am-start.txt" 2>&1 || true

dismiss_anr() { # clear a "System UI isn't responding" dialog if the slow emulator threw one
  for _ in 1 2 3 4 5; do
    if adb shell dumpsys window 2>/dev/null | grep -q "Application Not Responding"; then
      echo "dismissing an ANR dialog"
      adb shell input keyevent KEYCODE_BACK >/dev/null 2>&1 || true
      sleep 5
    else
      return 0
    fi
  done
}

ok=0
for i in $(seq 1 $((TIMEOUT/5))); do
  dismiss_anr
  focus=$(adb shell dumpsys window 2>/dev/null | grep -E 'mCurrentFocus' | head -1)
  if echo "$focus" | grep -q "$PKG" && ! echo "$focus" | grep -qi "Not Responding"; then
    ok=1; echo "focused: $focus" | tee "$ARTIFACTS/focus.txt"; break
  fi
  if adb logcat -d 2>/dev/null | grep -q "FATAL EXCEPTION"; then break; fi
  sleep 5
done
dismiss_anr
sleep 10
dismiss_anr

echo "== ui dump (the app's own view tree, independent of pixels)"
adb shell uiautomator dump /sdcard/ui-01.xml >/dev/null 2>&1 || true
adb pull /sdcard/ui-01.xml "$ARTIFACTS/ui-01.xml" >/dev/null 2>&1 || true
python3 - "$ARTIFACTS/ui-01.xml" <<'PYUI' || true
import re, sys
try:
    x = open(sys.argv[1], encoding='utf-8', errors='replace').read()
except OSError:
    print("no ui dump"); raise SystemExit
texts = [t for t in re.findall(r'text="([^"]*)"', x) if t.strip()]
pkgs = set(re.findall(r'package="([^"]*)"', x))
print("ui packages:", sorted(pkgs))
print("ui texts:", texts[:40])
PYUI

adb exec-out screencap -p > "$ARTIFACTS/screen-01-first-screen.png"
echo "captured screen-01-first-screen.png"

# the home feed is where ad slots live; scroll once and capture again
adb shell input swipe 540 1400 540 500 300 || true
sleep 8
dismiss_anr
adb shell uiautomator dump /sdcard/ui-02.xml >/dev/null 2>&1 || true
adb pull /sdcard/ui-02.xml "$ARTIFACTS/ui-02.xml" >/dev/null 2>&1 || true
adb exec-out screencap -p > "$ARTIFACTS/screen-02-home-feed.png"
echo "captured screen-02-home-feed.png"

adb logcat -d > "$ARTIFACTS/logcat.txt" || true
adb shell dumpsys activity activities > "$ARTIFACTS/activities.txt" || true
adb shell dumpsys package "$PKG" > "$ARTIFACTS/package-after.txt" 2>&1 || true

echo "== running process"
adb shell ps -A 2>/dev/null | grep "$PKG" | tee "$ARTIFACTS/process.txt" || true
grep -c "$PKG" "$ARTIFACTS/logcat.txt" | tee "$ARTIFACTS/logcat-pkg-hits.txt" || true

echo "== crash check"
if grep -q "FATAL EXCEPTION" "$ARTIFACTS/logcat.txt"; then
  echo "CRASH DETECTED"; grep -A20 "FATAL EXCEPTION" "$ARTIFACTS/logcat.txt" | head -40; exit 1
fi
if [ "$ok" -ne 1 ]; then
  echo "APP DID NOT REACH FIRST SCREEN within ${TIMEOUT}s"; tail -50 "$ARTIFACTS/logcat.txt"; exit 1
fi
echo "OK: $PKG installed, reached its first screen, and carries patch markers"
