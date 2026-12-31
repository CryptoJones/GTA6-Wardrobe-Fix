#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/crates
cp "$R/larp-core/src/logging.rs" /tmp/logging.rs 2>/dev/null
echo "=== A) larp-core logging.rs in full (how LARP_LOG maps to a level) ==="
cat /tmp/logging.rs 2>/dev/null | head -80 | clean
echo "=== B) what does missing::<N> do / log? ==="
grep -n 'fn missing' -A22 "$R/larp-hle/src/modules/xgameruntime.rs" 2>/dev/null | head -30 | clean
echo "=== C) does anything log E_NOTIMPL / 0x80004001 ? ==="
grep -rn 'NOTIMPL\|0x8000_4001\|0x80004001' "$R/larp-hle/src" 2>/dev/null | head -10 | clean
echo "=== D) xuser.rs 245-324 from the windows path ==="
sed -n '245,324p' "$R/larp-hle/src/modules/xuser.rs" | clean
echo "done"