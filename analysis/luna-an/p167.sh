set -u
B=/mnt/c/Users/akclark/vodka-headless.bat
I=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/bindings.ini
cp "$B" "$B.bak-20261230-keybinds"
sed -i 's/^set LARP_PROMPTS=xbox.*/set LARP_PROMPTS=keys/' "$B"
sed -i 's/^Prompts = auto.*/Prompts = keys/' "$I"
echo "=== vodka-headless.bat after ==="; cat "$B"
echo "=== bindings.ini Prompts line ==="; grep -n '^Prompts' "$I"
echo "=== scheduled task ==="
/mnt/c/Windows/System32/schtasks.exe /Query /TN VodkaHeadless /FO LIST 2>&1 | tr -cd '\11\12\15\40-\176' | head -20
