M=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/DiVIne
echo "=== FULL DiVIne.ini ($(wc -c < "$M/DiVIne.ini") bytes) ==="
cat -A "$M/DiVIne.ini" | sed 's/\$$//' | tr -d '\r'
echo "=== diff vs backup ==="
diff "$M/DiVIne.ini.bak-20261230" "$M/DiVIne.ini" && echo "(identical)"
echo "=== vodka running? ==="
tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>/dev/null | tr -d '\r' | head -5
