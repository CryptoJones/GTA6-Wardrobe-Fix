set -u
sleep 40
echo "=== vodka.exe? ==="
tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>/dev/null | tr -cd '\11\12\15\40-\176'
echo "=== task state ==="
schtasks.exe /Query /TN VodkaHeadless /FO LIST 2>&1 | tr -cd '\11\12\15\40-\176' | head -20
echo "=== tail of run log ==="
tail -25 /mnt/c/Users/akclark/p50-run.log 2>/dev/null
