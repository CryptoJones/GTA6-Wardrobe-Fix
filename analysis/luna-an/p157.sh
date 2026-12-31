#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
M=$R/mods
echo "=== 1. DiVIne.ini (FULL) ==="
cat "$M/DiVIne/DiVIne.ini" 2>&1 | head -80
echo ""
echo "=== 2. DiVIne.log tail 60 ==="
tail -60 "$M/DiVIne/DiVIne.log" 2>&1 | cut -c1-240
echo ""
echo "=== 3. DiVIne.log: incomplete / going back / restore / top ==="
grep -in "incomplete\|going back\|restore\|fallback\|anchor" "$M/DiVIne/DiVIne.log" 2>/dev/null | tail -30 | cut -c1-240
echo ""
echo "=== 4. DiVIne.asi strings: incomplete / going back ==="
strings -a "$M/DiVIne.asi" > /tmp/dv.txt 2>/dev/null
grep -n -- "incomplete\|going back\|no top\|topless\|restore the\|put.*back" /tmp/dv.txt | cut -c1-300 | head -40
echo ""
echo "=== 5. DiVIne.asi strings: ini keys ==="
grep -n -- "^\[\|=$\|=true\|=false" /tmp/dv.txt | cut -c1-200 | head -50
echo ""
echo "=== 6. bounded find for viper_appearance_menu.log ==="
timeout 90 find /mnt/c/Users/akclark /mnt/c/gta6-staging -maxdepth 5 -name 'viper_appearance_menu.log' 2>/dev/null | head
echo "(end find)"
echo ""
echo "=== 7. p50-run.log: appearance / asi / plugin (no 'mod' noise) ==="
grep -in "appearance\|\.asi\|plugin\|asi_loader\|mods" /mnt/c/Users/akclark/p50-run.log 2>/dev/null | head -30 | cut -c1-240
echo ""
echo "=== 8. DONE ==="