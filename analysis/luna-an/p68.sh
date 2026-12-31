#!/bin/bash
S=/mnt/c/Windows/System32
U=/mnt/c/Users/akclark
clean() { tr -cd '\11\12\15\40-\176'; }

PID=$("$S/tasklist.exe" /FI "IMAGENAME eq vodka.exe" /FO CSV /NH 2>/dev/null | grep -i vodka | head -1 | cut -d, -f2 | tr -d '"')
echo "vodka pid = [$PID]"

echo; echo "=== 1. netstat for the vodka pid (is the netfix making real sockets?) ==="
"$S/netstat.exe" -ano 2>&1 | grep -E "[[:space:]]$PID$" | clean | head -30
echo "--- counts ---"
"$S/netstat.exe" -ano 2>&1 | grep -cE "[[:space:]]$PID$" | clean
"$S/netstat.exe" -ano 2>&1 | grep -E "[[:space:]]$PID$" | grep -c TCP | clean

echo; echo "=== 2. vodka data dir, top level only (no recursive find) ==="
ls -la "$U/AppData/Roaming/app.skuza.vodka/" 2>&1 | clean | head -25
echo "--- data subdir ---"
ls -la "$U/AppData/Roaming/app.skuza.vodka/data/" 2>&1 | clean | head -25

echo; echo "=== 3. where does vodka persist settings? grep the repo for the config filename ==="
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
grep -rn --include=*.rs 'settings\.json\|settings\.toml\|config\.json\|\.toml"' "$R/crates/larp-hle/src/settings/" 2>/dev/null | head -12 | clean

echo; echo "=== 4. log tail: every line that is NOT xnetworking and NOT gpu ==="
tail -c 4000000 "$U/p50-run.log" 2>/dev/null | grep -v 'xnetworking' | grep -v 'larp_gpu' | tail -40 | clean
