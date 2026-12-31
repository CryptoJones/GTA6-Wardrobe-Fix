#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
clean() { tr -cd '\11\12\15\40-\176'; }
cd "$R" || exit 1

echo "=== view.rs 95..125 ==="
sed -n '95,125p' crates/larp-hle/src/settings/menu/view.rs | clean

echo
echo "=== hide key definitions ==="
grep -rn --include=*.rs 'hide_key' crates apps | head -25 | clean

echo
echo "=== DISMISS_KEY / F10 / F11 ==="
grep -rn --include=*.rs 'DISMISS_KEY\|VK_F10\|VK_F11\|0x79\|0x7A' crates/larp-gpu/src/overlay crates/larp-hle/src/settings crates/larp-game/src/settings.rs | head -25 | clean

echo
echo "=== how the menu is opened/closed (gameinput) ==="
grep -rn --include=*.rs -i 'settings menu\|open_menu\|menu_open\|toggle_menu' crates/larp-hle/src | head -30 | clean