set -u
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
echo "=== exact-path check for mod logs / preset_options ==="
for f in "$R/mods/viper_appearance_menu.log" "$R/viper_appearance_menu.log" "$R/viper.log" "$R/mods/preset_options.txt" "$R/preset_options.txt"; do
  if [ -e "$f" ]; then echo "EXISTS $f"; ls -la "$f"; else echo "absent $f"; fi
done
echo "=== deeper find (maxdepth 9, bounded) ==="
timeout 150 find /mnt/c/Users/akclark/source/repos/git.vodka.build/target/release -maxdepth 4 \( -name '*.log' -o -name 'preset_options.txt' -o -name 'settings.toml' -o -name 'viper.toml' \) 2>/dev/null | head -30
echo "=== data dir tree ==="
find /mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka -maxdepth 4 -type f 2>/dev/null | head -40
