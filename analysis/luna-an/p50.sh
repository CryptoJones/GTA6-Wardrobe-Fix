#!/bin/bash
S=/mnt/c/Windows/System32
U=/mnt/c/Users/akclark
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
clean() { sed 's/\x1b\[[0-9;]*m//g' | tr -d '\r'; }
LOG="$U/p50-run.log"

echo "=== A. kill every vodka process (single-slash /F, no MSYS mangling) ==="
"$S/taskkill.exe" /F /IM vodka.exe /T 2>&1 | clean | tail -3
"$S/taskkill.exe" /F /IM vodka-launcher.exe /T 2>&1 | clean | tail -2
sleep 6
echo "survivors: $("$S/tasklist.exe" /FO CSV /NH 2>&1 | clean | grep -ci vodka)"

echo
echo "=== B. set LARP_NET_LEVEL=4 (FULL) and relaunch ==="
rm -f "$LOG"
perl -pi -e 's{^set LARP_LOG_FILE=.*}{set LARP_LOG_FILE=C:\\Users\\akclark\\p50-run.log\nset LARP_NET_LEVEL=4}' "$U/vodka-headless.bat" 2>&1 | clean
grep -nE 'LARP_LOG_FILE|LARP_NET' "$U/vodka-headless.bat" | clean
"$S/schtasks.exe" /end /tn VodkaHeadless 2>&1 | clean | tail -1
sleep 3
"$S/schtasks.exe" /run /tn VodkaHeadless 2>&1 | clean | tail -1
sleep 175

echo
echo "=== C. processes + memory ==="
"$S/tasklist.exe" /FO CSV /NH 2>&1 | clean | grep -i vodka
PID=$("$S/tasklist.exe" /FO CSV /NH 2>&1 | clean | grep -i '"vodka.exe"' | head -1 | cut -d'"' -f4)
echo "vodka pid: $PID"

echo
echo "=== D. NETWORK: sockets for that pid (true negative source) ==="
"$S/netstat.exe" -ano 2>&1 | clean > /tmp/p50-net.txt
echo "netstat lines: $(wc -l < /tmp/p50-net.txt)"
echo "--- pid $PID: $(grep -cE "[[:space:]]$PID$" /tmp/p50-net.txt) sockets"
grep -E "[[:space:]]$PID$" /tmp/p50-net.txt | clean | head -20

echo
echo "=== E. what the title did on the network ==="
echo "looked up a name      : $(grep -c 'looked up a name' "$LOG" 2>/dev/null)"
grep 'looked up a name' "$LOG" 2>/dev/null | clean | sed 's/.*host=/host=/' | sort | uniq -c | sort -rn | head -20
echo "security information  : $(grep -c 'security information' "$LOG" 2>/dev/null)"
echo "verify_certificate    : $(grep -c 'verify' "$LOG" 2>/dev/null)"
echo "connectivity hint (distinct levels):"
grep -o 'level: [0-9]*' "$LOG" 2>/dev/null | sort | uniq -c | clean
echo "net/may reach host:"
grep 'may reach the host' "$LOG" 2>/dev/null | clean | head -3

echo
echo "=== F. is the game rendering? ==="
grep -o '[0-9.]* fps, [0-9.]* ms/frame' "$LOG" 2>/dev/null | tail -3
grep -o '[0-9]* draws/frame' "$LOG" 2>/dev/null | tail -3
echo "log bytes: $(wc -c < "$LOG" 2>/dev/null)"
