#!/bin/bash
# One clean vodka instance. Three were running at once, which starved commit
# memory (throttling the pipeline compiler to 1 worker) and held the dstorage
# cache lock (so the new run served nothing). Kill all, launch one, measure.
S=/mnt/c/Windows/System32
LOG=/mnt/c/Users/akclark/p44-run.log
rm -f "$LOG"
clean() { sed 's/\x1b\[[0-9;]*m//g' | tr -d '\r'; }

echo "=== A. kill every vodka/larp process ==="
"$S/tasklist.exe" /FO CSV /NH 2>/dev/null | grep -i vodka | clean
"$S/taskkill.exe" /F /IM vodka.exe /T 2>&1 | clean
"$S/taskkill.exe" /F /IM vodka-launcher.exe /T 2>&1 | clean
sleep 6
echo "--- survivors:"
"$S/tasklist.exe" /FO CSV /NH 2>/dev/null | grep -i vodka | clean || echo "(none)"

echo "=== B. memory before launch ==="
"$S/systeminfo.exe" /FO CSV /NH 2>/dev/null | grep -i 'Total Physical\|Virtual Memory' | clean || \
  grep -a . /dev/null

echo "=== C. launch ONE instance ==="
"$S/schtasks.exe" /end /tn VodkaHeadless 2>&1 | clean; sleep 3; "$S/schtasks.exe" /run /tn VodkaHeadless 2>&1 | clean
sleep 170

echo "=== D. process + memory ==="
"$S/tasklist.exe" /FO CSV /NH 2>/dev/null | grep -i vodka | clean
printf 'vodka processes: '; "$S/tasklist.exe" /FO CSV /NH 2>/dev/null | grep -ci vodka

echo "=== E. dstorage opened this time? ==="
grep -a 'dstorage' "$LOG" 2>/dev/null | clean | head -8
printf 'dstorage "cannot be opened" : '; grep -ac 'dstorage store: cannot be opened' "$LOG" 2>/dev/null

echo "=== F. pipeline backlog: first vs last, and worker throttle ==="
grep -ao '[0-9]\+ being made' "$LOG" 2>/dev/null | head -1
grep -ao '[0-9]\+ being made' "$LOG" 2>/dev/null | tail -1
grep -a 'throttling bulk compile' "$LOG" 2>/dev/null | clean | tail -3
grep -a 'host pipeline workers' "$LOG" 2>/dev/null | clean | tail -3

echo "=== G. network: sockets for EVERY vodka pid ==="
PIDS=$("$S/tasklist.exe" /FO CSV /NH 2>/dev/null | tr -d '\r' | grep -i 'vodka' | awk -F',' '{gsub(/"/,"",$2); printf "%s ", $2}')
echo "pids: $PIDS"
"$S/netstat.exe" -ano 2>/dev/null | tr -d '\r' > /tmp/ns2.txt
for p in $PIDS; do
  echo "--- pid $p: $(awk -v p="$p" 'NF && $NF==p' /tmp/ns2.txt | wc -l) sockets"
  awk -v p="$p" 'NF && $NF==p' /tmp/ns2.txt | head -6
done

echo "=== H. the instrumentation lines ==="
printf 'looked up a name      : '; grep -ac 'looked up a name' "$LOG" 2>/dev/null
grep -a 'looked up a name' "$LOG" 2>/dev/null | clean | sed 's/^[0-9T:.-]*Z //' | sort | uniq -c | head -20
printf 'security information  : '; grep -ac 'security information' "$LOG" 2>/dev/null
printf 'may reach the host    : '; grep -ac 'may reach the host network' "$LOG" 2>/dev/null
grep -a 'may reach the host network' "$LOG" 2>/dev/null | clean | head -3

echo "=== I. fps / draws / copies ==="
grep -a 'draws/frame' "$LOG" 2>/dev/null | clean | tail -5

echo "=== J. WARN/ERROR this run ==="
grep -a ' WARN \| ERROR ' "$LOG" 2>/dev/null | clean | sed 's/^[0-9T:.-]*Z //' | sort | uniq -c | head -15

echo "log bytes: $(wc -c < "$LOG" 2>/dev/null)"
echo "(end p43)"