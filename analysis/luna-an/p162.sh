cd /mnt/c/Users/akclark/source/repos/git.vodka.build || exit 1
echo "=== game bindings.ini (full) ==="
cat -A /mnt/c/gta6-staging/Game/bindings.ini | sed 's/\$$//' | head -60
echo
echo "=== plain ==="
cat /mnt/c/gta6-staging/Game/bindings.ini
echo "=== run.rs 240-290 ==="
sed -n '240,290p' apps/larp/src/run.rs
echo "=== mnk.rs 440-480 (prompt style) ==="
sed -n '440,480p' crates/larp-hle/src/modules/gameinput/mnk.rs
echo "=== grep LARP_CONTROLS all files ==="
grep -rn 'LARP_CONTROLS' . 2>/dev/null | grep -v '^\./target' | head -20
echo "=== DONE ==="
