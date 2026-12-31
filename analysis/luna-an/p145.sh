#!/bin/bash
M=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods
V="$M/viper_appearance_menu.dll"

echo "=== 1. byte offset of viper.toml / settings.toml ==="
LC_ALL=C grep -aob 'viper\.toml' "$V" 2>/dev/null | head -5
LC_ALL=C grep -aob 'settings\.toml' "$V" 2>/dev/null | head -5

echo "=== 2. context around viper.toml (offset +-600) ==="
off=$(LC_ALL=C grep -aob 'viper\.toml' "$V" 2>/dev/null | head -1 | cut -d: -f1)
if [ -n "$off" ]; then
  start=$((off-600)); [ $start -lt 0 ] && start=0
  dd if="$V" bs=1 skip=$start count=1400 2>/dev/null | LC_ALL=C tr -c '\11\12\15\40-\176' '\n' | LC_ALL=C grep -a '.' | head -60
fi

echo "=== 3. dll: any .toml path-ish strings ==="
LC_ALL=C strings -a -n 5 "$V" 2>/dev/null | grep -a '\.toml\|\.cfg\|\.json' | cut -c1-140 | head -25
echo P145 DONE
