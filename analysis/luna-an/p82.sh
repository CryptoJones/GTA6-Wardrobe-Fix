#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
L=/mnt/c/Users/akclark/p50-run.log
echo "=== ALL non-gpu non-hint lines, first 70 ==="
grep -av 'connectivity hint' $L 2>/dev/null \
 | grep -av 'larp_gpu::' \
 | head -70 | clean | cut -c1-260
