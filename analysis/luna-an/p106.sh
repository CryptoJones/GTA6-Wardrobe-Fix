#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
S=/mnt/c/Windows/System32
echo "=== 0) confirm the ps1/bat for enter13 exist ==="
ls -l /mnt/c/Users/akclark/enter13.ps1 /mnt/c/Users/akclark/enter13.bat 2>&1 | clean
echo "=== 1) run the input test in the Console session ==="
"$S/schtasks.exe" /Delete /TN VodkaEnter13 /F 2>&1 | clean
"$S/schtasks.exe" /Create /TN VodkaEnter13 /TR 'C:\Users\akclark\enter13.bat' /SC ONCE /ST 23:59 /F 2>&1 | clean
"$S/schtasks.exe" /Run /TN VodkaEnter13 2>&1 | clean
sleep 85
cat /mnt/c/Users/akclark/enter13.out 2>&1 | clean
echo "done"
