#!/bin/bash
# p30: read the launcher config (to reuse its game/save paths), then start the
# title headlessly with `vodka run --execute` and capture the log.
REPO=/mnt/c/Users/akclark/source/repos/git.vodka.build
R="$REPO/target/release"
APP="/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka"
OUT=/mnt/c/Users/akclark/p30-run.log

echo "=== A launcher config (keys only, values truncated) ==="
find "$APP" -maxdepth 2 -name '*.json' 2>/dev/null | head -20
CFG=$(find "$APP" -maxdepth 2 -name 'launcher-config.json' 2>/dev/null | head -1)
echo "  cfg=$CFG"
[ -n "$CFG" ] && tr ',' '\n' < "$CFG" | sed 's/^[[:space:]]*//' | cut -c1-90 | head -60

echo
echo "=== B stop anything already running ==="
cmd.exe /c "taskkill /F /IM vodka-launcher.exe /T" 2>&1 | tr -d '\r' | head -3
cmd.exe /c "taskkill /F /IM vodka.exe /T" 2>&1 | tr -d '\r' | head -3
sleep 5

echo
echo "=== C start the title headlessly ==="
cd "$R" || exit 1
export LARP_GAME_DIR='C:\gta6-staging\Game'
export LARP_LOG=info
export LARP_NET=1
nohup ./vodka.exe run 'C:\gta6-staging\Game\game_scarlett_master.exe' --execute \
  > "$OUT" 2>&1 &
echo "  pid=$!"
sleep 20
echo "  log bytes = $(wc -c < "$OUT" 2>/dev/null)"

echo
echo "=== D processes ==="
cmd.exe /c "tasklist /FO CSV /NH" > /tmp/ptl3.txt 2>&1
grep -iE 'vodka|game_scarlett' /tmp/ptl3.txt | head -10

echo
echo "=== E first 40 lines of the run log ==="
tr -d '\r' < "$OUT" 2>/dev/null | head -40
echo END