#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

assert_output() {
    local script="$1"
    local input="$2"
    local expected="$3"
    local output
    output="$(printf '%s\n' "$input" | bash "$script")"
    if ! grep -qi -- "$expected" <<<"$output"; then
        echo "FAIL: $script with input '$input' did not match '$expected'" >&2
        echo "  Got: $output" >&2
        exit 1
    fi
}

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
assert_output os/os_1.sh "10" "equal to 10"
assert_output os/os_1.sh "9"  "lesser than 10"
assert_output os/os_1.sh "0"  "lesser than 10"
assert_output os/os_1.sh "15" "greater than 10"
echo "OK: os_1.sh smoke tests passed"

echo "=== Smoke tests (os/os_2.sh) ==="
assert_output os/os_2.sh "5"  "Factorial of 5 --> 120"
assert_output os/os_2.sh "0"  "Factorial of 0 --> 1"
assert_output os/os_2.sh "-2" "Enter non -ve integer"
echo "OK: os_2.sh smoke tests passed"

echo "OK: all checks passed"
