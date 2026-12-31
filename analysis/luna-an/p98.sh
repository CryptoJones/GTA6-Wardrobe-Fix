#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
L=/mnt/c/Users/akclark/p50-run.log

echo "=== A) the ONE 'failed' line ==="
grep -ai 'failed' "$L" 2>/dev/null | head -5 | clean

echo
echo "=== B) all 18 'timeout' lines ==="
grep -ai 'timeout' "$L" 2>/dev/null | head -20 | clean

echo
echo "=== C) every larp_hle::modules::net line, whole log ==="
grep -a 'larp_hle::modules::net' "$L" 2>/dev/null | head -20 | clean

echo
echo "=== D) fence-wait counter lines: first 3 and last 3 ==="
grep -a 'fence wait counters' "$L" 2>/dev/null | head -3 | clean
echo "   ..."
grep -a 'fence wait counters' "$L" 2>/dev/null | tail -3 | clean
echo -n "count: "; grep -ac 'fence wait counters' "$L" 2>/dev/null

echo
echo "=== E) did the connectivity hint ever CHANGE? distinct hint payloads ==="
grep -a 'connectivity hint' "$L" 2>/dev/null | grep -ao 'level: [0-9]*, cost: [0-9]*, interface_type: [0-9]*' | sort | uniq -c | clean
echo -n "hint line count: "; grep -ac 'connectivity hint' "$L" 2>/dev/null

echo
echo "=== F) xnetworking lines, whole log, deduped ==="
grep -a 'xnetworking' "$L" 2>/dev/null | sed -E 's/^[^ ]+ +[A-Z]+ +//' | sed -E 's/[0-9]+/N/g' | sort -u | head -20 | clean

echo
echo "=== G) last 30 lines of the log, raw ==="
tail -30 "$L" 2>/dev/null | clean

rm -f /tmp/h8.log /tmp/t4.log
echo "done"