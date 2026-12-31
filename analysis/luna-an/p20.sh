#!/bin/bash
# p20: apply the network patch, then rebuild VODKA on the Windows toolchain.
REPO=/mnt/c/Users/akclark/source/repos/git.vodka.build
CARGO='C:\Users\akclark\.cargo\bin\cargo.exe'

echo "=== A apply patch ==="
python3 -I /mnt/c/Users/akclark/p20.py || { echo "PATCH FAILED"; exit 1; }

echo
echo "=== B workspace members ==="
grep -H '^name' "$REPO"/apps/*/Cargo.toml "$REPO"/crates/larp-hle/Cargo.toml 2>&1
grep -n 'default-members\|^members' "$REPO/Cargo.toml" 2>&1

echo
echo "=== C stage 1: compile the patched crate only ==="
cd "$REPO" || exit 1
export CARGO_TERM_COLOR=never
cmd.exe /c "$CARGO build --release -p larp-hle" 2>&1 | tail -80
echo "stage1 rc=${PIPESTATUS[0]}"

echo
echo "=== D stage 2: full release build ==="
cmd.exe /c "$CARGO build --release" 2>&1 | tail -80
echo "stage2 rc=${PIPESTATUS[0]}"

echo
echo "=== E resulting binaries ==="
ls -l "$REPO/target/release/"*.exe 2>&1
echo END