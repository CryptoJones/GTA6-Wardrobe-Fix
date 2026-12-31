M=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/DiVIne
echo "=== locate DiVIne.asi ==="
timeout 100 find /mnt/c/Users/akclark/source/repos/git.vodka.build/target/release -maxdepth 5 -iname '*divine*' 2>/dev/null
echo "=== mods dir listing ==="
ls -la "$M" 2>/dev/null | tr -d '\r'
echo "=== FULL DiVIne.log ==="
cat "$M/DiVIne.log"
