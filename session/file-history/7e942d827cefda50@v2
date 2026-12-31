#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
S=/mnt/c/Windows/System32
echo "=== vodka procs ==="
$S/tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>&1 | clean
echo "=== create+run enter13 task ==="
$S/schtasks.exe /Delete /TN VodkaEnter13 /F 2>&1 | clean
$S/schtasks.exe /Create /TN VodkaEnter13 /TR 'C:\Users\akclark\enter13.bat' /SC ONCE /ST 23:59 /F 2>&1 | clean
$S/schtasks.exe /Run /TN VodkaEnter13 2>&1 | clean
sleep 80
echo "=== enter13.out ==="
cat /mnt/c/Users/akclark/enter13.out 2>&1 | clean