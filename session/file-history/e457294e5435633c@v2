#!/bin/bash
# p121: correct paths. Economy data hunt in the VODKA save tree.
R=/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/data/7952987A
S=$R/saves/0009000000000001/00000000-0000-0000-0000-00007952987a

echo "=== 1. per-container file listing ==="
for c in "$S"/*~*; do
  echo "### $(basename "$c")"
  find "$c" -type f -printf '%s\t%p\n' 2>/dev/null | sort -rn | head -8
done

echo "=== 2. whole 7952987A tree, biggest 30 files ==="
find "$R" -type f -printf '%s\t%p\n' 2>/dev/null | sort -rn | head -30

echo "=== 3. storage subdir listing ==="
ls -lR "$R/storage" 2>&1 | head -40
echo "P121 DONE"