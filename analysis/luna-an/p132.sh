#!/bin/bash
# p132: which mod puts the top back? Full DiVIne log + viper fallback strings + configs.
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
M="$R/target/release/mods"
D="$M/DiVIne"
A="$M/DiVIne.asi"
V="$M/viper_appearance_menu.dll"
L=/mnt/c/Users/akclark/p50-run.log

echo "=== 1. FULL DiVIne.log ==="
cat "$D/DiVIne.log" 2>&1

echo "=== 2. DiVIne.log: the 'going back' guard lines ==="
grep -ain 'going back\|incomplete\|didn.t go on\|wasn.t taken\|kept for' "$D/DiVIne.log" 2>&1

echo "=== 3. run log: viper / appearance / wardrobe lines ==="
grep -ain 'viper\|appearance\|wardrobe\|am_get_state\|am_set_align' "$L" 2>/dev/null | cut -c1-200 | head -25

echo "=== 4. viper: fallback strings ==="
LC_ALL=C strings -a -n 6 "$V" 2>/dev/null | grep -i 'fallback' | cut -c1-240 | head -20

echo "=== 5. viper: top / torso / upper-body slot words ==="
LC_ALL=C strings -a -n 6 "$V" 2>/dev/null | grep -iE 'torso|upper body|upper-body|\btop\b|tank top|shirt slot' | cut -c1-240 | head -20

echo "=== 6. DiVIne strings: settings labels mentioning vehicle/car ==="
LC_ALL=C strings -a -n 12 "$A" 2>/dev/null | grep -iE 'vehicle|car |spawn' | grep -viE '^\?AV|^\.' | cut -c1-200 | head -25

echo "=== 7. where does viper persist? config files near the mod ==="
find "$R/target/release" -maxdepth 3 \( -iname '*appearance*' -o -iname 'custom_names*' -o -iname '*.toml' \) 2>/dev/null | head -20
ls -la /mnt/c/Users/akclark/AppData/Roaming/ 2>/dev/null | grep -iE 'viper|appear|divine|bbc' | head

echo "=== 8. any bbc-mods / vi_body present ==="
find /mnt/c/gta6-staging -maxdepth 4 -iname '*vi_body*' -o -maxdepth 4 -iname '*bbc*' 2>/dev/null | head -10
echo P132 DONE