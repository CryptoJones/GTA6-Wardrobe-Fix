set -u
/mnt/c/Windows/System32/schtasks.exe /End /TN VodkaHeadless >/dev/null 2>&1
sleep 2
/mnt/c/Windows/System32/schtasks.exe /Run /TN VodkaHeadless 2>&1 | tr -cd '\11\12\15\40-\176'
sleep 45
echo "=== task state ==="
/mnt/c/Windows/System32/tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>&1 | tr -cd '\11\12\15\40-\176'
echo "=== fresh log: prompt / mnk / mod lines ==="
grep -in 'prompts\|mouse and keyboard\|mod loaded\|key cap\|prompt' /mnt/c/Users/akclark/p50-run.log | tail -20
