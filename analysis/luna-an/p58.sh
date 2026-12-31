#!/bin/bash
S=/mnt/c/Windows/System32
U=/mnt/c/Users/akclark
clean() { sed 's/\x1b\[[0-9;]*m//g' | tr -d '\r'; }

rm -f "$U"/e4-*.png "$U/enter4.out"

"$S/schtasks.exe" /delete /tn VodkaEnter4 /f 2>&1 | clean
"$S/schtasks.exe" /create /tn VodkaEnter4 /tr 'C:\Users\akclark\enter4.bat' /sc ONCE /st 23:59 /f 2>&1 | clean
"$S/schtasks.exe" /run /tn VodkaEnter4 2>&1 | clean

sleep 110
echo "--- enter4.out ---"
cat "$U/enter4.out" 2>&1 | clean
echo "--- task result ---"
"$S/schtasks.exe" /query /tn VodkaEnter4 /fo LIST /v 2>&1 | clean | grep -i 'Last Result'
echo "--- captures ---"
ls -l "$U"/e4-*.png 2>&1 | clean