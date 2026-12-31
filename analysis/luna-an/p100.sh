#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
M=/mnt/c/Users/akclark/source/repos/git.vodka.build/crates/larp-hle/src/modules
echo "=== sizes ==="
wc -l "$M/xuser.rs" "$M/mod.rs" "$M/xgameruntime.rs" 2>&1 | clean
cp "$M/xuser.rs" /tmp/xuser.rs 2>&1
cp "$M/mod.rs" /tmp/hle-mod.rs 2>&1
cp "$M/xgameruntime.rs" /tmp/xgr.rs 2>&1
echo "=== mod.rs module + registration list ==="
grep -n 'pub mod\|pub use\|mod \w*;' /tmp/hle-mod.rs | head -60 | clean
echo "=== mod.rs: how modules become services ==="
grep -n 'INTERFACES\|register\|fn services\|&\[' /tmp/hle-mod.rs | head -40 | clean
echo "=== xuser.rs: vtable + any offline/stub markers ==="
grep -n 'Methods<\|missing::<\|extern "system"\|fn \|PROVIDER\|pub const\|todo!\|unimplemented!\|tracing::info!\|tracing::warn!' /tmp/xuser.rs | head -80 | clean
echo "=== xuser.rs: head 60 (module doc) ==="
head -60 /tmp/xuser.rs | clean
echo "done"