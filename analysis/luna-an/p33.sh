#!/bin/bash
# p33: why did LARP_DATA_DIR not take? Does env even reach a Windows exe from WSL?
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
REPO=/mnt/c/Users/akclark/source/repos/git.vodka.build

echo "=== A does env reach vodka.exe at all? ==="
cd "$R" || exit 1
echo "--- baseline (no env) ---"
timeout 40 ./vodka.exe config 2>&1 | tr -d '\r' | grep -aE 'dir' | head
echo "--- with LARP_DATA_DIR set (Windows path) ---"
LARP_DATA_DIR='C:\Users\akclark\AppData\Roaming\app.skuza.vodka\data' \
  timeout 40 ./vodka.exe config 2>&1 | tr -d '\r' | grep -aE 'dir' | head
echo "--- with LARP_GAME_DIR set (Windows path) ---"
LARP_GAME_DIR='C:\gta6-staging\Game' \
  timeout 40 ./vodka.exe config 2>&1 | tr -d '\r' | grep -aE 'dir' | head

echo
echo "=== B how does the launcher set it? (grep the launcher source) ==="
grep -rn "LARP_DATA_DIR\|LARP_GAME_DIR\|data_dir\|dataDir" "$REPO/launcher/src-tauri/src" 2>/dev/null | head -20

echo
echo "=== C is there a settings/ini that pins the data dir? ==="
ls -la /mnt/c/Users/akclark/AppData/Local/larp/ 2>&1 | head
find /mnt/c/Users/akclark/AppData/Local/larp -maxdepth 2 -name '*.ini' -o -maxdepth 2 -name '*.json' 2>/dev/null | head

echo
echo "=== D rpcrt4 / host-policy refusals in the run log ==="
grep -a 'outside the host policy' /mnt/c/Users/akclark/p32-run.log | tr -d '\r' | sed 's/.*refused/refused/' | sort | uniq -c | head -20

echo
echo "=== E swapchain failure count and first/last ==="
echo "  count = $(grep -ac 'swap chain: not made' /mnt/c/Users/akclark/p32-run.log)"
tr -d '\r' < /mnt/c/Users/akclark/p32-run.log | grep -a 'swap chain: not made' | head -2 | cut -c1-140
echo END