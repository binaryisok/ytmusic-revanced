# Independent arm64 verification

**Static checks passed on a fresh test build. Device verification remains open.** The reference build directory was absent here. I did not install or launch anything, sign in, or test playback, casting, downloads, updates or rollback. No x86_64 work was attempted. The installation steps are instructions for the owner. The limitations include the project brief's service and compatibility caveats.

The pinned stock input matched the expected 71,412,054 bytes and SHA-256. Morphe reported 76 applied and zero failed, including the repository's extra Disable Play Store updates selection. This run produced 85,911,909 bytes with a disposable signing identity. The brief describes a separate 75-patch, 85,371,050-byte build. This run cannot authenticate that file or establish byte reproducibility. The local certificate below must never be used as a release trust anchor.

Music retained version name 9.35.54, changed package and version code, and passed v2 and v3 verification and four-byte alignment. The signer reports v1 false even with v1 requested. Scheme lines describe what apksigner verified. Review the new REQUEST_DELETE_PACKAGES and BIND_SERVICE permission requests below before sideloading. The diff compares decompressed SHA-256 content by entry name and reports uncompressed category deltas. The overall file delta includes ZIP and signing overhead.

## Environment, sources and build

Commands and output excerpts follow. The release tag has no leading v. The repository and dependency downloads used HTTPS without a git remote. Source references for the owner are linked in the guides.

```text
$ ls -ld /data/work/ytm
ls: cannot access '/data/work/ytm': No such file or directory
$ curl -fsSL https://api.github.com/repos/MorpheApp/MicroG-RE/releases/tags/v7.6.2 -o /dev/null
curl: (22) The requested URL returned error: 404
$ grep -E "^(INFO: Applied: (Disable Play Store updates|GmsCore support)|INFO: Patching|INFO: Saved)" .run/patch.log
INFO: Applied: GmsCore support
INFO: Applied: Disable Play Store updates
INFO: Saved to /data/work/ytm-out/verify/.run/result-link
INFO: Patching took 8.4 seconds
INFO: Patching result saved to /data/work/ytm-out/verify/.run/result.json
+ head -9
+ curl -fsSL https://raw.githubusercontent.com/binaryisok/ytmusic-revanced/main/README.md
# ytmusic-revanced

Reproducible, CI-built patched YouTube Music for **non-root** Android.

- Patching engine: [Morphe](https://github.com/MorpheApp/morphe-patches) (the live successor to ReVanced Patches, which has been DMCA-blocked on GitHub since 2026-03-24).
- Google-account support on a non-root device: [MicroG-RE](https://github.com/MorpheApp/MicroG-RE).
- Target device: OnePlus 9 Pro (`arm64-v8a`), Android 11+. A universal build (arm64-v8a + x86_64) is also produced so the same artifact can be installed on an emulator.

## What this repo contains
+ curl -fsSL https://raw.githubusercontent.com/binaryisok/ytmusic-revanced/main/scripts/build.sh
+ grep -E 'Disable Play Store updates|ytmusic-morphe-.*arm64|args=\(patch'
  "Disable Play Store updates"
  local args=(patch "$in" -p "$MPP" -o "$out" --unsigned -r "$res")
      sign_one "$OUT/ytmusic-${BASE_VERSION}-arm64-v8a-unsigned.apk" "$OUT/ytmusic-morphe-${BASE_VERSION}-arm64-v8a.apk"
      record "$OUT/ytmusic-morphe-${BASE_VERSION}-arm64-v8a.apk" arm64 "$WORK/base-arm64.apk"
      record "$OUT/ytmusic-morphe-${BASE_VERSION}-universal.apk" universal "$WORK/base-arm64.apk"
+ curl -fsSL https://api.github.com/repos/MorpheApp/MicroG-RE/releases/tags/7.6.2
+ python3 -c 'import json,sys;print([(a["browser_download_url"],a["digest"]) for a in json.load(sys.stdin)["assets"] if "2-icon-arm64" in a["name"]])'
[('https://github.com/MorpheApp/MicroG-RE/releases/download/7.6.2/microg-7.6.2-icon-arm64-v8a.apk', 'sha256:8ef4773ac8238fc2ef4126b0765561e1969eee6d7e1777f1ebc67e59b1bc7046')]
+ grep -A1 app.revanced.android.gms
+ curl -fsSL https://raw.githubusercontent.com/MorpheApp/MicroG-RE/7.6.2/README.md
app.revanced.android.gms
0B:6C:95:15:AF:B1:95:FA:C5:96:01:69:6B:A0:A7:90:7A:0B:21:7C:CF:72:0B:43:14:84:27:CC:F6:43:43:E7
+ curl -fsSL 'https://support.google.com/android/answer/9457058?hl=en'
+ curl -fsSL 'https://support.google.com/googleplay/answer/2812853?hl=en'
 It warns you about potentially harmful apps. 
+ curl -fsSL 'https://support.google.com/googleplay/answer/113412?hl=en'
+ curl -fsSL 'https://www.youtube.com/static?template=terms&hl=en'
r permitted by this Agreement. You are not allowed to copy, modify, distribute, sell, or lease any part of the software, or to reverse-engineer or attempt t
$ cd .run && curl -fsSL https://raw.githubusercontent.com/binaryisok/ytmusic-revanced/main/scripts/fetch-deps.sh | WORK=$PWD bash
fetch https://github.com/MorpheApp/morphe-desktop/releases/download/v2.8.0/morphe-desktop-2.8.0-all.jar
fetch https://github.com/MorpheApp/morphe-patches/releases/download/v2.7.0/patches-2.7.0.mpp
fetch https://dl.google.com/android/repository/build-tools_r34-linux.zip
morphe-desktop: 75553a93e8fe8e12032a0e0ce1129191a8acd6e8198362e43dc2611214e5ead0
patches:        4675b30ebb182f081ef9ca307588721b3b9d56f1de9eb8bb11a4b059676cc5dc
build-tools:    /data/work/ytm-out/verify/.run/build-tools/android-14/
$ cat .run/env .run/ram.py
export HOME=$PWD/.run TMPDIR=$PWD/.run XDG_CACHE_HOME=$PWD/.run XDG_CONFIG_HOME=$PWD/.run
export JAVA_TOOL_OPTIONS="-XX:-UsePerfData -Duser.home=$HOME -Djava.io.tmpdir=$TMPDIR"
export PATH=$HOME/build-tools/android-14:$PATH
import os,subprocess as sp,hashlib,time
with open('.run/paths','w') as env:
 for name in ['stock','unsigned','aligned','signed']:
  fd=os.memfd_create(name)
  p=f'/proc/{os.getpid()}/fd/{fd}'
  print(name+'='+p,file=env)
  if name=='stock':
   url='https://archive.org/download/jhc-apks/apks/com.google.android.apps.youtube.music/com.google.android.apps.youtube.music-9.35.54-arm64-v8a.apk'
   sp.run(['curl','-fsSL','--retry','2',url],stdout=fd,check=True)
   h=hashlib.sha256(open(p,'rb').read()).hexdigest()
   print(url,os.stat(p).st_size,h,flush=True)
   assert h=='23166b0b6356bfd105db1174dc3f87a3f9f8b6c21a32946acb5fc84106095d6f'
while not os.path.exists('.run/stop'): time.sleep(1)
$ python3 .run/ram.py   # background process
https://archive.org/download/jhc-apks/apks/com.google.android.apps.youtube.music/com.google.android.apps.youtube.music-9.35.54-arm64-v8a.apk 71412054 23166b0b6356bfd105db1174dc3f87a3f9f8b6c21a32946acb5fc84106095d6f
$ cat .run/paths
stock=/proc/84375/fd/4
unsigned=/proc/84375/fd/5
aligned=/proc/84375/fd/6
signed=/proc/84375/fd/7
```

### Build retries and storage

The first CLI option was invalid. Two attempts to move the unsigned result directly onto a memory descriptor failed, including a scratch symlink attempt. The successful retry let Morphe generate its own temporary unsigned output inside the work directory. The attempt to capture that output with a symlink did not keep it anonymous. Morphe replaced the link with a regular file. I immediately opened and unlinked that file before alignment. No APK was copied into the tree. Stock, aligned, signed and MicroG inputs to the checks were held in anonymous memory files. All paths under /proc below are specific to this run.

```text
$ java -Xmx4g -jar morphe-desktop.jar patch "$stock" -p patches.mpp -o "$unsigned" --unsigned --save-original=false -r result.json -e 'Disable Play Store updates'
Invalid value "false" in --save-original. Valid values are: COPY, MOVE, OFF
$ java -Xmx4g -jar morphe-desktop.jar patch "$stock" -p patches.mpp -o "$unsigned" --unsigned --save-original=OFF -r result.json -e "Disable Play Store updates"
.run/second:java.nio.file.AccessDeniedException: /proc/84375/fd/5
.run/third:java.nio.file.AccessDeniedException: /proc/84375/fd/5
$ cat .run/build .run/capture.py
source .run/env
source .run/paths
test -s "$stock" || exit 1
cd .run
java -Xmx4g -jar morphe-desktop.jar patch "$stock" -p patches.mpp -o result-link --unsigned --save-original=OFF -r result.json -e 'Disable Play Store updates' >patch.log 2>&1
tail patch.log
import os,glob,time,subprocess
p=subprocess.Popen(['bash','.run/build'])
while p.poll() is None:
    for f in glob.glob('.run/morphe-data/tmp/patching-*/rebuilt.apk'):
        if os.path.islink(f): continue
        fd=os.open(f,os.O_RDONLY)
        path=f'/proc/{os.getpid()}/fd/{fd}'
        os.unlink(f)
        os.symlink(path,f)
        print(path,flush=True)
        p.wait()
        print('unsigned='+path,flush=True)
        while not os.path.exists('.run/stop'): time.sleep(1)
        quit()
    time.sleep(.005)
$ python3 .run/capture.py
/proc/89497/fd/3
INFO: Post-processing package name change
INFO: Processing aapt macros
INFO: Generating new resource IDs
INFO: Writing resource APK
INFO: Encoded 2804 of 2804 values in 83 files, 163 resource files and 271 configurations of patches for com.google.android.apps.youtube.music
INFO: Reusing 5061 unchanged archive entries, rebuilding 165 entries, dropping 0 entries, leaving out 7 replaced entries
INFO: Resource APK scan: 300ms write: 500ms
INFO: Saved to /data/work/ytm-out/verify/.run/result-link
INFO: Patching took 8.4 seconds
INFO: Patching result saved to /data/work/ytm-out/verify/.run/result.json
unsigned=/proc/89497/fd/3
$ ls -l .run/result-link
-rw-rw-r-- 1 user user 85480664 Dec 24 14:47 .run/result-link
$ keytool -genkeypair -keystore .run/test.jks -alias test -keyalg RSA -keysize 2048 -validity 365 -storepass ephemeral -dname 'CN=Disposable local test'
Generating 2,048 bit RSA key pair and self-signed certificate (SHA384withRSA) with a validity of 365 days
	for: CN=Disposable local test
$ source .run/env; source .run/paths
$ exec 9<.run/result-link; unlink .run/result-link; stat -Lc %s /proc/89497/fd/3 /proc/$$/fd/9
0
85480664
$ zipalign -p -f 4 /proc/$$/fd/9 "$aligned" && apksigner sign --ks .run/test.jks --ks-pass pass:ephemeral --v1-signing-enabled true --v2-signing-enabled true --v3-signing-enabled true --v4-signing-enabled false --out "$signed" "$aligned"
$ stat -Lc %s "$aligned" "$signed"
85480664
85911909
```

## Real APK checks

The first verifier filter missed SDK-specific certificate labels. The corrected run below includes both stock certificate digests. Exit 1 on unsigned input and on stock with the rename requirement are expected negative controls. The manifest includes a launcher category even though badging did not print a launchable activity. This does not demonstrate a working launch.

```text
$ ./verify-apk.sh "$stock"  # initial filter
package: name='com.google.android.apps.youtube.music' versionCode='93554240' versionName='9.35.54' platformBuildVersionName='DEV' platformBuildVersionCode='37' compileSdkVersion='37' compileSdkVersionCodename='DEV'
Renamed package: no
Verifies
Verified using v1 scheme (JAR signing): false
Verified using v2 scheme (APK Signature Scheme v2): true
Verified using v3 scheme (APK Signature Scheme v3): true
Verified using v3.1 scheme (APK Signature Scheme v3.1): true
Verified using v4 scheme (APK Signature Scheme v4): false
Number of signers: 1
File SHA-256: 23166b0b6356bfd105db1174dc3f87a3f9f8b6c21a32946acb5fc84106095d6f
ABIs: arm64-v8a
DEX files: 6 bytes: 32848568
ZIP entries: 5084 uncompressed bytes: 98730863
Verification succesful
Aligned (4 bytes): yes
$ apksigner verify --verbose --print-certs "$stock" | head -25   # relevant lines
Signer (minSdkVersion=33, maxSdkVersion=2147483647) certificate SHA-256 digest: 6a2f65ec694a6a632acdcb5080912a565f903d4b8d83f0eb8e44fbdf2660d8e1
Signer (minSdkVersion=24, maxSdkVersion=32) certificate SHA-256 digest: a2a1ad7ba7f41dfca4514e2afeb90691719af6d0fdbed4b09bbf0ed897701ceb
$ aapt2 dump badging "$signed" | grep -E "sdkVersion|targetSdkVersion|launchable-activity"
sdkVersion:'26'
targetSdkVersion:'36'
$ aapt2 dump xmltree "$signed" --file AndroidManifest.xml | grep -m 2 app.revanced.android.gms
            A: http://schemas.android.com/apk/res/android:name(0x01010003)="app.revanced.android.gms" (Raw: "app.revanced.android.gms")
            A: http://schemas.android.com/apk/res/android:name(0x01010003)="app.revanced.android.gms.SPOOFED_PACKAGE_NAME" (Raw: "app.revanced.android.gms.SPOOFED_PACKAGE_NAME")
$ aapt2 dump xmltree "$signed" --file AndroidManifest.xml | grep -B6 android.intent.category.LAUNCHER | head -7
                    A: http://schemas.android.com/apk/res/android:name(0x01010003)="android.media.action.MEDIA_PLAY_FROM_SEARCH" (Raw: "android.media.action.MEDIA_PLAY_FROM_SEARCH")
                  E: action (line=366)
                    A: http://schemas.android.com/apk/res/android:name(0x01010003)="com.google.android.youtube.music.action.BLUETOOTH" (Raw: "com.google.android.youtube.music.action.BLUETOOTH")
                  E: category (line=368)
                    A: http://schemas.android.com/apk/res/android:name(0x01010003)="android.intent.category.DEFAULT" (Raw: "android.intent.category.DEFAULT")
                  E: category (line=369)
                    A: http://schemas.android.com/apk/res/android:name(0x01010003)="android.intent.category.LAUNCHER" (Raw: "android.intent.category.LAUNCHER")
$ ./verify-apk.sh --require-renamed "$stock"
package: name='com.google.android.apps.youtube.music' versionCode='93554240' versionName='9.35.54' platformBuildVersionName='DEV' platformBuildVersionCode='37' compileSdkVersion='37' compileSdkVersionCodename='DEV'
Renamed package: no
Verifies
Verified using v1 scheme (JAR signing): false
Verified using v2 scheme (APK Signature Scheme v2): true
Verified using v3 scheme (APK Signature Scheme v3): true
Verified using v3.1 scheme (APK Signature Scheme v3.1): true
Verified using v4 scheme (APK Signature Scheme v4): false
Number of signers: 1
Signer (minSdkVersion=33, maxSdkVersion=2147483647) certificate SHA-256 digest: 6a2f65ec694a6a632acdcb5080912a565f903d4b8d83f0eb8e44fbdf2660d8e1
Signer (minSdkVersion=24, maxSdkVersion=32) certificate SHA-256 digest: a2a1ad7ba7f41dfca4514e2afeb90691719af6d0fdbed4b09bbf0ed897701ceb
File SHA-256: 23166b0b6356bfd105db1174dc3f87a3f9f8b6c21a32946acb5fc84106095d6f
ABIs: arm64-v8a
DEX files: 6 bytes: 32848568
ZIP entries: 5084 uncompressed bytes: 98730863
Verification succesful
Aligned (4 bytes): yes
exit=1

$ java -version
Picked up JAVA_TOOL_OPTIONS: -XX:-UsePerfData -Duser.home=/data/work/ytm-out/verify/.run -Djava.io.tmpdir=/data/work/ytm-out/verify/.run
openjdk version "21.0.12.1" 2026-08-18
OpenJDK Runtime Environment (build 21.0.12.1+1-1-deb13u1-Debian)
OpenJDK 64-Bit Server VM (build 21.0.12.1+1-1-deb13u1-Debian, mixed mode, sharing)
exit=0

$ cat .run/build-tools/android-14/source.properties
Pkg.UserSrc=false
Pkg.Revision=34.0.0
#Pkg.Revision=34.0.0 rc3
exit=0

$ python3 -c import\ json\;r=json.load\(open\(\".run/result.json\"\)\)\;print\(r\[\"success\"\]\,len\(r\[\"appliedPatches\"\]\)\,len\(r\[\"failedPatches\"\]\)\)\;print\(\[p\ for\ p\ in\ r\[\"appliedPatches\"\]\ if\ \"Play\ Store\"\ in\ p\ or\ \"Gms\"\ in\ p\]\)
True 76 0
['GmsCore support', 'Disable Play Store updates']
exit=0

$ stat -Lc %n\ %s /proc/84375/fd/4 /proc/84375/fd/6 /proc/84375/fd/7
/proc/84375/fd/4 71412054
/proc/84375/fd/6 85480664
/proc/84375/fd/7 85911909
exit=0

$ ./verify-apk.sh /proc/84375/fd/4
package: name='com.google.android.apps.youtube.music' versionCode='93554240' versionName='9.35.54' platformBuildVersionName='DEV' platformBuildVersionCode='37' compileSdkVersion='37' compileSdkVersionCodename='DEV'
Renamed package: no
Verifies
Verified using v1 scheme (JAR signing): false
Verified using v2 scheme (APK Signature Scheme v2): true
Verified using v3 scheme (APK Signature Scheme v3): true
Verified using v3.1 scheme (APK Signature Scheme v3.1): true
Verified using v4 scheme (APK Signature Scheme v4): false
Number of signers: 1
Signer (minSdkVersion=33, maxSdkVersion=2147483647) certificate SHA-256 digest: 6a2f65ec694a6a632acdcb5080912a565f903d4b8d83f0eb8e44fbdf2660d8e1
Signer (minSdkVersion=24, maxSdkVersion=32) certificate SHA-256 digest: a2a1ad7ba7f41dfca4514e2afeb90691719af6d0fdbed4b09bbf0ed897701ceb
File SHA-256: 23166b0b6356bfd105db1174dc3f87a3f9f8b6c21a32946acb5fc84106095d6f
ABIs: arm64-v8a
DEX files: 6 bytes: 32848568
ZIP entries: 5084 uncompressed bytes: 98730863
Verification succesful
Aligned (4 bytes): yes
exit=0

$ ./verify-apk.sh --require-renamed /proc/84375/fd/7
package: name='app.morphe.android.apps.youtube.music' versionCode='2147483647' versionName='9.35.54' platformBuildVersionName='DEV' platformBuildVersionCode='37' compileSdkVersion='37' compileSdkVersionCodename='DEV'
Renamed package: yes
Verifies
Verified using v1 scheme (JAR signing): false
Verified using v2 scheme (APK Signature Scheme v2): true
Verified using v3 scheme (APK Signature Scheme v3): true
Verified using v3.1 scheme (APK Signature Scheme v3.1): false
Verified using v4 scheme (APK Signature Scheme v4): false
Number of signers: 1
Signer #1 certificate SHA-256 digest: a05482ff57ed8a5e13c2e011473737370cfe1c29eb5db19db97345afa810d6c2
File SHA-256: 4c3866c1cdbe8f8f423e214231f023cc266611484b3bcb5953e125e0edb2cbdd
ABIs: arm64-v8a
DEX files: 14 bytes: 47976552
ZIP entries: 5326 uncompressed bytes: 133263527
Verification succesful
Aligned (4 bytes): yes
exit=0

$ ./verify-apk.sh --require-renamed /proc/84375/fd/6
package: name='app.morphe.android.apps.youtube.music' versionCode='2147483647' versionName='9.35.54' platformBuildVersionName='DEV' platformBuildVersionCode='37' compileSdkVersion='37' compileSdkVersionCodename='DEV'
Renamed package: yes
Picked up JAVA_TOOL_OPTIONS: -XX:-UsePerfData -Duser.home=/data/work/ytm-out/verify/.run -Djava.io.tmpdir=/data/work/ytm-out/verify/.run
DOES NOT VERIFY
ERROR: Missing META-INF/MANIFEST.MF
File SHA-256: f8a7a1948b32afcff31fd04d3dedb04c8efa6dd3c2875e531de02ed214593d5a
ABIs: arm64-v8a
DEX files: 14 bytes: 47976552
ZIP entries: 5324 uncompressed bytes: 132283424
Verification succesful
Aligned (4 bytes): yes
exit=1

$ ./diff-stock.sh /proc/84375/fd/4 /proc/84375/fd/7
APK bytes delta: +14499855
Uncompressed bytes     stock    patched      delta
dex                 32848568   47976552  +15127984
lib                 39646280   39646280         +0
res                  9891378   10609841    +718463
assets               5626127   21930047  +16303920
other               10718510   13100807   +2382297
Permissions added: 4
  "uses-permission: name='android.permission.REQUEST_DELETE_PACKAGES'"
  "uses-permission: name='app.morphe.android.apps.youtube.music.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'"
  "uses-permission: name='app.revanced.android.c2dm.permission.RECEIVE'"
  "uses-permission: name='com.google.android.apps.aicore.service.BIND_SERVICE'"
Permissions removed: 2
  "uses-permission: name='com.google.android.apps.youtube.music.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'"
  "uses-permission: name='com.google.android.c2dm.permission.RECEIVE'"
Entries added: 243
  "META-INF/MANIFEST.MF"
  "META-INF/TEST.RSA"
  "META-INF/TEST.SF"
  "MORPHE_BRANDING.TXT"
  "MORPHE_LICENSE.TXT"
  "MORPHE_LICENSE_NOTICE.TXT"
  "assets/art-profile/baseline.prof"
  "assets/morphe/strings/af.json"
  "assets/morphe/strings/am.json"
  "assets/morphe/strings/ar.json"
  "assets/morphe/strings/as.json"
  "assets/morphe/strings/az.json"
  "assets/morphe/strings/b+sr+Latn.json"
  "assets/morphe/strings/be.json"
  "assets/morphe/strings/bg.json"
  "assets/morphe/strings/bn.json"
  "assets/morphe/strings/bs.json"
  "assets/morphe/strings/ca.json"
  "assets/morphe/strings/ckb.json"
  "assets/morphe/strings/cs.json"
  "assets/morphe/strings/da.json"
  "assets/morphe/strings/de.json"
  "assets/morphe/strings/el.json"
  "assets/morphe/strings/es.json"
  "assets/morphe/strings/et.json"
  "assets/morphe/strings/eu.json"
  "assets/morphe/strings/fa.json"
  "assets/morphe/strings/fi.json"
  "assets/morphe/strings/fr.json"
  "assets/morphe/strings/ga.json"
  "assets/morphe/strings/gl.json"
  "assets/morphe/strings/gu.json"
  "assets/morphe/strings/hi.json"
  "assets/morphe/strings/hr.json"
  "assets/morphe/strings/hu.json"
  "assets/morphe/strings/hy.json"
  "assets/morphe/strings/in.json"
  "assets/morphe/strings/is.json"
  "assets/morphe/strings/it.json"
  "assets/morphe/strings/iw.json"
  "assets/morphe/strings/ja.json"
  "assets/morphe/strings/ka.json"
  "assets/morphe/strings/kk.json"
  "assets/morphe/strings/km.json"
  "assets/morphe/strings/kmr.json"
  "assets/morphe/strings/kn.json"
  "assets/morphe/strings/ko.json"
  "assets/morphe/strings/ky.json"
  "assets/morphe/strings/lo.json"
  "assets/morphe/strings/lt.json"
  "assets/morphe/strings/lv.json"
  "assets/morphe/strings/mk.json"
  "assets/morphe/strings/ml.json"
  "assets/morphe/strings/mn.json"
  "assets/morphe/strings/mr.json"
  "assets/morphe/strings/ms.json"
  "assets/morphe/strings/my.json"
  "assets/morphe/strings/nb.json"
  "assets/morphe/strings/ne.json"
  "assets/morphe/strings/nl.json"
  "assets/morphe/strings/or.json"
  "assets/morphe/strings/pa.json"
  "assets/morphe/strings/pl.json"
  "assets/morphe/strings/pt-rBR.json"
  "assets/morphe/strings/pt-rPT.json"
  "assets/morphe/strings/ro.json"
  "assets/morphe/strings/ru.json"
  "assets/morphe/strings/si.json"
  "assets/morphe/strings/sk.json"
  "assets/morphe/strings/sl.json"
  "assets/morphe/strings/sq.json"
  "assets/morphe/strings/sr.json"
  "assets/morphe/strings/sv.json"
  "assets/morphe/strings/sw.json"
  "assets/morphe/strings/ta.json"
  "assets/morphe/strings/te.json"
  "assets/morphe/strings/th.json"
  "assets/morphe/strings/tl.json"
  "assets/morphe/strings/tr.json"
  "assets/morphe/strings/uk.json"
  "assets/morphe/strings/ur.json"
  "assets/morphe/strings/uz.json"
  "assets/morphe/strings/vi.json"
  "assets/morphe/strings/zh-rCN.json"
  "assets/morphe/strings/zh-rTW.json"
  "assets/morphe/strings/zu.json"
  "classes10.dex"
  "classes11.dex"
  "classes12.dex"
  "classes13.dex"
  "classes14.dex"
  "classes7.dex"
  "classes8.dex"
  "classes9.dex"
  "res/drawable-hdpi/morphe_header_custom_dark.png"
  "res/drawable-xhdpi/morphe_header_custom_dark.png"
  "res/drawable-xxhdpi/morphe_header_custom_dark.png"
  "res/drawable-xxxhdpi/morphe_header_custom_dark.png"
  "res/drawable/$morphe_adaptive_foreground_black__0.xml"
  "res/drawable/$morphe_adaptive_foreground_dark__0.xml"
  "res/drawable/$morphe_adaptive_foreground_light__0.xml"
  "res/drawable/$morphe_adaptive_foreground_play__0.xml"
  "res/drawable/$morphe_adaptive_foreground_play_black__0.xml"
  "res/drawable/$morphe_header_dark__0.xml"
  "res/drawable/$morphe_settings_logo__0.xml"
  "res/drawable/$morphe_yt_copy_bold__0.xml"
  "res/drawable/$morphe_yt_copy_bold__1.xml"
  "res/drawable/morphe_adaptive_background_black.xml"
  "res/drawable/morphe_adaptive_background_dark.xml"
  "res/drawable/morphe_adaptive_background_light.xml"
  "res/drawable/morphe_adaptive_background_play.xml"
  "res/drawable/morphe_adaptive_background_play_black.xml"
  "res/drawable/morphe_adaptive_foreground_black.xml"
  "res/drawable/morphe_adaptive_foreground_dark.xml"
  "res/drawable/morphe_adaptive_foreground_light.xml"
  "res/drawable/morphe_adaptive_foreground_play.xml"
  "res/drawable/morphe_adaptive_foreground_play_black.xml"
  "res/drawable/morphe_adaptive_monochrome_black.xml"
  "res/drawable/morphe_adaptive_monochrome_custom.xml"
  "res/drawable/morphe_adaptive_monochrome_dark.xml"
  "res/drawable/morphe_adaptive_monochrome_light.xml"
  "res/drawable/morphe_adaptive_monochrome_play.xml"
  "res/drawable/morphe_adaptive_monochrome_play_black.xml"
  "res/drawable/morphe_duet_palette.xml"
  "res/drawable/morphe_fullscreen_enter.xml"
  "res/drawable/morphe_fullscreen_exit.xml"
  "res/drawable/morphe_header_dark.xml"
  "res/drawable/morphe_ic_dialog_alert.xml"
  "res/drawable/morphe_ic_sc_speed.xml"
  "res/drawable/morphe_lyrics_brand.xml"
  "res/drawable/morphe_notification_icon_black.xml"
  "res/drawable/morphe_notification_icon_custom.xml"
  "res/drawable/morphe_notification_icon_dark.xml"
  "res/drawable/morphe_notification_icon_light.xml"
  "res/drawable/morphe_notification_icon_play.xml"
  "res/drawable/morphe_notification_icon_play_black.xml"
  "res/drawable/morphe_settings_arrow_time.xml"
  "res/drawable/morphe_settings_arrow_time_bold.xml"
  "res/drawable/morphe_settings_bisect.xml"
  "res/drawable/morphe_settings_copy_all.xml"
  "res/drawable/morphe_settings_custom_checkmark.xml"
  "res/drawable/morphe_settings_custom_checkmark_bold.xml"
  "res/drawable/morphe_settings_deselect_all.xml"
  "res/drawable/morphe_settings_import_export.xml"
  "res/drawable/morphe_settings_language.xml"
  "res/drawable/morphe_settings_language_bold.xml"
  "res/drawable/morphe_settings_logo.xml"
  "res/drawable/morphe_settings_reset.xml"
  "res/drawable/morphe_settings_reset_bold.xml"
  "res/drawable/morphe_settings_screen_ads.xml"
  "res/drawable/morphe_settings_screen_ads_bold.xml"
  "res/drawable/morphe_settings_screen_advanced.xml"
  "res/drawable/morphe_settings_screen_advanced_bold.xml"
  "res/drawable/morphe_settings_screen_appearance.xml"
  "res/drawable/morphe_settings_screen_appearance_bold.xml"
  "res/drawable/morphe_settings_screen_discord_rpc.xml"
  "res/drawable/morphe_settings_screen_discord_rpc_bold.xml"
  "res/drawable/morphe_settings_screen_feed.xml"
  "res/drawable/morphe_settings_screen_feed_bold.xml"
  "res/drawable/morphe_settings_screen_general.xml"
  "res/drawable/morphe_settings_screen_general_bold.xml"
  "res/drawable/morphe_settings_screen_lyrics.xml"
  "res/drawable/morphe_settings_screen_lyrics_bold.xml"
  "res/drawable/morphe_settings_screen_morphe.xml"
  "res/drawable/morphe_settings_screen_morphe_bold.xml"
  "res/drawable/morphe_settings_screen_navigation.xml"
  "res/drawable/morphe_settings_screen_navigation_bold.xml"
  "res/drawable/morphe_settings_screen_player.xml"
  "res/drawable/morphe_settings_screen_player_bold.xml"
  "res/drawable/morphe_settings_screen_privacy.xml"
  "res/drawable/morphe_settings_screen_privacy_bold.xml"
  "res/drawable/morphe_settings_screen_return_youtube_dislike.xml"
  "res/drawable/morphe_settings_screen_return_youtube_dislike_bold.xml"
  "res/drawable/morphe_settings_screen_scrobbling.xml"
  "res/drawable/morphe_settings_screen_scrobbling_bold.xml"
  "res/drawable/morphe_settings_screen_sponsorblock.xml"
  "res/drawable/morphe_settings_screen_sponsorblock_bold.xml"
  "res/drawable/morphe_settings_screen_video.xml"
  "res/drawable/morphe_settings_screen_video_bold.xml"
  "res/drawable/morphe_settings_search_icon.xml"
  "res/drawable/morphe_settings_search_icon_bold.xml"
  "res/drawable/morphe_settings_search_remove.xml"
  "res/drawable/morphe_settings_search_remove_bold.xml"
  "res/drawable/morphe_settings_select_all.xml"
  "res/drawable/morphe_settings_toolbar_arrow_left.xml"
  "res/drawable/morphe_settings_toolbar_arrow_left_bold.xml"
  "res/drawable/morphe_share_bg_tag.xml"
  "res/drawable/morphe_share_date_tag.xml"
  "res/drawable/morphe_share_guess_tag.xml"
  "res/drawable/morphe_share_hook_tag.xml"
  "res/drawable/morphe_share_keyword_tag.xml"
  "res/drawable/morphe_share_mood_tag.xml"
  "res/drawable/morphe_share_source_tag.xml"
  "res/drawable/morphe_share_story_tag.xml"
  "res/drawable/morphe_share_time_tag.xml"
  "res/drawable/morphe_share_weekday_tag.xml"
  "res/drawable/morphe_soundproof_shield.xml"
  "res/drawable/morphe_soundproof_shield_alert.xml"
  "res/drawable/morphe_soundproof_shield_check.xml"
  "res/drawable/morphe_soundproof_shield_off.xml"
  "res/drawable/morphe_soundproof_shield_question.xml"
  "res/drawable/morphe_theme_arrow_left.xml"
  "res/drawable/morphe_yt_copy_bold.xml"
  "res/drawable/morphe_yt_crosshair.xml"
  "res/drawable/morphe_yt_romanize.xml"
  "res/layout/morphe_color_dot_widget.xml"
  "res/layout/morphe_preference_search_history_item.xml"
  "res/layout/morphe_preference_search_history_screen.xml"
  "res/layout/morphe_preference_search_no_result.xml"
  "res/layout/morphe_preference_search_result_color.xml"
  "res/layout/morphe_preference_search_result_list.xml"
  "res/layout/morphe_preference_search_result_regular.xml"
  "res/layout/morphe_preference_search_result_switch.xml"
  "res/layout/morphe_preference_with_icon.xml"
  "res/layout/morphe_settings_search_bar.xml"
  "res/layout/morphe_settings_with_toolbar.xml"
  "res/mipmap-anydpi/morphe_launcher_black.xml"
  "res/mipmap-anydpi/morphe_launcher_custom.xml"
  "res/mipmap-anydpi/morphe_launcher_dark.xml"
  "res/mipmap-anydpi/morphe_launcher_light.xml"
  "res/mipmap-anydpi/morphe_launcher_play.xml"
  "res/mipmap-anydpi/morphe_launcher_play_black.xml"
  "res/mipmap-hdpi/morphe_adaptive_background_custom.png"
  "res/mipmap-hdpi/morphe_adaptive_foreground_custom.png"
  "res/mipmap-mdpi/morphe_adaptive_background_custom.png"
  "res/mipmap-mdpi/morphe_adaptive_foreground_custom.png"
  "res/mipmap-xhdpi/morphe_adaptive_background_custom.png"
  "res/mipmap-xhdpi/morphe_adaptive_foreground_custom.png"
  "res/mipmap-xxhdpi/morphe_adaptive_background_custom.png"
  "res/mipmap-xxhdpi/morphe_adaptive_foreground_custom.png"
  "res/mipmap-xxxhdpi/morphe_adaptive_background_custom.png"
  "res/mipmap-xxxhdpi/morphe_adaptive_foreground_custom.png"
  "res/raw/astring-1.9.0.min.js"
  "res/raw/meriyah-6.1.4.min.js"
  "res/raw/morphe_startup_animation.json"
  "res/raw/morphe_startup_animation_play.json"
  "res/raw/po_token.html"
  "res/raw/polyfill.js"
  "res/raw/yt.solver.core.js"
  "res/raw/yt.solver.wrapper.js"
  "res/xml/morphe_prefs.xml"
  "res/xml/morphe_prefs_icons.xml"
  "res/xml/morphe_prefs_icons_bold.xml"
Entries removed: 1
  "stamp-cert-sha256"
Entries changed: 23
  "AndroidManifest.xml"
  "assets/dexopt/baseline.prof"
  "assets/dexopt/baseline.profm"
  "classes.dex"
  "classes2.dex"
  "classes3.dex"
  "classes4.dex"
  "classes5.dex"
  "res/0gI.xml"
  "res/4hC.xml"
  "res/9mb.xml"
  "res/Ck8.xml"
  "res/dEX.xml"
  "res/gAx.xml"
  "res/lvI.xml"
  "res/nsc.xml"
  "res/nuX.xml"
  "res/ugg.xml"
  "res/v2b.xml"
  "res/wYO.xml"
  "res/yTF.xml"
  "res/zGi.xml"
  "resources.arsc"
exit=0
$ cat .run/micro
import os,subprocess as sp
fd=os.memfd_create("micro")
sp.run(["curl","-fsSL","https://github.com/MorpheApp/MicroG-RE/releases/download/7.6.2/microg-7.6.2-icon-arm64-v8a.apk"],stdout=fd,check=True)
sp.run(["./verify-apk.sh",f"/proc/{os.getpid()}/fd/{fd}"],check=True)
$ python3 .run/micro
package: name='app.revanced.android.gms' versionCode='255070343' versionName='7.6.2' platformBuildVersionName='16' platformBuildVersionCode='36' compileSdkVersion='36' compileSdkVersionCodename='16'
Renamed package: no
Verifies
Verified using v1 scheme (JAR signing): true
Verified using v2 scheme (APK Signature Scheme v2): true
Verified using v3 scheme (APK Signature Scheme v3): true
Verified using v3.1 scheme (APK Signature Scheme v3.1): false
Verified using v4 scheme (APK Signature Scheme v4): false
Number of signers: 1
Signer #1 certificate SHA-256 digest: 0b6c9515afb195fac59601696ba0a7907a0b217ccf720b43148427ccf64343e7
File SHA-256: 8ef4773ac8238fc2ef4126b0765561e1969eee6d7e1777f1ebc67e59b1bc7046
ABIs: arm64-v8a
DEX files: 7 bytes: 53238568
ZIP entries: 3278 uncompressed bytes: 110419887
Verification succesful
Aligned (4 bytes): yes
```

## Script checks

Run the two APK scripts with Python 3.8+ and Android build-tools 34 on PATH. Use the tree scanner from the repository root or pass its path. It skips .git directories, checks hidden and ignored files, and uses a decimal 5 MB limit. The negative fixture used empty forbidden filenames and a sparse 5,000,001-byte file. The final clean scan covers this delivery directory.

```text
$ bash -n check-no-binaries.sh && test -x check-no-binaries.sh
exit=0
$ bash -n diff-stock.sh && test -x diff-stock.sh
exit=0
$ bash -n verify-apk.sh && test -x verify-apk.sh
exit=0
$ ./check-no-binaries.sh .run/test-tree
Forbidden file: '.run/test-tree/three.keystore'
Forbidden file: '.run/test-tree/one.JAR'
Oversize (5000001 bytes): '.run/test-tree/big'
Forbidden file: '.run/test-tree/two.mpp'
Forbidden file: '.run/test-tree/four.jks'
Violations: 5
exit=1
$ command -v adb || echo "adb unavailable"
adb unavailable
$ ./check-no-binaries.sh .
Violations: 0
exit=0
```
