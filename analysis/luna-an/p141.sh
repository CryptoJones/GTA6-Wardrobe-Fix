#!/bin/bash
L=/mnt/c/Users/akclark/p50-run.log
echo "=== log ==="
ls -la "$L" 2>&1
tail -8 "$L" 2>&1 | cut -c1-190
echo "=== vodka procs ==="
/mnt/c/Windows/System32/tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>&1 | head -5
echo "=== restart ==="
S=/mnt/c/Windows/System32/schtasks.exe
"$S" /End /TN VodkaHeadless 2>&1 | head -2
sleep 3
"$S" /Run /TN VodkaHeadless 2>&1 | head -2
sleep 90
/mnt/c/Windows/System32/tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>&1 | head -5
echo "=== fresh log tail ==="
ls -la "$L"
tail -4 "$L" | cut -c1-170
echo P141 DONE
