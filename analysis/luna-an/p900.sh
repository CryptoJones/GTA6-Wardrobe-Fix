#!/usr/bin/env bash
set -u
D="/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/DiVIne"
echo "=== ini backups present ==="
ls -la "$D" 2>/dev/null | grep -i ini
echo
echo "=== current ini (closet-ish keys) ==="
grep -Ei 'keep_clothes|replace_last|rest_save|fitness_keep' "$D/DiVIne.ini" 2>/dev/null
echo
echo "=== ini backup diffs ==="
for f in "$D"/DiVIne.ini.bak-*; do
  [ -f "$f" ] || continue
  echo "--- diff $f  vs current ---"
  diff "$f" "$D/DiVIne.ini" 2>/dev/null | head -30
done
echo
echo "=== all logs ==="
ls -la "$D"/DiVIne.log* 2>/dev/null
echo
echo "=== grep 'going back' / 'incomplete' / 'faulted' across all logs ==="
grep -nEi 'going back|incomplete|faulted' "$D"/DiVIne.log* 2>/dev/null | tail -40
echo "(end grep)"
echo
echo "=== log line count NOW (marker for the repro) ==="
wc -l "$D/DiVIne.log" 2>/dev/null
echo
echo "=== last 25 log lines ==="
tail -25 "$D/DiVIne.log" 2>/dev/null
