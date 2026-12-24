# Comparison with the reference build

Only the pre-existing reference is measured below. The final bash argument supplies a script name for directory resolution.

```console
$ ref=/data/work/ytm/out
apk="$ref/ytm-morphe-arm64-v8a.apk"
sha256sum "$apk"
python3 -B -c 'import json,sys; p=json.load(open(sys.argv[1]))["appliedPatches"]; print(len(p),p[:1],"Disable Play Store updates" in p)' "$ref/patch-result.json"
script=$(curl -qfsSL https://raw.githubusercontent.com/binaryisok/ytmusic-revanced/876afb7ab535416d2d81d4a96dd6a1841e910ba3/scripts/verify.sh) && TMPDIR="$PWD" JAVA_TOOL_OPTIONS="-XX:-UsePerfData -Djava.io.tmpdir=$PWD" BT="$PWD/work/build-tools/android-14/" bash -c "$script" work/verify.sh "$apk" "$ref/patch-result.json"
341bd06936ecb55347ddda714911bc7dd15ed60ab36cc290d72532c6795c17d2  /data/work/ytm/out/ytm-morphe-arm64-v8a.apk
75 ['A-B loop'] False
== signature
Picked up JAVA_TOOL_OPTIONS: -XX:-UsePerfData -Djava.io.tmpdir=/data/work/ytm-out/repro
Signer #1 certificate DN: CN=ytmusic-revanced, OU=build, O=binaryisok, L=NA, ST=NA, C=IN
Signer #1 certificate SHA-256 digest: c1b66b7250cc2200072d142d5422a085956f3fc9c46957c0dbace46e522accab
Signer #1 certificate SHA-1 digest: 89176db6d1c7e2cb288c7e23605fad122eca2ccb
Signer #1 certificate MD5 digest: 764d735430ce985eb663634b81934ee6
WARNING: No SourceStamp signature
== badging
package: name='app.morphe.android.apps.youtube.music' versionCode='93554240' versionName='9.35.54' platformBuildVersionName='DEV' platformBuildVersionCode='37' compileSdkVersion='37' compileSdkVersionCodename='DEV'
== abis
abis: arm64-v8a 
== size
85371050 bytes  /data/work/ytm/out/ytm-morphe-arm64-v8a.apk
== patches
applied=75 failed=0 success=True
exit=0
```

The reference passed signature verification with a SourceStamp warning. Its package, ABI, size and patch counts agree with the brief. The stock download measured in build.md also agrees.

The repository explicitly enables `Disable Play Store updates` in build.sh (see build.md). The reference JSON membership check above returned False. This is a potential difference in the requested patch set. Its effect on the resulting APK is unknown.

No new APK or result JSON exists for comparison. The 2% size test, exact patch name comparison, package rename, ABI and signature checks for a reproduction remain open. The reference hash above identifies only the existing file.
