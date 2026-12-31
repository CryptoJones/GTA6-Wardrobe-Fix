#!/bin/bash
A=/mnt/c/Users/akclark
O=$A/scrp.out
echo "=== size ==="
ls -l "$O"
echo "=== key lines ==="
grep -an '^pid=\|^caption\|^fg=\|^round\|^base\|Add-Type\|Assembly\|FullyQualifiedErrorId' "$O" | head -30
echo "=== tail 30 ==="
tail -30 "$O"
echo "P118 DONE"