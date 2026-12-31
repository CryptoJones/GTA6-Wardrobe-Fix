#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
B=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/bindings.ini
M=/mnt/c/Users/akclark/source/repos/git.vodka.build/crates/larp-hle/src/modules/gameinput/mnk.rs
echo "=== line endings ==="
file $B | clean
echo "=== default binding for A / Menu ==="
grep -n 'default_text' $M | grep -iE '"A"|"Menu"|"View"' | head
grep -nE '\("A",|\("Menu",' $M | head -20
echo
echo "=== backing up and appending A/Menu = Enter ==="
cp -n $B /mnt/c/Users/akclark/bindings.ini.bak && echo "backup ok"
CRLF=$(grep -c $'\r' $B 2>/dev/null || echo 0)
echo "crlf lines: $CRLF"
printf 'A = Enter\r\nMenu = Enter\r\n' >> $B
echo "=== new tail ==="
tail -6 $B | clean
