#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/DiVIne
echo "=== DiVIne.ini ==="
cat "$R/DiVIne.ini" 2>&1
echo ""
echo "=== outfits.txt ==="
cat "$R/outfits.txt" 2>&1
echo ""
echo "=== plugins dir ==="
ls -laR "$R/plugins" 2>&1 | head -40
echo "=== found.txt ==="
cat "$R/found.txt" 2>&1
echo "=== any readme/docs beside DiVIne ==="
find /mnt/c/Users/akclark/source/repos/git.vodka.build/target/release -maxdepth 3 -iname '*.md' -o -maxdepth 3 -iname 'readme*' 2>/dev/null | head
echo DONE