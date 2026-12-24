**Reproduction blocked by conflicting hard rules.** The required build directory is outside the permitted output directory, which itself prohibits APKs.

- Dependencies fetched successfully in 1.98 seconds.
- Stock APK size and SHA-256 matched exactly.
- Existing reference APK passed verification with 75 patches and zero failures.
- No fresh APK was produced.

**Manifest — `/data/work/ytm-out/repro/`**

- [build.md](./build.md)
- [repro-diff.md](./repro-diff.md)
- [manifest.txt](./manifest.txt) — includes every temporary dependency file created and subsequently removed.