cd /mnt/c/Users/akclark/source/repos/git.vodka.build || exit 1
echo "=== any 'CONTROLS' env read ==="
grep -rn 'var("LARP_CONTROLS")\|LARP_CONTROLS' --include=*.rs --include=*.md --include=*.ini --include=*.toml . 2>/dev/null | head -40
echo "=== controls.rs 1-90 ==="
sed -n '1,90p' crates/larp-hle/src/settings/menu/controls.rs
echo "=== bindings.ini mentions ==="
grep -rn 'bindings.ini' --include=*.rs --include=*.md . 2>/dev/null | head -30
echo "=== README docs mentioning LARP_ controls ==="
ls docs 2>/dev/null | head -40
echo "=== DONE ==="
