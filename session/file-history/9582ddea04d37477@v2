#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
L=/mnt/c/Users/akclark/p50-run.log

echo "=== 1) FIRST 70 lines of the current log ==="
head -70 "$L" 2>/dev/null | clean

echo
echo "=== 2) counts across whole log for failure-ish words ==="
for w in unimplemented 'not implemented' unsupported trap panic 'ERROR' ' WARN ' 'failed' 'refused' 'denied' 'timeout' 'XUser' 'account' 'picker' 'XTask' 'XService' 'XStore' 'profile'; do
  n=$(grep -aic "$w" "$L" 2>/dev/null)
  printf '%-18s %s\n' "$w" "$n"
done

echo
echo "=== 3) every WARN / ERROR line, deduped, first 40 ==="
grep -aE ' WARN | ERROR ' "$L" 2>/dev/null | sed -E 's/^[^ ]+ //' | sed -E 's/[0-9]+/N/g' | sort -u | head -40 | clean

echo
echo "=== 4) larp_hle module lines from first 8MB, deduped ==="
head -c 8000000 "$L" > /tmp/h8.log 2>/dev/null
grep -a 'larp_hle::' /tmp/h8.log 2>/dev/null | grep -av 'connectivity hint' | sed -E 's/^[^ ]+ +[A-Z]+ +//' | cut -c1-110 | sort -u | head -40 | clean

echo
echo "=== 5) account / picker / user / store lines anywhere (first 30) ==="
grep -aiE 'account|picker|xuser|gamertag|xstore|xuid|sign' "$L" 2>/dev/null | grep -av 'connectivity hint' | head -30 | clean

rm -f /tmp/h8.log
echo "done"