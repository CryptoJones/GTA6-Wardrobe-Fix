#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/crates/larp-hle/src/modules
clean() { tr -cd '\11\12\15\40-\176'; }
echo "=== GetAsyncKeyState / GetKeyState sites ==="
grep -rn 'GetAsyncKeyState\|GetKeyState' "$R/gameinput.rs" "$R/gameinput/mnk.rs" 2>/dev/null | head -20 | clean
echo; echo "=== the function that returns 'keys' (search backwards from 1035) ==="
awk 'NR>=960 && NR<=1036' "$R/gameinput.rs" 2>&1 | grep -n 'fn \|GetAsyncKeyState\|for vk\|push' | head -25 | clean
echo; echo "=== who calls menu_held (poll rate) ==="
grep -rn 'menu_held(' "$R/gameinput.rs" 2>/dev/null | head -10 | clean
