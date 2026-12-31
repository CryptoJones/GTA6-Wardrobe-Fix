#!/bin/bash
S=/mnt/c/Windows/System32
echo "=== reset ==="
"$S/taskkill.exe" /F /IM powershell.exe /T 2>&1 | tail -1
rm -f /mnt/c/Users/akclark/scrp.out /mnt/c/Users/akclark/scrp-out.jpg /mnt/c/Users/akclark/scrp-full.jpg
"$S/schtasks.exe" /End /TN VodkaScrp 2>&1 | tail -1
sleep 2
"$S/schtasks.exe" /Run /TN VodkaScrp 2>&1 | tail -1
sleep 140
echo "=== scrp.out ==="
cat /mnt/c/Users/akclark/scrp.out
echo "=== images ==="
ls -l /mnt/c/Users/akclark/scrp-*.jpg 2>&1
echo "=== proc ==="
"$S/tasklist.exe" /FI "IMAGENAME eq vodka.exe" | tail -2
echo P128 DONE
