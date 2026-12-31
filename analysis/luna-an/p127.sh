#!/bin/bash
L=/mnt/c/Users/akclark/p50-run.log
S=/mnt/c/Windows/System32
echo "=== size ==="; ls -l "$L"
echo "=== store ==="; grep -a 'xstore' "$L" | cut -c1-200
echo "=== owned/env ==="; grep -ain 'owned\|LARP_OWNED' "$L" | cut -c1-200 | head -20
echo "=== errors ==="; grep -acE ' ERROR ' "$L"
echo "=== proc ==="; "$S/tasklist.exe" /FI "IMAGENAME eq vodka.exe" | tail -2
echo P127 DONE
