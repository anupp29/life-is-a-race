# Verification and Testing Guidelines

## Verification Command
Run the verification script:
```bash
bash scripts/verify.sh
```

## Important Notes
- **Never execute** `iot/*.py` directly (uses RPi.GPIO and loops infinitely)
- **Never run** interactive `os/*.sh` scripts without piped stdin
- **Never commit** newly compiled `.class` or `a.out` binaries

## What the Script Checks
1. Python syntax (no execution)
2. Bash syntax (no execution)
3. C++ syntax (if g++ is installed)
4. Java compilation (if javac is installed)
5. Non-interactive smoke test on `os/os_1.sh`

## Success Output
If all checks pass, you'll see:
```
OK: all checks passed
```