#!/bin/bash
U=/mnt/c/Users/akclark
clean() { tr -cd '\11\12\15\40-\176'; }
echo "=== launcher-config.json ==="
cat "$U/AppData/Roaming/app.skuza.vodka/launcher-config.json" 2>&1 | clean
echo; echo "=== playtime.json ==="
cat "$U/AppData/Roaming/app.skuza.vodka/playtime.json" 2>&1 | clean
echo; echo "=== data/7952987A tree (2 levels) ==="
find "$U/AppData/Roaming/app.skuza.vodka/data/7952987A" -maxdepth 2 2>/dev/null | head -40 | clean
echo; echo "=== logs dir ==="
ls -la "$U/AppData/Roaming/app.skuza.vodka/logs/" 2>&1 | clean | head -15
