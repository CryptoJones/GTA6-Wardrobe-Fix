#!/bin/bash
# p125: regenerate the signal log and census EVERY non-GPU line in one session.
L=/mnt/c/Users/akclark/p50-run.log
echo "=== 1. regenerate ==="
grep -av 'connectivity hint' "$L" > /tmp/sig2.log
wc -l /tmp/sig2.log
echo "=== 2. non-larp_gpu lines, first 240 chars ==="
grep -av 'larp_gpu::' /tmp/sig2.log | cut -c1-240 | head -70
echo "=== 3. count of non-larp_gpu lines ==="
grep -avc 'larp_gpu::' /tmp/sig2.log
echo "P125 DONE"