#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
L=/mnt/c/Users/akclark/p50-run.log
echo "=== non-gpu non-hint lines 70..170 ==="
grep -av 'connectivity hint' $L 2>/dev/null \
 | grep -av 'larp_gpu::' \
 | sed -n '70,170p' | clean | cut -c1-230
echo
echo "=== total non-gpu non-hint line count ==="
grep -av 'connectivity hint' $L 2>/dev/null | grep -avc 'larp_gpu::'
