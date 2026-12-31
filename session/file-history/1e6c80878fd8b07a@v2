#!/bin/bash
# Capture the real game screen from a Console-session task.
S=/mnt/c/Windows/System32
U=/mnt/c/Users/akclark
clean() { sed 's/\x1b\[[0-9;]*m//g' | tr -d '\r'; }

echo "=== A. is the game still running? ==="
"$S/tasklist.exe" /FO CSV /NH 2>&1 | clean | grep -i vodka
echo "(count: $("$S/tasklist.exe" /FO CSV /NH 2>&1 | clean | grep -ci vodka))"

echo
echo "=== B. point a Console-session task at shot2.bat ==="
rm -f "$U/shot2.out"
"$S/schtasks.exe" /create /tn VodkaShot2 /tr "$U\\shot2.bat" /sc ONCE /st 23:59 /ru "$USER" /rp '' /f 2>&1 | clean
"$S/schtasks.exe" /run /tn VodkaShot2 2>&1 | clean

echo
echo "=== C. wait for the capture ==="
sleep 14

echo "--- shot2.out:"
cat "$U/shot2.out" 2>&1 | clean
echo "--- files:"
ls -l "$U"/shot2*.png 2>&1 | clean