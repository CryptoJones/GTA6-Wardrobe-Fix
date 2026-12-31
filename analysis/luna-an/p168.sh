set -u
D=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/viper_appearance_menu.dll
echo "=== .log / log-ish strings in the DLL ==="
strings -a $D 2>/dev/null | grep -i '\.log\|log_path\|viper_appearance_menu\.' | sort -u | head -30
echo "=== toml / config path strings ==="
strings -a $D 2>/dev/null | grep -i '\.toml\|preset_options\|\.ini$' | sort -u | head -20
echo "=== mods dir full tree ==="
find /mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods -maxdepth 3 -printf '%TY-%Tm-%Td %TH:%TM  %10s  %p\n' 2>/dev/null | sort
echo "=== any viper log anywhere on C: (bounded) ==="
timeout 120 find /mnt/c/Users/akclark -maxdepth 6 -name 'viper*log*' 2>/dev/null | head -20
