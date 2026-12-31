set -u
echo "=== sessions ==="
qwinsta.exe 2>&1 | tr -cd '\11\12\15\40-\176'
echo "=== any vodka/game procs ==="
tasklist.exe /FO CSV 2>/dev/null | tr -cd '\11\12\15\40-\176' | grep -iE 'vodka|scarlett|game_scarlett|cmd\.exe|conhost' | head -20
echo "=== end task then re-run ==="
schtasks.exe /End /TN VodkaHeadless 2>&1 | tr -cd '\11\12\15\40-\176'
sleep 2
schtasks.exe /Run /TN VodkaHeadless 2>&1 | tr -cd '\11\12\15\40-\176'
sleep 25
echo "=== after 25s ==="
tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>&1 | tr -cd '\11\12\15\40-\176'
ls -la --time-style=full-iso /mnt/c/Users/akclark/p50-run.log
