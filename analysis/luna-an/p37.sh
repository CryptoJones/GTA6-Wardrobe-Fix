#!/bin/bash
# p37: analyse the Console-session run. Did the swap chain get made? Is it on CJ's
#      save? Is anything actually hitting the network?
U=/mnt/c/Users/akclark
L="$U/p36-run.log"

clean() { tr -d '\r' < "$L" | sed 's/\x1b\[[0-9;]*m//g'; }

echo "=== A alive? ==="
cmd.exe /c 'tasklist /FO CSV /NH' 2>&1 | tr -d '\r' | grep -ai 'vodka' | head
echo "  log bytes = $(wc -c < "$L")"

echo
echo "=== B which save tree did it load? ==="
clean | grep -a 'storage\|saves\|container\|ASAV' | head -8

echo
echo "=== C swap chain ==="
echo "  'swap chain: not made' = $(clean | grep -ac 'swap chain: not made')"
echo "  any other swap lines:"
clean | grep -a 'swap' | grep -av 'not made' | head -5
echo "  --- last 6 lines of the log ---"
clean | tail -6 | cut -c1-150

echo
echo "=== D network activity (the real question) ==="
for k in 'may reach the host network' 'connectivity hint reported' 'getaddrinfo' 'ws2_32' 'winhttp' 'WinHttp' 'http' 'HTTP' 'dns' 'DNS' 'socket' 'connect'; do
  printf '  %-28s -> %s\n' "$k" "$(clean | grep -ac "$k")"
done

echo
echo "=== E errors ==="
clean | grep -aiE 'error|panic|unimplemented|refused|fail' | grep -av 'swap chain' | head -12

echo
echo "=== F is vodka.exe holding any TCP connections? ==="
cmd.exe /c 'netstat -ano' 2>&1 | tr -d '\r' | grep -a '34148' | head -15
echo "  (count: $(cmd.exe /c 'netstat -ano' 2>&1 | tr -d '\r' | grep -ac '34148'))"
echo END