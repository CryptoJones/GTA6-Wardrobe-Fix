#!/bin/bash
# p138: the viper log (fallback_guard evidence) + exact mod-object shape + write the toml.
M=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods
H="$M/viper_appearance_menu.ui.html"
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release

echo "=== 1. find viper_appearance_menu.log ==="
for d in "$R" /mnt/c/gta6-staging /mnt/c/Users/akclark /mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka; do
  ls -d "$d" >/dev/null 2>&1 || continue
  find "$d" -maxdepth 5 -name 'viper*' -name '*.log' 2>/dev/null | head -10
done

echo "=== 2. ui.html: the mod object construction ==="
LC_ALL=C tr -d '\r' < "$H" 2>/dev/null | grep -n 'const mod = \|mod\.preset_mode\|mod\.keep_anchor' | cut -c1-260 | head -20

echo "=== 3. ui.html: collect() start ==="
LC_ALL=C tr -d '\r' < "$H" 2>/dev/null | grep -n 'function collect' | cut -c1-120

echo "=== 4. write the toml ==="
cat > "$M/viper_appearance_menu.toml" <<'TOML'
[mod]
preset_mode = "off"
TOML
ls -la "$M/viper_appearance_menu.toml"
LC_ALL=C cat -A "$M/viper_appearance_menu.toml"
echo P138 DONE
