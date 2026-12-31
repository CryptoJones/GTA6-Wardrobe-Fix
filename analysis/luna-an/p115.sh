#!/bin/bash
S=/mnt/c/Users/akclark/source/repos/git.vodka.build/crates/larp-hle/src/modules/gameinput/script.rs
echo "=== script.rs lines 100-152 (when/what parsers) ==="
sed -n '100,152p' "$S" 2>&1