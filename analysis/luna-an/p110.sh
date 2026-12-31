#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
S=/mnt/c/Windows/System32
printf '@echo off\r\npowershell -NoProfile -ExecutionPolicy Bypass -File C:\\Users\\akclark\\enter14.ps1 > C:\\Users\\akclark\\enter14.out 2>&1\r\n' > /mnt/c/Users/akclark/enter14.bat
rm -f /mnt/c/Users/akclark/enter14.out
"$S/schtasks.exe" /Delete /TN VodkaEnter14 /F 2>&1 | clean
"$S/schtasks.exe" /Create /TN VodkaEnter14 /TR 'C:\Users\akclark\enter14.bat' /SC ONCE /ST 23:59 /F 2>&1 | clean
"$S/schtasks.exe" /Run /TN VodkaEnter14 2>&1 | clean
sleep 80
cat /mnt/c/Users/akclark/enter14.out 2>&1 | clean
echo "done"
