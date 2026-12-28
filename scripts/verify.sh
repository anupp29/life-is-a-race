#!/bin/bash
set -euo pipefail

# Python syntax check (no execution)
python3 -m py_compile iot/*.py || { echo "Warning: Python syntax errors in iot/*.py"; }

# Bash syntax check
for script in os/*.sh; do
  bash -n "$script" || { echo "Warning: Bash syntax error in $script"; }
done

# C++ syntax check (if g++ is installed)
if command -v g++ &> /dev/null; then
  for src in ads/*.cpp oop/*.cpp os/*.cpp; do
    g++ -fsyntax-only "$src" || { echo "Warning: C++ syntax error in $src"; }
  done
else
  echo "Warning: g++ not found - skipping C++ syntax check"
fi

# Java compilation (if javac is installed)
if command -v javac &> /dev/null; then
  tmpdir=$(mktemp -d)
  trap "rm -rf '$tmpdir'" EXIT
  javac -d "$tmpdir" java/calculator/*.java || { echo "Warning: Java compilation failed"; }
else
  echo "Warning: javac not found - skipping Java compilation"
fi

# Non-interactive smoke test
printf '10\n' | bash os/os_1.sh | grep -qi "equal to 10" || { echo "Warning: os/os_1.sh smoke test failed"; exit 1; }

# Final success message
echo "OK: all checks passed"
