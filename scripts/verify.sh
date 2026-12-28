#!/usr/bin/env bash
set -euo pipefail

echo "=== Python syntax check (iot/*.py) ==="
python3 -m py_compile iot/*.py
echo "OK: Python syntax check passed"

echo "=== Shell syntax check (os/*.sh) ==="
for f in os/*.sh; do
    bash -n "$f"
done
echo "OK: Shell syntax check passed"

echo "=== C++ syntax check (ads/, oop/, os/) ==="
if command -v g++ >/dev/null 2>&1; then
    for f in ads/*.cpp oop/*.cpp os/*.cpp; do
        g++ -fsyntax-only "$f"
    done
    echo "OK: C++ syntax check passed"
else
    echo "WARN: g++ not installed - skipping C++ syntax check"
fi

echo "=== Java compile check (java/calculator/*.java) ==="
if command -v javac >/dev/null 2>&1; then
    tmp_dir="$(mktemp -d)"
    trap 'rm -rf "$tmp_dir"' EXIT
    javac -d "$tmp_dir" java/calculator/*.java
    echo "OK: Java compile check passed"
else
    echo "WARN: javac not installed - skipping Java compile check"
fi

echo "=== Smoke tests (os/os_1.sh) ==="
printf '10\n' | bash os/os_1.sh | grep -qi "equal to 10"
printf '9\n'  | bash os/os_1.sh | grep -qi "lesser than 10"
printf '15\n' | bash os/os_1.sh | grep -qi "greater than 10"
echo "OK: Shell smoke tests passed"

echo "OK: all checks passed"
