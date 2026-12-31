M=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/DiVIne
TS=$(date +%Y%m%d-%H%M%S)

echo "=== backup ==="
cp "$M/DiVIne.ini"    "$M/DiVIne.ini.bak-$TS"
cp "$M/outfits.txt"   "$M/outfits.txt.bak-$TS"
echo "backed up with suffix .bak-$TS"

echo "=== outfits.txt line endings (CRLF count / total lines) ==="
printf 'CR lines: %s   total lines: %s\n' "$(grep -c $'\r' "$M/outfits.txt")" "$(wc -l < "$M/outfits.txt")"

echo "=== normalize DiVIne.ini to CRLF, then edit ==="
sed -i 's/\r$//' "$M/DiVIne.ini"
sed -i 's/$/\r/' "$M/DiVIne.ini"
sed -i 's/^bank_lock=1$/bank_lock=0/' "$M/DiVIne.ini"
sed -i 's/^controller=1$/controller=0/' "$M/DiVIne.ini"
echo "--- resulting keys of interest (cat -A) ---"
grep -n 'keep_clothes\|bank_lock\|cash_lock\|controller\|^dressing\|^loading' "$M/DiVIne.ini" | cat -A
echo "--- diff vs pre-edit backup (should be exactly 2 lines) ---"
diff "$M/DiVIne.ini.bak-$TS" "$M/DiVIne.ini" | cat -A

echo "=== append Lucia - Topless to outfits.txt ==="
# Match whatever ending the file already uses.
if grep -q $'\r' "$M/outfits.txt"; then E=$'\r'; else E=''; fi
printf 'Lucia - Topless|1|F627EE5C:864B03AE,CA00E972:83BC550A%s\n' "$E" >> "$M/outfits.txt"
echo "--- last 3 lines of outfits.txt ---"
tail -3 "$M/outfits.txt" | cat -A

echo "=== kill vodka so the new config is picked up ==="
tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>/dev/null | tr -d '\r' | head -5
taskkill.exe /IM vodka.exe /F 2>&1 | tr -d '\r' | head -3
sleep 3
echo "--- after kill ---"
tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>/dev/null | tr -d '\r' | head -5