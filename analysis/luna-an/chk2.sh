#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
echo "=== patch strings in deps/vodka.exe ==="
for s in "the title may reach the host network" "connectivity hint reported" "net: the title"; do
  n=$(grep -ac "$s" "$R/deps/vodka.exe" 2>/dev/null)
  echo "  [$s] -> $n"
done
echo "=== LARP_NET / LARP_NET_LEVEL in binary ==="
grep -ac 'LARP_NET_LEVEL' "$R/deps/vodka.exe" 2>/dev/null
grep -ac 'LARP_NET' "$R/deps/vodka.exe" 2>/dev/null
echo "=== timestamps ==="
ls -l --time-style=+%m-%d_%H:%M "$R/deps/vodka.exe" "$R/vodka.exe" 2>&1
echo "=== is cargo still alive? ==="
ps aux | grep -c '[c]argo'
echo END
