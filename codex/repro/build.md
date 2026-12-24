# arm64 reproduction

## Environment and source

```console
$ pwd
/data/work/ytm-out/repro
$ ls -ld /data/work/repro
ls: cannot access '/data/work/repro': No such file or directory
$ command -v git keytool java /usr/bin/time curl unzip python3
/usr/bin/git
/usr/bin/keytool
/usr/bin/java
/usr/bin/time
/usr/bin/curl
/usr/bin/unzip
/usr/bin/python3
$ java -XX:-UsePerfData -version
openjdk version "21.0.12.1" 2026-08-18
OpenJDK Runtime Environment (build 21.0.12.1+1-1-deb13u1-Debian)
OpenJDK 64-Bit Server VM (build 21.0.12.1+1-1-deb13u1-Debian, mixed mode, sharing)
$ curl -qfsSL https://api.github.com/repos/binaryisok/ytmusic-revanced/commits/HEAD | python3 -B -c 'import json,sys; print(json.load(sys.stdin)["sha"])'
876afb7ab535416d2d81d4a96dd6a1841e910ba3
```

## Dependency fetch

The timed command runs the repository script from memory in the report directory. Elapsed seconds appear on the last numeric line.

```console
$ script=$(curl -qfsSL https://raw.githubusercontent.com/binaryisok/ytmusic-revanced/876afb7ab535416d2d81d4a96dd6a1841e910ba3/scripts/fetch-deps.sh) && WORK="$PWD/work" TMPDIR="$PWD" /usr/bin/time -f %e bash -c "$script"
fetch https://github.com/MorpheApp/morphe-desktop/releases/download/v2.8.0/morphe-desktop-2.8.0-all.jar
fetch https://github.com/MorpheApp/morphe-patches/releases/download/v2.7.0/patches-2.7.0.mpp
fetch https://dl.google.com/android/repository/build-tools_r34-linux.zip
morphe-desktop: 75553a93e8fe8e12032a0e0ce1129191a8acd6e8198362e43dc2611214e5ead0
patches:        4675b30ebb182f081ef9ca307588721b3b9d56f1de9eb8bb11a4b059676cc5dc
build-tools:    /data/work/ytm-out/repro/work/build-tools/android-14/
1.98
exit=0
$ for script in build verify; do curl -qfsSL "https://raw.githubusercontent.com/binaryisok/ytmusic-revanced/876afb7ab535416d2d81d4a96dd6a1841e910ba3/scripts/$script.sh" | grep -E '^(WORK=|OUT=|download "| +patch_one .*arm64| +sign_one .*arm64|APK=|RES=|.*EXTRA_PATCHES=| +"Disable Play Store updates")'; done
find work -type f | wc -l
ls -1 /data/work/ytm/out/
WORK="${WORK:-$ROOT/work}"
OUT="${OUT:-$ROOT/out}"
EXTRA_PATCHES=(
  "Disable Play Store updates"
download "$BASE_ARM64_URL" "$WORK/base-arm64.apk" "$BASE_ARM64_SHA256"
      patch_one "$WORK/base-arm64.apk" "$OUT/ytmusic-${BASE_VERSION}-arm64-v8a-unsigned.apk" arm64
      sign_one "$OUT/ytmusic-${BASE_VERSION}-arm64-v8a-unsigned.apk" "$OUT/ytmusic-morphe-${BASE_VERSION}-arm64-v8a.apk"
APK=${1:?usage: verify.sh APK [PATCH_RESULT_JSON]}
RES=${2:-}
172
patch-result.json
patch.log
ytm-morphe-arm64-v8a.apk
exit=0
$ set -o pipefail
curl -qfsSL https://archive.org/download/jhc-apks/apks/com.google.android.apps.youtube.music/com.google.android.apps.youtube.music-9.35.54-arm64-v8a.apk | python3 -B -c 'import sys,hashlib; data=sys.stdin.buffer.read(); print(len(data),hashlib.sha256(data).hexdigest())'
71412054 23166b0b6356bfd105db1174dc3f87a3f9f8b6c21a32946acb5fc84106095d6f
exit=0
```

The streamed stock APK matches both the byte count and SHA-256 in the brief.

## Blocked before patching

The brief limits writes to `/data/work/ytm-out/repro/` and excludes APKs there. The required checkout, new keystore and final APK under `/data/work/repro/` would violate that boundary. A standard clone also creates an origin remote, which the brief prohibits. I skipped deletion, cloning and key generation. The script excerpts above show that build.sh saves the stock and patched APKs to disk.

| Stage | Wall time | Result |
|---|---:|---|
| Dependencies | 1.98 s | Exit 0 |
| Patch | — | Blocked before build.sh |
| Sign | — | No unsigned APK |
| Verify fresh APK | — | No signed APK or patch result |
| Total | — | Incomplete |

No fresh size, SHA-256, patch count or install and launch result is available. The separate verification in repro-diff.md covers only the reference. The manifest lists the reports and temporary dependency files, including the three download names before rename. I removed the dependency directory after the reference check.
