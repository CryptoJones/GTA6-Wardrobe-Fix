#!/bin/bash
U=/mnt/c/Users/akclark
LOG="$U/p50-run.log"
clean() { sed 's/\x1b\[[0-9;]*m//g' | tr -d '\r'; }

echo "=== A. module activity counts in this run ==="
grep -oE 'larp_hle::modules::[a-z_]+' "$LOG" 2>/dev/null | sort | uniq -c | sort -rn | head -20 | clean

echo
echo "=== B. xstore / xuser / xsystem / lifecycle lines ==="
for m in xstore xuser xsystem lifecycle xpackage storage; do
  n=$(grep -c "modules::$m" "$LOG" 2>/dev/null)
  echo "--- $m: $n"
  grep "modules::$m" "$LOG" 2>/dev/null | clean | sed 's/.*INFO //;s/.*WARN //' | sort | uniq -c | sort -rn | head -6
done

echo
echo "=== C. every distinct WARN/ERROR in the run ==="
grep -E ' WARN | ERROR ' "$LOG" 2>/dev/null | clean \
  | sed -E 's/^[0-9T:.Z-]+ +//' | sed -E 's/[0-9]{4,}//g' | sort | uniq -c | sort -rn | head -25

echo
echo "=== D. anything the title said about being online / restricted / locked ==="
grep -iE 'frozen|restrict|lock|offline|online|sign.?in|entitl|license|dlc|unlock' "$LOG" 2>/dev/null | clean \
  | sed -E 's/^[0-9T:.Z-]+ +//' | sort | uniq -c | sort -rn | head -20
