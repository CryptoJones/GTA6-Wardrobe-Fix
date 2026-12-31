#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
S=/mnt/c/Windows/System32
"$S/schtasks.exe" /Delete /TN VodkaEnter14 /F 2>&1 | clean
"$S/schtasks.exe" /Create /TN VodkaEnter14 /TR 'C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:\Users\akclark\enter14.ps1' /SC ONCE /ST 23:59 /F 2>&1 | clean
"$S/schtasks.exe" /Run /TN VodkaEnter14 2>&1 | clean
sleep 75
cat /mnt/c/Users/akclark/enter14.out 2>/dev/null | clean
echo "--- (if empty, rerun with redirect) ---"
echo "done"
