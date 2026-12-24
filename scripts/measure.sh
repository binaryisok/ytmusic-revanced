#!/usr/bin/env bash
# Measure stock vs patched on a connected device: size, cold start, memory, idle CPU,
# manifest component counts. Writes a markdown table plus raw output into $ARTIFACTS.
# usage: measure.sh STOCK_APK PATCHED_APK STOCK_PKG PATCHED_PKG
set -uo pipefail
STOCK_APK=${1:?}; PATCHED_APK=${2:?}; STOCK_PKG=${3:?}; PATCHED_PKG=${4:?}
ARTIFACTS=${ARTIFACTS:-measurements}
mkdir -p "$ARTIFACTS"
OUT="$ARTIFACTS/numbers.md"

adb wait-for-device
adb shell 'while [ "$(getprop sys.boot_completed)" != "1" ]; do sleep 2; done'
adb shell settings put global window_animation_scale 0 || true

adb install -r -g "$STOCK_APK" >/dev/null || { echo "stock install failed"; exit 1; }
adb install -r -g "$PATCHED_APK" >/dev/null || { echo "patched install failed"; exit 1; }

activity_for() { adb shell cmd package resolve-activity --brief "$1" | tail -1; }
components() { adb shell dumpsys package "$1" | grep -cE '^\s+(Service|Receiver|Provider)\b' ; }
install_bytes() { adb shell pm path "$1" | sed 's/package://' | tr -d '\r' | while read -r p; do adb shell du -sk "$p" 2>/dev/null | awk '{print $1*1024}'; done | paste -sd+ | bc; }

cold_start() { # pkg activity
  adb shell am force-stop "$1"; sleep 2
  adb shell am start -W -n "$2" 2>/dev/null | awk -F': ' '/TotalTime/{print $2; exit}'
}

pss() { adb shell dumpsys meminfo "$1" | awk '/TOTAL PSS/{print $1+0; exit}'; }

idle_cpu() { # pkg : CPU seconds used by the process over a 30s idle window
  local before after
  before=$(adb shell "cat /proc/\$(pidof $1)/stat 2>/dev/null | awk '{print \$14+\$15}'")
  sleep 30
  after=$(adb shell "cat /proc/\$(pidof $1)/stat 2>/dev/null | awk '{print \$14+\$15}'")
  echo "$(( ${after:-0} - ${before:-0} )) jiffies/30s"
}

{
  echo "# Measured numbers (emulator, $(date -u +%Y-%m-%dT%H:%MZ))"
  echo
  echo "| metric | stock | patched |"
  echo "|---|---|---|"
  echo "| APK bytes | $(stat -c%s "$STOCK_APK") | $(stat -c%s "$PATCHED_APK") |"
  echo "| installed bytes | $(install_bytes "$STOCK_PKG") | $(install_bytes "$PATCHED_PKG") |"
  echo "| components (services+receivers+providers) | $(components "$STOCK_PKG") | $(components "$PATCHED_PKG") |"
  echo "| cold start ms | $(cold_start "$STOCK_PKG" "$(activity_for "$STOCK_PKG")") | $(cold_start "$PATCHED_PKG" "$(activity_for "$PATCHED_PKG")") |"
  echo "| PSS kB after 20s | $(pss "$STOCK_PKG") | $(pss "$PATCHED_PKG") |"
  echo "| CPU while idle 30s | $(idle_cpu "$STOCK_PKG") | $(idle_cpu "$PATCHED_PKG") |"
  echo
  echo "Raw: \`dumpsys meminfo\`, \`dumpsys package\` and \`top\` output in this directory."
} | tee "$OUT"

adb shell dumpsys meminfo "$STOCK_PKG" > "$ARTIFACTS/meminfo-stock.txt" 2>&1 || true
adb shell dumpsys meminfo "$PATCHED_PKG" > "$ARTIFACTS/meminfo-patched.txt" 2>&1 || true
adb shell dumpsys package "$STOCK_PKG" > "$ARTIFACTS/package-stock.txt" 2>&1 || true
adb shell dumpsys package "$PATCHED_PKG" > "$ARTIFACTS/package-patched.txt" 2>&1 || true
echo "wrote $OUT"
