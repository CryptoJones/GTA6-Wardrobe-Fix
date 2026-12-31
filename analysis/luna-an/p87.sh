#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
B=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/bindings.ini
S=/mnt/c/Windows/System32
echo "=== strip the CRs I appended (file is LF-only) ==="
printf '%s\n' "$(cat $B)" > /tmp/b.ini
grep -c $'\r' /tmp/b.ini || true
cp -f /tmp/b.ini $B
echo "--- tail now (od of last 40 bytes) ---"
tail -c 40 $B | od -c | clean
echo "--- grep A/Menu lines ---"
grep -n '^A =\|^Menu =' $B | clean

echo
echo "=== restart vodka with the new bindings ==="
$S/taskkill.exe /F /IM vodka.exe /T 2>&1 | clean | tail -2
sleep 3
$S/schtasks.exe /End /TN VodkaHeadless 2>&1 | clean
sleep 3
$S/schtasks.exe /Run /TN VodkaHeadless 2>&1 | clean
sleep 45
echo "--- vodka processes ---"
$S/tasklist.exe /FI "IMAGENAME eq vodka.exe" /FO CSV 2>&1 | clean
