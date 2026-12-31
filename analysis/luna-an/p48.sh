#!/bin/bash
S=/mnt/c/Windows/System32
U=/mnt/c/Users/akclark
clean() { sed 's/\x1b\[[0-9;]*m//g' | tr -d '\r'; }

rm -f "$U/shot2.out"
"$S/schtasks.exe" /delete /tn VodkaShot2 /f 2>&1 | clean
"$S/schtasks.exe" /create /tn VodkaShot2 /tr 'C:\Users\akclark\shot2.bat' /sc ONCE /st 23:59 /f 2>&1 | clean
"$S/schtasks.exe" /run /tn VodkaShot2 2>&1 | clean
sleep 18
echo "--- shot2.out:"
cat "$U/shot2.out" 2>&1 | clean
echo "--- files:"
ls -l "$U"/shot2*.png 2>&1 | clean
"$S/schtasks.exe" /query /tn VodkaShot2 /v /fo LIST 2>&1 | clean | grep -iE 'Task To Run|Last Result'
