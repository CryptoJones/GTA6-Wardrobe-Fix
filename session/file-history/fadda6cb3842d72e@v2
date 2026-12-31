#!/bin/bash
# p131: what do DiVIne's replace_last / keep_clothes do? Find the mod's UI labels.
M=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods
D="$M/DiVIne"
A="$M/DiVIne.asi"

echo "=== 1. DiVIne strings: every ini key name (context) ==="
LC_ALL=C strings -a -n 4 "$A" 2>/dev/null | grep -nE '^(replace_last|keep_clothes|rest_save|stay_clean|relationship_lock|warp_in|ped_mode|item_missing|item_found|markers|map_cards)$' | head -40

echo "=== 2. DiVIne strings containing 'replace' ==="
LC_ALL=C strings -a -n 6 "$A" 2>/dev/null | grep -i 'replace' | cut -c1-220 | head -30

echo "=== 3. DiVIne strings: closet / wardrobe / wear / strip / undress ==="
LC_ALL=C strings -a -n 5 "$A" 2>/dev/null | grep -iE 'closet|wardrobe|wear|strip|undress|equip|take off|remove' | cut -c1-220 | head -50

echo "=== 4. outfits.txt ==="
cat "$D/outfits.txt" 2>&1 | head -40

echo "=== 5. found.txt ==="
cat "$D/found.txt" 2>&1

echo "=== 6. DiVIne.log HEAD ==="
head -25 "$D/DiVIne.log" 2>&1

echo "=== 7. plugins dir ==="
ls -la "$D/plugins/" 2>&1 | head -20
echo P131 DONE