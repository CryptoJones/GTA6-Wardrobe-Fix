#!/bin/bash
# p133: the fallback_guard. Full messages, current settings, and where settings persist.
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
M="$R/target/release/mods"
V="$M/viper_appearance_menu.dll"
H="$M/viper_appearance_menu.ui.html"
L=/mnt/c/Users/akclark/p50-run.log

echo "=== 1. run log: fallback / anchor / outfit ==="
grep -ain 'fallback\|anchor\|outfit\|closet\|DiVIne' "$L" 2>/dev/null | cut -c1-200 | head -25

echo "=== 2. every fallback_guard message, full ==="
LC_ALL=C strings -a -n 8 "$V" 2>/dev/null | grep -a 'fallback_guard' | tr '\001\002\003\004\005\006\007\b\t' '\n\n\n\n\n\n\n\n' | grep -a 'fallback_guard' | cut -c1-200 | sort -u | head -30

echo "=== 3. anchor accessory strings, full ==="
LC_ALL=C strings -a -n 8 "$V" 2>/dev/null | grep -ai 'anchor' | cut -c1-300 | head -15

echo "=== 4. ui.html: preset_mode options + defaults ==="
LC_ALL=C tr -d '\r' < "$H" 2>/dev/null | grep -n -A3 -B3 'preset_mode' | cut -c1-200 | head -40

echo "=== 5. ui.html: keep_anchor_accessory row ==="
LC_ALL=C tr -d '\r' < "$H" 2>/dev/null | grep -n -B2 -A6 'keep_anchor_accessory' | cut -c1-220 | head -30

echo "=== 6. viper: file names it writes/reads ==="
LC_ALL=C strings -a -n 5 "$V" 2>/dev/null | grep -aE '\.txt$|\.ini$|\.toml$|\.json$|\.cfg$' | sort -u | head -30

echo "=== 7. search for those files on disk ==="
for n in custom_names.txt preset_pins.txt; do
  find /mnt/c/Users/akclark /mnt/c/gta6-staging -maxdepth 6 -name "$n" 2>/dev/null | head -5
done
echo "--- AppData/Roaming dirs ---"
ls /mnt/c/Users/akclark/AppData/Roaming/ 2>/dev/null | head -40
echo P133 DONE