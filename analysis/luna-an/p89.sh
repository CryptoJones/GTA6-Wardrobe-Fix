#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
G=/mnt/c/Users/akclark/source/repos/git.vodka.build/crates/larp-hle/src/modules/gameinput
echo "=== split calls in mnk.rs ==="
grep -n "split" $G/mnk.rs | head -14 | clean
echo
echo "=== fn names for binding load ==="
grep -n "fn bindings\|fn parse_binding\|fn load_binding\|fn apply_binding\|fn read_binding" $G/mnk.rs $G.rs | head -12 | clean
echo
echo "=== how a multi-key value is stored (set_binding signature) ==="
grep -n "fn set_binding" $G/mnk.rs | head -5 | clean
echo "--- context around set_binding ---"
N=$(grep -n "fn set_binding" $G/mnk.rs | head -1 | cut -d: -f1)
sed -n "${N},$((N+26))p" $G/mnk.rs | clean
