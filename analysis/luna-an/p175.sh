set -u
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
M="$R/mods/viper_appearance_menu"
mkdir -p "$M"
if [ -f "$M/settings.toml" ]; then cp "$M/settings.toml" "$M/settings.toml.bak-20261230-topless"; fi
printf '[mod]\npreset_mode = "off"\n' > "$M/settings.toml"
echo "=== wrote ==="; ls -la "$M"; echo "---"; cat "$M/settings.toml"
echo
echo "=== leaving the old sidecar in place for reference ==="
cat "$R/mods/viper_appearance_menu.toml"
