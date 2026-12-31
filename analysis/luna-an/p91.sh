#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
L=/mnt/c/Users/akclark/p50-run.log
S=/mnt/c/Windows/System32
echo "=== move mods aside ==="
$S/taskkill.exe /F /IM vodka.exe /T 2>&1 | clean | tail -1
sleep 3
if [ -d $R/mods ]; then mv $R/mods $R/mods.off && echo "mods -> mods.off"; fi
ls -d $R/mods* 2>&1 | clean

echo
echo "=== relaunch with no mods ==="
$S/schtasks.exe /End /TN VodkaHeadless 2>&1 | clean
sleep 3
$S/schtasks.exe /Run /TN VodkaHeadless 2>&1 | clean
sleep 65
$S/tasklist.exe /FI "IMAGENAME eq vodka.exe" /FO CSV 2>&1 | clean
echo "--- mods loaded this run? (expect none) ---"
grep -a 'vodka::mods' $L | head -4 | clean | cut -c1-170
echo "--- prompts / draws ---"
grep -a 'prompts:\|draws/frame' $L | tail -4 | clean | cut -c1-170

echo
echo "=== capture ==="
$S/schtasks.exe /End /TN VodkaEnter8 2>&1 | clean
sleep 2
$S/schtasks.exe /Run /TN VodkaEnter8 2>&1 | clean
sleep 50
cat /mnt/c/Users/akclark/enter8.out 2>/dev/null | clean | grep -a 'game hwnd\|captured\|ForceFore' | cut -c1-140
