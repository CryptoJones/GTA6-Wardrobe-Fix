#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
M=$R/mods
D=$M/viper_appearance_menu.dll
strings -a "$D" > /tmp/vs.txt 2>/dev/null

echo "=== 1. EVERY line containing 'anchor' (capped 500 cols) ==="
grep -n -- "anchor" /tmp/vs.txt | cut -c1-500

echo ""
echo "=== 2. default-config template region (lines 52530-52600) ==="
sed -n '52530,52600p' /tmp/vs.txt | cut -c1-300

echo ""
echo "=== 3. section-parse messages ==="
echo "--- 54190-54215 ---"
sed -n '54190,54215p' /tmp/vs.txt | cut -c1-400
echo "--- 54950-54975 ---"
sed -n '54950,54975p' /tmp/vs.txt | cut -c1-400

echo ""
echo "=== 4. config-key blob region (28350-28375) ==="
sed -n '28350,28375p' /tmp/vs.txt | cut -c1-900

echo ""
echo "=== 5. preset_mode value strings ==="
grep -n -- "clothing_only\|body_only\|\"off\"\|preset" /tmp/vs.txt | cut -c1-300 | head -30

echo ""
echo "=== 6. is vodka running? ==="
/mnt/c/Windows/System32/tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>&1 | tr -cd '\11\12\15\40-\176' | head -10

echo ""
echo "=== 7. restart the game ==="
/mnt/c/Windows/System32/schtasks.exe /End /TN VodkaHeadless 2>&1 | tr -cd '\11\12\15\40-\176'
sleep 4
/mnt/c/Windows/System32/schtasks.exe /Run /TN VodkaHeadless 2>&1 | tr -cd '\11\12\15\40-\176'
sleep 12
/mnt/c/Windows/System32/tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>&1 | tr -cd '\11\12\15\40-\176' | head -10

echo ""
echo "=== DONE ==="