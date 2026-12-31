#!/bin/bash
# Ship the freshly linked deps\vodka.exe over the stale release\vodka.exe.
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
echo "=== holders ==="
tasklist //FO CSV //NH 2>/dev/null | tr -d '\r' | grep -iE 'vodka|larp' || echo "no vodka/larp processes"

echo "=== rename stale aside, copy fresh ==="
mv -f "$R/vodka.exe" "$R/vodka.exe.pre-instr" 2>&1 && echo MOVED_OLD
cp -f "$R/deps/vodka.exe" "$R/vodka.exe" && echo COPIED
ls -l "$R/vodka.exe" | tr -s ' '

echo "=== patch strings in the shipped binary ==="
printf '  looked up a name     : '; grep -ac 'looked up a name' "$R/vodka.exe"
printf '  security information : '; grep -ac 'security information' "$R/vodka.exe"
printf '  connectivity hint    : '; grep -ac 'connectivity hint reported' "$R/vodka.exe"
printf '  may reach the host   : '; grep -ac 'may reach the host network' "$R/vodka.exe"
md5sum "$R/vodka.exe" "$R/deps/vodka.exe"
echo "(end ship)"