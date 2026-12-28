#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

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
printf '0\n'  | bash os/os_1.sh | grep -qi "lesser than 10"
printf '15\n' | bash os/os_1.sh | grep -qi "greater than 10"
echo "OK: os_1.sh smoke tests passed"
printf -- '-5\n' | bash os/os_1.sh | grep -qi "lesser than 10"
printf -- '-5\n' | bash os/os_1.sh | grep -qi "lesser than 10"

echo "=== Smoke tests (os/os_2.sh) ==="
printf '5\n'  | bash os/os_2.sh | grep -qi "Factorial of 5 --> 120"
printf '0\n'  | bash os/os_2.sh | grep -qi "Factorial of 0 --> 1"
printf -- '-2\n' | bash os/os_2.sh | grep -qi "Enter non -ve integer"
echo "OK: os_2.sh smoke tests passed"
printf '1\n' | bash os/os_2.sh | grep -qi "Factorial of 1 --> 1"
printf '1\n' | bash os/os_2.sh | grep -qi "Factorial of 1 --> 1"

echo "OK: all checks passed"
