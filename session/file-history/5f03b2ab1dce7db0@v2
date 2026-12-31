#!/bin/bash
# p32: relaunch headlessly against the LAUNCHER's data dir (where the real saves
# are) and the launcher's console model, then watch for network activity.
REPO=/mnt/c/Users/akclark/source/repos/git.vodka.build
R="$REPO/target/release"
OUT=/mnt/c/Users/akclark/p32-run.log

echo "=== A stop the previous headless run ==="
cmd.exe /c "taskkill /F /IM vodka.exe /T" 2>&1 | tr -d '\r' | head -3
sleep 6

echo
echo "=== B full launcher-config launch block ==="
CFG="/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/launcher-config.json"
tr ',' '\n' < "$CFG" | sed 's/^[[:space:]]*//' | sed -n '/"launch"/,/^}/p' | head -60

echo
echo "=== C relaunch with the launcher's data dir ==="
cd "$R" || exit 1
export LARP_GAME_DIR='C:\gta6-staging\Game'
export LARP_DATA_DIR='C:\Users\akclark\AppData\Roaming\app.skuza.vodka\data'
export LARP_CACHE_DIR='C:\Users\akclark\AppData\Roaming\app.skuza.vodka\cache'
export LARP_LOG=info
nohup ./vodka.exe run 'C:\gta6-staging\Game\game_scarlett_master.exe' \
  --console series-s --execute > "$OUT" 2>&1 &
echo "  pid=$!"
sleep 25
echo "  log bytes = $(wc -c < "$OUT" 2>/dev/null)"
echo "  --- storage/save lines ---"
tr -d '\r' < "$OUT" | grep -aiE 'storage |title  |saves|container|console ' | head -12

echo
echo "=== D wait for the title to settle ==="
sleep 90
echo "  log bytes = $(wc -c < "$OUT" 2>/dev/null)"
cmd.exe /c "tasklist /FO CSV /NH" > /tmp/ptl5.txt 2>&1
grep -iE 'vodka|game_scarlett' /tmp/ptl5.txt | head

echo
echo "=== E network / http activity ==="
tr -d '\r' < "$OUT" | grep -aiE 'http|curl|url|host|dns|resolv|socket|connect|winhttp|tls|certificat' \
  | grep -av 'connectivity hint reported' | head -30
echo "  hint lines = $(grep -ac 'connectivity hint reported' "$OUT")"
echo "  online lines = $(grep -ac 'may reach the host network' "$OUT")"

echo
echo "=== F errors and warnings ==="
tr -d '\r' < "$OUT" | grep -aE ' WARN | ERROR |panic|unimplemented|missing|fail' | head -25

echo
echo "=== G last 15 lines ==="
tr -d '\r' < "$OUT" | tail -15 | cut -c1-170
echo END