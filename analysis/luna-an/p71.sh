#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/crates/larp-hle/src/modules/gameinput
clean() { tr -cd '\11\12\15\40-\176'; }
echo "=== raw input vs window queue ==="
grep -rn 'RegisterRawInputDevices\|WM_INPUT\|RIM_TYPEKEYBOARD\|GetRawInputData' "$R" 2>/dev/null | head -15 | clean
echo; echo "=== WM_KEYDOWN handling in mnk.rs ==="
grep -n 'WM_KEYDOWN\|WM_SYSKEYDOWN\|WM_CHAR\|WM_KEYUP' "$R/mnk.rs" 2>/dev/null | head -20 | clean
echo; echo "=== settings_message signature + menu_open ==="
grep -n 'fn settings_message\|fn menu_open\|fn set_menu_open\|static MENU_OPEN' "$R/mnk.rs" 2>/dev/null | head -10 | clean
echo; echo "=== any env var that forces the menu closed at launch ==="
grep -rn --include=*.rs 'LARP_NO_SETTINGS\|LARP_MENU\|LARP_OVERLAY\|LARP_HIDE_MENU\|menu_open().*then\|start_open\|open_at_launch' "$R/.." 2>/dev/null | head -15 | clean
