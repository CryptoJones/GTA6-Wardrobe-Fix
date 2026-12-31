#!/bin/bash
M=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods
H="$M/viper_appearance_menu.ui.html"
V="$M/viper_appearance_menu.dll"

echo "=== 1. ui.html 225-250 ==="
LC_ALL=C tr -d '\r' < "$H" 2>/dev/null | sed -n '225,250p' | cut -c1-160

echo "=== 2. dll: .toml strings ==="
LC_ALL=C strings -a -n 4 "$V" 2>/dev/null | grep -a 'toml' | cut -c1-160 | head -20

echo "=== 3. dll: config path / mods dir strings ==="
LC_ALL=C strings -a -n 5 "$V" 2>/dev/null | grep -ai 'mods\\\\\|config\|\.ini\|load.*cfg\|cfg.*load' | cut -c1-160 | head -25

echo "=== 4. dll: preset_mode / applySettings / loadSettings ==="
LC_ALL=C strings -a -n 5 "$V" 2>/dev/null | grep -ai 'preset_mode\|applySettings\|loadSettings\|saveSettings\|writeConfig\|readConfig' | cut -c1-160 | head -20

echo "=== 5. dll: the word 'off' near modes ==="
LC_ALL=C strings -a -n 6 "$V" 2>/dev/null | grep -a 'clothing_only\|body_only' | cut -c1-200 | head -10
echo P144 DONE
