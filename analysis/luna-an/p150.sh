#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
D="$R/mods/DiVIne.asi"
V="$R/mods/viper_appearance_menu.dll"

echo "=== 1. DiVIne.asi: keep_clothes context ==="
LC_ALL=C grep -ao '.\{0,90\}keep_clothes.\{0,90\}' "$D" 2>/dev/null | head -8

echo "=== 2. DiVIne.asi: rest_save / fitness_keep context ==="
LC_ALL=C grep -ao '.\{0,70\}rest_save.\{0,70\}' "$D" 2>/dev/null | head -5

echo "=== 3. DiVIne.asi: strings mentioning top/shirt/torso/upper ==="
LC_ALL=C grep -aoi '.\{0,50\}\(tank\|shirt\|torso\|upper body\|no top\|topless\).\{0,50\}' "$D" 2>/dev/null | head -20

echo "=== 4. viper dll: strings with 'top' near outfit/slot ==="
LC_ALL=C grep -ao '.\{0,70\}\(top slot\|slot=top\|empty slot\|missing top\|refill\|topless\).\{0,70\}' "$V" 2>/dev/null | head -20

echo "=== 5. viper dll: all 'slot=' style strings ==="
LC_ALL=C grep -ao '.\{0,60\}slot=.\{0,60\}' "$V" 2>/dev/null | head -25
echo P150 DONE
