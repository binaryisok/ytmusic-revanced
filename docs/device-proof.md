# Device proof: what CI can and cannot show

Three emulator runs on GitHub-hosted `ubuntu-latest` runners established the limit below. Read this before spending another run.

## The limit

A GitHub-hosted runner has no `/dev/kvm` on most instances, so the emulator falls back to TCG software emulation. Under TCG the device boots (about 10.5 minutes for API 34 x86_64 with `-accel off`), installs the APK, and then dies: `system_server` wedges and the Android system restarts while the 129 MB universal APK is being installed and launched.

What CI therefore proves, and what it does not:

| claim | proven in CI |
|---|---|
| the APK installs on API 34 x86_64 | **yes** - `adb install` returns `Success` (twice, runs 51631062125 and 51636735435) |
| the installed package carries patch output | **yes** - package is `app.morphe.android.apps.youtube.music` (GmsCore support patch) and `versionCode=2147483647` (Disable Play Store updates patch) |
| the app reaches its first screen | **no** - see the failure below |
| a patch is visibly working (no ads, unlocked UI) | **no** - needs a real device |

Visual proof comes from a physical phone. Do not spend another runner cycle expecting a different result.

## What the failure actually looks like

Run 51636735435, device-evidence artifact 17790507610:

- `18:08:07` install `Success`; package renamed and versionCode patched.
- `18:08:07` `focus-post-install.txt` shows `mCurrentFocus=Window{... com.android.settings/com.android.settings.FallbackHome}`, and `screen-00-post-install-pre-launch.png` shows **"Process system isn't responding"**. The emulator's own system process was already failing **before** the app was launched. This screenshot is the reason the negative is attributed to the runner and not to the APK.
- `18:09:12` ANR in `com.google.android.gms`, `18:09:22` ANR in `com.android.phone`, `18:09:27` ANR in `com.google.android.as`, `18:12:02` ANR in gms again.
- `18:17:42` `system_server` dies: `DeadSystemException: The system died`, `ActivityManager has died`. `uiautomator` can no longer attach (`registerUiTestAutomationService ... on a null object reference`), so there is no view dump.
- No `Start proc ... app.morphe.android.apps.youtube.music` line exists in 3.8 MB of logcat: the app process never started, because the activity manager was already wedged.

## Things this taught us about the APK

1. **The launcher activity is renamed.** `am start -n <pkg>/com.google.android.apps.youtube.music.activity.MusicActivity` returns `Error type 3 ... Activity class does not exist`. The patched entry activity is `app.morphe.android.apps.youtube.music/.morphe_black_1` (observed as `mFocusedApp` in run 51631062125). Anything scripted must launch by launcher intent (`monkey -p <pkg> -c android.intent.category.LAUNCHER 1`), never by the stock class name.
2. **A GmsCore companion app is required for account sign-in.** The patch source (`patches/src/main/kotlin/app/morphe/patches/music/misc/gms/`) renames the package to `app.morphe.android.apps.youtube.music` and redirects Google services to a GmsCore implementation under the legacy vendor id `app.revanced`. The companion build used here is verified in CI: package `app.revanced.android.gms`, signed v2+v3 by `CN=Morphe, O=MorpheApp`.
3. **The app itself should open without the companion**; only sign-in and other Google-service features need it. That part is not proven either, for the same emulator reason.

## How the CI job is wired

- `kvm preflight` tests `/dev/kvm` for read+write and chooses the emulator options: `-accel on` when usable, otherwise `-accel off -no-metrics` with `ANDROID_I_WANT_MY_TCG=yes` and `emulator-boot-timeout: 1800`. Without that variable the emulator action appends `-accel off` anyway and the emulator then refuses to start with `Software CPU emulation (-accel off) is not supported`.
- The emulator action runs each line of `script:` in its own shell, so the script must be **one command**: `bash scripts/device-test.sh "<apk>" "$PATCHED_PKG"`.
- `scripts/device-test.sh` records: install result, package identity, the focus line before install, right after install and at launch, a 75 second quiet period after boot before installing, `hide_error_dialogs`, screenshots at pre-launch / first screen / home feed, `uiautomator` dumps, full logcat, and the running process.
