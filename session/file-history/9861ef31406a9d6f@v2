#!/bin/bash
U=/mnt/c/Users/akclark
PS=/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe
clean() { tr -cd '\11\12\15\40-\176'; }

echo "--- resize e5 captures ---"
"$PS" -NoProfile -ExecutionPolicy Bypass -File 'C:\Users\akclark\resize5.ps1' 2>&1 | clean
echo
echo "--- log census of the enter5 delta ---"
LOG="$U/p50-run.log"
tail -c +205282093 "$LOG" | head -c 5674958 > /tmp/e5slice.log
wc -c /tmp/e5slice.log | clean
sed 's/\x1b\[[0-9;]*m//g' /tmp/e5slice.log > /tmp/e5clean.log
echo "== module census (top 15) =="
grep -o 'larp_[a-z_]*::[a-z_:]*' /tmp/e5clean.log | sort | uniq -c | sort -rn | head -15 | clean
echo "== non-xnetworking lines (first 45) =="
grep -v 'xnetworking' /tmp/e5clean.log | head -45 | clean
echo "== keyword counts =="
for k in security_info verify_certificate 'host=' store purchase buckme wallet bank freeze container save; do
  printf '%-22s %s\n' "$k" "$(grep -ci "$k" /tmp/e5clean.log)"
done
echo "== gameinput / xstore / xgamesave lines =="
grep -Ei 'gameinput|xstore|xgamesave|dstorage|mouselook' /tmp/e5clean.log | head -25 | clean