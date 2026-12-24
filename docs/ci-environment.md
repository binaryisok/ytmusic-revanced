# CI environment findings (measured, 2026-12-24)

Probes are in `.github/workflows/probe.yml` and `.github/workflows/probe-arm.yml`.

| runner | /dev/kvm | Android SDK preinstalled | APKMirror (variant page) | archive.org |
|---|---|---|---|---|
| `ubuntu-latest` (x86_64) | yes (`crw-rw---- root kvm`) | no | **403 + Cloudflare challenge** | 302, works |
| `ubuntu-24.04-arm` (arm64) | **no** | no | not tested | not tested |

Consequences:

1. **The device proof must run on the x86_64 runner**, because that is the only runner with KVM. The arm64 runner cannot accelerate an arm64 emulator, so it cannot boot one in reasonable time.
2. An x86_64 emulator cannot install an arm64-only APK (`INSTALL_FAILED_NO_MATCHING_ABIS`), so the device job needs a **universal APK that carries x86_64 native libraries**.
3. The stock x86_64 APK for YouTube Music 9.35.54 is only published on APKMirror, which returns a Cloudflare challenge to both the build boxes and the runners. Until that file is obtained, `device-test` cannot pass, and the workflow says so explicitly instead of going green on a build-only run.

The arm64 APK that ships to the phone is built and signed today; it is verified statically (signature, badging, ABI set, 75/75 patches). It is not yet proven on a device. That gap closes only with the universal build.
