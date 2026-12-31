#!/bin/bash
# p117: run scrp.ps1 in a Console-session task so it can PrintWindow the game.
A=/mnt/c/Users/akclark
S=/mnt/c/Windows/System32

echo "=== 1. write scrp.bat ==="
cat > "$A/scrp.bat" <<'EOF'
@echo off
C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:\Users\akclark\scrp.ps1 > C:\Users\akclark\scrp.out 2>&1
EOF
cat "$A/scrp.bat"

echo "=== 2. fresh output files ==="
rm -f "$A/scrp.out" "$A/scrp-out.jpg"
ls -l "$A/scrp.out" "$A/scrp-out.jpg" 2>&1 | head -4

echo "=== 3. create + run VodkaScrp ==="
$S/schtasks.exe /Delete /TN VodkaScrp /F 2>&1 | tr -cd '\11\12\15\40-\176' | head -2
$S/schtasks.exe /Create /TN VodkaScrp /TR "C:\\Users\\akclark\\scrp.bat" /SC ONCE /ST 23:59 /F 2>&1 | tr -cd '\11\12\15\40-\176' | head -3
$S/schtasks.exe /End /TN VodkaScrp 2>&1 | tr -cd '\11\12\15\40-\176' | head -2
sleep 3
$S/schtasks.exe /Run /TN VodkaScrp 2>&1 | tr -cd '\11\12\15\40-\176' | head -2

echo "=== 4. confirm it started, and vodka pid ==="
sleep 12
$S/tasklist.exe /FI "IMAGENAME eq powershell.exe" /FO CSV 2>&1 | tr -cd '\11\12\15\40-\176' | head -5
$S/tasklist.exe /FI "IMAGENAME eq vodka.exe" /FO CSV 2>&1 | tr -cd '\11\12\15\40-\176' | head -4
echo "--- scrp.out so far ---"
cat "$A/scrp.out" 2>&1 | tr -cd '\11\12\15\40-\176' | head -20

echo "=== 5. vodka log: input script + prompts lines ==="
grep -ai 'input script\|prompts:\|gamepad\|pad slot' "$A/p50-run.log" 2>/dev/null | tail -12

echo "P117 DONE"