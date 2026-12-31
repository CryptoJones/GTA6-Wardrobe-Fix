#!/bin/bash
# p134: find and dump viper's settings.toml / viper.toml, plus the full FLAGS defaults.
M=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods
H="$M/viper_appearance_menu.ui.html"
V="$M/viper_appearance_menu.dll"

echo "=== 1. hunt the toml/config files (bounded) ==="
for d in /mnt/c/Users/akclark/source/repos/git.vodka.build/target/release \
         /mnt/c/gta6-staging \
         /mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka \
         /mnt/c/Users/akclark/Documents \
         /mnt/c/Users/akclark/AppData/Local; do
  echo "--- root: $d"
  ls -d "$d" >/dev/null 2>&1 || { echo "   (root missing)"; continue; }
  find "$d" -maxdepth 5 \( -name 'settings.toml' -o -name 'viper.toml' -o -name 'pieces.txt' -o -name 'catalog.txt' -o -name 'preset_current.txt' -o -name 'custom_names.txt' -o -name 'live_preview.json' \) 2>/dev/null | head -20
done

echo "=== 2. anything named *viper* anywhere under C:\\Users\\akclark (maxdepth 6) ==="
find /mnt/c/Users/akclark -maxdepth 6 -iname '*viper*' 2>/dev/null | head -20

echo "=== 3. full FLAGS / KEYS line from ui.html ==="
LC_ALL=C tr -d '\r' < "$H" 2>/dev/null | grep -n 'const FLAGS' | cut -c1-1200

echo "=== 4. the full 'Preset & persist mode' description text ==="
LC_ALL=C tr -d '\r' < "$H" 2>/dev/null | sed -n '236,246p' | cut -c1-600

echo "=== 5. viper strings: the toml key names it reads/writes ==="
LC_ALL=C strings -a -n 4 "$V" 2>/dev/null | grep -aE '^(keep_anchor_accessory|preset_mode|preset_options|native_wardrobe|no_tights_cull|keep_lower_details|sliders_uncapped|persist_body_hair|preview|wardrobe_screen|only_my_character|replace_same_place|yield_scale_in_intimacy|load_bbc_plugins|menu|restore)$' | sort -u | head -30

echo "=== 6. viper strings: settings.toml context ==="
LC_ALL=C strings -a -n 6 "$V" 2>/dev/null | grep -a 'settings.toml\|viper.toml\|\.toml' | cut -c1-200 | head -20

echo "=== 7. DiVIne: does it call S_APPLY_OUTFIT / 0x0277_8520? ==="
LC_ALL=C strings -a -n 6 "$M/DiVIne.asi" 2>/dev/null | grep -aiE 'apply_outfit|applyOutfit|SET_PED_COMPONENT|setComponent|0277_8520|02778520' | cut -c1-200 | head -20
echo P134 DONE