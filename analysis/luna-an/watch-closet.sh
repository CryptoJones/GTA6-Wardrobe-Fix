#!/bin/bash
D=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/DiVIne/DiVIne.log
base=$(wc -c < "$D")
for i in $(seq 1 120); do
  sleep 10
  if ! tasklist.exe /FI "IMAGENAME eq vodka.exe" /FO CSV 2>/dev/null | grep -q vodka.exe; then
    echo "GONE after $((i*10))s"; break
  fi
  now=$(wc -c < "$D")
  if [ "$now" != "$base" ]; then
    echo "LOG GREW at $((i*10))s: $base -> $now"
    tail -c 3000 "$D"
    break
  fi
done
echo "=== final ==="
tasklist.exe /FI "IMAGENAME eq vodka.exe" /FO CSV 2>&1 | tr -cd '\11\12\15\40-\176'
wc -c < "$D"
