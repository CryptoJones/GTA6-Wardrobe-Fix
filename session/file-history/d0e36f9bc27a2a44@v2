#!/bin/bash
# p27: get the launcher into the interactive console session via Task Scheduler.
REPO=/mnt/c/Users/akclark/source/repos/git.vodka.build
R="$REPO/target/release"
LOG="/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/logs/launcher.log"
BAT='C:\Users\akclark\vodka-run.bat'

echo "=== A drop the inert session-0 launcher ==="
cmd.exe /c "taskkill /F /IM vodka-launcher.exe /T" 2>&1 | tr -d '\r'
sleep 3

echo
echo "=== B how was the last real session started? ==="
grep -a -m6 -iE 'game_scarlett_master|argv|command line|exec(ing)? |spawn' "$LOG" 2>/dev/null | cut -c1-260

echo
echo "=== C write and run the scheduled-task launcher ==="
printf '@echo off\r\nschtasks /create /tn "VodkaGTA6" /tr "\\"%s\\" /tr "\"%%s\""\r\n' "$R/vodka-launcher.exe" >/dev/null 2>&1
{
  printf '@echo off\r\n'
  printf 'schtasks /create /tn "VodkaGTA6" /tr "\\"%s\\" /sc once /st 23:59 /f\r\n' "$R/vodka-launcher.exe"
  printf 'schtasks /run /tn "VodkaGTA6"\r\n'
} > /mnt/c/Users/akclark/vodka-run.bat
cat -A /mnt/c/Users/akclark/vodka-run.bat | head -5
cmd.exe /c 'C:\Users\akclark\vodka-run.bat' 2>&1 | tr -d '\r'

echo
echo "=== D wait 90s ==="
sleep 90
cmd.exe /c "tasklist /FO CSV /NH" 2>&1 | grep -iE 'vodka' | tr -d '\r' || echo "  (nothing running)"
echo "  log size now = $(stat -c %s "$LOG" 2>/dev/null)"

echo
echo "=== E patch lines in the log ==="
grep -ac 'the title may reach the host network' "$LOG" 2>/dev/null
grep -ac 'connectivity hint reported' "$LOG" 2>/dev/null
grep -a -m4 'the title may reach the host network' "$LOG" 2>/dev/null | cut -c1-200
grep -a -m4 'connectivity hint reported' "$LOG" 2>/dev/null | cut -c1-200

echo
echo "=== F last 8 log lines ==="
tail -8 "$LOG" 2>/dev/null | cut -c1-220
echo END