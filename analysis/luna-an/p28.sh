#!/bin/bash
# p28: correct the scheduled-task launch (Windows path, correct quoting).
REPO=/mnt/c/Users/akclark/source/repos/git.vodka.build
R="$REPO/target/release"
WINEXE='C:\Users\akclark\source\repos\git.vodka.build\target\release\vodka-launcher.exe'
LOG="/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/logs/launcher.log"

echo "=== A can vodka.exe be run directly? (--help, 20s cap) ==="
cd "$R" || exit 1
timeout 20 ./vodka.exe --help 2>&1 | head -30
echo "  (--help rc=$?)"

echo
echo "=== B write the corrected bat ==="
{
  printf '@echo off\r\n'
  printf 'schtasks /create /tn "VodkaGTA6" /tr "\\"%s\\"" /sc ONCE /st 23:59 /f\r\n' "$WINEXE"
  printf 'schtasks /run /tn "VodkaGTA6"\r\n'
} > /mnt/c/Users/akclark/vodka-run.bat
cat /mnt/c/Users/akclark/vodka-run.bat

echo
echo "=== C create + run ==="
cmd.exe /c 'C:\Users\akclark\vodka-run.bat' 2>&1 | tr -d '\r'

echo
echo "=== D wait 100s ==="
sleep 100
cmd.exe /c "tasklist /FO CSV /NH" 2>&1 | grep -iE 'vodka' | tr -d '\r' || echo "  (nothing running)"
echo "  log size = $(stat -c %s "$LOG" 2>/dev/null)  (was 5195082)"

echo
echo "=== E patch lines ==="
echo "  host-network : $(grep -ac 'the title may reach the host network' "$LOG" 2>/dev/null)"
echo "  hint         : $(grep -ac 'connectivity hint reported' "$LOG" 2>/dev/null)"
grep -a -m3 'the title may reach the host network' "$LOG" 2>/dev/null | cut -c1-200
grep -a -m3 'connectivity hint reported' "$LOG" 2>/dev/null | cut -c1-200

echo
echo "=== F last 6 log lines ==="
tail -6 "$LOG" 2>/dev/null | cut -c1-200
echo END