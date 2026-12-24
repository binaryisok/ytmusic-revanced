# ytmusic-revanced

Reproducible, CI-built patched YouTube Music for **non-root** Android.

- Patching engine: [Morphe](https://github.com/MorpheApp/morphe-patches) (the live successor to ReVanced Patches, which has been DMCA-blocked on GitHub since 2026-03-24).
- Google-account support on a non-root device: [MicroG-RE](https://github.com/MorpheApp/MicroG-RE).
- Target device: OnePlus 9 Pro (`arm64-v8a`), Android 11+. A universal build (arm64-v8a + x86_64) is also produced so the same artifact can be installed on an emulator.

## What this repo contains

Code, CI and documentation only. **No Google APK, no patched APK and no GmsCore binary is ever committed.** The base APK is downloaded at build time and pinned by SHA-256; built APKs are published as CI artifacts and release assets only.

## Build

```bash
scripts/fetch-deps.sh          # morphe-desktop, patches, Android build-tools
scripts/build.sh               # base APK -> patched, aligned, signed APKs in out/
scripts/verify.sh out/*.apk    # signature, badging, ABI set, patch count
```

## CI

- `build.yml` — fetch base APK, verify its SHA-256, patch, align, sign, verify, upload artifacts.
- `device-test.yml` — boot an Android emulator (KVM), install the universal APK, launch it, wait for the first activity, capture a screenshot and logcat, fail if the app does not reach the first screen.
- `measure.yml` — stock vs patched: APK size, install size, cold start, idle CPU, PSS, manifest component counts.

Green means **installed and launched**, never merely built.

## Docs

- [docs/patches.md](docs/patches.md) — every applied patch and what it does.
- [docs/install.md](docs/install.md) — installing on the phone, with MicroG-RE.
- [docs/numbers.md](docs/numbers.md) — measured before/after numbers.

## Legal

Patching Google's client breaches Google's terms of service. This repository ships no Google code and no modified application; it documents a build that a device owner runs on their own device, for personal use.
