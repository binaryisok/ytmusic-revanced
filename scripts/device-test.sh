#!/usr/bin/env bash
# Install a patched APK on a connected device/emulator, launch it, and prove it
# reached its first screen. Writes screenshots and logs into $ARTIFACTS.
set -uo pipefail
APK=${1:?usage: device-test.sh APK PKG}
PKG=${2:-app.morphe.android.apps.youtube.music}
ARTIFACTS=${ARTIFACTS:-artifacts}
TIMEOUT=${TIMEOUT:-120}
mkdir -p "$ARTIFACTS"

adb wait-for-device
adb shell 'while [ "$(getprop sys.boot_completed)" != "1" ]; do sleep 2; done'

echo "== device"
adb shell getprop ro.product.cpu.abilist
adb shell getprop ro.build.version.release

echo "== install"
adb install -r -g "$APK" | tee "$ARTIFACTS/install.txt"
if ! grep -q "Success" "$ARTIFACTS/install.txt"; then
  echo "INSTALL FAILED"; exit 1
fi

adb shell dumpsys package "$PKG" | sed -n '1,40p' > "$ARTIFACTS/package.txt"

echo "== launch"
adb logcat -c
adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 > "$ARTIFACTS/monkey.txt" 2>&1
adb shell am start -W -n "$PKG/com.google.android.apps.youtube.music.activity.MusicActivity" > "$ARTIFACTS/am-start.txt" 2>&1 || true

ok=0
for i in $(seq 1 $((TIMEOUT/3))); do
  sleep 3
  focus=$(adb shell dumpsys window 2>/dev/null | grep -E 'mCurrentFocus|mFocusedApp' | head -2)
  if echo "$focus" | grep -q "$PKG"; then ok=1; echo "focused: $focus"; break; fi
  if adb logcat -d 2>/dev/null | grep -q "FATAL EXCEPTION"; then break; fi
done

adb exec-out screencap -p > "$ARTIFACTS/screen-$(date +%H%M%S).png"
sleep 3
adb exec-out screencap -p > "$ARTIFACTS/screen-first-screen.png"
adb logcat -d > "$ARTIFACTS/logcat.txt" || true
adb shell dumpsys activity activities > "$ARTIFACTS/activities.txt" || true

echo "== crash check"
if grep -q "FATAL EXCEPTION" "$ARTIFACTS/logcat.txt"; then
  echo "CRASH DETECTED"; grep -A20 "FATAL EXCEPTION" "$ARTIFACTS/logcat.txt" | head -40; exit 1
fi
if [ "$ok" -ne 1 ]; then
  echo "APP DID NOT REACH FIRST SCREEN within ${TIMEOUT}s"; tail -50 "$ARTIFACTS/logcat.txt"; exit 1
fi
echo "OK: $PKG installed and showing its first screen"
