#!/bin/bash
set -u
M=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods
A=$M/DiVIne.asi
T=/tmp/divine_strings.txt
strings -a -t d "$A" > "$T" 2>/dev/null
echo "total strings: $(wc -l < "$T")"
echo
echo "=== context around 'left the body incomplete' ==="
grep -n 'left the body incomplete' "$T" | head
echo "--- window ---"
n=$(grep -n 'left the body incomplete' "$T" | head -1 | cut -d: -f1)
if [ -n "$n" ]; then
  s=$((n-45)); [ $s -lt 1 ] && s=1
  e=$((n+45))
  sed -n "${s},${e}p" "$T" | tr -cd '\11\12\15\40-\176'
fi
echo
echo "=== context around 'an outfit left the body incomplete' ==="
n2=$(grep -n 'an outfit left the body incomplete' "$T" | head -1 | cut -d: -f1)
if [ -n "$n2" ]; then
  s=$((n2-30)); [ $s -lt 1 ] && s=1
  e=$((n2+30))
  sed -n "${s},${e}p" "$T" | tr -cd '\11\12\15\40-\176'
fi
echo
echo "=== all strings mentioning 'incomplete' or 'go back' or 'went back' ==="
grep -iE 'incomplete|going back|went back|revert|restore' "$T" | tr -cd '\11\12\15\40-\176' | head -30
echo
echo "=== strings mentioning 'kept for the save' region ==="
n3=$(grep -n 'kept for the save' "$T" | head -1 | cut -d: -f1)
if [ -n "$n3" ]; then
  s=$((n3-40)); [ $s -lt 1 ] && s=1
  e=$((n3+40))
  sed -n "${s},${e}p" "$T" | tr -cd '\11\12\15\40-\176'
fi