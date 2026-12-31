#!/bin/bash
S=/mnt/c/Windows/System32
U=/mnt/c/Users/akclark
clean() { sed 's/\x1b\[[0-9;]*m//g' | tr -d '\r'; }

echo "--- processes ---"
"$S/tasklist.exe" /FI "IMAGENAME eq vodka.exe" /FO CSV /NH 2>&1 | clean
echo "--- log before ---"
ls -l "$U/p50-run.log" | clean
date -u

rm -f "$U"/e3-*.png "$U/enter3.out" "$U/e3-delta.txt"

"$S/schtasks.exe" /delete /tn VodkaEnter3 /f 2>&1 | clean
"$S/schtasks.exe" /create /tn VodkaEnter3 /tr 'C:\Users\akclark\enter3.bat' /sc ONCE /st 23:59 /f 2>&1 | clean
"$S/schtasks.exe" /run /tn VodkaEnter3 2>&1 | clean

sleep 130
echo "--- enter3.out ---"
cat "$U/enter3.out" 2>&1 | clean
echo "--- task result ---"
"$S/schtasks.exe" /query /tn VodkaEnter3 /fo LIST /v 2>&1 | clean | grep -i 'Last Result'
echo "--- log after ---"
ls -l "$U/p50-run.log" | clean
echo "--- captures ---"
ls -l "$U"/e3-*.png 2>&1 | clean