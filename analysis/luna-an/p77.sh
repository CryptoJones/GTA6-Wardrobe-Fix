#!/bin/bash
S=/mnt/c/Windows/System32
clean() { tr -cd '\11\12\15\40-\176'; }
echo "=== vodka procs ==="
$S/tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>&1 | clean
echo "=== enter8.out exists? ==="
ls -l /mnt/c/Users/akclark/enter8.out 2>&1
echo "=== task state ==="
$S/schtasks.exe /query /TN VodkaEnter8 /FO LIST 2>&1 | clean | head -20
echo "=== manual run of bat, capture stderr ==="
/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe -NoProfile -ExecutionPolicy Bypass -File 'C:\Users\akclark\enter8.ps1' 2>&1 | clean | head -30
