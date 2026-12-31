#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
M="$R/mods"

echo "=== 1. DiVIne.ini ==="
cat -A "$M/DiVIne/DiVIne.ini" 2>&1 | LC_ALL=C tr -cd '\11\12\15\40-\176' | head -60

echo "=== 2. DiVIne.log (full, 2681 B) ==="
LC_ALL=C tr -cd '\11\12\15\40-\176' < "$M/DiVIne/DiVIne.log" 2>&1 | head -60

echo "=== 3. found.txt / places.txt ==="
cat "$M/DiVIne/found.txt" 2>&1; echo "---"; cat "$M/DiVIne/places.txt" 2>&1

echo "=== 4. mods tree, depth 3 ==="
find "$M" -maxdepth 3 2>/dev/null | head -40

echo "=== 5. any viper* file anywhere under release (depth 5) ==="
find "$R" -maxdepth 5 -iname '*viper*' 2>/dev/null | head -30
echo P149 DONE
