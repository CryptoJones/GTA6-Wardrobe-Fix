#!/bin/bash
D="/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka"
L="$D/logs/launcher.log"
OUT=/mnt/c/Users/akclark/p7.out
exec > "$OUT" 2>&1

echo "=== A. log level histogram ==="
grep -aoE '\b(ERROR|WARN|INFO|DEBUG|TRACE)\b' "$L" | sort | uniq -c | sort -rn

echo
echo "=== B. ERROR lines verbatim (last 25) ==="
grep -aE '\bERROR\b' "$L" | tail -25 | cut -c1-400

echo
echo "=== C. WARN grouped by module ==="
grep -aE '\bWARN\b' "$L" | grep -aoE '[a-z0-9_]+::[a-z0-9_]+(::[a-z0-9_]+)?' | sort | uniq -c | sort -rn | head -25

echo
echo "=== D. hang: sample + module histogram ==="
grep -ai 'hang' "$L" | head -3 | cut -c1-400
echo "--- modules ---"
grep -ai 'hang' "$L" | grep -aoE '[a-z0-9_]+::[a-z0-9_]+(::[a-z0-9_]+)?' | sort | uniq -c | sort -rn | head -15

echo
echo "=== E. timeout lines (20) ==="
grep -ai 'timeout' "$L" | cut -c1-400 | head -20

echo
echo "=== F. fail lines ==="
grep -ai 'fail' "$L" | cut -c1-400 | head -20

echo
echo "=== G. http lines ==="
grep -ai 'http' "$L" | cut -c1-400 | head -10

echo
echo "=== H. startup head (first 6000 bytes) ==="
head -c 6000 "$L"

echo
echo "=== I. script guard occurrences ==="
grep -rain 'script guard' "$D" 2>/dev/null | tail -8 | cut -c1-400
echo "--- in vodka repo ---"
grep -rain 'script guard' /mnt/c/Users/akclark/source/repos/git.vodka.build --include='*.rs' 2>/dev/null | head -10 | cut -c1-300

echo
echo "=== J. crash/temp dir + crashes.log tail ==="
ls -la "$D/data/7952987A/temp/" 2>/dev/null
echo "--- crashes.log tail ---"
tail -c 2500 "$D/data/7952987A/crashes.log" 2>/dev/null