set -u
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
echo "=== Enabled default in mnk.rs ==="
grep -n 'enabled' $R/crates/larp-hle/src/modules/gameinput/mnk.rs | grep -i 'default\|"Enabled"\|b.enabled =' | head -20
echo "=== parse: Enabled key ==="
grep -n '"Enabled"\|Enabled' $R/crates/larp-hle/src/modules/gameinput/mnk.rs | head -20
echo "=== input.txt ==="
ls -la /mnt/c/Users/akclark/input.txt 2>&1
echo "--- content (first 40 lines) ---"
head -40 /mnt/c/Users/akclark/input.txt 2>&1
echo "=== p50-run.log: bindings / mnk / prompts / gamepad lines ==="
grep -in 'binding\|mnk\|prompt\|gamepad\|keyboard\|mouse\|input_script\|LARP_PROMPTS\|LARP_CONTROLS' /mnt/c/Users/akclark/p50-run.log | head -40
echo "=== is vodka running? ==="
/mnt/c/Windows/System32/tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>&1 | tr -cd '\11\12\15\40-\176'
echo "=== mods dir listing ==="
ls -la $R/target/release/mods/ 2>&1
