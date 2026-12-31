#!/bin/bash
# Read the part of the log that is NOT connectivity-hint spam: startup, warnings,
# errors, and anything the title said about what it is waiting for.
S=/mnt/c/Windows/System32
LOG=/mnt/c/Users/akclark/p41-run.log
clean() { sed 's/\x1b\[[0-9;]*m//g' | tr -d '\r'; }

echo "=== A. log shape: counts by module ==="
grep -ao 'larp_[a-z_]*::[a-z_:]*' "$LOG" 2>/dev/null | sort | uniq -c | sort -rn | head -25

echo "=== B. WARN / ERROR lines ==="
grep -a ' WARN \| ERROR ' "$LOG" 2>/dev/null | clean | sed 's/^[0-9T:.-]*Z //' | sort | uniq -c | sort -rn | head -30

echo "=== C. first 60 non-hint lines of the run ==="
grep -av 'connectivity hint reported' "$LOG" 2>/dev/null | clean | head -60

echo "=== D. sockets for EVERY vodka pid ==="
PIDS=$("$S/tasklist.exe" /FO CSV /NH 2>/dev/null | tr -d '\r' | grep -i 'vodka' | awk -F',' '{gsub(/"/,"",$2); printf "%s ", $2}')
echo "pids: $PIDS"
"$S/netstat.exe" -ano 2>/dev/null | tr -d '\r' > /tmp/ns.txt
echo "netstat lines: $(wc -l < /tmp/ns.txt)"
for p in $PIDS; do
  echo "--- pid $p: $(awk -v p="$p" 'NF && $NF==p' /tmp/ns.txt | wc -l) sockets"
  awk -v p="$p" 'NF && $NF==p' /tmp/ns.txt | head -8
done

echo "=== E. anything mentioning http/url/tls/cert/socket/connect ==="
grep -aiE 'https?://|winhttp|tls|certificat|socket|XContent|Live|Xbl' "$LOG" 2>/dev/null | clean | sed 's/^[0-9T:.-]*Z //' | sort | uniq -c | sort -rn | head -25

echo "=== F. pipeline backlog trend (first vs last) ==="
grep -ao '[0-9]\+ being made' "$LOG" 2>/dev/null | head -1
grep -ao '[0-9]\+ being made' "$LOG" 2>/dev/null | tail -1
echo "=== G. dstorage / asset load lines ==="
grep -aiE 'dstorage|levels\.rpf|loaded|streaming' "$LOG" 2>/dev/null | clean | tail -12
echo "(end p42)"