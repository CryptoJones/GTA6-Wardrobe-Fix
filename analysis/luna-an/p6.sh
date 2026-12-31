#!/bin/bash
D="/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka"
echo "=== early_xmas/README.txt ==="
cat /mnt/c/gta6-staging/early_xmas/README.txt 2>&1
echo
echo "=== launcher-config.json ==="
cat "$D/launcher-config.json" 2>&1
echo
echo "=== playtime.json ==="
cat "$D/playtime.json" 2>&1
echo
echo "=== crashes.log (live) ==="
cat "$D/data/7952987A/crashes.log" 2>&1 | tail -60
echo
echo "=== launcher.log size/mtime ==="
stat -c '%s %y' "$D/logs/launcher.log" 2>&1
echo "=== launcher.log last 60 lines ==="
tail -60 "$D/logs/launcher.log" 2>&1
echo
echo "=== launcher.log keyword counts ==="
for k in save Save SAVE xgamesave XGamesave container quota error ERROR fail FAIL warn WARN timeout Timeout hung hang freeze frozen Freeze network Network http rockstar Rockstar social Social offline Offline auth Auth token login entitlement cloud Cloud shader Shader crash Crash assert panic; do
  c=$(grep -c -- "$k" "$D/logs/launcher.log" 2>/dev/null)
  [ "$c" != "0" ] && echo "  $k = $c"
done
echo
echo "=== any vodka/launcher config or mods ini ==="
ls -la /mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/ 2>&1 | head -40
echo "=== mods dir ==="
ls -la /mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/ 2>&1 | head -20
echo "=== uw-options.ini ==="
find /mnt/c/Users/akclark/source/repos/git.vodka.build -maxdepth 4 -name 'uw-options.ini' -o -maxdepth 4 -name '*.ini' 2>/dev/null | head -20