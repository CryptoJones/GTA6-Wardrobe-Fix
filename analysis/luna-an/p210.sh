M=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/DiVIne
echo "=== current DiVIne.ini head ==="
head -6 "$M/DiVIne.ini"
echo "=== backup head ==="
head -6 "$M/DiVIne.ini.bak-20261230"
echo "=== diff ==="
diff "$M/DiVIne.ini.bak-20261230" "$M/DiVIne.ini" && echo "(identical)"
echo "=== revert keep_clothes 0 -> 1 ==="
sed -i 's/^keep_clothes=0$/keep_clothes=1/' "$M/DiVIne.ini"
sed -n '1,6p' "$M/DiVIne.ini"
echo "=== vodka still alive? ==="
tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>/dev/null | tr -d '\r'
echo "=== DiVIne.log size/mtime ==="
ls -l "$M/DiVIne.log"
