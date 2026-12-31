#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
G=/mnt/c/gta6-staging/Game
echo "=== place settings.toml in the TITLE exe dir too ==="
mkdir -p "$G/mods/viper_appearance_menu"
printf '[mod]\npreset_mode = "off"\n' > "$G/mods/viper_appearance_menu/settings.toml"
ls -la "$G/mods/viper_appearance_menu/" 2>&1
cat "$G/mods/viper_appearance_menu/settings.toml" 2>&1
echo "=== also a viper.toml next to the title exe (harmless, covers the global-config path) ==="
printf '[mod]\npreset_mode = "off"\n' > "$G/viper.toml"
ls -la "$G/viper.toml" 2>&1
echo "=== start vodka detached (PowerShell Start-Process) ==="
taskkill.exe /F /IM vodka.exe >/dev/null 2>&1
sleep 2
powershell.exe -NoProfile -Command "Start-Process -FilePath 'C:\Users\akclark\vodka-headless.bat' -WindowStyle Normal" 2>&1 | tr -cd '\11\12\15\40-\176'
echo "=== wait 60s ==="
sleep 60
echo "=== vodka.exe ==="
tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>/dev/null | tr -cd '\11\12\15\40-\176'
echo "=== LOG HUNT: title exe dir ==="
find "$G" -maxdepth 3 \( -name '*.log' -o -name 'preset_options.txt' -o -name 'settings.toml' -o -name 'viper.toml' \) -printf '%TY-%Tm-%Td %TH:%TM %10s %p\n' 2>/dev/null
echo "=== LOG HUNT: target/release mods ==="
find "$R/mods" -maxdepth 3 \( -name '*.log' -o -name 'preset_options.txt' -o -name 'settings.toml' \) -printf '%TY-%Tm-%Td %TH:%TM %10s %p\n' 2>/dev/null
echo "=== run log tail ==="
tail -6 /mnt/c/Users/akclark/p50-run.log 2>/dev/null | tr -cd '\11\12\15\40-\176'
echo "=== run log mod lines ==="
grep -aiE 'vodka::mods|viper|appearance' /mnt/c/Users/akclark/p50-run.log 2>/dev/null | tail -10
echo DONE