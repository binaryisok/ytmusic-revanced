# Static APK comparison — identical inputs (smoke test only)

| Metric | Stock | Patched | Delta | Unit |
|---|---:|---:|---:|---|
| apk_bytes | 71412054 | 71412054 | 0 | bytes |
| dex_bytes | 32848568 | 32848568 | 0 | bytes |
| native_lib_bytes | 39646280 | 39646280 | 0 | bytes |
| resource_bytes | 20349562 | 20349562 | 0 | bytes |
| entry_count | 5084 | 5084 | 0 | entries |
| largest_01_bytes | 26360184 | 26360184 | 0 | bytes |
| largest_02_bytes | 10458184 | 10458184 | 0 | bytes |
| largest_03_bytes | 8412820 | 8412820 | 0 | bytes |
| largest_04_bytes | 8044284 | 8044284 | 0 | bytes |
| largest_05_bytes | 7831648 | 7831648 | 0 | bytes |
| largest_06_bytes | 7663232 | 7663232 | 0 | bytes |
| largest_07_bytes | 7147648 | 7147648 | 0 | bytes |
| largest_08_bytes | 3849542 | 3849542 | 0 | bytes |
| largest_09_bytes | 3780400 | 3780400 | 0 | bytes |
| largest_10_bytes | 863168 | 863168 | 0 | bytes |

Stock SHA-256 `23166b0b6356bfd105db1174dc3f87a3f9f8b6c21a32946acb5fc84106095d6f`

Patched SHA-256 `23166b0b6356bfd105db1174dc3f87a3f9f8b6c21a32946acb5fc84106095d6f`

## Largest files by uncompressed size

| Rank | Stock entry | Bytes | Patched entry | Bytes |
|---:|---|---:|---|---:|
| 1 | `lib/arm64-v8a/libgoogle3.so` | 26360184 | `lib/arm64-v8a/libgoogle3.so` | 26360184 |
| 2 | `resources.arsc` | 10458184 | `resources.arsc` | 10458184 |
| 3 | `classes.dex` | 8412820 | `classes.dex` | 8412820 |
| 4 | `classes3.dex` | 8044284 | `classes3.dex` | 8044284 |
| 5 | `classes2.dex` | 7831648 | `classes2.dex` | 7831648 |
| 6 | `classes4.dex` | 7663232 | `classes4.dex` | 7663232 |
| 7 | `lib/arm64-v8a/libcronet.151.0.7922.83.so` | 7147648 | `lib/arm64-v8a/libcronet.151.0.7922.83.so` | 7147648 |
| 8 | `res/7Yz` | 3849542 | `res/7Yz` | 3849542 |
| 9 | `lib/arm64-v8a/libicing.so` | 3780400 | `lib/arm64-v8a/libicing.so` | 3780400 |
| 10 | `lib/arm64-v8a/libgvr_audio.so` | 863168 | `lib/arm64-v8a/libgvr_audio.so` | 863168 |
