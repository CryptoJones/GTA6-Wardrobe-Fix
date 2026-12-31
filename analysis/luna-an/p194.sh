#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
echo "=== every log-ish file under target/release and gta6-staging ==="
timeout 120 find "$R" /mnt/c/gta6-staging -maxdepth 4 \( -name '*.log' -o -name '*.txt' -o -iname '*divine*' \) -printf '%TY-%Tm-%Td %TH:%TM  %10s  %p\n' 2>/dev/null | sort | head -60
echo "=== grep all logs for closet:/dress:/keep_clothes/going back ==="
timeout 120 grep -rainE 'closet:|dress:|keep_clothes|going back|didn.t go on|incomplete' \
  --include='*.log' --include='*.txt' "$R" /mnt/c/gta6-staging 2>/dev/null | grep -viE 'outfits.txt|locked.txt|garage.txt|places.txt|found.txt' | head -40
echo "=== DiVIne.log full, current ==="
cat "$R/mods/DiVIne/DiVIne.log" 2>/dev/null
echo "=== any DiVIne log backups / history ==="
ls -la "$R/mods/DiVIne/" 2>/dev/null
echo "=== vodka run log tail ==="
tail -40 /mnt/c/Users/akclark/p50-run.log 2>/dev/null
echo DONE