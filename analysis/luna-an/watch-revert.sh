#!/bin/bash
# Watch DiVIne.log for the revert messages that distinguish WHO refills the top.
set -u
D=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/DiVIne/DiVIne.log
if ! tasklist.exe /FI "IMAGENAME eq vodka.exe" /FO CSV 2>/dev/null | grep -q vodka.exe; then
  echo "vodka.exe NOT running - nothing to watch"
  exit 0
fi
echo "watching $D for new lines (up to 45 min)"
base=$(wc -c < "$D")
echo "start size $base"
for i in $(seq 1 180); do
  sleep 15
  if ! tasklist.exe /FI "IMAGENAME eq vodka.exe" /FO CSV 2>/dev/null | grep -q vodka.exe; then
    echo "GONE after $((i*15))s"
    break
  fi
  now=$(wc -c < "$D")
  if [ "$now" != "$base" ]; then
    echo "=== NEW CONTENT at $((i*15))s ($base -> $now) ==="
    tail -c +$((base+1)) "$D" | tr -cd '\11\12\15\40-\176'
    base=$now
    echo "=== end of delta; continuing to watch ==="
  fi
done
echo "=== final ==="
tasklist.exe /FI "IMAGENAME eq vodka.exe" /FO CSV 2>&1 | tr -cd '\11\12\15\40-\176'
echo "--- full DiVIne.log ---"
cat "$D" 2>&1 | tr -cd '\11\12\15\40-\176'