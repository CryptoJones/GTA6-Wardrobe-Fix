#!/bin/bash
set -u
M=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
R=/mnt/c/Users/akclark/source/repos/git.vodka.build

echo "=== is vodka running ==="
tasklist.exe /FI "IMAGENAME eq vodka.exe" /FO CSV 2>&1 | tr -cd '\11\12\15\40-\176'

echo
echo "=== DiVIne.log FULL (final) ==="
ls -l "$M/mods/DiVIne/DiVIne.log" 2>&1
cat "$M/mods/DiVIne/DiVIne.log" 2>&1 | tr -cd '\11\12\15\40-\176'

echo
echo "=== DiVIne.log: any revert / closet / dress line ever ==="
grep -ainE 'closet|dress|going back|keeping them|incomplete|piece off' "$M/mods/DiVIne/DiVIne.log" 2>&1 | tr -cd '\11\12\15\40-\176'
echo "(end)"

echo
echo "=== DiVIne.ini current keep_clothes line ==="
grep -ain 'keep_clothes\|fitness_keep\|rest_save' "$M/mods/DiVIne/DiVIne.ini" 2>&1 | tr -cd '\11\12\15\40-\176'

echo
echo "=== p50-run.log size / mtime ==="
ls -l /mnt/c/Users/akclark/p50-run.log 2>&1

echo
echo "=== p50-run.log: clothing / outfit / ped component lines ==="
grep -ainE 'outfit|cloth|wardrobe|torso|top[^a-z]|drawable|ped.*(change|component)|component' /mnt/c/Users/akclark/p50-run.log 2>&1 | tail -60 | tr -cd '\11\12\15\40-\176'
echo "(end)"

echo
echo "=== p50-run.log tail 40 ==="
tail -40 /mnt/c/Users/akclark/p50-run.log 2>&1 | tr -cd '\11\12\15\40-\176'

echo
echo "=== VODKA hooks.rs: size + hook registrations ==="
ls -l "$R/crates/larp-game/src/hooks.rs" 2>&1
grep -c '' "$R/crates/larp-game/src/hooks.rs" 2>&1
grep -anE 'fn |const |static |pub ' "$R/crates/larp-game/src/hooks.rs" 2>&1 | head -80 | tr -cd '\11\12\15\40-\176'

echo
echo "=== VODKA: where hooks are installed / registered ==="
grep -ranE 'hooks::|install_hook|add_hook|register_hook|hook_at|patch_at' "$R/crates" "$R/apps" --include='*.rs' 2>&1 | head -40 | tr -cd '\11\12\15\40-\176'

echo
echo "=== VODKA: game function name table (_q suffixed) ==="
grep -ranE '"[a-z0-9_]+_q"' "$R/crates" "$R/apps" --include='*.rs' 2>&1 | head -40 | tr -cd '\11\12\15\40-\176'
echo "(end)"