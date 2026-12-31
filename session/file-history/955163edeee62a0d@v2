#!/bin/bash
# p24: why is target/release/vodka.exe undeletable?
REPO=/mnt/c/Users/akclark/source/repos/git.vodka.build
R="$REPO/target/release"
W="$REPO\\target\\release"

echo "=== A any vodka/larp/game process running? ==="
cmd.exe /c "tasklist /FO CSV /NH" > /tmp/ptl.txt 2>&1
echo "  (tasklist rc=$?, $(wc -l < /tmp/ptl.txt) lines)"
grep -iE 'vodka|larp|scarlett|gta|buck' /tmp/ptl.txt || echo "  (no match)"

echo
echo "=== B file attributes / acl ==="
cmd.exe /c "attrib \"$W\\vodka.exe\"" 2>&1 | tr -d '\r'

echo
echo "=== C who holds a handle? (openfiles / powershell) ==="
cmd.exe /c "powershell -NoProfile -Command \"Get-Process | Where-Object { \$_.Path -like '*git.vodka.build*' } | Select-Object Id,ProcessName,Path | Format-Table -AutoSize\"" 2>&1 | tr -d '\r' | head -20

echo
echo "=== D try a plain delete from Windows ==="
cmd.exe /c "del /F /Q \"$W\\vodka.exe\"" 2>&1 | tr -d '\r'
echo "  del rc=$?"
ls -l --time-style=+%m-%d_%H:%M "$R/vodka.exe" 2>&1

echo
echo "=== E the freshly linked binary in deps/ ==="
ls -l --time-style=+%m-%d_%H:%M "$R/deps/vodka.exe" 2>&1

echo
echo "=== F is deps/vodka.exe patched? ==="
for s in "the title may reach the host network" "connectivity hint reported" "LARP_NET_LEVEL" "LARP_NET"; do
  n=$(grep -ac "$s" "$R/deps/vodka.exe" 2>/dev/null)
  echo "  [$s] -> ${n:-ERR}"
done
echo END