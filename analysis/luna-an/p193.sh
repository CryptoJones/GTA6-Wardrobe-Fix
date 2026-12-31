#!/bin/bash
A=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/DiVIne.asi
S=$(mktemp)
strings -n 3 "$A" > "$S" 2>/dev/null
echo "=== 46700-46870 : clothing component table + dress logic ==="
sed -n '46700,46870p' "$S" | nl -ba -v46700
echo DONE
rm -f "$S"