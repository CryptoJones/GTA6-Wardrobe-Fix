#!/bin/bash
# p120: locate the bank/buckme economy data in the VODKA save tree.
D=/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/data
echo "=== 1. save tree (dirs only, depth 4) ==="
find "$D" -maxdepth 4 -type d 2>/dev/null | head -40

echo "=== 2. all container dirs ==="
find "$D" -maxdepth 5 -type d -name '*~*' 2>/dev/null | head -40

echo "=== 3. files under saves, biggest 25 ==="
find "$D/saves" -type f 2>/dev/null -printf '%s %p\n' | sort -rn | head -25

echo "=== 4. PersistentLocalStorage / big blobs anywhere in data ==="
find "$D" -type f -size +50M 2>/dev/null -printf '%s %p\n' | sort -rn | head -15

echo "=== 5. grep plaintext containers for currency-ish tokens ==="
for f in $(find "$D" -type f -size -20M 2>/dev/null | head -200); do
  hit=$(strings -a "$f" 2>/dev/null | grep -iE 'buck|bank|acct|account|balance|cash|money|wallet' | head -4)
  if [ -n "$hit" ]; then
    echo "--- $f"
    echo "$hit"
  fi
done | head -60
echo "P120 DONE"