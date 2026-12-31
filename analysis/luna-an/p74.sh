#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/crates/larp-hle/src/modules
clean() { tr -cd '\11\12\15\40-\176'; }
echo "=== gameinput.rs 1035-1085 (the toggle site) ==="
sed -n '1035,1085p' "$R/gameinput.rs" 2>&1 | clean
echo; echo "=== mnk.rs 28-60 (the vk match arm) ==="
sed -n '28,60p' "$R/gameinput/mnk.rs" 2>&1 | clean
