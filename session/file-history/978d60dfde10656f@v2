#!/bin/bash
# p135: how does viper serialise its settings? Find the toml shape + the save path.
M=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods
H="$M/viper_appearance_menu.ui.html"
V="$M/viper_appearance_menu.dll"

echo "=== 1. ui.html: save / serialize logic ==="
LC_ALL=C tr -d '\r' < "$H" 2>/dev/null | grep -n 'saveBtn\|JSON.stringify\|settings.toml\|viper.toml\|other\[' | cut -c1-260 | head -25

echo "=== 2. ui.html: the postMessage / bridge to the dll ==="
LC_ALL=C tr -d '\r' < "$H" 2>/dev/null | grep -n 'postMessage\|window\.chrome\|viper\|__' | cut -c1-200 | head -20

echo "=== 3. viper strings: toml section / key=value shapes ==="
LC_ALL=C strings -a -n 3 "$V" 2>/dev/null | grep -aE '\[options\]|^\[|=[a-z_]*$' | grep -aiE 'preset|anchor|wardrobe|options|\[' | cut -c1-160 | head -30

echo "=== 4. viper strings: 'preset_mode' and neighbours ==="
LC_ALL=C strings -a -n 5 "$V" 2>/dev/null | grep -a 'preset_mode\|preset_clothing_only\|preset_options\|preset_current' | cut -c1-200 | head -20

echo "=== 5. where does viper look for its config? (dir/env strings) ==="
LC_ALL=C strings -a -n 6 "$V" 2>/dev/null | grep -aiE 'config|\.asi|mods|exodont|directory|GetModuleFileName' | cut -c1-200 | head -20

echo "=== 6. is there a second viper copy in Downloads (same hash?) ==="
md5sum /mnt/c/Users/akclark/Downloads/viper_appearance_menu.dll "$V" 2>&1
echo P135 DONE