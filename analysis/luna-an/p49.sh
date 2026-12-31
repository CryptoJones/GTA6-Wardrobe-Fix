#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
clean() { sed 's/\x1b\[[0-9;]*m//g' | tr -d '\r'; }

echo "=== A. xasync.rs public helpers ==="
grep -nE '^\s*(pub )?(unsafe )?(extern "C" )?fn ' "$R/crates/larp-hle/src/modules/xasync.rs" 2>&1 | clean | head -40

echo
echo "=== B. who FIRES a function pointer callback in larp-hle? ==="
grep -rn 'callback' "$R/crates/larp-hle/src/modules/" --include=*.rs 2>/dev/null | clean \
  | grep -viE '^\S+:\s*//|register.*out|_callback: \*const c_void,\s*$' | head -30

echo
echo "=== C. any 'extern \"system\" fn' typedef used to CALL a title callback ==="
grep -rnE 'type .*Callback.*=|Option<extern "system" fn>|unsafe fn call_callback|cb\(' "$R/crates/larp-hle/src/" --include=*.rs 2>/dev/null | clean | head -30

echo
echo "=== D. how other modules register+fire (xgameruntime / events) ==="
ls "$R/crates/larp-hle/src/modules/" 2>&1 | clean | tr '\n' ' '
