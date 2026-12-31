#!/bin/bash
# What does LARP_CONTROLS do, and what is the LARP_INPUT_SCRIPT format?
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/crates

echo "=== A. LARP_CONTROLS sites ==="
grep -rn 'LARP_CONTROLS' "$R" 2>/dev/null | head -30

echo
echo "=== B. LARP_INPUT_SCRIPT sites ==="
grep -rn 'LARP_INPUT_SCRIPT' "$R" 2>/dev/null | head -20

echo
echo "=== C. script parser: context around the var read ==="
F=$R/larp-hle/src/modules/gameinput.rs
L=$(grep -n 'LARP_INPUT_SCRIPT' "$F" | head -1 | cut -d: -f1)
echo "hit at line $L"
if [ -n "$L" ]; then
  S=$((L-70)); [ $S -lt 1 ] && S=1
  E=$((L+40))
  sed -n "${S},${E}p" "$F"
fi