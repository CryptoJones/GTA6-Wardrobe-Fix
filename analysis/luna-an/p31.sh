#!/bin/bash
# p31: check the headless run's log for the network patches, and find where the
# saves actually live (launcher data dir vs larp data dir).
OUT=/mnt/c/Users/akclark/p30-run.log
L=/mnt/c/Users/akclark/AppData/Local/larp/data
R=/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka

echo "=== A the patch lines in the headless run ==="
for s in "the title may reach the host network" "connectivity hint reported" "net:"; do
  echo "  [$s] -> $(grep -ac "$s" "$OUT" 2>/dev/null)"
done
echo "  --- matching lines ---"
tr -d '\r' < "$OUT" | grep -a -iE 'network|hint|unreachable|certificat' | head -25

echo
echo "=== B is it still alive / how far did it get? ==="
cmd.exe /c "tasklist /FO CSV /NH" > /tmp/ptl4.txt 2>&1
grep -iE 'vodka|game_scarlett' /tmp/ptl4.txt | head
echo "  log bytes = $(wc -c < "$OUT" 2>/dev/null)"
echo "  --- last 12 lines ---"
tr -d '\r' < "$OUT" | tail -12 | cut -c1-160

echo
echo "=== C where are the saves? ==="
echo "--- Local\\larp\\data ---"
find "$L" -maxdepth 4 -type d 2>/dev/null | head -20
echo "--- Roaming\\app.skuza.vodka\\data ---"
find "$R/data" -maxdepth 5 -type d 2>/dev/null | head -20

echo
echo "=== D any Container dirs anywhere under both roots ==="
find "$L" "$R" -maxdepth 6 -type d -name '*~*' 2>/dev/null | head -20
echo END