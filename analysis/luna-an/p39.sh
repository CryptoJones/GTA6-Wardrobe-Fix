#!/bin/bash
# p39: screenshot via a bat (schtasks cannot take a spaced /tr), and validate netstat.
U=/mnt/c/Users/akclark

echo "=== A netstat sanity: does it output anything at all? ==="
echo "  total netstat lines = $(cmd.exe /c 'netstat -ano' 2>&1 | tr -d '\r' | wc -l)"
echo "  listening lines     = $(cmd.exe /c 'netstat -ano' 2>&1 | tr -d '\r' | grep -ac LISTEN)"
echo "  any 443             = $(cmd.exe /c 'netstat -ano' 2>&1 | tr -d '\r' | grep -ac ':443')"

echo
echo "=== B screenshot task ==="
cmd.exe /c 'schtasks /delete /tn VodkaShot /f' 2>&1 | tr -d '\r' | head -1
cmd.exe /c 'schtasks /create /tn VodkaShot /tr C:\Users\akclark\shot.bat /sc ONCE /st 23:59 /f' 2>&1 | tr -d '\r' | head -2
for i in 1 2 3; do
  rm -f "$U/shot.png" "$U/shot.out"
  cmd.exe /c 'schtasks /run /tn VodkaShot' >/dev/null 2>&1
  sleep 7
  echo "  attempt $i: $(cat "$U/shot.out" 2>/dev/null | tr -d '\r' | head -1) | png=$(stat -c%s "$U/shot.png" 2>/dev/null || echo none)"
  [ -s "$U/shot.png" ] && cp "$U/shot.png" "$U/shot-$i.png"
  sleep 10
done

echo
echo "=== C what state is the game in? (progress markers) ==="
tr -d '\r' < "$U/p36-run.log" | sed 's/\x1b\[[0-9;]*m//g' \
  | grep -aiE 'main menu|loading|intro|splash|title screen|first run|present|frame|fps|window' | tail -12 | cut -c1-160
echo END