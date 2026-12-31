#!/bin/bash
# p129: why does removing Lucia's top auto-restore the last top?
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
M=$R/target/release/mods
L=/mnt/c/Users/akclark/p50-run.log
echo "=== 1. mods dir ==="
ls -la "$M" 2>&1
echo "=== 2. configs beside the mods ==="
ls -la "$R/target/release/" 2>&1 | grep -iE 'ini|json|toml|cfg|xml|yaml' | head -30
echo "=== 3. viper/divine configs anywhere ==="
find "$R" -maxdepth 5 \( -iname '*viper*' -o -iname '*divine*' \) -not -path '*/target/debug/*' 2>/dev/null | head -30
echo "=== 4. appearance words in VODKA source ==="
grep -rain 'appearance\|outfit\|wardrobe\|clothing\|costume' "$R/crates/" --include=*.rs 2>/dev/null | cut -c1-150 | head -40
echo "=== 5. strings in the appearance mod ==="
for f in "$M"/*.dll "$M"/*.asi; do
  [ -f "$f" ] || continue
  echo "--- $f"
  LC_ALL=C strings -a -n 5 "$f" 2>/dev/null | grep -iE 'outfit|appear|shirt|cloth|equip|wardrobe|topless|nude|underwear' | sort -u | head -40
done
echo "=== 6. mod lines in the run log ==="
grep -ain 'viper\|divine' "$L" 2>/dev/null | cut -c1-180 | head -20
echo "=== 7. game staging top level ==="
ls -la /mnt/c/gta6-staging/ 2>&1 | head -20
echo "=== 8. Game dir ==="
ls -la /mnt/c/gta6-staging/Game 2>&1 | head -40
echo P129 DONE