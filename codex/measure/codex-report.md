Completed the measurement harness in `/data/work/ytm-out/measure/`.

**Validation passed:** Bash syntax, Python compilation, JSON schema, Markdown consistency, and synthetic tests for all 10 device metrics.

The static smoke test used the verified stock APK against itself because only 188 MB of disk space was available. No patched APK or device measurements were obtained.

| Static metric | Stock |
|---|---:|
| APK bytes | 71,412,054 |
| DEX bytes | 32,848,568 |
| Native library bytes | 39,646,280 |
| Resource bytes | 20,349,562 |
| ZIP entries | 5,084 |

Command evidence and limitations are documented in `measure-method.md`. No APK binaries were saved.

**Manifest**
```text
docs/measure-method.md
docs/numbers.md
manifest.txt
measure-method.md
measure-static.py
measure.sh
measurements.json
numbers.md
```