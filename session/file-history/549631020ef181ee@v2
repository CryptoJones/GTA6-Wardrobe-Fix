#!/bin/bash
S=/mnt/c/Windows/System32
U=/mnt/c/Users/akclark
LOG="$U/p50-run.log"
clean() { sed 's/\x1b\[[0-9;]*m//g' | tr -d '\r'; }

echo "--- vodka processes ---"
"$S/tasklist.exe" /FI "IMAGENAME eq vodka.exe" /FO CSV /NH 2>&1 | clean

rm -f "$U"/ent2-*.png "$U/enter2.out"

BEFORE=$(stat -c %s "$LOG" 2>/dev/null || echo 0)
echo "log size before: $BEFORE"

"$S/schtasks.exe" /delete /tn VodkaEnter2 /f 2>&1 | clean
"$S/schtasks.exe" /create /tn VodkaEnter2 /tr 'C:\Users\akclark\enter2.bat' /sc ONCE /st 23:59 /f 2>&1 | clean
"$S/schtasks.exe" /run /tn VodkaEnter2 2>&1 | clean

sleep 110

echo "--- enter2.out ---"
cat "$U/enter2.out" 2>&1 | clean
echo "--- task result ---"
"$S/schtasks.exe" /query /tn VodkaEnter2 /v /fo LIST 2>&1 | clean | grep -i 'Last Result'

AFTER=$(stat -c %s "$LOG" 2>/dev/null || echo 0)
echo "--- new log bytes: $((AFTER - BEFORE)) (before=$BEFORE after=$AFTER) ---"
if [ "$AFTER" -gt "$BEFORE" ]; then
  tail -c +"$((BEFORE + 1))" "$LOG" > /tmp/luna-an/p54-new.log
  echo "--- module census of the new bytes ---"
  grep -o 'larp_hle::modules::[a-z_]*' /tmp/luna-an/p54-new.log | sort | uniq -c | sort -rn | head -20
  echo "--- xstore / xuser / lifecycle / xsystem / storage lines ---"
  grep -iE 'xstore|xuser|lifecycle|xsystem|::storage|entitl|license|purchase|store:' /tmp/luna-an/p54-new.log | head -25
fi
echo "--- captures ---"
ls -l "$U"/ent2-*-small.png 2>&1 | clean