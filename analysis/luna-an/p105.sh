#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
S=/mnt/c/Windows/System32
B=/mnt/c/Users/akclark/vodka-headless.bat

echo "=== 1) back up the current bat ==="
cp -f "$B" /mnt/c/Users/akclark/vodka-headless.bat.bak4 2>&1 | clean
ls -l /mnt/c/Users/akclark/vodka-headless.bat.bak4 2>&1 | clean

echo "=== 2) write the new bat: add LARP_CONTROLS / LARP_PROMPTS, NET_LEVEL=3 ==="
cat > "$B" <<'BAT'
@echo off
rem Runs GTA 6 under VODKA with the network patch active, pointed at CJ's real
rem save tree. Launched from a Console-session scheduled task so the swap chain
rem can be made (session 0 has no desktop, so presentation fails there).
set LARP_GAME_DIR=C:\gta6-staging\Game
set LARP_DATA_DIR=C:\Users\akclark\AppData\Roaming\app.skuza.vodka\data
set LARP_CACHE_DIR=C:\Users\akclark\AppData\Roaming\app.skuza.vodka\cache
set LARP_LOG=info
set LARP_LOG_FILE=C:\Users\akclark\p50-run.log
set LARP_NET_LEVEL=3
set LARP_CONTROLS=pad
set LARP_PROMPTS=xbox
set LARP_NO_COLOR=1
set LARP_ULTRAWIDE=0
set LARP_RAIN_FIX=1
set LARP_HIDE_PIPELINE_BANNER=1
cd /d C:\Users\akclark\source\repos\git.vodka.build\target\release
vodka.exe run "C:\gta6-staging\Game\game_scarlett_master.exe" --console series-s --execute
BAT
sed -i 's/\r$//' "$B"
grep -n 'LARP_' "$B" | clean

echo "=== 3) kill the running vodka ==="
"$S/taskkill.exe" /F /IM vodka.exe /T 2>&1 | clean
"$S/taskkill.exe" /F /IM vodka-launcher.exe /T 2>&1 | clean
sleep 4
"$S/tasklist.exe" /FI "IMAGENAME eq vodka.exe" 2>&1 | clean

echo "=== 4) relaunch via the Console-session task ==="
"$S/schtasks.exe" /End /TN VodkaHeadless 2>&1 | clean
sleep 3
"$S/schtasks.exe" /Run /TN VodkaHeadless 2>&1 | clean

echo "=== 5) wait for boot ==="
sleep 55
"$S/tasklist.exe" /FI "IMAGENAME eq vodka.exe" 2>&1 | clean
echo "=== 6) new log head: controls / prompts / net lines ==="
grep -anE 'LARP_CONTROLS|LARP_PROMPTS|prompts:|net:|net=|controls|icon' /mnt/c/Users/akclark/p50-run.log 2>/dev/null | head -25 | clean
echo "done"
