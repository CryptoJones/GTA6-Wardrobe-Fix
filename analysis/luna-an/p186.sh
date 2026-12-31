#!/bin/bash
echo "=== C:/gta6-staging tree (depth 2) ==="
ls -la /mnt/c/gta6-staging/ 2>&1 | head -20
echo "--- Game ---"
ls -la /mnt/c/gta6-staging/Game/ 2>&1 | head -40
echo "=== any mods dir / viper artefacts under gta6-staging ==="
find /mnt/c/gta6-staging -maxdepth 3 -iname 'mods' -o -maxdepth 3 -iname 'viper*' -o -maxdepth 3 -iname 'settings.toml' -o -maxdepth 3 -iname 'preset_options.txt' 2>/dev/null | head -20
echo "=== tail of run log (last 25 lines) ==="
tail -25 /mnt/c/Users/akclark/p50-run.log 2>/dev/null | tr -cd '\11\12\15\40-\176'
echo "=== grep run log for image/path/main ==="
grep -aiE 'main image|image_path|game_scarlett|staging|exe' /mnt/c/Users/akclark/p50-run.log 2>/dev/null | head -20
echo DONE