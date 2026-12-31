#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
clean() { tr -cd '\11\12\15\40-\176'; }
cd "$R" || exit 1

echo "=== menu_key() definition and default ==="
grep -rn --include=*.rs 'fn menu_key' crates | head -10 | clean
echo "--- body ---"
grep -rn -A14 --include=*.rs 'pub(crate) fn menu_key\|pub fn menu_key' crates | head -40 | clean

echo
echo "=== MENU_KEY static / default vk ==="
grep -rn --include=*.rs 'MENU_KEY\b' crates/larp-hle/src | head -20 | clean

echo
echo "=== TOGGLE / BACK consts in settings/menu ==="
grep -rn --include=*.rs 'const TOGGLE\|const BACK\|const PAD_BACK\|const CONFIRM' crates/larp-hle/src/settings/menu | head -20 | clean