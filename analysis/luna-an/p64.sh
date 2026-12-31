#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
clean() { tr -cd '\11\12\15\40-\176'; }
cd "$R" || exit 1

echo "=== are the on-screen strings VODKA's or the game's? ==="
for s in "Smooth frame pacing" "Sharpening filter" "Ray Reconstruction" "Reflex Frame Warp" "Next tab" "Empty Slot" "VCIA" "Image quality" "Frame generation"; do
  n=$(grep -rl --include=*.rs -F "$s" crates apps 2>/dev/null | head -3 | tr '\n' ' ')
  printf '%-24s rs=[%s]\n' "$s" "$n"
done

echo
echo "=== settings catalog row keys (Graphics tab) ==="
grep -n 'row("' crates/larp-hle/src/settings/menu/catalog.rs | head -60 | clean

echo
echo "=== is the menu an immediate-mode overlay or its own window? ==="
grep -rn --include=*.rs 'MENU_WINDOW' crates/larp-hle/src/modules/gameinput/mnk.rs | head -20 | clean