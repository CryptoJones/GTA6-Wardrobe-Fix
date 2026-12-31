#!/bin/bash
S=/mnt/c/Windows/System32
clean() { tr -cd '\11\12\15\40-\176'; }
echo "=== kill stale ==="
$S/taskkill.exe /F /IM vodka.exe /T 2>&1 | clean
sleep 3
echo "=== relaunch headless (session 1) ==="
$S/schtasks.exe /delete /TN VodkaHeadless /F 2>&1 | clean
$S/schtasks.exe /create /TN VodkaHeadless /TR 'C:\Users\akclark\vodka-headless.bat' /SC ONCE /ST 23:58 /F 2>&1 | clean
$S/schtasks.exe /run /TN VodkaHeadless 2>&1 | clean
echo "=== wait 40s for window ==="
sleep 40
$S/tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>&1 | clean
echo "=== run enter8 ==="
$S/schtasks.exe /delete /TN VodkaEnter8 /F 2>&1 | clean
$S/schtasks.exe /create /TN VodkaEnter8 /TR 'C:\Users\akclark\enter8.bat' /SC ONCE /ST 23:59 /F 2>&1 | clean
$S/schtasks.exe /run /TN VodkaEnter8 2>&1 | clean
sleep 80
echo "--- enter8.out ---"
cat /mnt/c/Users/akclark/enter8.out 2>/dev/null | clean
