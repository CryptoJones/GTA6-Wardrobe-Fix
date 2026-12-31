#!/bin/bash
# p136: mods tree + does the viper config dir/toml exist?
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
M="$R/mods"

echo "=== 1. mods dir listing ==="
ls -la "$M" 2>&1 | head -30

echo "=== 2. any viper_appearance_menu subdir / toml ==="
find "$M" -maxdepth 3 2>/dev/null | head -40

echo "=== 3. does viper_appearance_menu.toml exist? ==="
ls -la "$M/viper_appearance_menu.toml" 2>&1
ls -la "$R/viper_appearance_menu.toml" 2>&1

echo "=== 4. charedit present? ==="
find /mnt/c/Users/akclark /mnt/c/gta6-staging -maxdepth 6 -iname 'charedit*' 2>/dev/null | head -10

echo "=== 5. VIPER_MODS_DIR referenced in the bat / env? ==="
grep -ain 'VIPER\|LARP_' /mnt/c/Users/akclark/vodka-headless.bat 2>&1 | head -25
echo P136 DONE