# Merging Morphe and ReVanced Extended (RVX): what works, what cannot

Measured on YouTube Music **9.15.51** (the version both patch sets support), with
morphe-desktop 2.8.0 loading `patches-2.7.0.mpp` (Morphe) and the RVX bundle
resolved from `github.com/anddea/revanced-patches` (v4.4.0-dev.9).

## Results

| configuration | applied | failed | notes |
|---|---|---|---|
| Morphe alone | 75 | 0 | every feature present |
| RVX alone | 44 | 0 | every feature present |
| both bundles, no selection | 87 applications, 76 unique | 33 | four features lost outright |
| both, RVX copies disabled by index | 83 | 16 | Morphe's copies then fail instead |

## Why the union is not a simple merge

Two independent obstacles:

1. **Shared patch class.** Both bundles ship a `LithoFilterPatch` (the shared
   machinery for filtering feed and player components). Whichever bundle runs
   second throws:

   ```
   ERROR: The patch "Hide ads" depends on "LithoFilterPatch.lithoFilterPatch", which raised an exception
   ```

   That removes Hide ads, Downloads, Return YouTube Dislike and Third-party lyrics
   from the merged build entirely, because both copies of each name fail.

2. **Index selection is per patch-run, not per bundle.** `--di`/`--ei` do work
   (a disabled patch prints `Skipping disabled: <name>`), but the index space is
   the list the patcher considers for that APK, in the order it considers it.
   In this build RVX's patches occupy the low indexes: `--di=8` is RVX's
   *Hide ads*, `--di=48` is *Return YouTube Username*, `--di=49` is
   *Settings for YouTube Music*. Disabling an RVX copy does not hand the feature
   to Morphe, because RVX ran first and its litho patch is what Morphe's copy
   then trips over.

   The `list-patches` indexes are a different space (Morphe's Hide ads is 5,
   RVX's copy 336 there), so a script cannot map one to the other without
   enumerating the patch run, which is what `index-map.tsv` does.

## What ships today

The union that keeps every feature is built on **9.35.54**: Morphe's 75 patches
plus the two RVX patches that apply cleanly and add behaviour Morphe lacks
(`Disable edge-to-edge display`, `Spoof Wi-Fi connection`).

- 77 patches applied, 0 failed
- 86,833,572 bytes, signed
- sha256 `809903181d7f109a81b14dcf47045970fe94af47110144e4756b17be718f1389`

On 9.35.54 the RVX set contributes only those two because its own supported bases
are 9.15.51 and 8.x; 26 of its 30 unique patches do not match 9.35.54 code.

## The path to a genuine union, if it is wanted

Take RVX as the base patcher (it is the set with the litho patches that win the
first position) and add Morphe's non-duplicate patches by index, accepting that
Morphe's litho-dependent patches cannot be included. That is a real trade: RVX's
44 + Morphe's non-litho extras, rather than Morphe's 75 + RVX's extras.
