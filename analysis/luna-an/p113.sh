#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/crates
S=$R/larp-hle/src/modules/gameinput/script.rs

echo "=== A. script.rs size ==="
ls -l "$S" 2>&1

echo
echo "=== B. script.rs lines 1-90 (format docs) ==="
sed -n '1,90p' "$S" 2>&1

echo
echo "=== C. manifest.rs 300-345 (what LARP_CONTROLS is in) ==="
sed -n '300,345p' "$R/larp-gpu/src/pipeline/manifest.rs" 2>&1