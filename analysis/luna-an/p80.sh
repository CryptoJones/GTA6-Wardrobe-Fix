#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
L=/mnt/c/Users/akclark/p50-run.log
echo "=== last 60 NON-hint lines in last 20 MB ==="
tail -c 20000000 $L 2>/dev/null | grep -av 'connectivity hint' | tail -60 | clean
echo
echo "=== FIRST 45 lines of the log ==="
head -45 $L 2>/dev/null | clean
echo
echo "=== vodka process state ==="
/mnt/c/Windows/System32/tasklist.exe /FI "IMAGENAME eq vodka.exe" /V 2>&1 | clean | head -5
