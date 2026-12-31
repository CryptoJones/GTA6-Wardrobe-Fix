#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
echo "=== files that parse bindings.ini ==="
grep -rl 'bindings.ini' $R/crates --include=*.rs 2>/dev/null | head
echo
echo "=== where key tokens like CapsLock / Mouse2 are parsed ==="
grep -rn '"CapsLock"\|"Mouse4"\|"Mouse2"\|"Space"' $R/crates --include=*.rs 2>/dev/null | head -20
echo
echo "=== does Enter / Return appear as a token? ==="
grep -rn '"Enter"\|"Return"\|"NumpadEnter"' $R/crates --include=*.rs 2>/dev/null | head -20
