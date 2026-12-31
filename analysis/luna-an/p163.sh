set -u
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
echo "=== manifest.rs LARP_CONTROLS context ==="
sed -n '300,345p' $R/crates/larp-gpu/src/pipeline/manifest.rs
echo "=== manifest.rs 1380-1400 ==="
sed -n '1380,1400p' $R/crates/larp-gpu/src/pipeline/manifest.rs
echo "=== any LARP_CONTROLS read anywhere (broad) ==="
grep -rn 'LARP_CONTROLS' $R --include=*.rs | head -20
echo "=== mnk.rs prompt_mode + enabled + auto ==="
grep -n 'fn prompt_mode\|fn enabled\|PromptMode\|fn bound_keys' $R/crates/larp-hle/src/modules/gameinput/mnk.rs | head -40
