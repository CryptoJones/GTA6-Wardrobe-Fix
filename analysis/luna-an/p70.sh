#!/bin/bash
U=/mnt/c/Users/akclark
D="$U/AppData/Roaming/app.skuza.vodka/data/7952987A"
clean() { tr -cd '\11\12\15\40-\176'; }
echo "=== settings.ini (size $(wc -c < "$D/settings.ini" 2>/dev/null)) ==="
cat "$D/settings.ini" 2>&1 | clean | head -80
echo; echo "=== grep menu_key / key in settings.ini ==="
grep -in 'key\|menu\|panel\|overlay' "$D/settings.ini" 2>&1 | clean | head -25
echo; echo "=== game-window.json ==="
cat "$D/game-window.json" 2>&1 | clean | head -5
echo; echo "=== crashes.log tail ==="
tail -c 2000 "$D/crashes.log" 2>&1 | clean
echo; echo "=== repo: who writes settings.ini ==="
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
grep -rn --include=*.rs 'settings\.ini' "$R/crates" 2>/dev/null | head -12 | clean
