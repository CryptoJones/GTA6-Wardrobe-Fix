#!/bin/bash
# p25: release the lock, ship the patched binary, verify it.
REPO=/mnt/c/Users/akclark/source/repos/git.vodka.build
R="$REPO/target/release"

echo "=== A stop the running title + launcher ==="
cmd.exe /c "taskkill /F /IM vodka.exe /T" 2>&1 | tr -d '\r'
cmd.exe /c "taskkill /F /IM vodka-launcher.exe /T" 2>&1 | tr -d '\r'
sleep 6
cmd.exe /c "tasklist /FO CSV /NH" > /tmp/ptl2.txt 2>&1
grep -iE 'vodka|larp' /tmp/ptl2.txt && echo "  !! still running" || echo "  gone"

echo
echo "=== B archive the old binary, ship the new one ==="
if [ -f "$R/vodka.exe" ]; then
  mv "$R/vodka.exe" "$R/vodka.exe.pre-netfix" && echo "  old -> vodka.exe.pre-netfix"
fi
cp -f "$R/deps/vodka.exe" "$R/vodka.exe" && echo "  copied deps/vodka.exe -> vodka.exe"
ls -l --time-style=+%m-%d_%H:%M "$R"/vodka.exe* 2>&1

echo
echo "=== C verify the SHIPPED binary ==="
for s in "the title may reach the host network" "net: the title" "connectivity hint reported" "LARP_NET_LEVEL" "LARP_NET"; do
  n=$(grep -ac "$s" "$R/vodka.exe" 2>/dev/null)
  echo "  [$s] -> ${n:-ERR}"
done

echo
echo "=== D md5 match between deps and shipped ==="
md5sum "$R/deps/vodka.exe" "$R/vodka.exe" 2>&1
echo END