#!/bin/bash
# p26: launch the rebuilt title and confirm the network patch fires at runtime.
REPO=/mnt/c/Users/akclark/source/repos/git.vodka.build
R="$REPO/target/release"

LOGDIR=$(ls -d /mnt/c/Users/akclark/AppData/*/app.skuza.vodka/logs 2>/dev/null | head -1)
LOG="$LOGDIR/launcher.log"
echo "=== A log location ==="
echo "  $LOGDIR"
ls -l --time-style=+%m-%d_%H:%M "$LOG" 2>&1
BEFORE=$(stat -c %s "$LOG" 2>/dev/null || echo 0)
echo "  size before = $BEFORE"

echo
echo "=== B launch ==="
cd "$R" || exit 1
setsid nohup "$R/vodka-launcher.exe" >/dev/null 2>&1 </dev/null &
sleep 8
cmd.exe /c "tasklist /FO CSV /NH" 2>&1 | grep -iE 'vodka' | tr -d '\r' || echo "  (nothing yet)"

echo
echo "=== C wait 150s for the title to boot and poll the service ==="
sleep 150
cmd.exe /c "tasklist /FO CSV /NH" 2>&1 | grep -iE 'vodka' | tr -d '\r' || echo "  (not running)"
AFTER=$(stat -c %s "$LOG" 2>/dev/null || echo 0)
echo "  size after = $AFTER"

echo
echo "=== D the new patch lines, anywhere in the log ==="
grep -an 'the title may reach the host network' "$LOG" 2>/dev/null | head -5
grep -an 'connectivity hint reported' "$LOG" 2>/dev/null | head -5
grep -an 'net: the title' "$LOG" 2>/dev/null | head -5

echo
echo "=== E last 25 log lines ==="
tail -25 "$LOG" 2>/dev/null

echo
echo "=== F errors / panics in the new tail ==="
tail -c +$((BEFORE+1)) "$LOG" 2>/dev/null | grep -aiE 'panic|ERROR|unreachable' | head -20
echo END