#!/bin/bash
# p137: exact config shape viper saves -> so we can write the toml correctly.
M=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods
H="$M/viper_appearance_menu.ui.html"
V="$M/viper_appearance_menu.dll"

echo "=== 1. ui.html: the save handler (660-700) ==="
LC_ALL=C tr -d '\r' < "$H" 2>/dev/null | sed -n '660,700p' | cut -c1-300

echo "=== 2. ui.html: how cfg is assembled ==="
LC_ALL=C tr -d '\r' < "$H" 2>/dev/null | grep -n 'cfg\b\|cfg\[' | cut -c1-260 | head -30

echo "=== 3. ui.html: onConfig / loadConfig ==="
LC_ALL=C tr -d '\r' < "$H" 2>/dev/null | sed -n '490,520p' | cut -c1-260

echo "=== 4. viper dll: bytes around preset_mode ==="
LC_ALL=C strings -a -n 3 "$V" 2>/dev/null | grep -a 'preset_mode' | cut -c1-400 | head -10

echo "=== 5. viper dll: toml section headers ==="
LC_ALL=C strings -a -n 4 "$V" 2>/dev/null | grep -aoE '\[[a-z_]{3,24}\]' | sort -u | head -30

echo "=== 6. viper dll: appearance_menu section? ==="
LC_ALL=C strings -a -n 6 "$V" 2>/dev/null | grep -a 'appearance_menu' | cut -c1-200 | head -15
echo P137 DONE
