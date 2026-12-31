M=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/DiVIne

echo "=== EVERY file in mods/DiVIne/ (is there a saved-look file?) ==="
ls -la "$M" 2>/dev/null
echo "--- mods root ---"
ls -la /mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/ 2>/dev/null

echo
echo "=== the OTHER DiVIne.asi (downloads) vs installed ==="
ls -la /mnt/c/Users/akclark/Downloads/vodka-trainers-virustotal/ 2>/dev/null | head -30
echo "--- sha256 of both ---"
sha256sum /mnt/c/Users/akclark/Downloads/vodka-trainers-virustotal/DiVIne.asi \
          /mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/DiVIne.asi 2>/dev/null

echo
echo "=== any DiVIne docs / readme / changelog? ==="
find /mnt/c/Users/akclark/Downloads/vodka-trainers-virustotal -maxdepth 2 -iname '*.txt' -o -maxdepth 2 -iname '*.md' 2>/dev/null | head -20