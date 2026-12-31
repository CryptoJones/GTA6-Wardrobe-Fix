#!/bin/bash
U=/mnt/c/Users/akclark
LOG="$U/p50-run.log"
clean() { sed 's/\x1b\[[0-9;]*m//g' | tr -d '\r'; }

echo "=== A. xnetworking line breakdown (message text, counts) ==="
grep 'modules::xnetworking' "$LOG" 2>/dev/null \
  | sed -E 's/.*INFO +//; s/.*WARN +//' \
  | sed -E 's/[0-9]{3,}//g' \
  | sort | uniq -c | sort -rn | head -15

echo
echo "=== B. the 2 net lines verbatim ==="
grep 'modules::net' "$LOG" 2>/dev/null | clean | cut -c1-200

echo
echo "=== C. gameinput lines ==="
grep 'modules::gameinput' "$LOG" 2>/dev/null | clean | cut -c1-200

echo
echo "=== D. first 40 and last 20 non-xnetworking log lines ==="
grep -v 'modules::xnetworking' "$LOG" 2>/dev/null | clean | grep -E 'INFO|WARN|ERROR' \
  | cut -c1-170 | head -40
echo "   ...tail..."
grep -v 'modules::xnetworking' "$LOG" 2>/dev/null | clean | grep -E 'INFO|WARN|ERROR' \
  | cut -c1-170 | tail -20
