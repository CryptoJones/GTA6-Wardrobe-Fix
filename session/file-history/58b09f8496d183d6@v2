M=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/DiVIne

echo "=== keep_clothes / locks in the 14:04 backup (pre-experiment) ==="
grep -n 'keep_clothes\|bank_lock\|cash_lock\|controller' "$M/DiVIne.ini.bak-20261230" | cat -A

echo
echo "=== restore keep_clothes to the pre-experiment value ==="
OLD=$(grep '^keep_clothes=' "$M/DiVIne.ini.bak-20261230" | tr -d '\r' | cut -d= -f2)
echo "pre-experiment keep_clothes=$OLD"
sed -i "s/^keep_clothes=.\r\?$/keep_clothes=$OLD\r/" "$M/DiVIne.ini"
grep -n 'keep_clothes\|bank_lock\|cash_lock\|controller' "$M/DiVIne.ini" | cat -A

echo
echo "=== rotate DiVIne.log so the next run is clean ==="
if [ -f "$M/DiVIne.log" ]; then
  cp "$M/DiVIne.log" "$M/DiVIne.log.pre-$(date +%H%M%S)"
  : > "$M/DiVIne.log"
  echo "log rotated, now $(wc -c < "$M/DiVIne.log") bytes"
fi

echo
echo "=== relaunch vodka in the console session ==="
powershell.exe -NoProfile -ExecutionPolicy Bypass -File 'C:\Users\akclark\launch-vodka.ps1' 2>&1 | tr -d '\r' | tail -20
sleep 25
echo
echo "=== vodka after launch ==="
tasklist.exe /FI "IMAGENAME eq vodka.exe" /FO CSV 2>/dev/null | tr -d '\r'
echo
echo "=== DiVIne.log head ==="
head -40 "$M/DiVIne.log" 2>/dev/null | tr -d '\r'