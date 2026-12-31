#!/bin/bash
S=/mnt/c/Windows/System32
U=/mnt/c/Users/akclark
clean() { sed 's/\x1b\[[0-9;]*m//g' | tr -d '\r'; }
rm -f "$U"/ent-*.png "$U/enter.out"
"$S/schtasks.exe" /delete /tn VodkaEnter /f 2>&1 | clean
"$S/schtasks.exe" /create /tn VodkaEnter /tr 'C:\Users\akclark\enter.bat' /sc ONCE /st 23:59 /f 2>&1 | clean
"$S/schtasks.exe" /run /tn VodkaEnter 2>&1 | clean
sleep 70
echo "--- enter.out:"
cat "$U/enter.out" 2>&1 | clean
echo "--- files:"
ls -l "$U"/ent-*.png 2>&1 | clean
"$S/schtasks.exe" /query /tn VodkaEnter /v /fo LIST 2>&1 | clean | grep -iE 'Last Result'
