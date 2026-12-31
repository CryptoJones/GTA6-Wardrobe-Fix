#!/bin/bash
# p116: wire LARP_INPUT_SCRIPT into the headless bat and relaunch.
A=/mnt/c/Users/akclark
B=$A/vodka-headless.bat
S=/mnt/c/Windows/System32

echo "=== 1. backup bat ==="
cp -f "$B" "$A/vodka-headless.bat.bak5" && ls -l "$A/vodka-headless.bat.bak5"

echo "=== 2. write input script (no comments, no blank lines: first bad line kills it) ==="
printf '90s press A 400\n120s press A 400\n150s press A 400\n180s press Y 400\n210s press A 400\n' > "$A/input.txt"
ls -l "$A/input.txt"
echo "--- od of input.txt (must be LF only, no 0d) ---"
od -c "$A/input.txt" | head -8

echo "=== 3. rebuild bat with LARP_INPUT_SCRIPT ==="
cat > "$B" <<'EOF'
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
set LARP_INPUT_SCRIPT=C:\Users\akclark\input.txt
set LARP_NO_COLOR=1
set LARP_ULTRAWIDE=0
set LARP_RAIN_FIX=1
set LARP_HIDE_PIPELINE_BANNER=1
cd /d C:\Users\akclark\source\repos\git.vodka.build\target\release
vodka.exe run "C:\gta6-staging\Game\game_scarlett_master.exe" --console series-s --execute
EOF
echo "--- grep env lines ---"
grep -n '^set ' "$B"

echo "=== 4. kill existing vodka ==="
$S/taskkill.exe /F /IM vodka.exe /T 2>&1 | tr -cd '\11\12\15\40-\176' | head -5
$S/taskkill.exe /F /IM vodka-launcher.exe /T 2>&1 | tr -cd '\11\12\15\40-\176' | head -5
sleep 3
echo "--- surviving vodka procs ---"
$S/tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>&1 | tr -cd '\11\12\15\40-\176' | head -6

echo "=== 5. relaunch VodkaHeadless (session 1) ==="
$S/schtasks.exe /End /TN VodkaHeadless 2>&1 | tr -cd '\11\12\15\40-\176' | head -3
sleep 3
$S/schtasks.exe /Run /TN VodkaHeadless 2>&1 | tr -cd '\11\12\15\40-\176' | head -3

echo "=== 6. wait 65s for boot ==="
sleep 65
$S/tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>&1 | tr -cd '\11\12\15\40-\176' | head -6

echo "=== 7. log size + any script/input lines ==="
ls -l "$A/p50-run.log" 2>&1 | head -2
echo "--- grep -i 'script\|input' in last signal lines ---"
grep -ai 'input script\|LARP_INPUT\|script:' "$A/p50-run.log" 2>/dev/null | tail -15
echo "--- tail of non-hint signal ---"
grep -av 'connectivity hint' "$A/p50-run.log" 2>/dev/null | tail -25

echo "=== 8. working set ==="
$S/tasklist.exe /FI "IMAGENAME eq vodka.exe" /FO CSV 2>&1 | tr -cd '\11\12\15\40-\176' | head -4

echo "P116 DONE"