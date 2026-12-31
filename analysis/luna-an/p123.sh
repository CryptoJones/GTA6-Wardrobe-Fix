#!/bin/bash
# p123: the LIVE log now that the title is past the picker.
L=/mnt/c/Users/akclark/p50-run.log
echo "=== 1. log size / mtime ==="
ls -l "$L"
echo "=== 2. strip connectivity-hint noise, count what is left ==="
grep -av 'connectivity hint' "$L" > /tmp/sig2.log 2>/dev/null
wc -l /tmp/sig2.log
echo "=== 3. last 60 signal lines ==="
tail -60 /tmp/sig2.log | cut -c1-220
echo "=== 4. account / bank / store / buck / net words ==="
grep -ainE 'buck|bank|account|gamertag|store|xstore|purchase|wallet|currency|sign.?in|profile card|entitlement' /tmp/sig2.log | tail -40 | cut -c1-220
echo "=== 5. WARN / ERROR census in the live log ==="
grep -acE ' WARN | ERROR ' "$L"
grep -aE ' WARN | ERROR ' "$L" | tail -20 | cut -c1-220
echo "=== 6. xnetworking lines ==="
grep -ain 'xnetworking\|net=' /tmp/sig2.log | tail -20 | cut -c1-220
echo "P123 DONE"