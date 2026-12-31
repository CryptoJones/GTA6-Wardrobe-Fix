#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/crates/larp-hle/src/modules/gameinput
clean() { tr -cd '\11\12\15\40-\176'; }
echo "=== menu_key consumers across the crate ==="
grep -rn 'menu_key()\|set_menu_key\|menu_key ==' "$R/.." 2>/dev/null | grep -v '^.*tests\.rs' | head -20 | clean
echo; echo "=== GameInput keyboard device creation / enable ==="
grep -rn 'GameInputCreate\|CreateForKeyboard\|Keyboard.*Device\|DeviceKind\|GameInputCreateForDevice' "$R/gameinput.rs" 2>/dev/null | head -20 | clean
echo; echo "=== where keys are read out of GameInput readings ==="
grep -rn 'ReadingKind\|KeyboardState\|VirtualKey\|readings\|Signal' "$R/gameinput.rs" 2>/dev/null | head -25 | clean
