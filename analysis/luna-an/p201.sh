#!/bin/bash
set -u
M=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods
echo "=== mods/DiVIne dir ==="
ls -la "$M/DiVIne" 2>&1 | tr -cd '\11\12\15\40-\176'
echo
echo "=== mods/ top ==="
ls -la "$M" 2>&1 | tr -cd '\11\12\15\40-\176'
echo
echo "=== outfits.txt (verbatim, cat -A first 40 lines) ==="
cat -A "$M/DiVIne/outfits.txt" 2>&1 | head -40 | tr -cd '\11\12\15\40-\176'
echo
echo "=== outfits.txt byte count / line count ==="
wc -c "$M/DiVIne/outfits.txt" 2>&1
wc -l "$M/DiVIne/outfits.txt" 2>&1
echo
echo "=== any README/txt/doc in DiVIne ==="
for f in "$M/DiVIne"/*; do
  echo "--- $f ($(wc -c < "$f") bytes)"
done
echo
echo "=== DiVIne.ini verbatim ==="
cat "$M/DiVIne/DiVIne.ini" 2>&1 | tr -cd '\11\12\15\40-\176'