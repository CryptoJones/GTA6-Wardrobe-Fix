#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/crates
S=$R/larp-hle/src/modules/gameinput/script.rs

echo "=== A. script.rs parse fn: lines 150-260 ==="
sed -n '150,260p' "$S" 2>&1