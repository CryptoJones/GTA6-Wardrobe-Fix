set -u
echo "=== search C: for the mod log (bounded, excluding Windows) ==="
timeout 240 find /mnt/c/Users /mnt/c/gta6-staging -maxdepth 8 -name 'viper_appearance_menu.log' 2>/dev/null | head
echo "=== gta6-staging tree top ==="
ls -la /mnt/c/gta6-staging/ 2>&1 | head -20
ls -la /mnt/c/gta6-staging/Game/ 2>&1 | head -40
echo "=== any *.log under gta6-staging ==="
timeout 120 find /mnt/c/gta6-staging -maxdepth 5 -name '*.log' 2>/dev/null | head -20
echo "=== new run log: prompt-related lines ==="
grep -in 'prompt\|keys\|keycaps\|keyboard' /mnt/c/Users/akclark/p50-run.log | tail -15
