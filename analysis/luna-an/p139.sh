#!/bin/bash
# p139: restart vodka so the new toml is read; confirm mods load.
S=/mnt/c/Windows/System32/schtasks.exe
L=/mnt/c/Users/akclark/p50-run.log

echo "=== before: vodka processes ==="
/mnt/c/Windows/System32/tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>&1 | head -5

"$S" /End /TN VodkaHeadless 2>&1 | head -3
sleep 4
"$S" /Run /TN VodkaHeadless 2>&1 | head -3
sleep 75

echo "=== after: vodka processes ==="
/mnt/c/Windows/System32/tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>&1 | head -5

echo "=== mod load lines in the fresh log ==="
grep -a 'mod loaded\|viper\|appearance' "$L" 2>/dev/null | cut -c1-200 | head -10

echo "=== log freshness ==="
ls -la "$L" 2>&1
echo P139 DONE
