#!/bin/bash
# p38: capture the real desktop (session 1) so the game can actually be seen.
U=/mnt/c/Users/akclark

echo "=== A create + run the capture task ==="
cmd.exe /c 'schtasks /delete /tn VodkaShot /f' 2>&1 | tr -d '\r' | head -1
cmd.exe /c 'schtasks /create /tn VodkaShot /tr "powershell -NoProfile -ExecutionPolicy Bypass -File C:\Users\akclark\shot.ps1" /sc ONCE /st 23:59 /f' 2>&1 | tr -d '\r' | head -2
for i in 1 2; do
  rm -f "$U/shot.png"
  cmd.exe /c 'schtasks /run /tn VodkaShot' >/dev/null 2>&1
  sleep 6
  ls -la "$U/shot.png" 2>&1 | head -1
  cp "$U/shot.png" "$U/shot-$i.png" 2>/dev/null && echo "  saved shot-$i.png"
  sleep 8
done

echo
echo "=== B still running? ==="
cmd.exe /c 'tasklist /FO CSV /NH' 2>&1 | tr -d '\r' | grep -ai 'vodka' | head
echo "  log bytes = $(wc -c < "$U/p36-run.log")"

echo
echo "=== C any TCP for the vodka pid now? ==="
PID=$(cmd.exe /c 'tasklist /FO CSV /NH' 2>&1 | tr -d '\r' | grep -ai 'vodka.exe' | head -1 | awk -F'","' '{print $2}' | tr -d '"')
echo "  pid=$PID"
cmd.exe /c 'netstat -ano' 2>&1 | tr -d '\r' | grep -a "$PID" | head -10
echo "  count = $(cmd.exe /c 'netstat -ano' 2>&1 | tr -d '\r' | grep -ac "$PID")"

echo
echo "=== D new log lines mentioning the title's own network modules ==="
tr -d '\r' < "$U/p36-run.log" | sed 's/\x1b\[[0-9;]*m//g' \
  | grep -aiE 'xbox\.live|xlive|title server|social|profile|webapi|rstar|rockstar|cloud|sync' | head -10
echo END