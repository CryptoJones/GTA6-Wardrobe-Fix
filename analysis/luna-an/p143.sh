#!/bin/bash
M=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods
H="$M/viper_appearance_menu.ui.html"
V="$M/viper_appearance_menu.dll"

echo "=== 1. toml still there? ==="
ls -la "$M"/*.toml 2>&1
LC_ALL=C cat -A "$M/viper_appearance_menu.toml" 2>&1

echo "=== 2. viper log now? ==="
for d in /mnt/c/Users/akclark/source/repos/git.vodka.build/target/release /mnt/c/gta6-staging /mnt/c/Users/akclark; do
  find "$d" -maxdepth 4 -name 'viper*log*' 2>/dev/null | head -5
done

echo "=== 3. ui.html: preset_mode option labels ==="
LC_ALL=C tr -d '\r' < "$H" 2>/dev/null | grep -n 'preset_mode' | cut -c1-220 | head -20

echo "=== 4. ui.html: text about fallback / anchor / top ==="
LC_ALL=C tr -d '\r' < "$H" 2>/dev/null | grep -oni 'fallback[^<"]\{0,90\}' | head -20

echo "=== 5. ui.html: mode descriptions ==="
LC_ALL=C tr -d '\r' < "$H" 2>/dev/null | grep -oni 'body_only[^<"]\{0,120\}\|clothing_only[^<"]\{0,120\}' | head -20
echo P143 DONE
