cd /mnt/c/Users/akclark/source/repos/git.vodka.build || exit 1
echo "=== manifest.rs 315-335 ==="
sed -n '315,335p' crates/larp-gpu/src/pipeline/manifest.rs
echo "=== manifest.rs 1385,1398 ==="
sed -n '1385,1398p' crates/larp-gpu/src/pipeline/manifest.rs
echo "=== is LARP_CONTROLS a real read? grep env var tables ==="
grep -rn 'CONTROLS' --include=*.rs crates/larp-hle/src/settings/ 2>/dev/null | head -20
echo "=== settings.ini / bindings.ini on disk ==="
ls -la "/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/data" 2>/dev/null | head -40
echo "--- find bindings.ini ---"
find /mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka -maxdepth 4 -iname 'bindings.ini' -o -maxdepth 4 -iname 'settings.ini' 2>/dev/null | head
echo "=== bindings.ini content if any ==="
for f in $(find /mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka -maxdepth 4 \( -iname 'bindings.ini' -o -iname 'settings.ini' \) 2>/dev/null | head -4); do echo "--- $f ---"; head -80 "$f"; done
echo "=== game dir ini ==="
ls -la /mnt/c/gta6-staging/Game 2>/dev/null | grep -i 'ini' | head -20
echo "=== DONE ==="
