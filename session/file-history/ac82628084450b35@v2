#!/bin/bash
# p34: (A) what env does the launcher actually set on the child?
#      (B) prove WSL->Windows env passing is the problem via WSLENV
#      (C) build a Console-session .bat that runs vodka.exe directly
REPO=/mnt/c/Users/akclark/source/repos/git.vodka.build
ENVF="$REPO/launcher/src-tauri/src/process/environment.rs"

echo "=== A what env vars does the launcher put on the child? ==="
grep -n 'child\.env\|\.env("' "$ENVF" 2>/dev/null | head -40

echo
echo "=== A2 any LARP_ env the launcher sets ==="
grep -rn 'LARP_[A-Z_]*' "$REPO/launcher/src-tauri/src" 2>/dev/null | grep -o 'LARP_[A-Z_]*' | sort -u

echo
echo "=== A3 does vodka read LARP_DATA_DIR from source? ==="
grep -rn 'LARP_DATA_DIR\|LARP_GAME_DIR' "$REPO/crates" "$REPO/apps" 2>/dev/null | head -10

echo
echo "=== B prove it: WSLENV passthrough ==="
cd "$REPO/target/release" || exit 1
echo "--- no WSLENV ---"
LARP_DATA_DIR='C:\Users\akclark\AppData\Roaming\app.skuza.vodka\data' \
  timeout 40 ./vodka.exe config 2>&1 | tr -d '\r' | grep -a 'data_dir'
echo "--- with WSLENV ---"
WSLENV='LARP_DATA_DIR/u' \
LARP_DATA_DIR='C:\Users\akclark\AppData\Roaming\app.skuza.vodka\data' \
  timeout 40 ./vodka.exe config 2>&1 | tr -d '\r' | grep -a 'data_dir'

echo
echo "=== C write the Console-session bat ==="
cat > /mnt/c/Users/akclark/vodka-headless.bat <<'BAT'
@echo off
set LARP_GAME_DIR=C:\gta6-staging\Game
set LARP_DATA_DIR=C:\Users\akclark\AppData\Roaming\app.skuza.vodka\data
set LARP_CACHE_DIR=C:\Users\akclark\AppData\Roaming\app.skuza.vodka\cache
set LARP_LOG=info
cd /d C:\Users\akclark\source\repos\git.vodka.build\target\release
vodka.exe run "C:\gta6-staging\Game\game_scarlett_master.exe" --console series-s --execute > C:\Users\akclark\p34-run.log 2>&1
BAT
tr -d '\n' < /mnt/c/Users/akclark/vodka-headless.bat > /tmp/b.tmp && printf '\r\n' >> /tmp/b.tmp && cp /tmp/b.tmp /mnt/c/Users/akclark/vodka-headless.bat
echo "  bat written, $(wc -c < /mnt/c/Users/akclark/vodka-headless.bat) bytes"
echo END