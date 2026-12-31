#!/bin/bash
set -u
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
echo "=== repo top level ==="
ls "$R" 2>&1 | head -40
echo "=== anything named viper under the repo (bounded) ==="
timeout 120 find "$R" -maxdepth 4 -iname '*viper*' 2>/dev/null | head -30
echo "=== target/release listing (bins + mods) ==="
ls -l "$R/target/release" 2>&1 | grep -v '\.dll$' | head -40
echo "=== mods dir ==="
ls -l "$R/target/release/mods" 2>&1 | head -30
echo "=== docs / README mentions of viper or mods ==="
timeout 60 grep -rain -l 'viper' "$R" --include='*.md' --include='*.toml' 2>/dev/null | head -20
echo "=== exe: any .viper section now? ==="
timeout 60 objdump -h /mnt/c/gta6-staging/Game/game_scarlett_master.exe 2>&1 | head -25