#!/bin/bash
S=/mnt/c/Windows/System32
U=/mnt/c/Users/akclark
clean() { tr -cd '\11\12\15\40-\176'; }

rm -f "$U"/e6-*.png "$U/enter6.out"

# Write the launcher bat. schtasks /tr needs a WINDOWS path and a single token.
cat > "$U/enter6.bat" <<'EOF'
@echo off
cd /d C:\Users\akclark
powershell -NoProfile -ExecutionPolicy Bypass -File C:\Users\akclark\enter6.ps1 > C:\Users\akclark\enter6.out 2>&1
EOF

"$S/schtasks.exe" /delete /tn VodkaEnter6 /f 2>&1 | clean
"$S/schtasks.exe" /create /tn VodkaEnter6 /tr 'C:\Users\akclark\enter6.bat' /sc ONCE /st 23:59 /f 2>&1 | clean
"$S/schtasks.exe" /end /tn VodkaEnter6 2>&1 | clean
sleep 3
"$S/schtasks.exe" /run /tn VodkaEnter6 2>&1 | clean

sleep 185
echo "--- enter6.out ---"
cat "$U/enter6.out" 2>&1 | clean
echo
echo "--- task result ---"
"$S/schtasks.exe" /query /tn VodkaEnter6 /fo LIST /v 2>&1 | clean | grep -i 'Last Result'
echo "--- captures ---"
ls -l "$U"/e6-*.png 2>&1 | clean