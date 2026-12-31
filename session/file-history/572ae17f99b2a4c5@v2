#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/crates
echo "=== A) xuser.rs lines 240-324 (register / find_for_device / vtables) ==="
sed -n '240,324p' /tmp/xuser.rs | clean
echo "=== B) is there an input package / controller service anywhere? ==="
grep -rnil -e 'InputPackage' -e 'XInputServer' -e 'ControllerState' -e 'GamepadState' -e 'input package' "$R" 2>/dev/null | head -15 | clean
echo "=== C) LARP_CONTROLS: what does it gate? ==="
grep -rn 'LARP_CONTROLS' "$R" 2>/dev/null | head -10 | clean
echo "=== D) does the gameinput module report a controller to the title? ==="
grep -rn 'XInput\|controller\|gamepad' "$R/larp-hle/src/modules/gameinput.rs" 2>/dev/null | head -20 | clean
echo "=== E) LARP_PROMPTS / live_icons meaning ==="
grep -rn 'live_icons\|LARP_PROMPTS\b' "$R" 2>/dev/null | head -12 | clean
echo "=== F) xg.rs / xgame.rs: which service GUIDs are registered ==="
for f in xg xgame xgameruntime xgameui; do
  echo "--- $f.rs ---"
  grep -n 'INTERFACES' -A14 "$R/larp-hle/src/modules/$f.rs" 2>/dev/null | head -20 | clean
done
echo "done"