#!/bin/bash
set -u
D='/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/DiVIne'
echo "=== vodka ==="
tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>&1 | tr -cd '\11\12\15\40-\176'
echo "=== DiVIne.log ==="
ls -l "$D/DiVIne.log"
cat "$D/DiVIne.log"
echo "=== run log tail ==="
ls -l /mnt/c/Users/akclark/p50-run.log
tail -n 25 /mnt/c/Users/akclark/p50-run.log | tr -cd '\11\12\15\40-\176'