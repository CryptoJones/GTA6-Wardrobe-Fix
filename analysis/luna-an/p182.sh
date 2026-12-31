set -u
L=/mnt/c/Users/akclark/p50-run.log
echo "=== viper / appearance / preset lines ==="
grep -inE 'viper|appearance|preset|fallback|preset_mode|settings\.toml' "$L" | tr -cd '\11\12\15\40-\176' | head -40
echo "=== mod log files present? ==="
ls -la --time-style=full-iso /mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/*.log /mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/*.log 2>&1 | tr -cd '\11\12\15\40-\176'
echo "=== settings.toml on disk ==="
ls -la --time-style=full-iso /mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/viper_appearance_menu/ 2>&1 | tr -cd '\11\12\15\40-\176'
