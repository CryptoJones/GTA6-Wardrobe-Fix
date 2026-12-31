#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
L=/mnt/c/Users/akclark/p50-run.log

echo "=== slice first 8MB of log into WSL-native tmp ==="
head -c 8000000 "$L" > /tmp/h8.log 2>/dev/null
ls -l /tmp/h8.log | clean

echo
echo "=== A) socket / network syscalls the TITLE made (first 8MB) ==="
grep -aiE '3074|socket|udp|tcp|connect|sendto|recvfrom|wsasend|wsarecv|getaddrinfo|gethostby|select\(|poll\(|epoll|bind\(|listen\(|accept\(|hton|sockaddr|winsock|WSP' /tmp/h8.log 2>/dev/null | grep -av 'connectivity hint' | head -50 | clean

echo
echo "=== B) distinct message shapes in the first 8MB (field-1 = logger) ==="
grep -av 'connectivity hint' /tmp/h8.log 2>/dev/null | sed -E 's/^[^ ]+ +[A-Z]+ +//' | sed -E 's/[=:][^ ]*/=/g' | cut -c1-90 | sort | uniq -c | sort -rn | head -35 | clean

echo
echo "=== C) anything listening on / using port 3074 ==="
/mnt/c/Windows/System32/netstat.exe -ano 2>&1 | clean | grep -a '3074' | head -20
echo "--- (end of 3074 grep) ---"

echo
echo "=== D) fence-wait / stall counters: are they still the only thing? (last 4MB) ==="
tail -c 4000000 "$L" > /tmp/t4.log 2>/dev/null
grep -av 'connectivity hint' /tmp/t4.log 2>/dev/null | grep -av 'larp_gpu::' | sed -E 's/^[^ ]+ +[A-Z]+ +//' | cut -c1-70 | sort | uniq -c | sort -rn | head -25 | clean

echo
echo "=== E) log line count in last 4MB, and last 8 raw non-gpu lines ==="
wc -l < /tmp/t4.log | clean
tail -400 /tmp/t4.log 2>/dev/null | grep -av 'connectivity hint' | grep -av 'larp_gpu::' | tail -8 | clean

rm -f /tmp/h8.log /tmp/t4.log
echo "done"