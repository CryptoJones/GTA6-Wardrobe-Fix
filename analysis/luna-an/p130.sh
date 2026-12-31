#!/bin/bash
# p130: the topless-auto-restore bug. Read the two mods' configs and UI text.
M=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods
echo "=== 1. DiVIne.ini ==="
cat "$M/DiVIne/DiVIne.ini" 2>&1 | head -60
echo "=== 2. DiVIne dir ==="
ls -la "$M/DiVIne/" 2>&1
echo "=== 3. DiVIne.log tail ==="
tail -30 "$M/DiVIne/DiVIne.log" 2>&1
echo "=== 4. viper ui.html: setting keys ==="
LC_ALL=C tr -d '\r' < "$M/viper_appearance_menu.ui.html" 2>/dev/null | grep -oiE '(data-[a-z-]+|id="[a-z_]+"|>[A-Z][A-Za-z &/,-]{6,60}<)' | sort -u | head -80
echo "=== 5. viper ui.html: top/topless/restore words ==="
LC_ALL=C tr -d '\r' < "$M/viper_appearance_menu.ui.html" 2>/dev/null | grep -inE 'topless|top|restore|remember|last|re-?equip|put back' | cut -c1-200 | head -40
echo "=== 6. strings: put back / restore / remember ==="
LC_ALL=C strings -a -n 6 "$M/viper_appearance_menu.dll" 2>/dev/null | grep -iE 'put back|restore|remember|last worn|re-?equip|auto|topless|no top|without a top' | sort -u | head -40
echo "=== 7. DiVIne strings: closet / outfit logic ==="
LC_ALL=C strings -a -n 6 "$M/DiVIne.asi" 2>/dev/null | grep -iE 'topless|put back|restore|remember|last|auto|equip|unequip|remove' | sort -u | head -40
echo P130 DONE