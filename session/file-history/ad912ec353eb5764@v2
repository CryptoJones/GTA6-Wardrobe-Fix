#!/bin/bash
# p29: read `vodka config` and `vodka run --help` to get the headless launch args.
REPO=/mnt/c/Users/akclark/source/repos/git.vodka.build
R="$REPO/target/release"

echo "=== A vodka config (what the environment gives) ==="
cd "$R" && LARP_GAME_DIR=/mnt/c/gta6-staging/Game timeout 60 ./vodka.exe config 2>&1 | tr -d '\r' | head -40
echo "  (rc=$?)"

echo
echo "=== B vodka run --help ==="
cd "$R" && timeout 60 ./vodka.exe run --help 2>&1 | tr -d '\r' | head -60

echo
echo "=== C what is the game dir really called? ==="
ls -d /mnt/c/gta6-staging/*/ 2>&1 | head -20
ls /mnt/c/gta6-staging/Game/*.exe 2>&1 | head -20
echo END