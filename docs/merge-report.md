# Merged build: Morphe + ReVanced Extended (RVX)

Goal: one signed arm64-v8a APK carrying the best of both patch sets, with a written record of what each side contributed and what could not be merged.

## What was actually built

| | |
|---|---|
| base | YouTube Music 9.35.54, arm64-v8a, sha256 `23166b0b6356bfd105db1174dc3f87a3f9f8b6c21a32946acb5fc84106095d6f` |
| patchers | morphe-desktop 2.8.0 (one process, two bundles) |
| bundles | morphe-patches 2.7.0 (`.mpp`) + ReVanced Extended v4.4.0-dev.9 (`.mpp`, resolved by the CLI from `github.com/anddea/revanced-patches`) |
| patches applied | **77** (75 from Morphe + 2 from RVX), **0 failed** |
| output | 86,833,572 bytes, signed, package `app.morphe.android.apps.youtube.music`, versionCode 93554240 |
| sha256 | `809903181d7f109a81b14dcf47045970fe94af47110144e4756b17be718f1389` |

The two RVX patches that survive on this base and are worth having:

- `Disable edge-to-edge display`
- `Spoof Wi-Fi connection`

Two more RVX-only patches apply but are deliberately excluded from the shipped build, because both are packaging hacks with side effects:

- `Change version code` — sets versionCode to 2147483647. Morphe's `Disable Play Store updates` already handles update blocking more cleanly.
- `Change installer package name` — can confuse package managers and backups for no user benefit.

## Why the union is small

The two sets target different app versions.

| | Morphe 2.7.0 | RVX v4.4.0-dev.9 |
|---|---|---|
| YouTube Music patches available | 83 (75 enabled by default) | 53 |
| versions it targets | 9.35.54, 9.15.51 | 9.15.51, 8.30.54, 8.28.54, 8.12.54 |
| patch names shared with the other set | 23 | 23 |

- **23 duplicate names** resolve to Morphe's implementation. Reason: Morphe 2.7.0 is four months newer, its fingerprints are built against 9.35.54, and when both were enabled in the same run the RVX copies failed to match the code (`Failed to match the fingerprint`, e.g. `Disable dislike redirection`).
- **30 RVX-only names**. On 9.35.54 only 4 of them match the code at all, and 2 of those 4 are the packaging hacks above. The other 26 are skipped by the patcher as incompatible with this base — they were written against 9.15.51 and 8.x.

The 26 that cannot be merged onto 9.35.54:

Bitrate default value, Bypass image region restrictions, Certificate spoof, Change share sheet, Custom branding for YouTube Music, Disable Cairo splash animation, Disable forced auto captions, Disable music video in album, Enable debug logging, Enable landscape mode, Flyout menu components, Hide account components, Hide action bar components, Hide overlay filter, Hide player overlay filter, Navigation bar components, Player components, Restore old style library shelf, Return YouTube Username, Settings for YouTube Music, Spoof app version for lyrics, Track crossfade, Translations for YouTube Music, Video playback, Visual preferences icons for YouTube Music, Watch history.

None of these are silently dropped: this list is the record.

## The one way to get a real union

Both sets support **9.15.51** (Morphe 75 patches, RVX 44 patches). A build on that base would carry a genuine union of both. It is blocked on one file: no free source I can reach publishes the stock 9.15.51 APK. archive.org's mirror holds 9.35.54, 9.50.51 and 9.51.51; Aptoide holds 9.51.51, 9.46.51, 9.45.51 and 6.42.52; APKMirror has 9.15.51 but answers every non-browser request with a Cloudflare challenge.

Give the build that APK, or let it through APKMirror once, and the union build follows directly with the same pipeline.

## CI build (authoritative numbers)

The `universal-device` workflow builds the merged APK too, so all three signed APKs land in one artifact (`universal-apk`). Numbers from run 51636735435:

| | |
|---|---|
| patches applied | **78** = 76 from the Morphe pass (75 defaults + `Disable Play Store updates`) + 2 from RVX |
| output | `ytmusic-merged-9.35.54-arm64-v8a.apk`, 86,948,319 bytes, signed `CN=ytmusic-revanced` |
| sha256 | `e42efb1684e3860e6816fbd9c66ed3cdff3d948e87ec3f6ffc505ab7e62a4476` |

The 77-patch figure above is the earlier box build, made before the merged pass ran `build.sh` with `Disable Play Store updates` enabled. **78 is the current count.** Any document or message that says 77 is stale.

Also established on the device side: the launcher activity is renamed to `.morphe_black_1`, so scripted launches must use a launcher intent, and Google sign-in needs the Morphe GmsCore companion (`app.revanced.android.gms`). See `docs/device-proof.md`.

## Reproduce

```bash
scripts/build.sh                                   # Morphe-only arm64 build
scripts/merge-build.sh  # merged build: Morphe + RVX-only patches that apply
```
