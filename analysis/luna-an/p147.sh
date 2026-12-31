#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
H="$R/mods/viper_appearance_menu.ui.html"

echo "=== 1. exe files present ==="
ls -la "$R"/*.exe 2>&1 | head -10

echo "=== 2. grep exes for viper.toml / settings.toml / appearance_menu.toml ==="
for e in "$R"/*.exe; do
  [ -f "$e" ] || continue
  echo "--- $(basename "$e")"
  LC_ALL=C grep -aoc 'viper\.toml' "$e" 2>/dev/null
  LC_ALL=C grep -aoc 'settings\.toml' "$e" 2>/dev/null
  LC_ALL=C grep -aoc 'viper_appearance_menu\.toml' "$e" 2>/dev/null
done

echo "=== 3. ui.html: saveParsed / filename / write ==="
LC_ALL=C tr -d '\r' < "$H" 2>/dev/null | grep -n 'saveParsed\|viperMod\.\|fileName\|\.toml' | cut -c1-180 | head -25

echo "=== 4. ui.html: 690-730 ==="
LC_ALL=C tr -d '\r' < "$H" 2>/dev/null | sed -n '690,730p' | cut -c1-180
echo P147 DONE
