#!/bin/bash
# p124: census the signal log, then read the xstore HLE source for LARP_OWNED.
L=/tmp/sig2.log
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
echo "=== 1. signal log: lines by module (top 40) ==="
grep -aoE '(INFO|WARN|ERROR) [a-z_]+::[a-z_:0-9]+' "$L" | sort | uniq -c | sort -rn | head -40
echo "=== 2. every NON-larp_gpu line in the signal log ==="
grep -av 'larp_gpu::' "$L" | cut -c1-230 | head -60
echo "=== 3. full text of the xstore lines ==="
grep -an 'xstore' "$L" | cut -c1-400
echo "=== 4. xstore.rs: LARP_OWNED / owned ==="
grep -n 'LARP_OWNED\|owned\|OWNED' "$R/crates/larp-hle/src/modules/xstore.rs" | head -40
echo "=== 5. xstore.rs size and head ==="
wc -c "$R/crates/larp-hle/src/modules/xstore.rs"
sed -n '1,30p' "$R/crates/larp-hle/src/modules/xstore.rs"
echo "P124 DONE"