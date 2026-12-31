#!/bin/bash
S=/mnt/c/Windows/System32
U=/mnt/c/Users/akclark
clean() { sed 's/\x1b\[[0-9;]*m//g' | tr -d '\r'; }

rm -f "$U/shot2.out"
echo "=== create (known-good form, no /ru /rp) ==="
"$S/schtasks.exe" /create /tn VodkaShot2 /tr "$U\\shot2.bat" /sc ONCE /st 23:59 /f 2>&1 | clean
"$S/schtasks.exe" /run /tn VodkaShot2 2>&1 | clean
sleep 16
echo "--- shot2.out:"
cat "$U/shot2.out" 2>&1 | clean
echo "--- files:"
ls -l "$U"/shot2*.png 2>&1 | clean
