#!/bin/bash
# p126: set LARP_OWNED, relaunch, confirm the store licences flip to owned=true.
B=/mnt/c/Users/akclark/vodka-headless.bat
L=/mnt/c/Users/akclark/p50-run.log
S=/mnt/c/Windows/System32

echo "=== 1. backup + current file ==="
cp -f "$B" "$B.bak6"
wc -c "$B" "$B.bak6"
grep -an 'LARP_' "$B" | cut -c1-120

echo "=== 2. insert LARP_OWNED before the cd line ==="
sed -i 's|^set LARP_RAIN_FIX=1|set LARP_OWNED=9PN4LLBR8RCH,9PLVSSH8849X\nset LARP_RAIN_FIX=1|' "$B"
grep -an 'LARP_OWNED\|LARP_RAIN_FIX' "$B"

echo "=== 3. kill vodka, wipe log ==="
"$S/taskkill.exe" /F /IM vodka.exe /T 2>&1 | tail -2
sleep 3
rm -f "$L"

echo "=== 4. relaunch ==="
"$S/schtasks.exe" /End /TN VodkaHeadless 2>&1 | tail -1
sleep 3
"$S/schtasks.exe" /Run /TN VodkaHeadless 2>&1 | tail -1

echo "=== 5. wait for the title to come up ==="
for i in $(seq 1 40); do
  sleep 6
  if [ -f "$L" ]; then
    n=$(wc -c < "$L")
    if [ "$n" -gt 2000000 ]; then echo "log up after $((i*6))s size=$n"; break; fi
  fi
done
sleep 20
ls -l "$L" 2>&1

echo "=== 6. the store lines ==="
grep -a 'xstore' "$L" | cut -c1-200

echo "=== 7. build id + net lines ==="
grep -a 'build version\|may reach the host\|input script' "$L" | cut -c1-200

echo "=== 8. warn/error census ==="
grep -acE ' WARN | ERROR ' "$L"
grep -aE ' WARN | ERROR ' "$L" | cut -c1-200 | tail -15

echo "=== 9. process ==="
"$S/tasklist.exe" /FI "IMAGENAME eq vodka.exe" 2>&1 | tail -3
echo "P126 DONE"