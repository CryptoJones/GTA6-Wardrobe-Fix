#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
H="$R/mods/viper_appearance_menu.ui.html"

echo "=== 1. ui.html lines 340-360 (the Save message) ==="
LC_ALL=C tr -d '\r' < "$H" | sed -n '340,360p' | cut -c1-260

echo "=== 2. every occurrence of 'toml' with 60 chars of context ==="
LC_ALL=C tr -d '\r' < "$H" | grep -n -o '.\{0,60\}toml.\{0,60\}' | head -30

echo "=== 3. loadFiles / readFile paths in ui.html ==="
LC_ALL=C tr -d '\r' < "$H" | sed -n '490,520p' | cut -c1-200
echo P148 DONE
