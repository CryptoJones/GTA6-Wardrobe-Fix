#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
S=/mnt/c/Windows/System32
echo "=== 0) current vodka processes ==="
"$S/tasklist.exe" /FI "IMAGENAME eq vodka.exe" 2>&1 | clean
echo "=== 1) current vodka-headless.bat ==="
cat /mnt/c/Users/akclark/vodka-headless.bat 2>/dev/null | clean
echo "done"
