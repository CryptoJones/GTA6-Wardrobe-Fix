#!/bin/bash
# Read the keyboard stand-in gamepad table in gameinput.rs: which VK -> which pad button.
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
G=$R/crates/larp-hle/src/modules/gameinput.rs

echo "=== A. file exists / size ==="
ls -l "$G" 2>&1

echo
echo "=== B. header lines 1-20 ==="
sed -n '1,20p' "$G" 2>&1

echo
echo "=== C. lines 140-260 (stand-in area) ==="
sed -n '140,260p' "$G" 2>&1