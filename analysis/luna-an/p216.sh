M=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/DiVIne

echo "=== vodka alive? ==="
tasklist.exe /FI "IMAGENAME eq vodka.exe" /FO CSV 2>/dev/null | tr -d '\r'

echo
echo "=== outfits.txt tail (is Lucia - Topless present and well-formed?) ==="
tail -3 "$M/outfits.txt" | cat -A
echo "--- line count ---"
wc -l < "$M/outfits.txt"

echo
echo "=== DiVIne.ini relevant keys ==="
grep -n 'keep_clothes\|bank_lock\|cash_lock\|controller\|dressing\|loading' "$M/DiVIne.ini" | cat -A

echo
echo "=== DiVIne.log full (fresh run) ==="
cat "$M/DiVIne.log" 2>/dev/null | tr -d '\r'

echo
echo "=== any closet/dressing lines already? ==="
grep -n 'closet\|dress\|going back\|gave way\|faulted' "$M/DiVIne.log" 2>/dev/null | tr -d '\r' | tail -30