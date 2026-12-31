#!/bin/bash
echo "=== appdata tree ==="
ls -la "/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/" 2>&1
echo "=== logs anywhere under appdata ==="
find "/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka" -name '*.log' 2>/dev/null | head -20
echo "=== release dir logs ==="
ls -la /mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/*.log 2>&1 | head -20
echo "=== processes ==="
tasklist.exe /FO CSV 2>/dev/null | grep -iE 'vodka|scarlett|xbgame|XBC' | head -20
echo "=== launcher.log tail (find it) ==="
for f in $(find /mnt/c/Users/akclark -maxdepth 4 -name 'launcher.log' 2>/dev/null | head -3); do
  echo "  FOUND $f  ($(stat -c%s "$f") bytes, mtime $(stat -c%y "$f"))"
done
echo "=== gta6-staging logs ==="
ls -la /mnt/c/gta6-staging/*.log 2>&1 | head
echo "=== pipeline logs ==="
for f in /mnt/c/gta6-staging/pipeline*.log; do echo "--- $f"; cat "$f"; done
echo "=== telesto-recopy.log tail ==="
tail -30 /mnt/c/gta6-staging/telesto-recopy.log 2>&1
echo "=== early_xmas ==="
ls -la /mnt/c/gta6-staging/early_xmas 2>&1 | head -30
echo "=== Launcher dir ==="
ls -la /mnt/c/gta6-staging/Launcher 2>&1 | head -30