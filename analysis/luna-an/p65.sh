#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
D=/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka
clean() { tr -cd '\11\12\15\40-\176'; }
cd "$R" || exit 1

echo "=== mnk.rs 370..435 (MENU_WINDOW set/use) ==="
sed -n '370,435p' crates/larp-hle/src/modules/gameinput/mnk.rs | clean

echo
echo "=== mnk.rs 3725..3760 ==="
sed -n '3725,3760p' crates/larp-hle/src/modules/gameinput/mnk.rs | clean

echo
echo "=== mnk.rs 3840..3895 (which window owns the keys) ==="
sed -n '3840,3895p' crates/larp-hle/src/modules/gameinput/mnk.rs | clean

echo
echo "=== who calls set_menu_open / creates the menu window ==="
grep -rn --include=*.rs 'set_menu_open\|menu_window\|create_menu' crates | head -25 | clean

echo
echo "=== persisted settings: files in the vodka data dir ==="
find "$D" -maxdepth 3 -type f 2>/dev/null | head -40 | clean

echo
echo "=== grep persisted config for the menu key ==="
grep -rail 'menu_key\|0x79\|"F10"\|f10' "$D" 2>/dev/null | head -10 | clean