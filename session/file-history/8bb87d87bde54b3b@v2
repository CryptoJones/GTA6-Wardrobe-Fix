M=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/DiVIne
echo "=== keys in the PRE-EDIT backup (.bak-20261230-172520) ==="
grep -n 'keep_clothes\|bank_lock\|cash_lock\|controller\|fitness_keep\|rest_save' "$M/DiVIne.ini.bak-20261230-172520" | cat -A

echo
echo "=== every .bak of DiVIne.ini present ==="
ls -la "$M"/DiVIne.ini* 2>/dev/null | tr -s ' '

echo
echo "=== fix controller now that CRLF is in place (match with explicit CR) ==="
sed -i 's/^controller=1\r\?$/controller=0\r/' "$M/DiVIne.ini"
grep -n 'controller\|bank_lock\|cash_lock\|keep_clothes' "$M/DiVIne.ini" | cat -A

echo
echo "=== full diff: pre-edit backup vs now ==="
diff "$M/DiVIne.ini.bak-20261230-172520" "$M/DiVIne.ini" | cat -A
echo "(exit $?)"

echo
echo "=== vodka processes, twice, 5s apart ==="
tasklist.exe /FI "IMAGENAME eq vodka.exe" /FO CSV 2>/dev/null | tr -d '\r'
sleep 5
echo "--- 5s later ---"
tasklist.exe /FI "IMAGENAME eq vodka.exe" /FO CSV 2>/dev/null | tr -d '\r'