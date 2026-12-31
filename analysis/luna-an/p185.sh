#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
echo "=== vodka.exe ==="
tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>/dev/null | tr -cd '\11\12\15\40-\176'
echo "=== target/release top-level (newest 12) ==="
ls -lat "$R" 2>/dev/null | head -14
echo "=== mods tree ==="
ls -laR "$R/mods" 2>/dev/null | head -60
echo "=== any viper.toml / preset_options / mod logs anywhere under target/release ==="
find "$R" -maxdepth 4 \( -name 'viper.toml' -o -name 'preset_options.txt' -o -name '*.log' -o -name 'preset_keys.txt' -o -name 'preset_pins.txt' -o -name 'presets.txt' \) -printf '%TY-%Tm-%Td %TH:%TM  %10s  %p\n' 2>/dev/null | head -40
echo "=== settings.toml content ==="
cat "$R/mods/viper_appearance_menu/settings.toml" 2>/dev/null
echo "=== gta6-staging search ==="
find /mnt/c/gta6-staging -maxdepth 4 \( -name 'viper*' -o -name 'preset_options.txt' -o -name 'settings.toml' \) -printf '%TY-%Tm-%Td %TH:%TM  %10s  %p\n' 2>/dev/null | head -30
echo "=== DiVIne.log tail ==="
tail -25 "$R/mods/DiVIne/DiVIne.log" 2>/dev/null | tr -cd '\11\12\15\40-\176'
echo "=== run log: mod/viper/appearance lines ==="
grep -aiE 'viper|appearance|preset|mod |\.dll|\.asi|fallback|outfit' /mnt/c/Users/akclark/p50-run.log 2>/dev/null | tail -40
echo "=== run log size/mtime ==="
ls -la /mnt/c/Users/akclark/p50-run.log 2>/dev/null
echo DONE