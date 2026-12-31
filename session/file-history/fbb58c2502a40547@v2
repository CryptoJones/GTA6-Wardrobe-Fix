#!/bin/bash
set -u
L=/mnt/c/Users/akclark/p50-run.log
echo "=== size/mtime ==="
ls -l --time-style=full-iso "$L"
echo "=== clothing-ish lines (last 40) ==="
grep -a -i -E 'cloth|wardrobe|outfit|topless|torso|shirt|ped.*component|drawables' "$L" | tail -40
echo "=== distinct message shapes, top 40 by count ==="
sed -e 's/^[^ ]* //' "$L" | sed -E 's/[0-9]+/N/g' | sort | uniq -c | sort -rn | head -40