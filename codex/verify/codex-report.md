Completed the verification harness, installation guide, and report.

- All three scripts are executable and pass `bash -n`.
- Stock, independently patched, and MicroG-RE APKs passed signature and alignment checks.
- The independent build applied 76 patches with zero failures.
- Final binary scan found zero violations.
- **Device installation and launch remain unverified.** The original reference build was unavailable on this VM.

Full command output and findings are in [report.md](./report.md).

**Manifest — `/data/work/ytm-out/verify/`**

```text
check-no-binaries.sh
diff-stock.sh
docs/install.md
docs/limits.md
manifest.txt
report.md
verify-apk.sh
```