#!/bin/bash
A=/mnt/c/Users/akclark
S=/mnt/c/Windows/System32

echo "=== 1. kill stray powershell ==="
$S/taskkill.exe /F /IM powershell.exe /T 2>&1 | tr -cd '\11\12\15\40-\176' | tail -3
sleep 2
$S/tasklist.exe /FI "IMAGENAME eq powershell.exe" /FO CSV 2>&1 | tr -cd '\11\12\15\40-\176' | head -3

echo "=== 2. wipe output ==="
rm -f "$A/scrp.out" "$A/scrp-out.jpg"
ls -l "$A/scrp.out" "$A/scrp-out.jpg" 2>&1 | head -3

echo "=== 3. run ==="
$S/schtasks.exe /End /TN VodkaScrp 2>&1 | tr -cd '\11\12\15\40-\176' | head -1
sleep 2
$S/schtasks.exe /Run /TN VodkaScrp 2>&1 | tr -cd '\11\12\15\40-\176' | head -1

echo "=== 4. wait 130s ==="
sleep 130

echo "=== 5. results ==="
ls -l "$A/scrp.out" "$A/scrp-out.jpg" 2>&1 | head -3
echo "--- scrp.out ---"
cat "$A/scrp.out" 2>&1 | tr -cd '\11\12\15\40-\176' | head -40
echo "=== 6. vodka still alive? ==="
$S/tasklist.exe /FI "IMAGENAME eq vodka.exe" /FO CSV 2>&1 | tr -cd '\11\12\15\40-\176' | head -3
echo "P119 DONE"