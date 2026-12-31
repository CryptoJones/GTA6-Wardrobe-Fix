#!/bin/bash
S=/mnt/c/Windows/System32
U=/mnt/c/Users/akclark
clean() { tr -cd '\11\12\15\40-\176'; }

rm -f "$U"/e5-*.png "$U/enter5.out"

"$S/schtasks.exe" /delete /tn VodkaEnter5 /f 2>&1 | clean
"$S/schtasks.exe" /create /tn VodkaEnter5 /tr 'C:\Users\akclark\enter5.bat' /sc ONCE /st 23:59 /f 2>&1 | clean
"$S/schtasks.exe" /run /tn VodkaEnter5 2>&1 | clean

sleep 200
echo "--- enter5.out ---"
cat "$U/enter5.out" 2>&1 | clean
echo
echo "--- task result ---"
"$S/schtasks.exe" /query /tn VodkaEnter5 /fo LIST /v 2>&1 | clean | grep -i 'Last Result'
echo "--- captures ---"
ls -l "$U"/e5-*.png 2>&1 | clean