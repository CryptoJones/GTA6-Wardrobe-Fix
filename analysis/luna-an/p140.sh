#!/bin/bash
# p140: is the buckme/bank path alive now? log census on the fresh run.
L=/mnt/c/Users/akclark/p50-run.log

echo "=== 1. log size / span ==="
ls -la "$L"; head -1 "$L" | cut -c1-60; tail -1 "$L" | cut -c1-60

echo "=== 2. store / net / licence lines ==="
grep -a 'xstore\|LARP_OWNED\|xnetworking\|net=' "$L" 2>/dev/null | cut -c1-190 | tail -20

echo "=== 3. ERROR / WARN census ==="
grep -ac ' ERROR ' "$L" 2>/dev/null
grep -a ' WARN ' "$L" 2>/dev/null | sed 's/.*WARN  *//' | cut -c1-90 | sort | uniq -c | sort -rn | head -12

echo "=== 4. non-gpu signal lines (count) ==="
grep -av 'connectivity hint' "$L" 2>/dev/null | grep -av 'larp_gpu' | wc -l

echo "=== 5. any bank/buck/account/cash string anywhere ==="
grep -ain 'buck\|bank\|account\|wallet\|cash' "$L" 2>/dev/null | cut -c1-170 | head -15
echo P140 DONE
