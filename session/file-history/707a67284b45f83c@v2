#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
L=/mnt/c/Users/akclark/p50-run.log
echo "=== 0) log stat ==="
ls -l "$L" 2>&1 | clean
echo "=== 1) one pass: strip connectivity-hint noise to WSL-native /tmp ==="
grep -av 'connectivity hint' "$L" > /tmp/sig.log 2>/dev/null
wc -l /tmp/sig.log 2>&1 | clean
echo "=== 2) WARN census (warn IS visible at INFO) ==="
grep -a ' WARN ' /tmp/sig.log 2>/dev/null | cut -c1-170 | sort | uniq -c | sort -rn | head -25 | clean
echo "=== 3) ERROR census ==="
grep -a ' ERROR ' /tmp/sig.log 2>/dev/null | cut -c1-170 | sort | uniq -c | sort -rn | head -15 | clean
echo "=== 4) ANY mention of input / gamepad / controller / pad / profile / account ==="
grep -aiE 'gameinput|gamepad|controller|joystick|profile|account|gamertag|user' /tmp/sig.log 2>/dev/null | cut -c1-170 | sort | uniq -c | sort -rn | head -40 | clean
echo "=== 5) counts only ==="
for p in gameinput gamepad controller joystick profile account gamertag 'method not implemented' 'USER_NOT_FOUND' 'find_for_device'; do
  printf '%-24s %s\n' "$p" "$(grep -aci "$p" /tmp/sig.log 2>/dev/null)"
done | clean
echo "=== 6) first 55 signal lines (startup block) ==="
head -55 /tmp/sig.log 2>/dev/null | cut -c1-170 | clean
echo "=== 7) last 45 signal lines ==="
tail -45 /tmp/sig.log 2>/dev/null | cut -c1-170 | clean
echo "done"