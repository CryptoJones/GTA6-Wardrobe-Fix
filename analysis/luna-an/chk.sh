#!/bin/bash
T=/mnt/c/Users/akclark/source/repos/git.vodka.build/target
echo "=== procs ==="
ps aux | grep -E 'cargo|rustc' | grep -v grep | head -8
echo "=== newest files under target (last 20 min) ==="
find "$T" -type f -newermt '-20 minutes' 2>/dev/null | head -8
echo "=== count ==="
find "$T" -type f -newermt '-20 minutes' 2>/dev/null | wc -l
echo "=== release exes ==="
ls -l --time-style=+%m-%d_%H:%M "$T/release/"*.exe
echo "=== date ==="
date +%m-%d_%H:%M
echo END
