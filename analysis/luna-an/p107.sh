#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
S=/mnt/c/Windows/System32
echo "=== 1) fresh PrintWindow capture + log tail ==="
"$S/schtasks.exe" /Delete /TN VodkaShot2 /F 2>&1 | clean
"$S/schtasks.exe" /Create /TN VodkaShot2 /TR 'C:\Users\akclark\shot2.bat' /SC ONCE /ST 23:59 /F 2>&1 | clean
"$S/schtasks.exe" /Run /TN VodkaShot2 2>&1 | clean
sleep 40
echo "--- log: non-hint signal count now ---"
L=/mnt/c/Users/akclark/p50-run.log
ls -l "$L" 2>&1 | clean
grep -av 'connectivity hint' "$L" > /tmp/sig.log 2>/dev/null
wc -l /tmp/sig.log 2>&1 | clean
echo "--- last 35 signal lines ---"
tail -35 /tmp/sig.log 2>/dev/null | cut -c1-165 | clean
echo "done"
