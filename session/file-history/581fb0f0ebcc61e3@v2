#!/bin/bash
A=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/DiVIne.asi
S=$(mktemp)
strings -n 3 "$A" > "$S" 2>/dev/null
echo "=== context: lines 20240-20300 (settings table) ==="
sed -n '20240,20300p' "$S"
echo "=== context: lines 20360,20400 ==="
sed -n '20360,20400p' "$S"
echo "=== all clothing-ish words anywhere ==="
grep -inE 'shirt|torso|jacket|nude|topless|bare|underwear|bra|hoodie|vest|coat|pants|shorts' "$S" | head -60
echo "=== the 'dress' family of strings, full ==="
grep -n 'dress' "$S" | head -40
echo "=== keys near 'keep_clothes' by byte offset (raw) ==="
grep -aboE 'keep_clothes' "$A" | head -3
echo DONE
rm -f "$S"