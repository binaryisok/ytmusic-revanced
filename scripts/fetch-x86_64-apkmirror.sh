#!/usr/bin/env bash
# Fetch the stock x86_64 APK of the pinned YouTube Music version from APKMirror.
#
# APKMirror sits behind Cloudflare, so this is best-effort: it works from some
# networks and not others. It never trusts the file it gets: the caller verifies
# Google's signing certificate and the versionCode before using it.
#
# usage: fetch-x86_64-apkmirror.sh OUT.apk
set -euo pipefail
OUT=${1:?usage: fetch-x86_64-apkmirror.sh OUT.apk}
VARIANT_URL=${VARIANT_URL:-https://www.apkmirror.com/apk/google-inc/youtube-music/youtube-music-9-35-54-release/youtube-music-9-35-54-6-android-apk-download/}
UA=${UA:-Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36}

pick() { python3 -c "$1" "$2"; }

page=$(curl -fsSL -A "$UA" --retry 2 --retry-delay 3 "$VARIANT_URL") || { echo "variant page unreachable"; exit 3; }
case "$page" in *"Just a moment"*) echo "cloudflare challenge on variant page"; exit 3;; esac

btn=$(printf '%s' "$page" | pick '
import sys, re, urllib.parse
base, html = sys.argv[1], sys.stdin.read()
m = re.search(r"href=\"([^\"]*download/\?key=[^\"]+)\"", html)
print(urllib.parse.urljoin(base, m.group(1)).replace("&amp;", "&") if m else "")
' "$VARIANT_URL")
[ -n "$btn" ] || { echo "download button not found"; exit 3; }
echo "button: ${btn%%\?*}"

dlpage=$(curl -fsSL -A "$UA" -H "Referer: $VARIANT_URL" --retry 2 "$btn") || { echo "download page unreachable"; exit 3; }
final=$(printf '%s' "$dlpage" | pick '
import sys, re, urllib.parse
base, html = sys.argv[1], sys.stdin.read()
m = re.search(r"<a[^>]+href=\"([^\"]+)\"[^>]*rel=\"nofollow\"", html) or re.search(r"rel=\"nofollow\"[^>]*href=\"([^\"]+)\"", html)
print(urllib.parse.urljoin(base, m.group(1)).replace("&amp;", "&") if m else "")
' "$btn")
[ -n "$final" ] || { echo "final link not found"; exit 3; }

curl -fsSL -A "$UA" -H "Referer: $btn" --retry 3 --retry-delay 2 -o "$OUT.part" "$final" || { echo "file fetch blocked"; exit 3; }
mv "$OUT.part" "$OUT"
echo "downloaded $(stat -c%s "$OUT") bytes to $OUT"
