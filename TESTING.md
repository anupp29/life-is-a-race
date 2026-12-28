# Testing Guide

## Exact Verification Command

```bash
bash scripts/verify.sh
```

Configured in `.aidlc/verify.yaml` under `abca_testing.unit_tests`.

## What `scripts/verify.sh` Checks

- **Python (`iot/*.py`):** `python3 -m py_compile` (syntax check only — never execute directly because scripts import `RPi.GPIO` and loop forever).
- **Shell (`os/*.sh`):** `bash -n` syntax check on all shell scripts (must use Unix LF line endings; enforced by `.gitattributes`).
- **C++ (`ads/*.cpp`, `oop/*.cpp`, `os/*.cpp`):** `g++ -fsyntax-only` when `g++` is installed.
- **Java (`java/calculator/*.java`):** compiles into a temporary directory via `javac` when `javac` is installed (skipped with warning otherwise).
- **Smoke tests (`os/os_1.sh`):** non-interactive piped stdin checks for `10`, `9`, and `15`.

## Mandatory Rules

- Never execute `iot/*.py` directly on headless hosts.
- Never run interactive `os/*.sh` scripts without piped stdin.
- Never commit newly compiled `.class` or `a.out` binaries.
- Keep shell scripts on Unix LF (`\n`) line endings.
