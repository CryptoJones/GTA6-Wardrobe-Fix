set -u
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
D=$R/mods/viper_appearance_menu.dll
echo "=== DLL strings: viper runtime markers ==="
strings -a "$D" 2>/dev/null | grep -iE 'viper\.toml|settings\.toml|preset_options|viper\.log|GetModuleFileName' | sort -u | head -20
echo "=== DLL strings: config log lines ==="
strings -a "$D" 2>/dev/null | grep -iE 'config: embedded|saved setting|mods\\\\' | sort -u | head -20
echo "=== does VODKA export GetModuleFileNameW? (search vodka.exe + gameinput.dll) ==="
strings -a "$R/vodka.exe" 2>/dev/null | grep -ixE 'GetModuleFileNameW|GetModuleFileNameA' | sort -u
echo "--- larp-hle export lists ---"
grep -rn 'GetModuleFileName' /mnt/c/Users/akclark/source/repos/git.vodka.build/crates --include=*.rs 2>/dev/null | tr -cd '\11\12\15\40-\176' | head -20
