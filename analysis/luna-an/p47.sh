#!/bin/bash
S=/mnt/c/Windows/System32
U=/mnt/c/Users/akclark
clean() { sed 's/\x1b\[[0-9;]*m//g' | tr -d '\r'; }
echo "=== last result / state ==="
"$S/schtasks.exe" /query /tn VodkaShot2 /v /fo LIST 2>&1 | clean | grep -iE 'Last Result|Status|Run As|Logon Mode|Last Run Time|Next Run Time|Task To Run|Schedule'
echo
echo "=== does shot2.bat exist and what is in it? ==="
ls -l "$U/shot2.bat" "$U/shot2.ps1" 2>&1 | clean
file "$U/shot2.bat" 2>&1 | clean
echo "--- bat bytes:"
od -c "$U/shot2.bat" 2>&1 | head -8
echo
echo "=== try running the bat directly (session 0, but proves it parses) ==="
cmd.exe /c "$U\\shot2.bat" 2>&1 | clean | head -20
echo "RC=$?"
echo "--- shot2.out now:"
cat "$U/shot2.out" 2>&1 | clean | head -30
