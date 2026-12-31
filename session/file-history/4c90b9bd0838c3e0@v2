#!/bin/bash
A=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/DiVIne.asi
echo "=== file type ==="
file "$A" 2>/dev/null
head -c 64 "$A" | od -c | head -4
echo "=== strings: the two suspect keys + neighbours ==="
strings -n 4 "$A" 2>/dev/null | grep -nE 'keep_clothes|replace_last|fitness_keep|rest_save' | head -20
echo "=== strings: clothing / top / outfit / wardrobe terms ==="
strings -n 5 "$A" 2>/dev/null | grep -iE '^(keep|replace|restore|auto|redress|dress|undress|top|torso|outfit|wardrobe|clothes)' | sort -u | head -60
echo "=== strings: anything about putting clothing back ==="
strings -n 6 "$A" 2>/dev/null | grep -iE 'put.*back|back on|re-?equip|re-?dress|last worn|previous' | sort -u | head -30
echo "=== is it Haxe? ==="
strings -n 8 "$A" 2>/dev/null | grep -iE 'haxe|neko|cpp|rustc|gnu c' | sort -u | head -10
echo DONE