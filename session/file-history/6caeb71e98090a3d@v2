#!/bin/bash
# Relaunch GTA 6 headless (Console session, so the swap chain can be made),
# wait, then read the two new instrumentation lines and the socket count.
# NOTE: under `wsl -e bash` the Windows dirs are NOT on PATH - use absolute paths.
S=/mnt/c/Windows/System32
LOG=/mnt/c/Users/akclark/p41-run.log
rm -f "$LOG"

echo "=== A. vodka scheduled tasks ==="
"$S/schtasks.exe" /query /fo LIST 2>/dev/null | grep -i 'TaskName' | grep -i vodka | tr -d '\r'

echo "=== B. launch ==="
"$S/schtasks.exe" /run /tn VodkaHeadless 2>&1 | tr -d '\r'
sleep 110

echo "=== C. process ==="
"$S/tasklist.exe" /FO CSV /NH 2>/dev/null | grep -i vodka | tr -d '\r'

echo "=== D. the two NEW instrumentation lines ==="
echo "--- security_info_async URLs (was debug!, invisible until now):"
grep -a 'security information' "$LOG" 2>/dev/null | sed 's/\x1b\[[0-9;]*m//g' | tr -d '\r' | head -40
echo "   count: $(grep -ac 'security information' "$LOG" 2>/dev/null)"
echo "--- hostnames the title looked up:"
grep -a 'looked up a name' "$LOG" 2>/dev/null | sed 's/\x1b\[[0-9;]*m//g' | tr -d '\r' | head -40
echo "   count: $(grep -ac 'looked up a name' "$LOG" 2>/dev/null)"

echo "=== E. network gate status ==="
printf 'hint polls          : '; grep -ac 'connectivity hint reported' "$LOG" 2>/dev/null
printf 'may reach the host  : '; grep -ac 'may reach the host network' "$LOG" 2>/dev/null
grep -a 'may reach the host network' "$LOG" 2>/dev/null | sed 's/\x1b\[[0-9;]*m//g' | tr -d '\r' | head -3
echo "--- last hint sample:"
grep -a 'connectivity hint reported' "$LOG" 2>/dev/null | sed 's/\x1b\[[0-9;]*m//g' | tr -d '\r' | tail -2

echo "=== F. sockets owned by vodka ==="
PID=$("$S/tasklist.exe" /FO CSV /NH 2>/dev/null | tr -d '\r' | grep -i 'vodka.exe' | head -1 | awk -F',' '{gsub(/"/,"",$2); print $2}')
echo "pid=$PID"
"$S/netstat.exe" -ano 2>/dev/null | tr -d '\r' | awk -v p="$PID" 'NF && $NF==p' | head -20
echo "socket count: $("$S/netstat.exe" -ano 2>/dev/null | tr -d '\r' | awk -v p="$PID" 'NF && $NF==p' | wc -l)"
echo "netstat total lines: $("$S/netstat.exe" -ano 2>/dev/null | wc -l)"

echo "=== G. caption / screen ==="
grep -a 'draws/frame\|screen active\|menus' "$LOG" 2>/dev/null | sed 's/\x1b\[[0-9;]*m//g' | tr -d '\r' | tail -6
echo "=== H. log tail ==="
tail -20 "$LOG" 2>/dev/null | sed 's/\x1b\[[0-9;]*m//g' | tr -d '\r'
echo "log bytes: $(wc -c < "$LOG" 2>/dev/null)"
echo "(end p41)"