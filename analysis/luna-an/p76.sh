#!/bin/bash
# enter8 driver: kill stale vodka, relaunch headless, run held-key injection.
S=/mnt/c/Windows/System32
clean() { tr -cd '\11\12\15\40-\176'; }

echo "=== 1. kill stale vodka ==="
$S/taskkill.exe /F /IM vodka.exe /T 2>&1 | clean
$S/taskkill.exe /F /IM vodka-launcher.exe /T 2>&1 | clean
sleep 3
echo "survivors:"
$S/tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>&1 | clean

echo "=== 2. schedule VodkaEnter8 ==="
$S/schtasks.exe /delete /TN VodkaEnter8 /F 2>&1 | clean
$S/schtasks.exe /create /TN VodkaEnter8 /TR 'C:\Users\akclark\enter8.bat' /SC ONCE /ST 23:59 /F 2>&1 | clean
$S/schtasks.exe /run /TN VodkaEnter8 2>&1 | clean

echo "=== 3. wait for run ==="
sleep 75
echo "--- enter8.out ---"
cat /mnt/c/Users/akclark/enter8.out 2>/dev/null | clean
echo "=== 4. done waiting ==="