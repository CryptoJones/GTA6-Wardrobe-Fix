#!/bin/bash
U=/mnt/c/Users/akclark
LOG="$U/p50-run.log"
clean() { sed 's/\x1b\[[0-9;]*m//g' | tr -d '\r'; }
tail -c +43706244 "$LOG" > "$U/p55-new.log"
echo "new log bytes: $(stat -c %s "$U/p55-new.log")"
echo "--- module census ---"
grep -o 'larp_hle::modules::[a-z_]*' "$U/p55-new.log" | sort | uniq -c | sort -rn | head -20
echo "--- non-xnetworking distinct lines ---"
grep -v 'xnetworking' "$U/p55-new.log" | sed 's/^[0-9T:.Z-]*//' | sed 's/[0-9]\+/N/g' | sort -u | head -40
echo "--- xstore/xuser/lifecycle/xsystem/storage/entitl/license/purchase ---"
grep -iE 'xstore|xuser|lifecycle|xsystem|::storage|entitl|license|purchase|store:' "$U/p55-new.log" | head -30
echo "--- first and last timestamps ---"
head -1 "$U/p55-new.log" | clean
tail -1 "$U/p55-new.log" | clean