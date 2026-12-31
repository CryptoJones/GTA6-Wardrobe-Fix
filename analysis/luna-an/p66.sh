#!/bin/bash
S=/mnt/c/Windows/System32
U=/mnt/c/Users/akclark
clean() { tr -cd '\11\12\15\40-\176'; }

rm -f "$U"/e7-*.png "$U/enter7.out"

# Is the title still up? enter6/enter7 only attach to a running vodka.exe.
N=$("$S/tasklist.exe" /FI "IMAGENAME eq vodka.exe" /NH 2>&1 | grep -ci vodka)
echo "vodka.exe running: $N"
if [ "$N" -eq 0 ]; then
  echo "--- relaunching via VodkaHeadless ---"
  "$S/schtasks.exe" /end /tn VodkaHeadless 2>&1 | clean
  sleep 3
  "$S/schtasks.exe" /run /tn VodkaHeadless 2>&1 | clean
  sleep 90
  "$S/tasklist.exe" /FI "IMAGENAME eq vodka.exe" /NH 2>&1 | clean
fi

cat > "$U/enter7.bat" <<'EOF'
@echo off
cd /d C:\Users\akclark
powershell -NoProfile -ExecutionPolicy Bypass -File C:\Users\akclark\enter7.ps1 > C:\Users\akclark\enter7.out 2>&1
EOF

"$S/schtasks.exe" /delete /tn VodkaEnter7 /f 2>&1 | clean
"$S/schtasks.exe" /create /tn VodkaEnter7 /tr 'C:\Users\akclark\enter7.bat' /sc ONCE /st 23:59 /f 2>&1 | clean
"$S/schtasks.exe" /end /tn VodkaEnter7 2>&1 | clean
sleep 3
"$S/schtasks.exe" /run /tn VodkaEnter7 2>&1 | clean
sleep 190

echo "--- enter7.out ---"
cat "$U/enter7.out" 2>&1 | clean
echo
"$S/schtasks.exe" /query /tn VodkaEnter7 /fo LIST /v 2>&1 | clean | grep -i 'Last Result'
echo "--- captures ---"
ls -l "$U"/e7-*.png 2>&1 | clean