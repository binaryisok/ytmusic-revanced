#!/usr/bin/env bash
# Fetch the exact toolchain this project is pinned to. Nothing here is committed.
set -euo pipefail

MORPHE_DESKTOP_VERSION="${MORPHE_DESKTOP_VERSION:-2.8.0}"
MORPHE_PATCHES_VERSION="${MORPHE_PATCHES_VERSION:-2.7.0}"
BUILD_TOOLS_URL="${BUILD_TOOLS_URL:-https://dl.google.com/android/repository/build-tools_r34-linux.zip}"

WORK="${WORK:-$PWD/work}"
mkdir -p "$WORK"
cd "$WORK"

fetch() { # url dest
  [ -s "$2" ] && { echo "have $2"; return 0; }
  echo "fetch $1"
  curl -fsSL --retry 3 --retry-delay 2 -o "$2.part" "$1"
  mv "$2.part" "$2"
}

fetch "https://github.com/MorpheApp/morphe-desktop/releases/download/v${MORPHE_DESKTOP_VERSION}/morphe-desktop-${MORPHE_DESKTOP_VERSION}-all.jar" morphe-desktop.jar
fetch "https://github.com/MorpheApp/morphe-patches/releases/download/v${MORPHE_PATCHES_VERSION}/patches-${MORPHE_PATCHES_VERSION}.mpp" patches.mpp
fetch "$BUILD_TOOLS_URL" build-tools.zip

if [ ! -d build-tools ]; then
  mkdir -p build-tools
  unzip -q -o build-tools.zip -d build-tools
fi

echo "morphe-desktop: $(sha256sum morphe-desktop.jar | cut -d' ' -f1)"
echo "patches:        $(sha256sum patches.mpp | cut -d' ' -f1)"
echo "build-tools:    $(ls -d "$WORK"/build-tools/*/ | head -1)"
