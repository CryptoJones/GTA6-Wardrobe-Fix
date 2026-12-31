#!/bin/bash
# p23: apply the connectivity-hint patch, then finish the release build.
REPO=/mnt/c/Users/akclark/source/repos/git.vodka.build
CARGO='C:\Users\akclark\.cargo\bin\cargo.exe'
R=$REPO/target/release

echo "=== A apply p22 (connectivity hint) ==="
python3 -I /mnt/c/Users/akclark/p22.py || { echo "PATCH2 FAILED"; exit 1; }

echo
echo "=== B back up the patched sources ==="
cd "$REPO/crates/larp-hle/src/modules" || exit 1
for f in net.rs xnetworking.rs; do
  cp -f "$f" "$f.patched" && echo "  $f -> $f.patched"
done

echo
echo "=== C final release build (streamed, no tail) ==="
cd "$REPO" || exit 1
export CARGO_TERM_COLOR=never
cmd.exe /c "$CARGO build --release" > /mnt/c/Users/akclark/p23-build.log 2>&1
echo "build rc=$?"
tail -30 /mnt/c/Users/akclark/p23-build.log

echo
echo "=== D resulting binaries ==="
ls -l --time-style=+%m-%d_%H:%M "$R"/*.exe 2>&1

echo
echo "=== E patch present in the shipped binary? ==="
for s in "the title may reach the host network" "connectivity hint reported" "LARP_NET_LEVEL" "LARP_NET"; do
  n=$(grep -ac "$s" "$R/vodka.exe" 2>/dev/null)
  echo "  [$s] -> ${n:-ERR}"
done
echo END