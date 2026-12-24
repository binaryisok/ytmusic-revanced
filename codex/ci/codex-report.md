Created all six deliverables in `/data/work/ytm-out/ci/`.

YAML parsing, Bash syntax, ShellCheck, actionlint, and all 16 simulated gate combinations passed.

**Remaining limitation:** A compatible native Linux ARM64 emulator archive could not be verified. No real device launch is claimed. The gate fails if neither device job proves installation and launch.

**Manifest**
```text
ci.md
ci.yml
device-test.sh
manifest.txt
measure.sh
verify-no-binaries.sh
```