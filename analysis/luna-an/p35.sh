#!/bin/bash
# p35: B/C only — prove WSL->Windows env passthrough is the blocker, and write the bat.
cd /mnt/c/Users/akclark/source/repos/git.vodka.build/target/release || exit 1

echo "=== B no WSLENV ==="
LARP_DATA_DIR='C:\Users\akclark\AppData\Roaming\app.skuza.vodka\data' \
  timeout 40 ./vodka.exe config 2>&1 | tr -d '\r' | grep -a 'data_dir'

echo "=== B2 with WSLENV ==="
WSLENV='LARP_DATA_DIR/u' \
LARP_DATA_DIR='C:\Users\akclark\AppData\Roaming\app.skuza.vodka\data' \
  timeout 40 ./vodka.exe config 2>&1 | tr -d '\r' | grep -a 'data_dir'

echo "=== B3 with cmd.exe /c set (the guaranteed path) ==="
cmd.exe /c 'set LARP_DATA_DIR=C:\Users\akclark\AppData\Roaming\app.skuza.vodka\data&& vodka.exe config' 2>&1 | tr -d '\r' | grep -a 'data_dir'

echo
echo "=== C the bat ==="
ls -la /mnt/c/Users/akclark/vodka-headless.bat 2>&1
cat -A /mnt/c/Users/akclark/vodka-headless.bat 2>/dev/null | head -12
echo END