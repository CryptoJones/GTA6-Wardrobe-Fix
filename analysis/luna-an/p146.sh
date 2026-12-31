#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
G=/mnt/c/gta6-staging
U=/mnt/c/Users/akclark
A=/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka

echo "=== 1. find viper.toml / settings.toml / viper.log / assignments.json ==="
for d in "$R" "$G" "$U" "$A"; do
  [ -d "$d" ] || continue
  find "$d" -maxdepth 4 \( -name 'viper.toml' -o -name 'settings.toml' -o -name 'viper.log' -o -name 'assignments.json' -o -name 'live_preview.json' \) 2>/dev/null | head -20
done

echo "=== 2. mods dir full listing ==="
ls -la "$R/mods" 2>&1 | head -20
ls -la "$R/mods/DiVIne" 2>&1 | head -20

echo "=== 3. any *.toml under release + gta6 ==="
find "$R" -maxdepth 3 -name '*.toml' 2>/dev/null | head -20
find "$G" -maxdepth 3 -name '*.toml' 2>/dev/null | head -20

echo "=== 4. dll: strings mentioning dir/env for config ==="
V="$R/mods/viper_appearance_menu.dll"
LC_ALL=C strings -a -n 5 "$V" 2>/dev/null | grep -ai 'VIPER_\|_DIR\|exe_dir\|current_dir\|appdata\|documents' | cut -c1-140 | head -25
echo P146 DONE
