#!/bin/bash
S=/mnt/c/Windows/System32
U=/mnt/c/Users/akclark
clean() { sed 's/\x1b\[[0-9;]*m//g' | tr -d '\r'; }

echo "--- processes ---"
"$S/tasklist.exe" /FO CSV /NH 2>&1 | clean | grep -iE 'vodka|game_scarlett' | head

echo "--- tail of log -> /tmp/t.log ---"
tail -c 8000000 "$U/p50-run.log" > /tmp/t.log
echo "slice bytes: $(stat -c %s /tmp/t.log)"
echo "--- first ts / last ts in slice ---"
head -1 /tmp/t.log | clean | cut -c1-120
tail -1 /tmp/t.log | clean | cut -c1-120
echo "--- module census of slice ---"
grep -o 'larp_hle::modules::[a-z_]*' /tmp/t.log | sort | uniq -c | sort -rn | head -20
echo "--- non-xnetworking distinct shapes ---"
grep -v 'xnetworking' /tmp/t.log | sed 's/^[0-9T:.Z-]*//' | sed 's/[0-9]\+/N/g' | sort -u | head -45
echo "--- xstore/xuser/lifecycle/xsystem/storage/entitl/license/purchase ---"
grep -iE 'xstore|xuser|lifecycle|xsystem|::storage|entitl|license|purchase|store:' /tmp/t.log | head -30
echo "--- done ---"