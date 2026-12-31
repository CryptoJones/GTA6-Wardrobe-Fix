set -u
echo "=== before ==="
tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>/dev/null | tr -cd '\11\12\15\40-\176'
echo "=== stopping ==="
taskkill.exe /F /IM vodka.exe 2>&1 | tr -cd '\11\12\15\40-\176'
sleep 4
echo "=== starting ==="
schtasks.exe /Run /TN VodkaHeadless 2>&1 | tr -cd '\11\12\15\40-\176'
sleep 45
echo "=== after ==="
tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>/dev/null | tr -cd '\11\12\15\40-\176'
echo
echo "=== mod log now? ==="
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
for f in "$R/mods/viper_appearance_menu.log" "$R/viper.log"; do
  if [ -e "$f" ]; then echo "PRESENT $f"; tail -40 "$f"; else echo "absent $f"; fi
done
