set -u
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
echo "=== release dir: toml/log files ==="
ls -la "$R" 2>/dev/null | grep -Ei '\.(toml|log|ini|txt)$'
echo
echo "=== exact existence checks ==="
for f in "$R/viper.toml" "$R/viper.log" "$R/mods/viper_appearance_menu.log" \
         "$R/mods/viper_appearance_menu/settings.toml" "$R/viper_appearance_menu.toml" \
         "$R/mods/viper_appearance_menu.toml"; do
  if [ -e "$f" ]; then echo "PRESENT $(stat -c '%s %y' "$f") $f"; else echo "absent  $f"; fi
done
echo
echo "=== any viper* anywhere under the repo (bounded) ==="
timeout 120 find /mnt/c/Users/akclark/source/repos/git.vodka.build -maxdepth 4 -iname 'viper*' 2>/dev/null | head -40
echo
echo "=== VODKA mod loader: does it read a toml sidecar? ==="
L=/mnt/c/Users/akclark/source/repos/git.vodka.build/crates
timeout 60 grep -rn 'toml' "$L"/larp-hle/src/mods* "$L"/larp-hle/src/*mod* 2>/dev/null | head -20
echo "--- loader files ---"
timeout 60 find /mnt/c/Users/akclark/source/repos/git.vodka.build/crates -maxdepth 4 -ipath '*mod*' -name '*.rs' 2>/dev/null | head -20
